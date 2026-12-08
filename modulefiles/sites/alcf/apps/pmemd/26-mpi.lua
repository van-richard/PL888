--- Point to package
local PkgDir = "/lus/eagle/projects/EnzymeSim/Programs"
local Pkg    = "pmemd26"
local Base   = tostring(pathJoin(PkgDir, Pkg))
local PmemdMpi = pathJoin(Base, "bin", "pmemd.MPI")
local PmemdCudaMpi = pathJoin(Base, "bin", "pmemd.cuda.MPI")

if mode() == "load" and not isFile(PmemdMpi) and not isFile(PmemdCudaMpi) then
    LmodError("pmemd/26-mpi requires pmemd.MPI or pmemd.cuda.MPI under ",
              pathJoin(Base, "bin"), ". Rebuild PMEMD 26 with MPI enabled first.")
end

--- module load
depends_on("PrgEnv-gnu/8.7.0")
depends_on("cray-mpich/9.1.0")
depends_on("cudatoolkit-standalone/12.4.0")
depends_on("craype-x86-milan")
depends_on("cray-libsci/26.03.0")
depends_on("plumed/2.9.4-pe26.03-gnu14-mpi")

setenv("PMEMDHOME", Base)
prepend_path("LD_LIBRARY_PATH", pathJoin(Base, "lib"))
prepend_path("PATH", pathJoin(Base, "bin"))

whatis("Amber PMEMD 26 MPI executables with the PE 26.03 GNU 14 MPI PLUMED kernel")
help([[
mpiexec -n $NCPUS --ppn $NCPUS pmemd.MPI
mpiexec -n $NGPUS --ppn $NGPUS pmemd.cuda.MPI
]])

family("amber")
