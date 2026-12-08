help([[
Shared perturbation response scanning (PRS) environment for HPCC.
Python 3.12.7, ProDy 2.6.1, AmberTools 23.6; CPU-only.

Run inside a Slurm compute allocation. To expose the shared modules:
  source /home/van/github/PL888/modulefiles/share-hpcc.sh
  module load prs_workflow
If base is loaded, use: module swap base prs_workflow

Installation and validation: /home/van/Programs/prs_workflow-offline/README.md
]])
whatis("Name: PRS workflow (ProDy / AmberTools)")
whatis("Version: ProDy 2.6.1, AmberTools 23.6, Python 3.12.7")
family("conda")
local prefix = "/home/van/Programs/miniforge3/envs/prs_workflow"
if mode() == "load" and not isDir(prefix) then
    LmodError("The prs_workflow Conda environment is not installed: " .. prefix)
end
execute{cmd="source /home/van/Programs/miniforge3/bin/activate " .. prefix,
        modeA={"load"}}
execute{cmd='if [ "${CONDA_PREFIX:-}" = "' .. prefix .. '" ]; then conda deactivate; fi',
        modeA={"unload"}}
