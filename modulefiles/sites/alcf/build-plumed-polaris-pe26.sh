#!/bin/bash
# Build separate serial and MPI PLUMED 2.9.4 kernels on Polaris after the
# August 2026 HPE PE 26.03 upgrade. Run this script on Polaris, not locally.

set -euo pipefail

script_revision="2026-08-21.5"
mode="all"
action="fresh"
run_tests="false"
for argument in "$@"; do
    case "${argument}" in
        all|serial|mpi) mode="${argument}" ;;
        resume|--resume)
            if [[ "${action}" == "reset" || "${action}" == "status" ]]; then
                echo "Choose only one of resume, reset, or status." >&2
                exit 2
            fi
            action="resume"
            ;;
        reset|--reset)
            if [[ "${action}" == "resume" || "${action}" == "status" ]]; then
                echo "Choose only one of resume, reset, or status." >&2
                exit 2
            fi
            action="reset"
            ;;
        status|--status)
            if [[ "${action}" == "resume" || "${action}" == "reset" ]]; then
                echo "Choose only one of resume, reset, or status." >&2
                exit 2
            fi
            action="status"
            ;;
        --test) run_tests="true" ;;
        -h|--help)
            echo "Usage: $0 [all|serial|mpi] [resume|reset|status] [--test]"
            echo "  resume  reuse an existing configured source tree"
            echo "  reset   archive existing source/install trees and rebuild cleanly"
            echo "  status  inspect configured and installed trees without modifying them"
            echo "  --test  run the full regression suite (MPI requires a PBS allocation)"
            exit 0
            ;;
        *)
            echo "Unknown argument: ${argument}" >&2
            echo "Usage: $0 [all|serial|mpi] [resume|reset|status] [--test]" >&2
            exit 2
            ;;
    esac
done

host_name="$(hostname -f)"
case "${host_name}" in
    *polaris*) ;;
    *)
        echo "This script must run on Polaris; current host is ${host_name}." >&2
        exit 2
        ;;
esac

if [[ "${action}" == "status" && "${run_tests}" == "true" ]]; then
    echo "--test cannot be combined with status." >&2
    exit 2
fi

if [[ "${run_tests}" == "true" && "${mode}" != "serial" && -z "${PBS_JOBID:-}" ]]; then
    echo "MPI regression tests require a Polaris PBS allocation." >&2
    echo "Run without --test, test only the serial build, or enter an allocation." >&2
    exit 2
fi

project_root="/lus/eagle/projects/EnzymeSim"
source_root="${project_root}/Programs/source"
install_root="${project_root}/Programs"
plumed_version="2.9.4"
cray_mpich_version="9.1.0"
jobs="${PLUMED_BUILD_JOBS:-8}"
test_threads="${PLUMED_TEST_THREADS:-1}"

canonical_source="${source_root}/plumed-${plumed_version}"
serial_source="${source_root}/plumed-${plumed_version}-pe26.03-gnu14-serial-src"
serial_prefix="${install_root}/plumed-${plumed_version}-pe26.03-gnu14-serial"
mpi_source="${source_root}/plumed-${plumed_version}-pe26.03-gnu14-mpi-src"
mpi_prefix="${install_root}/plumed-${plumed_version}-pe26.03-gnu14-mpi"
backup_stamp="$(date -u +%Y%m%dT%H%M%SZ)"

resolved_script="$(readlink -f "$0" 2>/dev/null || printf '%s' "$0")"
echo "PLUMED Polaris build script revision: ${script_revision}"
echo "Script: ${resolved_script}"
echo "Canonical source: ${canonical_source}"
echo "Serial build tree: ${serial_source}"
echo "Serial install prefix: ${serial_prefix}"
echo "MPI build tree: ${mpi_source}"
echo "MPI install prefix: ${mpi_prefix}"

