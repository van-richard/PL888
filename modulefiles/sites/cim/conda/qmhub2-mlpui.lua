help([[
Cimarron QMHub vibing-mlpui, package baseline b5c26ff with MLPUI fae948d,
CPython 3.12, native helPME and PyTorch 2.11.0+cu128. The package baseline is
retained with the qualified SQM/LREC source overlay. See REPAIR_VALIDATION.md
and deployment provenance for the published repair commit.
Select Sander and Q-Chem separately. For CUDA compilation, explicitly load
cuda/12.8.1. Keep caches and simulation output in your own writable space.
No Conda activation or global library/thread overrides are applied.
]])
whatis("Cimarron QMHub/MLPUI: tested source pins and CUDA 12.8 PyTorch")
conflict("qmhub2", "qmhub")
local prefix = "/scratch/van/shared_envs/qmhub2-mlpui"
local launch = "/scratch/van/Programs/qmhub-launchers/qmhub2-mlpui"
if mode() == "load" then
    if (os.getenv("CONDA_PREFIX") or "") ~= "" then
        LmodError("Deactivate the active Conda environment before loading qmhub2-mlpui.")
    end
    if not isFile(pathJoin(prefix, "bin", "python")) or not isFile(pathJoin(launch, "qmhub")) then
        LmodError("The shared qmhub2-mlpui environment or launcher is missing.")
    end
end
prepend_path("PATH", pathJoin(prefix, "bin"))
prepend_path("PATH", launch)
pushenv("PYTHONNOUSERSITE", "1")
pushenv("PYTHONDONTWRITEBYTECODE", "1")
pushenv("PYTHONPATH", false)
pushenv("MLPUI_NEIGHBORS", "python")
local user = os.getenv("USER") or ""
if user ~= "" then
    local cache = pathJoin(os.getenv("SLURM_TMPDIR") or pathJoin("/scratch", user),
                           ".cache", "qmhub2-mlpui", os.getenv("SLURM_JOB_ID") or "interactive")
    for name, leaf in pairs({XDG_CACHE_HOME="xdg", TORCH_EXTENSIONS_DIR="torch-extensions", TRITON_CACHE_DIR="triton"}) do
        local existing = os.getenv(name) or ""
        pushenv(name, existing ~= "" and existing or pathJoin(cache, leaf))
    end
end
