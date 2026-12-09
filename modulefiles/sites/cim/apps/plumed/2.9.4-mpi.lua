help([[
Standalone PLUMED 2.9.4 with OpenMPI 4.1.8 and GNU 13.4 on Cimarron.
Sander's compiled PLUMED variant is selected by its own launcher, independently
of this standalone selector; PLUMED_KERNEL cannot switch a hard-linked kernel.
]])
whatis("Cimarron PLUMED 2.9.4: MPI")
conflict("plumed")
depends_on("gcc/13.4.0", "openmpi/4.1.8-gcc")
local prefix = "/scratch/van/Programs/plumed/2.9.4/mpi"
if mode() == "load" and not isFile(pathJoin(prefix, "bin", "plumed")) then
    LmodError("Missing MPI PLUMED installation: " .. prefix)
end
prepend_path("PATH", pathJoin(prefix, "bin"))
pushenv("PLUMED_ROOT", prefix)
pushenv("PLUMED_KERNEL", pathJoin(prefix, "lib", "libplumedKernel.so"))
