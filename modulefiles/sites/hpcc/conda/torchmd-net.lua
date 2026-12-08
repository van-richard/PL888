help([[
Shared HPCC Conda environment: torchmd-net (Python 3.12.13).
Run workloads inside a Slurm compute allocation.

To expose the shared modules:
  source /home/van/github/PL888/modulefiles/share-hpcc.sh
  module load torchmd-net
If base is loaded, use: module swap base torchmd-net
Environment: /home/van/Programs/miniforge3/envs/torchmd-net
]])
whatis("Name: Conda environment torchmd-net")
whatis("Version: Python 3.12.13")
family("conda")
local prefix = "/home/van/Programs/miniforge3/envs/torchmd-net"
if mode() == "load" and not isDir(prefix) then
    LmodError("The torchmd-net Conda environment is not installed: " .. prefix)
end
execute{cmd="source /home/van/Programs/miniforge3/bin/activate " .. prefix,
        modeA={"load"}}
execute{cmd='if [ "${CONDA_PREFIX:-}" = "' .. prefix .. '" ]; then conda deactivate; fi',
        modeA={"unload"}}