validate_canonical_source() {
    local detected_version

    if [[ ! -d "${canonical_source}" ]]; then
        echo "PLUMED source directory is missing on Polaris: ${canonical_source}" >&2
        exit 1
    fi
    if [[ ! -x "${canonical_source}/configure" ]]; then
        echo "PLUMED configure script is missing or not executable:" >&2
        echo "  ${canonical_source}/configure" >&2
        exit 1
    fi
    if [[ ! -f "${canonical_source}/VERSION.txt" ]]; then
        echo "PLUMED VERSION.txt is missing: ${canonical_source}/VERSION.txt" >&2
        exit 1
    fi

    detected_version="$(awk '!/^[[:space:]]*(#|$)/ { version=$1 } END { print version }' \
        "${canonical_source}/VERSION.txt")"
    if [[ "${detected_version}" != "${plumed_version}" ]]; then
        echo "Expected PLUMED ${plumed_version}, but ${canonical_source} reports:" >&2
        echo "  ${detected_version:-unknown}" >&2
        exit 1
    fi

    echo "Using read-only canonical source: ${canonical_source}"
}

if [[ "${action}" != "status" ]]; then
    validate_canonical_source
fi

module reset
module use /soft/modulefiles
module swap PrgEnv-nvidia PrgEnv-gnu/8.7.0
module load "cray-mpich/${cray_mpich_version}"
if module is-loaded craype-accel-nvidia80 >/dev/null 2>&1; then
    module unload craype-accel-nvidia80
fi
if module is-loaded darshan >/dev/null 2>&1; then
    module unload darshan
fi

# Do not let a previously loaded PLUMED module affect configure, linking, or
# validation. Module reset can leave inherited path entries in some shells.
unset PLUMED_ROOT PLUMED_KERNEL PLUMED_VARIANT

sanitize_project_plumed_path() {
    local variable_name="$1"
    local current_value="${!variable_name:-}"
    local cleaned_value=""
    local path_entry
    local -a path_entries=()

    IFS=':' read -r -a path_entries <<< "${current_value}"
    for path_entry in "${path_entries[@]}"; do
        [[ -n "${path_entry}" ]] || continue
        case "${path_entry}" in
            "${install_root}"/plumed-*/lib)
                echo "Removing inherited PLUMED path from ${variable_name}: ${path_entry}"
                ;;
            *)
                if [[ -n "${cleaned_value}" ]]; then
                    cleaned_value+=":${path_entry}"
                else
                    cleaned_value="${path_entry}"
                fi
                ;;
        esac
    done

    if [[ -n "${cleaned_value}" ]]; then
        export "${variable_name}=${cleaned_value}"
    else
        unset "${variable_name}"
    fi
}

for path_variable in LD_LIBRARY_PATH LIBRARY_PATH CPLUS_INCLUDE_PATH CPATH; do
    sanitize_project_plumed_path "${path_variable}"
done

export CRAYPE_LINK_TYPE=dynamic
export CRAY_ADD_RUNPATH=yes

cray_mpich_root="/opt/cray/pe/mpich/${cray_mpich_version}"
if [[ ! -d "${cray_mpich_root}" ]]; then
    echo "Loaded Cray MPICH installation is missing: ${cray_mpich_root}" >&2
    exit 1
fi

if ! cray_runtime_path="$(CC --cray-print-opts=cray_ld_library_path)" ||
    [[ -z "${cray_runtime_path}" ]]; then
    echo "CC did not report a Cray runtime library path." >&2
    exit 1
fi
if [[ "${cray_runtime_path}" == *"/darshan/"* ]]; then
    echo "Darshan remains in the Cray compiler-wrapper runtime path:" >&2
    echo "  ${cray_runtime_path}" >&2
    exit 1
fi
if [[ ":${cray_runtime_path}:" != *":${cray_mpich_root}/"* ]]; then
    echo "The Cray compiler wrapper does not report the loaded MPICH installation:" >&2
    echo "  expected under ${cray_mpich_root}" >&2
    echo "  reported ${cray_runtime_path}" >&2
    exit 1
