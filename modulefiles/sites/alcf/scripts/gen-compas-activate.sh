#!/bin/bash
# Sourced by Lmod execute after site conda initialization, never by .bashrc.
gc_conda_activate_module() {
    local executable base prefix
    prefix="/lus/eagle/projects/EnzymeSim/conda/gen-compas-polaris"
    executable="${CONDA_EXE:-}"
    if [[ -z "$executable" ]]; then
        executable=$(type -P conda) || {
            printf '%s\n' 'Site conda executable is unavailable after initialization; inspect the recorded site module with module show.' >&2
            return 1
        }
    fi
    [[ -x "$executable" ]] || {
        printf 'Invalid site conda executable: %s\n' "$executable" >&2
        return 1
    }
    base=$("$executable" info --base) || return 1
    [[ -r "$base/etc/profile.d/conda.sh" ]] || {
        printf 'Missing conda shell initialization: %s\n' "$base" >&2
        return 1
    }
    source "$base/etc/profile.d/conda.sh" || return 1
    if [[ "${CONDA_PREFIX:-}" != "$prefix" ]]; then
        conda activate "$prefix" || return 1
    fi
}
gc_conda_activate_module || return 1
unset -f gc_conda_activate_module
