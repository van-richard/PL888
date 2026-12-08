--- Point to package 
local PkgDir = "/lus/eagle/projects/EnzymeSim/Programs"
local Pkg    = "pmemd24"
local Base   = tostring(pathJoin(PkgDir, Pkg))
local PmemdCuda = pathJoin(Base, "bin", "pmemd.cuda")

if mode() == "load" and not isFile(PmemdCuda) then
    LmodError("amber/24 requires ", PmemdCuda,
              ". Check the PMEMD 24 installation on Polaris.")
end

--- module load
depends_on("PrgEnv-gnu/8.7.0")
depends_on("cudatoolkit-standalone/12.4.0")
depends_on("craype-x86-milan")

--- From `amber.sh` ($LMOD_DIR/sh_to_modulefile /path/to/amber.sh > VERSION.lua)
setenv("PMEMDHOME", Base)
prepend_path("LD_LIBRARY_PATH", pathJoin(Base, "lib"))
prepend_path("PATH", pathJoin(Base, "bin"))

if (mode() == "unload") then
    unsetenv("PMEMDHOME", Base)
    remove_path("LD_LIBRARY_PATH", pathJoin(Base, "lib"))
    remove_path("PATH", pathJoin(Base, "bin"))
end

--- Description of software (`module whatis [module name]`)
whatis("Amber PMEMD 24 single-GPU CUDA executable for Polaris PE 26.03")

--- Examples: How to use package (`module help [module name]`)
help([[
Use pmemd.cuda for a single-GPU Amber simulation on Polaris.

export CUDA_VISIBLE_DEVICES=0
pmemd.cuda -O -i input.mdin -p system.parm7 -c input.rst7
]])

family("amber")
