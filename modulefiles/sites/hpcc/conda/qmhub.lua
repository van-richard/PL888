-- HPCC-only QM/MM compatibility policy; Q-Chem 6.1 is retired.
if mode() == "load" and (isloaded("qchem/6.1")) then
    LmodError("HPCC Q-Chem 6.1 was retired because its build lacks native scalar ESP file 1521.0 required by QMHub. Use the default qchem/7.0 with sander/26 and qmhub2, or explicitly select the qchem/6.3 fallback.")
end
conflict("qchem/6.1")
whatis("HPCC QM/MM policy: qchem/6.1 retired; default qchem/7.0; fallback qchem/6.3.")
help([[HPCC Q-Chem 6.1 was retired because its build lacks native scalar ESP file 1521.0 required by QMHub. Use the default qchem/7.0 with sander/26 and qmhub2, or explicitly select the qchem/6.3 fallback.]])

help([[
Shared HPCC Conda environment: qmhub (Python 3.10.15).
Run workloads inside a Slurm compute allocation.

To expose the shared modules:
  source /home/van/github/PL888/modulefiles/share-hpcc.sh
  module load qmhub
If base is loaded, use: module swap base qmhub
Environment: /home/van/Programs/miniforge3/envs/qmhub
]])
whatis("Name: Conda environment qmhub")
whatis("Version: Python 3.10.15")
family("conda")
local prefix = "/home/van/Programs/miniforge3/envs/qmhub"
if mode() == "load" and not isDir(prefix) then
    LmodError("The qmhub Conda environment is not installed: " .. prefix)
end
execute{cmd="source /home/van/Programs/miniforge3/bin/activate " .. prefix,
        modeA={"load"}}
execute{cmd='if [ "${CONDA_PREFIX:-}" = "' .. prefix .. '" ]; then conda deactivate; fi',
        modeA={"unload"}}
