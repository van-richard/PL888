help([[
Weighted-ensemble Python and OpenMM for HPCC, with CUDA 12.4.
Use a guest-gpu allocation. Single-node multi-GPU runs are supported.
To expose these modules in Bash, source PL888/modulefiles/share-hpcc.sh.
See the guide for validated GPU nodes.
When base is loaded, use: module swap base we-openmm-cu124
See PL888/docs/wepy-hpcc.md for versions, offline installation, and GPU checks.
]])
whatis("Name: wepy / OpenMM CUDA 12.4")
whatis("Version: wepy 1.2+hpcc.1, OpenMM 8.2.0, Python 3.10")
family("conda")
depends_on("cuda/12.4")

local prefix = "/home/van/Programs/miniforge3/envs/we-openmm-cu124"
if mode() == "load" and not isDir(prefix) then
    LmodError("The we-openmm-cu124 Conda environment is not installed: " .. prefix)
end
execute{cmd="source /home/van/Programs/miniforge3/bin/activate " .. prefix,
        modeA={"load"}}
execute{cmd='if [ "${CONDA_PREFIX:-}" = "' .. prefix .. '" ]; then conda deactivate; fi',
        modeA={"unload"}}
