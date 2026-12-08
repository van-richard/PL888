--- PLUMED 2.9.4 rebuilt for the Polaris HPE PE 26.03 environment.
local PkgDir = "/lus/eagle/projects/EnzymeSim/Programs"
local Pkg    = "plumed-2.9.4-pe26.03-gnu14-serial"
local Base   = tostring(pathJoin(PkgDir, Pkg))

depends_on("PrgEnv-gnu/8.7.0")

setenv("PLUMED_ROOT", Base)
setenv("PLUMED_KERNEL", pathJoin(Base, "lib", "libplumedKernel.so"))
setenv("PLUMED_VARIANT", "serial")
prepend_path("PATH", pathJoin(Base, "bin"))
prepend_path("LD_LIBRARY_PATH", pathJoin(Base, "lib"))
prepend_path("LIBRARY_PATH", pathJoin(Base, "lib"))
prepend_path("CPLUS_INCLUDE_PATH", pathJoin(Base, "include"))

whatis("PLUMED 2.9.4, serial build for Polaris PE 26.03 and GNU 14")
help([[
Use this module with one-process MD engines such as pmemd.cuda on one GPU.
This build deliberately has no MPI library dependency.
]])

family("plumed")
