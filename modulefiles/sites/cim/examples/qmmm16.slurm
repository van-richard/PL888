#!/bin/bash
#SBATCH --account=sa-pi1-zyang2-1
#SBATCH --partition=batch
#SBATCH --nodes=1
#SBATCH --ntasks=16
#SBATCH --cpus-per-task=1
#SBATCH --hint=nomultithread
#SBATCH --mem=64G
#SBATCH --time=08:00:00
#SBATCH --job-name=qmmm16

set -euo pipefail
# Submit from your own writable simulation directory. No production inputs are
# provided by this example; replace the names in the final command as needed.
module purge
module use /scratch/van/github/PL888/modulefiles/sites/cim/conda
module use /scratch/van/github/PL888/modulefiles/sites/cim/apps
module load sander/26 qchem/7.0 qmhub2
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 QCTHREADS=1
export QM_QCHEM_THREADS=16 SANDER26_SHARED_CORES=16
export PYTHONNOUSERSITE=1 PYTHONDONTWRITEBYTECODE=1
export QCSCRATCH="${SLURM_TMPDIR:-/scratch/${USER:?}}/qchem-${SLURM_JOB_ID:?}"
mkdir -p "$QCSCRATCH"
mpirun -np 16 --map-by slot --bind-to none --mca mpi_yield_when_idle 1 --mca btl self,vader \
    sander.MPI -O -i qmmm.mdin -o qmmm.mdout -p system.parm7 \
    -c start.rst7 -r restart.rst7 -x trajectory.nc
