help([[
Q-Chem 7.0: GNU/OpenMP build on OU Schooner. Run calculations through Slurm.
Requires AVX2/FMA (x86-64-v3); verified OU normal/debug node types support it.
Load qmhub2 or qmhub2-mlpui separately for QMHub, and sander/26 for Sander.
This module preserves the shell's threading and library settings. The Q-Chem
driver applies its own runtime settings only to its child process. Q-Chem
OpenMP follows -nt; MKL uses one thread.
Standalone: qchem -nt 8 input.in output.out save
Sander/QMHub: export QM_QCHEM_THREADS=8; keep their own workers at one thread.
Allocate at least eight CPUs per task and bind each MPI rank to eight CPUs.
An explicit QCSCRATCH is preserved. When unset, the driver creates scratch
below /scratch/<actual-user>/qchem/<job-id> in its Slurm job.
Guide and Slurm examples: /home/van/Programs/qchem/7.0/share/qchem7
Build and validation provenance: /home/van/Programs/qchem/7.0/share/qchem7/provenance
]])
whatis("Q-Chem 7.0: OU GNU/OpenMP, with isolated child runtime")
conflict("qchem")

local prefix = "/home/van/Programs/qchem/7.0"
local aux = "/home/van/Programs/qchem/qcaux-7.0"
if mode() == "load" then
    if not isFile(pathJoin(prefix, "bin", "qchem")) then
        LmodError("Q-Chem driver is missing: " .. prefix)
    end
    if not isDir(aux) then LmodError("Q-Chem auxiliary data is missing: " .. aux) end
end
-- Leave QCSCRATCH unchanged. The public driver derives an unset default
-- from the actual Unix UID at launch; module load creates no scratch.
prepend_path("PATH", pathJoin(prefix, "bin"))
pushenv("QC", prefix)
pushenv("QCSRC", prefix)
pushenv("QCBIN", pathJoin(prefix, "bin"))
pushenv("QCPROG", pathJoin(prefix, "exe", "qcprog.exe"))
pushenv("QCAUX", aux)
pushenv("QCHEM_REAL_EXECUTABLE", pathJoin(prefix, "bin", "qchem"))
