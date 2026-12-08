--- Point to package 
local PkgDir = "/lus/eagle/projects/EnzymeSim/Programs"
local Pkg    = "amber23"
local Base   = tostring(pathJoin(PkgDir, Pkg))

--- module load
depends_on("PrgEnv-gnu/8.5.0")
depends_on("cray-mpich/8.1.32")
depends_on("cray-libsci/25.03.0")

--- From `amber.sh` ($LMOD_DIR/sh_to_modulefile /path/to/amber.sh > 23.lua)
setenv("AMBERHOME", Base)
prepend_path("PATH", pathJoin(Base, "bin"))
prepend_path("LD_LIBRARY_PATH", pathJoin(Base, "lib"))

if (mode() == "unload") then
    unsetenv(   "AMBERHOME"             , Base)
    remove_path("LD_LIBRARY_PATH"       , pathJoin(Base, "lib"))
    remove_path("PATH"                  , pathJoin(Base, "bin"))
end

--- Description of software (`module whatis [module name]`)
whatis('AmberTools23 with our modified sander.MPI.')
whatis('compiled on CRAY CRUX')

--- Examples: How to use package (`module help [module name]`)
help([[
mpiexec -n $NCPUS --ppe $NCPUS sander.MPI
]])

family('amber')

