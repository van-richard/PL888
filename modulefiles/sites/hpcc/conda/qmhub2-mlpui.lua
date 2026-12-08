-- HPCC QMHub/MLPUI environment validated with Q-Chem 7.0 and Sander 26.
local prefix = "/home/van/Programs/miniforge3/envs/qmhub2-mlpui"
whatis("HPCC QMHub + MLPUI; PyTorch 2.6.0+cu124; CPU and H100 checks passed")
help([[
HPCC isolated QMHub/MLPUI environment with PyTorch 2.6.0 and CUDA 12.4.
QMHub b5c26ffb65b138a44d0373adfa3bdfe28c7a5fc1.
MLPUI fae948d1c8d78889a27cba9d213ffaac620f03ca.
Validated on glibc 2.17: installed/native PME tests, H100 synthetic QEq and
TensorNet checkpoints, and Q-Chem 7.0/Sander 26 water and selected I-PpoI checks.
Simulation acceptance selects Q-Chem/SQM; MLPUI model execution is covered
separately by the synthetic checkpoint tests.

Load the optional environment before Sander so its default does not replace it:
    module load qmhub2-mlpui sander/26 qchem/7.0
    export OMP_NUM_THREADS=1
    export QCTHREADS=8

This module selects executable PATH without Conda activation hooks or global
compiler-library overrides. Deactivate a manually active Conda environment and
unload other Python-environment modules before selecting it. It does not set
backend thread counts. Q-Chem threads are separate from Amber MPI ranks.
MLPUI_NEIGHBORS=python selects the CPU/CUDA PyTorch fallback; native QMHub PME
remains enabled. The complete stack loads its site FFTW dependency through
qchem/7.0. CUDA acceptance used an H100 with driver 550.54.14/API 12.4; select a
compatible GPU allocation for CUDA calculations.
No trained checkpoint accuracy is certified by package installation tests.

HPCC Q-Chem 6.1 was retired because its build lacks required native scalar ESP
output. Select the default qchem/7.0 or the explicit qchem/6.3 fallback.
]])
conflict("qmhub", "qmhub2", "qchem/6.1")
if mode() == "load" then
    if isloaded("qchem/6.1") then
        LmodError("HPCC Q-Chem 6.1 was retired; select the default qchem/7.0 or the qchem/6.3 fallback.")
    end
    if (os.getenv("CONDA_PREFIX") or "") ~= "" then
        LmodError("Deactivate the active Conda environment before loading qmhub2-mlpui.")
    end
    if not isFile(pathJoin(prefix, "bin", "python")) then
        LmodError("The isolated HPCC qmhub2-mlpui environment is missing: " .. prefix)
    end
end
prepend_path("PATH", pathJoin(prefix, "bin"))
pushenv("PYTHONNOUSERSITE", "1")
pushenv("PYTHONPATH", false)
pushenv("MLPUI_NEIGHBORS", "python")
family("conda")