fi
export LD_LIBRARY_PATH="${cray_runtime_path}${LD_LIBRARY_PATH:+:${LD_LIBRARY_PATH}}"

echo "Cray compiler-wrapper runtime path: ${cray_runtime_path}"

module list

if [[ "${run_tests}" == "false" ]]; then
    echo "Full PLUMED regression tests are disabled; use --test to enable them."
fi
echo "Optional Python, generated Vim, and JSON syntax artifacts will not be built."

prepare_paths() {
    local source_dir="$1"
    local prefix_dir="$2"

    case "${action}" in
        fresh)
            if [[ -e "${source_dir}" ]]; then
                echo "Configured source tree already exists: ${source_dir}" >&2
                echo "Use --resume to reuse it or --reset for a clean rebuild." >&2
                exit 1
            fi
            if [[ -e "${prefix_dir}" ]]; then
                echo "Installation already exists: ${prefix_dir}" >&2
                echo "Use --resume to reuse it or --reset for a clean rebuild." >&2
                exit 1
            fi
            ;;
        resume)
            if [[ ! -f "${source_dir}/Makefile.conf" ]]; then
                echo "Cannot resume: ${source_dir}/Makefile.conf is missing." >&2
                echo "Use --reset for a clean rebuild." >&2
                exit 1
            fi
            ;;
        reset)
            if [[ -e "${source_dir}" ]]; then
                mv "${source_dir}" "${source_dir}.backup-${backup_stamp}"
                echo "Archived source tree as ${source_dir}.backup-${backup_stamp}"
            fi
            if [[ -e "${prefix_dir}" ]]; then
                mv "${prefix_dir}" "${prefix_dir}.backup-${backup_stamp}"
                echo "Archived installation as ${prefix_dir}.backup-${backup_stamp}"
            fi
            ;;
    esac
}

copy_source_if_needed() {
    local source_dir="$1"
    local stale_path

    if [[ "${action}" != "resume" ]]; then
        mkdir "${source_dir}"
        cp -a "${canonical_source}/." "${source_dir}/"

        # The shared source may have been configured previously. Clean only the
        # private build copy so compiler and MPI settings cannot leak forward.
        make -C "${source_dir}" fullclean
        rm -f "${source_dir}/config.status"

        for stale_path in \
            Makefile.conf sourceme.sh config.log config.status stamp-h \
            src/config/config.txt src/config/compile_options.sh; do
            if [[ -e "${source_dir}/${stale_path}" ]]; then
                echo "Stale configuration remains after cleaning:" >&2
                echo "  ${source_dir}/${stale_path}" >&2
                exit 1
            fi
        done
    fi
}

prepare_regression_tests() {
    local source_dir="$1"
    local vim_config="${source_dir}/regtest/basic/rt-vimsyntax/config"

    if [[ ! -f "${vim_config}" ]]; then
        echo "Expected Vim regression-test configuration is missing:" >&2
        echo "  ${vim_config}" >&2
        exit 1
    fi

    # PLUMED 2.9.4's vim2html test drives Vim interactively through stdin.
    # Modern noninteractive Vim on Polaris produces an empty annotation file.
    # This tests only the optional editor syntax highlighter, not the kernel.
    if ! grep -q 'PLUMED_POLARIS_SKIP_VIMSYNTAX' "${vim_config}"; then
        cat >> "${vim_config}" <<'EOF'

# PLUMED_POLARIS_SKIP_VIMSYNTAX
function plumed_custom_skip(){
    return 0
}
EOF
    fi
}

run_regression_tests() {
    local target="$1"

    # Prevent libgomp and threaded math libraries from exhausting the process
    # limit on shared Polaris login nodes. This affects tests only.
    env \
        CRAYBLAS_WARNING=0 \
        OMP_NUM_THREADS="${test_threads}" \
        OMP_THREAD_LIMIT="${test_threads}" \
        OPENBLAS_NUM_THREADS="${test_threads}" \
        MKL_NUM_THREADS="${test_threads}" \
        make "${target}"
}

