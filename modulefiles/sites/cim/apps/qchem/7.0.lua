help([[
Cimarron Q-Chem 7.0 GNU/OpenMP build; MPI is disabled in Q-Chem.
Use Slurm compute nodes. Standalone: qchem -nt 16 input.in output.out save
For 16-rank Sander QM/MM, use this site's shared-core Slurm example with
QM_QCHEM_THREADS=16 and single-threaded Sander/QMHub parent processes.
The driver checks the actual allocation and affinity, isolates its child
libraries, fixes MKL at one thread, and uses per-user/job writable scratch.
Auxiliary data are included in /scratch/van/Programs/qchem/7.0/qcaux_7.0.
]])
whatis("Cimarron Q-Chem 7.0: isolated GNU/OpenMP runtime")
conflict("qchem")
local prefix = "/scratch/van/Programs/qchem/7.0"
if mode() == "load" then
    if not isFile(pathJoin(prefix, "bin", "qchem")) then
        LmodError("Missing Q-Chem driver: " .. prefix)
    end
    if not isDir(pathJoin(prefix, "qcaux_7.0")) then
        LmodError("Missing Q-Chem auxiliary data: " .. prefix)
    end
end
prepend_path("PATH", pathJoin(prefix, "bin"))
pushenv("QC", prefix)
pushenv("QCSRC", prefix)
pushenv("QCBIN", pathJoin(prefix, "bin"))
pushenv("QCPROG", pathJoin(prefix, "exe", "qcprog.exe"))
pushenv("QCAUX", pathJoin(prefix, "qcaux_7.0"))
pushenv("QCHEM_REAL_EXECUTABLE", pathJoin(prefix, "bin", "qchem"))
