local prefix = "/lus/eagle/projects/EnzymeSim/conda/qmhub2"
conflict("qmhub2-mlpui", "qmhub", "conda")

if mode() == "load" then
    if (os.getenv("CONDA_PREFIX") or "") ~= "" then
        LmodError("Deactivate the active Conda environment before loading qmhub2.")
    end
    if not isFile(pathJoin(prefix, "bin", "python")) then
        LmodError("The shared environment is missing: " .. prefix)
    end
end

-- Avoid activation hooks and a global Conda library path: native Sander and
-- Q-Chem must retain the compiler/runtime closure of their own installations.
prepend_path("PATH", pathJoin(prefix, "bin"))
pushenv("PYTHONNOUSERSITE", "1")
-- Empty clears inherited search directories and also works in Lmod 8's show
-- mode, where the boolean-unset form of pushenv raises a Lua type error.
pushenv("PYTHONPATH", "")
whatis("QMHub vibing: shared Crux/Polaris CPU environment")
help([[
Shared EnzymeSim qmhub2 environment, installed from the pinned vibing revision.
Select sander/26-shared and qchem/7-shared separately. This module selects Python
executables and isolates imports; it does not activate Conda or change thread
counts or library search paths. Unload it before selecting qmhub2-mlpui.
]])