validate_configured_variant() {
    local variant="$1"
    local source_dir="$2"
    local config="${source_dir}/src/config/config.txt"

    if [[ ! -f "${config}" ]]; then
        echo "PLUMED configuration summary is missing: ${config}" >&2
        exit 1
    fi

    if [[ "${variant}" == "serial" ]]; then
        if ! grep -q '^has mpi off$' "${config}"; then
            echo "Serial PLUMED unexpectedly enabled MPI." >&2
            exit 1
        fi
    elif ! grep -q '^has mpi on$' "${config}"; then
        echo "MPI was requested but PLUMED did not detect it." >&2
        echo "Check ${source_dir}/config.log and the loaded Cray PE modules." >&2
        exit 1
    fi
}

maybe_run_regression_tests() {
    local target="$1"

    if [[ "${run_tests}" == "true" ]]; then
        run_regression_tests "${target}"
    fi
}

clean_optional_artifacts() {
    local source_dir="$1"

    # PLUMED's top-level all target generates editor/documentation metadata.
    # Those files are not required by the kernel. In particular, Cray LibSci
    # can append a warning to stdout and thereby corrupt json/syntax.json.
    make -C "${source_dir}/vim" clean
    make -C "${source_dir}/json" clean
    echo "Removed optional generated Vim and JSON artifacts from ${source_dir}."
}

preflight_mpi_toolchain() {
    local preflight_dir
    local preflight_source
    local preflight_executable
    local dependency_report

    preflight_dir="$(mktemp -d "${TMPDIR:-/tmp}/plumed-mpi-preflight.XXXXXX")"
    preflight_source="${preflight_dir}/conftest.cpp"
    preflight_executable="${preflight_dir}/conftest"

    printf '%s\n' 'int main() { return 0; }' > "${preflight_source}"
    if ! CC -add-runpath -o "${preflight_executable}" "${preflight_source}"; then
        echo "The Cray C++/MPI wrapper could not compile its preflight program." >&2
        rm -rf -- "${preflight_dir}"
        return 1
    fi
    if ! dependency_report="$(ldd "${preflight_executable}" 2>&1)"; then
        echo "Could not inspect the Cray wrapper preflight executable:" >&2
        echo "${dependency_report}" >&2
        rm -rf -- "${preflight_dir}"
        return 1
    fi
    if grep -q 'not found' <<< "${dependency_report}"; then
        echo "The Cray wrapper preflight executable has missing libraries:" >&2
        grep 'not found' <<< "${dependency_report}" >&2
        rm -rf -- "${preflight_dir}"
        return 1
    fi
    if grep -qi 'libdarshan' <<< "${dependency_report}"; then
        echo "Darshan unexpectedly entered the Cray wrapper preflight executable:" >&2
        echo "${dependency_report}" >&2
        rm -rf -- "${preflight_dir}"
        return 1
    fi
    if ! "${preflight_executable}"; then
        echo "The Cray wrapper preflight executable compiled but could not run." >&2
        echo "LD_LIBRARY_PATH=${LD_LIBRARY_PATH:-<unset>}" >&2
        rm -rf -- "${preflight_dir}"
        return 1
    fi

    rm -rf -- "${preflight_dir}"
    echo "Cray C++/MPI wrapper compile-and-run preflight passed."
}

