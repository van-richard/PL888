help([[
Patched AmberTools 26 Sander for Cimarron: QMHub, SQM, SINR, and PLUMED 2.9.4.
Load qchem/7.0 and qmhub2 or qmhub2-mlpui separately for external QM/MM.
The launchers select the matching serial or MPI PLUMED libraries privately.
For 16-rank QM/MM, allocate 16 physical cores on one node and follow the
shared-core Slurm example in this site's examples directory. Q-Chem receives
16 OpenMP workers while Sander and the QMHub parent remain single threaded.
]])
whatis("Cimarron AmberTools 26 Sander: serial/MPI QMHub/SINR/PLUMED")
conflict("sander", "amber", "ambertools")
depends_on("gcc/13.4.0", "openmpi/4.1.8-gcc")
local prefix = "/scratch/van/Programs/sander/26"
if mode() == "load" then
    for _, name in ipairs({"sander", "sander.MPI"}) do
        if not isFile(pathJoin(prefix, "bin", name)) then
            LmodError("Missing Sander launcher: " .. pathJoin(prefix, "bin", name))
        end
    end
end
prepend_path("PATH", pathJoin(prefix, "bin"))
pushenv("AMBERHOME", prefix)
