--- Point to package 
local PkgDir = "/lus/eagle/projects/EnzymeSim/Programs"
local Pkg    = "amber23"
local Base   = tostring(pathJoin(PkgDir, Pkg))

--- module load
---depends_on("spack-pe-gnu/0.8.1 ")
depends_on("PrgEnv-gnu/8.5.0")
depends_on("spack-pe-gnu/0.8.1")
depends_on("boost/1.82.0-gcc12")
depends_on("fftw/3.3.10")
depends_on("bzip2")

--- From `amber.sh` ($LMOD_DIR/sh_to_modulefile /path/to/amber.sh > 23.lua)
setenv("AMBERHOME", Base)
prepend_path("PATH", pathJoin(Base, "bin"))
prepend_path("LD_LIBRARY_PATH", pathJoin(Base, "lib"))
prepend_path("MKLROOT", pathJoin("/soft/compilers/oneapi/release/2025.0/mkl/2025.0"))

if (mode() == "unload") then
    unsetenv(   "AMBERHOME"             , Base)
    remove_path("LD_LIBRARY_PATH"       , pathJoin(Base, "lib"))
    remove_path("PATH"                  , pathJoin(Base, "bin"))
    remove_path("MKLROOT", pathJoin("/soft/compilers/oneapi/release/2025.0/mkl/2025.0"))
end

--- Description of software (`module whatis [module name]`)
whatis('AmberTools23 with our modified sander.MPI.')
whatis('Patches: qmhub.patch, sinr_at23.patch, sqm_at23.patch, and sinr_at23.patch')

--- Examples: How to use package (`module help [module name]`)
help([[
mpiexec -n $NCPUS --ppe $NCPUS sander.MPI
]])

family('amber')