validate_kernel() {
    local variant="$1"
    local prefix_dir="$2"
    local kernel="${prefix_dir}/lib/libplumedKernel.so"
    local config="${prefix_dir}/lib/plumed/src/config/config.txt"
    local dependency_report
    local dynamic_report

    if [[ ! -f "${kernel}" ]]; then
        echo "Installed PLUMED kernel is missing: ${kernel}" >&2
        return 1
    fi
    if [[ ! -f "${config}" ]]; then
        echo "Installed PLUMED configuration is missing: ${config}" >&2
        return 1
    fi

    if ! dependency_report="$(ldd "${kernel}" 2>&1)"; then
        echo "Could not resolve runtime dependencies for ${kernel}:" >&2
        echo "${dependency_report}" >&2
        return 1
    fi
    if ! dynamic_report="$(readelf -d "${kernel}" 2>&1)"; then
        echo "Could not read dynamic dependencies for ${kernel}:" >&2
        echo "${dynamic_report}" >&2
        return 1
    fi

    if grep -q "not found" <<< "${dependency_report}"; then
        echo "Missing runtime dependency in ${kernel}:" >&2
        grep "not found" <<< "${dependency_report}" >&2
        return 1
    fi

    if grep -qi 'libdarshan' <<< "${dynamic_report}" ||
        grep -qi 'libdarshan' <<< "${dependency_report}"; then
        echo "Darshan unexpectedly appears in ${kernel}." >&2
        return 1
    fi

    if [[ "${variant}" == "serial" ]]; then
        if ! grep -q '^has mpi off$' "${config}"; then
            echo "Installed serial PLUMED configuration unexpectedly has MPI enabled." >&2
            return 1
        fi
        if grep -q 'Shared library: \[libmpi' <<< "${dynamic_report}"; then
            echo "Serial kernel unexpectedly links MPI: ${kernel}" >&2
            return 1
        fi
    else
        local mpi_dependency

        if ! grep -q '^has mpi on$' "${config}"; then
            echo "Installed MPI PLUMED configuration does not have MPI enabled." >&2
            return 1
        fi
        if ! grep -q 'Shared library: \[libmpi' <<< "${dynamic_report}"; then
            echo "MPI kernel does not have a dynamic MPI dependency: ${kernel}" >&2
            return 1
        fi
        mpi_dependency="$(grep -E 'libmpi[^[:space:]]*\.so' <<< "${dependency_report}" |
            head -n 1 || true)"
        if [[ -z "${mpi_dependency}" ]]; then
            echo "MPI kernel dependency could not be resolved by ldd: ${kernel}" >&2
            return 1
        fi
        if [[ "${mpi_dependency}" != *"${cray_mpich_root}/"* ]]; then
            echo "MPI kernel resolved MPI outside the loaded Cray MPICH installation:" >&2
            echo "  ${mpi_dependency}" >&2
            echo "  expected under ${cray_mpich_root}" >&2
            return 1
        fi
    fi

    if ! env CRAYBLAS_WARNING=0 \
        LD_LIBRARY_PATH="${prefix_dir}/lib:${LD_LIBRARY_PATH:-}" \
        "${prefix_dir}/bin/plumed" --no-mpi info --configuration; then
        echo "Installed PLUMED executable validation failed: ${prefix_dir}/bin/plumed" >&2
        return 1
    fi
    grep NEEDED <<< "${dynamic_report}" || true
}

report_variant_status() {
    local variant="$1"
    local source_dir="$2"
    local prefix_dir="$3"
    local status_code=0

    echo
    echo "===== PLUMED ${variant} status ====="
    if [[ -d "${source_dir}" ]]; then
        ls -ld "${source_dir}"
    else
        echo "Build tree is missing: ${source_dir}" >&2
        status_code=1
    fi

    if [[ -f "${source_dir}/Makefile.conf" ]]; then
        echo "Configured installation paths:"
        grep -E '^(prefix|exec_prefix|bindir|libdir)[[:space:]]*[:?+]?=' \
            "${source_dir}/Makefile.conf" || true
    else
        echo "Configured Makefile is missing: ${source_dir}/Makefile.conf" >&2
        status_code=1
    fi

    if [[ -d "${prefix_dir}" ]]; then
        echo "Resolved installation: $(realpath -e "${prefix_dir}")"
        ls -ld "${prefix_dir}"
        ls -l "${prefix_dir}/bin/plumed" "${prefix_dir}/lib/libplumedKernel.so" 2>&1 ||
            status_code=1
    else
        echo "Installation directory is missing: ${prefix_dir}" >&2
        status_code=1
    fi

    if ! validate_kernel "${variant}" "${prefix_dir}"; then
        status_code=1
    fi

    return "${status_code}"
}

