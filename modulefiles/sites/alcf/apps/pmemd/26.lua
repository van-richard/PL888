--- Point to package 
local PkgDir = "/lus/eagle/projects/EnzymeSim/Programs"
local Pkg    = "pmemd26"
local Base   = tostring(pathJoin(PkgDir, Pkg))

--- module load
depends_on("PrgEnv-gnu/8.7.0")
depends_on("cudatoolkit-standalone/12.4.0")
depends_on("craype-x86-milan")
--- depends_on("craype-accel-nvidia80")
depends_on("cray-libsci/26.03.0")
depends_on("plumed/2.9.4-pe26.03-gnu14-serial")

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
whatis('Amber PMEMD 26 with the PE 26.03 GNU 14 serial PLUMED kernel')

--- Examples: How to use package (`module help [module name]`)
help([[
mpiexec -n $NCPUS --ppn $NCPUS pmemd.MPI

export CUDA VISIBLE DEVICES=0
pmemd.cuda
]])

family('amber')
