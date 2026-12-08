-- Auto-load the exact site conda version recorded during environment creation.
local prefix = "/lus/eagle/projects/EnzymeSim/conda/gen-compas-polaris"
local record = prefix .. ".conda-module"
local directory = splitFileName(myFileName())
local activation = pathJoin(directory, "../scripts/gen-compas-activate.sh")

whatis("Gen-COMPAS dedicated Python/CUDA environment on Polaris")
help([[
Load in Bash with: module load gen-compas-polaris
The site conda dependency is loaded automatically from the recorded version.
Requires scripts/gen-compas-activate.sh in the modulefiles tree.
Unload with module unload gen-compas-polaris; conda deactivates this prefix
before Lmod unloads dependencies. No manual conda-state cleanup is needed.
Unload before manually activating another environment or editing conda state.
NAMD's compiler/CUDA modules are loaded separately in its child process.
]])

-- Emit deactivation first, while the dependency's conda shell function still
-- exists. execute(modeA={"unload"}) would run too late, after dependency cleanup.
if mode() == "unload" then
    print('if [[ "${CONDA_PREFIX:-}" == "' .. prefix .. '" ]]; then conda deactivate; fi')
end

local file = io.open(record, "r")
local dependency = nil
if file then
    dependency = file:read("*l")
    file:close()
end
if not dependency or not dependency:match("^conda/[^%s]+$") then
    if mode() == "load" then
        LmodError("Missing/invalid site conda module record: " .. record)
    end
    return
end
if mode() == "load" and myShellName() ~= "bash" then
    LmodError("gen-compas-polaris activation is configured for Bash, including the supplied PBS scripts.")
end
if mode() == "load" and (not isDir(prefix) or not isFile(activation)) then
    LmodError("Missing conda prefix or activation helper: " .. activation)
end
depends_on(dependency)
-- Run in the caller after the dependency's deferred shell initialization,
-- rather than using source_sh during Lua evaluation.
execute{cmd='source "' .. activation .. '"', modeA={"load"}}
family("conda")
