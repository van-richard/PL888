help([[
Cimarron QMHub vibing in a shared CPython 3.12 environment. Package baseline
commit 4cde6ecc is retained with the qualified SQM/LREC source overlay.
See REPAIR_VALIDATION.md and deployment provenance for the published repair
commit. Native helPME is built for this host. Select Sander and Q-Chem
separately. This module selects executables without activating Conda or
changing backend libraries or thread settings. Run in your own work directory.
]])
whatis("Cimarron QMHub vibing: qmhub2 shared environment")
conflict("qmhub2-mlpui", "qmhub")
local prefix = "/scratch/van/shared_envs/qmhub2"
local launch = "/scratch/van/Programs/qmhub-launchers/qmhub2"
if mode() == "load" then
    if (os.getenv("CONDA_PREFIX") or "") ~= "" then
        LmodError("Deactivate the active Conda environment before loading qmhub2.")
    end
    if not isFile(pathJoin(prefix, "bin", "python")) or not isFile(pathJoin(launch, "qmhub")) then
        LmodError("The shared qmhub2 environment or launcher is missing.")
    end
end
prepend_path("PATH", pathJoin(prefix, "bin"))
prepend_path("PATH", launch)
pushenv("PYTHONNOUSERSITE", "1")
pushenv("PYTHONDONTWRITEBYTECODE", "1")
pushenv("PYTHONPATH", false)
local user = os.getenv("USER") or ""
if user ~= "" then
    local cache = pathJoin(os.getenv("SLURM_TMPDIR") or pathJoin("/scratch", user),
                           ".cache", "qmhub2", os.getenv("SLURM_JOB_ID") or "interactive")
    local existing = os.getenv("XDG_CACHE_HOME") or ""
    pushenv("XDG_CACHE_HOME", existing ~= "" and existing or cache)
end
