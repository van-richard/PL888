-- HPCC Q-Chem OpenMP runtime with child-private compiler libraries.
local prefix = "/home/van/Programs/qchem/7"
local aux = "/home/van/Programs/qchem/qcaux-7.0"

whatis("Q-Chem 7.0: HPCC GNU 13 OpenMP build; Q-Chem MPI disabled")
whatis("DFT-D4 enabled; native energy/analytic-gradient smoke passed")
help([[
Q-Chem 7.0 for HPCC sander/26 with qmhub2 or qmhub2-mlpui.

The installed qchem launcher supplies private GNU 13 and dependency libraries
only to its Q-Chem child process. The existing site FFTW module is loaded for
the unchanged installed QMHub native PME extension; it supplies that helper's
library search path. No compiler, MPI, BLAS, HDF5 or Python modules are loaded.
Sander retains its GNU 7 / OpenMPI stack. Q-Chem itself uses OpenMP, not MPI.
DFT-D4 is enabled; a native water energy/analytic-gradient smoke passed.
The QM/MM acceptance matrix used D3(BJ). Water forces and serial/MPI transports,
selected physical I-PpoI forces, short MTS/SINR startup and TP/WTP workers
passed under both QMHub environments.

Run Q-Chem and create scratch only inside a Slurm compute allocation:
    module load sander/26 qmhub2 qchem/7.0
    export OMP_NUM_THREADS=1
    export QCTHREADS=8
    mkdir -p "$QCSCRATCH"
    qchem -nt 8 qchem.inp qchem.out

For the optional MLPUI environment, load it before Sander:
    module load qmhub2-mlpui sander/26 qchem/7.0

For Amber MPI, allocate the required ranks/CPUs and launch sander.MPI with
Sander's matching MPI launcher. QCTHREADS selects Q-Chem's OpenMP threads;
SLURM_NTASKS must not be used as its thread count. Set thread variables after
all module loads. Q-Chem's wrapper also honors QCTHREADS when -nt is omitted.

An existing QCSCRATCH is preserved exactly. Otherwise the module selects:
    /work/van/qchem-scratch/<USER>/<SLURM_JOB_ID or manual>
The module creates no directories. QCSCRATCH must already exist and be writable
before running qchem; the launcher refuses an absent or unwritable directory.
Use a task-specific directory when separate calculations require isolated scratch.

Q-Chem 7.0 is the HPCC default: module load qchem selects this version.
Q-Chem 6.3 remains available explicitly as a fallback (module load qchem/6.3).
]])

if mode() == "load" then
    if not isFile(pathJoin(prefix, "bin", "qchem")) then
        LmodError("Q-Chem 7.0's isolated launcher is missing: " .. pathJoin(prefix, "bin", "qchem"))
    end
    if not isDir(aux) then
        LmodError("Q-Chem 7.0 auxiliary data is missing: " .. aux)
    end
end

-- HPCC's existing QMHub helPME binary requires this site's libfftw3.so.3.5.7.
-- This module selects no compiler/MPI and Q-Chem still uses its private runtime.
load("share_modules/FFTW/3.3.8_gcc_dp")

-- Expose only the isolated launcher directory, never the raw executable directory.
prepend_path("PATH", pathJoin(prefix, "bin"))
pushenv("QC", prefix)
pushenv("QCAUX", aux)
local scratch = os.getenv("QCSCRATCH")
if scratch == nil or scratch == "" then
    local user = os.getenv("USER") or "van"
    local job = os.getenv("SLURM_JOB_ID") or "manual"
    if user == "" then user = "van" end
    if job == "" then job = "manual" end
    scratch = pathJoin("/work/van/qchem-scratch", user, job)
end
-- Always register pushenv so Lmod also restores a previously unset value on unload.
pushenv("QCSCRATCH", scratch)

family("qchem")
