local base = pathJoin("/lus/eagle/projects/EnzymeSim/conda")
local env  = tostring(myModuleName())

--- module load
depends_on("conda/2024-04-29")

--- load 
cmd=table.concat({"conda activate ", pathJoin(base, env)})
execute{cmd=cmd, modeA={"load"}}

--- unload
if (mode() == "unload") then
    remove_path("PATH", pathJoin(base, "condabin"))
end

cmd ="unset CONDA_EXE; "..
    "unset CONDA_PYTHON_EXE; "..
    "unset CONDA_SHLVL; "..
    "unset _CE_CONDA"
execute{cmd=cmd, modeA={"unload"}}

family('conda')
