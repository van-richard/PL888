#!/usr/bin/env bash
#SBATCH --account=sa-pi1-zyang2-1
#SBATCH --partition=express
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --hint=nomultithread
#SBATCH --mem=4G
#SBATCH --time=00:05:00
#SBATCH --job-name=qmhub-peer-import

# Example for a willing ok001 member to submit from their own directory.
# A user may override --account with another account they are authorized to use.
# This tests access/imports only. It starts no Amber/Q-Chem calculation and does
# not write to Van's software, repositories, home, or scratch directories.
set -euo pipefail
umask 077
test -n "${SLURM_JOB_ID:-}" || { echo 'Submit through Slurm.' >&2; exit 2; }
test "$(type -t module)" = function || { echo 'Inherited Lmod is required.' >&2; exit 2; }
peer_user=$(id -un)
peer_uid=$(id -u)
case " $(id -nG) " in *' ok001 '*) ;; *) echo 'The current session needs ok001 membership.' >&2; exit 2 ;; esac
case $(hostname -s) in cim*|login*) echo 'Do not run on a login node.' >&2; exit 2 ;; esac
scheduler=$(scontrol show job -o "$SLURM_JOB_ID")
case " $scheduler " in *' JobState=RUNNING '*) ;; *) echo 'A running allocation is required.' >&2; exit 2 ;; esac
case " $scheduler " in *" BatchHost=$(hostname -s) "*|*" BatchHost=$(hostname -f) "*) ;; *) echo 'Not on the assigned batch host.' >&2; exit 2 ;; esac
if test -n "${CONDA_PREFIX:-}"; then
    echo 'Deactivate Conda before submitting this example so shared modules can select their own Python.' >&2
    exit 2
fi
peer_root="/scratch/$peer_user"
if ! test -e "$peer_root"; then mkdir "$peer_root"; fi
test -d "$peer_root" && test -O "$peer_root" && ! test -L "$peer_root"
work=$(mktemp -d "$peer_root/qmhub-peer-${SLURM_JOB_ID}-XXXXXX")
cd "$work"
exec > >(tee "$work/peer-access.log") 2>&1
printf 'Caller: %s uid=%s primary-group=%s\n' "$peer_user" "$peer_uid" "$(id -gn)"
id
printf 'Compute host: %s; diagnostic directory: %s\n' "$(hostname -f)" "$work"
if test "$peer_user" = van; then
    echo 'This is a Van-account smoke test; it does not demonstrate execution by another UID.'
else
    echo 'This execution uses the submitting UID and supplementary groups.'
fi
mkdir -p "$work/tmp" "$work/cache/xdg" "$work/cache/torch-extensions" "$work/cache/triton"
export TMPDIR="$work/tmp" XDG_CACHE_HOME="$work/cache/xdg"
export TORCH_EXTENSIONS_DIR="$work/cache/torch-extensions" TRITON_CACHE_DIR="$work/cache/triton"
export PYTHONNOUSERSITE=1 PYTHONDONTWRITEBYTECODE=1
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 QCTHREADS=1
unset PYTHONPATH PYTHONHOME CIM_QMHUB_OBSERVER CIM_QMHUB_OBSERVER_SHA256
for profile in qmhub2 qmhub2-mlpui; do
    module purge
    module use /scratch/van/github/PL888/modulefiles/sites/cim/conda
    module use /scratch/van/github/PL888/modulefiles/sites/cim/apps
    module load sander/26 qchem/7.0 "$profile"
    export QCSCRATCH="$work/qchem-$profile"
    mkdir "$QCSCRATCH"
    module -t list
    for executable in sander sander.MPI qchem qmhub python; do command -v "$executable"; done
    for executable in /scratch/van/Programs/sander/26/runtime/serial/libexec/sander \
        /scratch/van/Programs/sander/26/runtime/mpi/libexec/sander.MPI \
        /scratch/van/Programs/qchem/7.0/exe/qcprog.exe; do
        test -r "$executable" && test -x "$executable"
    done
    qmhub --preflight > "$work/$profile-preflight.json"
    cat "$work/$profile-preflight.json"
    python -I -B - "$profile" <<'PY'
import importlib
import json
from pathlib import Path
import sys
profile = sys.argv[1]
prefix = Path('/scratch/van/shared_envs') / profile
assert Path(sys.prefix).resolve() == prefix.resolve()
modules = ['numpy', 'scipy', 'qmhub', 'qmhub.helpmelib']
if profile == 'qmhub2-mlpui':
    modules += ['torch', 'mlpui']
origins = {}
for name in modules:
    module = importlib.import_module(name)
    origin = Path(module.__file__).resolve()
    assert origin.is_relative_to(prefix.resolve()), (name, str(origin))
    origins[name] = str(origin)
print(json.dumps({'profile': profile, 'python': sys.executable, 'imports': origins,
                  'isolated': bool(sys.flags.isolated), 'user_site_enabled': False}, indent=2))
PY
done
printf 'PASS shared imports under uid=%s; results: %s\n' "$peer_uid" "$work"
