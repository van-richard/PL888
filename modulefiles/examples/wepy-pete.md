# wepy and OpenMM on PETE

The environment is `/scratch/van/shared_envs/we-openmm-cu121`. wepy controls
weighted-ensemble sampling and REVO resampling; OpenMM is the molecular-dynamics
engine and uses CUDA inside a GPU allocation.

The installed Python application packages match the working HPCC environment,
including Python 3.10.22, OpenMM 8.2.0, wepy 1.2+hpcc.1, NumPy 1.26.4, and the
patched CSNAnalysis package. The wepy patch fixes the upstream runner's undefined
`get_parameter_derivs` assignment; it does not change forces or resampling formulas.
All non-CUDA Conda package builds are preserved, together with the installed pip
overlay. 8,159 application-file hashes were checked against the source.

PETE's tested Quadro RTX 6000 driver is 530.30.02. The CUDA runtime layer therefore
uses CUDA 12.1 instead of HPCC's CUDA 12.4: `cuda-version=12.1`,
`cuda-nvrtc=12.1.105`, and `libcufft=11.0.2.54`. These are the only three changed
Conda packages. The OpenMM package itself is unchanged. OpenMM 8.2 generates PTX
at runtime, so the compiler/runtime must match the driver's supported PTX level.
See [NVIDIA's compatibility guidance](https://docs.nvidia.com/deploy/cuda-compatibility/minor-version-compatibility.html)
and [OpenMM 8.2's CUDA implementation](https://github.com/openmm/openmm/blob/8.2.0/platforms/cuda/src/CudaContext.cpp).

## Activate

In a clean module session:

```bash
source /home/van/github/PL888/modulefiles/share-pete.sh
module load we-openmm-cu121
python -c 'import openmm; print(openmm.__version__)'
```

If the `base` module is already loaded, replace the `module load` command with:

```bash
module swap base we-openmm-cu121
```

The module activates the absolute shared prefix and loads `cuda/12.1`.
It preserves Slurm's `CUDA_VISIBLE_DEVICES`, disables user-site Python packages
while loaded, and restores those module settings when unloaded. The helper only
initializes Lmod and adds PETE module paths; it does not change shell startup files.
Direct activation is also possible after sourcing Miniforge's Conda initialization:
load `cuda/12.1` first, then use
`conda activate /scratch/van/shared_envs/we-openmm-cu121`.

## Batch use

```bash
#!/bin/bash
#SBATCH --partition=bullet
#SBATCH --gres=gpu:rtx6000:1
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=8G
#SBATCH --time=01:00:00
#SBATCH --export=NONE
set -euo pipefail
source /home/van/github/PL888/modulefiles/share-pete.sh
module purge
module load we-openmm-cu121
export OPENMM_CPU_THREADS="$SLURM_CPUS_PER_TASK"
export OMP_NUM_THREADS="$SLURM_CPUS_PER_TASK"
export OPENBLAS_NUM_THREADS=1
python /absolute/path/to/your_wepy_driver.py
```

Select OpenMM's `CUDA` platform explicitly in the driver; do not silently fall
back to CPU. CUDA device index 0 is the first device visible inside the allocation,
not a request for physical GPU 0. For multiple workers, assign local device indices
within the Slurm allocation. PETE's bullet nodes provide two or four RTX 6000 GPUs;
a ten-GPU, single-node HPCC request cannot be reused unchanged here. Scientific
inputs and production simulation drivers are separate from this environment setup.

## Validation and provenance

The compact installation and execution receipt is stored in
`/scratch/van/shared_envs/we-openmm-cu121/share/wepy-pete/validation.json`.
GPU validation passed in job **8335005** on **bullet10** (Quadro RTX 6000),
including a clean module round trip, on November 17, 2026.
The receipt records the actual GPU node/job, exact application versions, the CUDA-only
package differences, source/archive checksums, and completed checks.

Validation includes the official OpenMM installation test; explicit CUDA MD;
four weighted walkers undergoing REVO; HDF5 write/read; atomic checkpoint save,
reload and a resumed cycle; native geomm alignment; patched CSNAnalysis/NetworkX
compatibility; dependency checks; and module load/swap/unload/reload in a clean
Slurm batch environment. The small wepy test verifies installation and restart
mechanics; it is not a production-system benchmark.

Temporary environment archives, packaging tools, package caches created for the
installation, and smoke-test outputs are removed after successful validation.
The installed environment, these module definitions/instructions, and the compact
validation record remain. The source HPCC environment and unrelated PETE modules,
environments and jobs are left unchanged.
