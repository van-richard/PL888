help([[
Weighted-ensemble Python (wepy 1.2+hpcc.1) with OpenMM 8.2.0 and Python 3.10.
The application packages match the working HPCC environment. PETE uses CUDA 12.1
runtime libraries to match its NVIDIA 530 driver, instead of HPCC's CUDA 12.4.
Use the bullet partition with --gres=gpu:rtx6000:1 (or more allocated GPUs).
Preserve Slurm's CUDA_VISIBLE_DEVICES. This module does not select GPU indices.
Source modulefiles/share-pete.sh, then module load we-openmm-cu121.
If base is loaded: module swap base we-openmm-cu121.
See modulefiles/examples/wepy-pete.md for validation and batch usage.
]])
whatis("Name: wepy / OpenMM CUDA 12.1 for PETE")
whatis("Version: wepy 1.2+hpcc.1, OpenMM 8.2.0, Python 3.10")
family("conda")
pushenv("PYTHONNOUSERSITE", "1")
depends_on("cuda/12.1")
local prefix = "/scratch/van/shared_envs/we-openmm-cu121"
if mode() == "load" and not isDir(prefix) then
    LmodError("The wepy Conda environment is not installed: " .. prefix)
end
execute{cmd='source /home/van/miniforge3/bin/activate "' .. prefix .. '"', modeA={"load"}}
execute{cmd='if [ "${CONDA_PREFIX:-}" = "' .. prefix .. '" ]; then conda deactivate; fi', modeA={"unload"}}
