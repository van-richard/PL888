local prefix = "/lus/eagle/projects/EnzymeSim/Programs/plumed/2.9.4-shared-20261201"
depends_on("PrgEnv-gnu/8.7.0", "gcc-native/14", "cray-mpich/9.1.0")
conflict("plumed")

local kernel = pathJoin(prefix, "lib", "libplumedKernel.so")
if mode() == "load" and not isFile(kernel) then
    LmodError("The shared PLUMED MPI kernel is missing: " .. kernel)
end
prepend_path("PATH", pathJoin(prefix, "bin"))
pushenv("PLUMED_ROOT", prefix)
pushenv("PLUMED_KERNEL", kernel)
pushenv("PLUMED_VARIANT", "mpi-shared")
whatis("PLUMED 2.9.4: shared Crux/Polaris CPU MPI kernel, GNU 14 / Cray MPICH 9.1")
help([[
Portable CPU MPI kernel for runtime-linked Sander26 on Crux and Polaris.
The same kernel also supports the serial Sander reference executable.
This module does not set OpenMP thread counts or select a GPU runtime.
]])
