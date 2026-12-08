local base = pathJoin("/lus/eagle/projects/EnzymeSim/conda")
local env  = tostring(myModuleName())
local path = pathJoin(base, env)

--- load 
cmd=table.concat({"source ", pathJoin("/lus/eagle/projects/EnzymeSim/conda", env, "bin/activate")})
execute{cmd=cmd, modeA={"load"}}

setenv("VENV_HOME","")

--- unload
cmd=table.concat({"deactivate")})
execute{cmd=cmd, modeA={"unload"}}

family('conda')
