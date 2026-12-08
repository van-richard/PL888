local prefix = "/lus/eagle/projects/EnzymeSim/conda/qmhub2-mlpui"
conflict("qmhub2", "qmhub", "conda")

if mode() == "load" then
    if (os.getenv("CONDA_PREFIX") or "") ~= "" then
        LmodError("Deactivate the active Conda environment before loading qmhub2-mlpui.")
    end
    if not isFile(pathJoin(prefix, "bin", "python")) then
        LmodError("The shared environment is missing: " .. prefix)
    end
end

-- Keep Conda's libraries out of the MPI/OpenMP application search path.
prepend_path("PATH", pathJoin(prefix, "bin"))
pushenv("PYTHONNOUSERSITE", "1")
-- Use the show-compatible form supported by both deployed Lmod generations.
pushenv("PYTHONPATH", "")
local neighbors = os.getenv("MLPUI_NEIGHBORS")
if not neighbors or neighbors == "" then
    neighbors = "python"
end
-- Avoid compiling a host-specific extension at the first force evaluation.
-- Execute pushenv on unload too, so Lmod reverses the saved value even after
-- this module has replaced an originally unset/empty value with its default.
pushenv("MLPUI_NEIGHBORS", neighbors)
whatis("QMHub vibing-mlpui: shared Crux CPU / Polaris CPU+CUDA environment")
help([[
Shared EnzymeSim qmhub2-mlpui environment, installed from the pinned combined
branch. Select CPU execution on Crux; CUDA is also available on Polaris.
Select Sander, Q-Chem and PLUMED separately. This module isolates Python imports
without activation hooks, thread changes or global library overrides. It ships
no trained potential checkpoints. Unload it before selecting qmhub2.
For repeated MLPUI MD, use comm=2 in Sander's &qmhub namelist to keep the worker
and model resident; binary comm=1 remains available for reference checks.
]])
