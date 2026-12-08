--- PLUMED 2.9.4 rebuilt for the Polaris HPE PE 26.03 environment.
local PkgDir = "/lus/eagle/projects/EnzymeSim/Programs"
local Pkg    = "plumed-2.9.4-pe26.03-gnu14-mpi"
local Base   = tostring(pathJoin(PkgDir, Pkg))
local CrayMpichLib = "/opt/cray/pe/mpich/9.1.0/ofi/gnu/12.3/lib"

depends_on("PrgEnv-gnu/8.7.0")
depends_on("cray-mpich/9.1.0")

local CrayLdLibraryPath = os.getenv("CRAY_LD_LIBRARY_PATH")
local CrayRuntimePaths = {}

setenv("PLUMED_ROOT", Base)
setenv("PLUMED_KERNEL", pathJoin(Base, "lib", "libplumedKernel.so"))
setenv("PLUMED_VARIANT", "mpi")
prepend_path("PATH", pathJoin(Base, "bin"))
if CrayLdLibraryPath and CrayLdLibraryPath ~= "" then
    for RuntimePath in string.gmatch(CrayLdLibraryPath, "([^:]+)") do
        table.insert(CrayRuntimePaths, RuntimePath)
    end
    for Index = #CrayRuntimePaths, 1, -1 do
        prepend_path("LD_LIBRARY_PATH", CrayRuntimePaths[Index])
    end
end
-- The 12.3 component is the ABI directory shipped by cray-mpich/9.1.0;
-- it is independent of the gcc-native/14 compiler module used to build PLUMED.
prepend_path("LD_LIBRARY_PATH", CrayMpichLib)
prepend_path("LD_LIBRARY_PATH", pathJoin(Base, "lib"))
prepend_path("LIBRARY_PATH", pathJoin(Base, "lib"))
prepend_path("CPLUS_INCLUDE_PATH", pathJoin(Base, "include"))

whatis("PLUMED 2.9.4, MPI build for Polaris PE 26.03, GNU 14, and Cray MPICH 9.1")
help([[
Use this module with MPI-enabled MD engines, MPI plumed driver runs, or
MPI-coordinated multiple-walker calculations.
]])

family("plumed")