print_install_summary() {
    local variant="$1"
    local prefix_dir="$2"

    echo
    echo "PLUMED ${variant} installation completed:"
    echo "  $(realpath -e "${prefix_dir}")"
    ls -l "${prefix_dir}/bin/plumed" "${prefix_dir}/lib/libplumedKernel.so"
}

build_serial() {
    prepare_paths "${serial_source}" "${serial_prefix}"
    copy_source_if_needed "${serial_source}"
    cd "${serial_source}"
    if [[ "${action}" != "resume" ]]; then
        env CXX=g++ CC=gcc FC="gfortran -fallow-argument-mismatch" ./configure \
            --prefix="${serial_prefix}" \
            --disable-mpi \
            --disable-external-blas \
            --disable-external-lapack
    fi
    if [[ "${run_tests}" == "true" ]]; then
        prepare_regression_tests "${serial_source}"
    fi
    make -j "${jobs}" lib
    validate_configured_variant serial "${serial_source}"
    maybe_run_regression_tests check
    clean_optional_artifacts "${serial_source}"
    make install
    maybe_run_regression_tests installcheck
    validate_kernel serial "${serial_prefix}"
    print_install_summary serial "${serial_prefix}"
}

build_mpi() {
    preflight_mpi_toolchain
    prepare_paths "${mpi_source}" "${mpi_prefix}"
    copy_source_if_needed "${mpi_source}"
    cd "${mpi_source}"
    if [[ "${action}" != "resume" ]]; then
        env CXX="CC -add-runpath" CC="cc -add-runpath" \
            FC="ftn -add-runpath -fallow-argument-mismatch" ./configure \
            --prefix="${mpi_prefix}" \
            --enable-mpi \
            --disable-external-blas \
            --disable-external-lapack
    fi
    if [[ "${run_tests}" == "true" ]]; then
        prepare_regression_tests "${mpi_source}"
    fi
    make -j "${jobs}" lib
    validate_configured_variant mpi "${mpi_source}"
    maybe_run_regression_tests check
    clean_optional_artifacts "${mpi_source}"
    make install
    maybe_run_regression_tests installcheck
    validate_kernel mpi "${mpi_prefix}"
    if [[ -n "${PBS_JOBID:-}" ]]; then
        env CRAYBLAS_WARNING=0 \
            LD_LIBRARY_PATH="${mpi_prefix}/lib:${LD_LIBRARY_PATH:-}" \
            mpiexec -n 2 --ppn 2 "${mpi_prefix}/bin/plumed" info --configuration
    else
        echo "Skipping the two-rank MPI launch outside a PBS allocation."
        echo "Run this in an interactive or batch allocation:"
        echo "  module load plumed/2.9.4-pe26.03-gnu14-mpi"
        echo "  mpiexec -n 2 --ppn 2 plumed info --configuration"
    fi
    print_install_summary mpi "${mpi_prefix}"
}

if [[ "${action}" == "status" ]]; then
    status_code=0
    case "${mode}" in
        all)
            report_variant_status serial "${serial_source}" "${serial_prefix}" || status_code=1
            report_variant_status mpi "${mpi_source}" "${mpi_prefix}" || status_code=1
            ;;
        serial)
            report_variant_status serial "${serial_source}" "${serial_prefix}" || status_code=1
            ;;
        mpi)
            report_variant_status mpi "${mpi_source}" "${mpi_prefix}" || status_code=1
            ;;
    esac

    if [[ "${status_code}" -eq 0 ]]; then
        echo "PLUMED ${mode} installation status is healthy."
    else
        echo "PLUMED ${mode} installation status found missing or invalid files." >&2
    fi
    exit "${status_code}"
fi

case "${mode}" in
    all)
        build_serial
        build_mpi
        ;;
    serial) build_serial ;;
    mpi) build_mpi ;;
esac

echo "PLUMED ${mode} build (${action}) completed successfully."
