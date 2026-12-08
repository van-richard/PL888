help([[
Shared HPCC Conda environment: ambertools23 (Python 3.10.20).
Run workloads inside a Slurm compute allocation.

To expose the shared modules:
  source /home/van/github/PL888/modulefiles/share-hpcc.sh
  module load ambertools23
If base is loaded, use: module swap base ambertools23
Environment: /home/van/Programs/miniforge3/envs/ambertools23
]])
whatis("Name: Conda environment ambertools23")
whatis("Version: Python 3.10.20")
family("conda")
local prefix = "/home/van/Programs/miniforge3/envs/ambertools23"
if mode() == "load" and not isDir(prefix) then
    LmodError("The ambertools23 Conda environment is not installed: " .. prefix)
end
execute{cmd="source /home/van/Programs/miniforge3/bin/activate " .. prefix,
        modeA={"load"}}
execute{cmd='if [ "${CONDA_PREFIX:-}" = "' .. prefix .. '" ]; then conda deactivate; fi',
        modeA={"unload"}}
