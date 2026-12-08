-- OSU Q-Chem 7.0 development build; validated with QMHub2.
help([[
Q-Chem 7.0 (development), installed by Moriya on OSU.
QMHub2 analytic-SCF-gradient and MM-ESP interface tested.
One-step serial and one-rank MPI Amber tests:
  sander/26: PASS
  amber/23-panxl: PASS
D3(BJ) energy/gradient consistency (water test): PASS

Inside a Slurm allocation, use either:
  module load sander/26 qchem/7 qmhub2
  module load amber/23-panxl qchem/7 qmhub2
Load the Amber variants separately, beginning with module purge.
Q-Chem and Amber dependencies must load before the QMHub2 environment.

Loading this module sets QCSCRATCH=/scratch/$USER for the loading user.
A job may select a subdirectory after loading the module.
For a standalone Q-Chem run:
  export QCSCRATCH=/scratch/$USER/qchem/$SLURM_JOB_ID
  mkdir -p "$QCSCRATCH"
  qchem -nt 1 input.in output.out

Validation reports and raw evidence were archived locally before test cleanup.
]])
whatis("Q-Chem 7.0 development build, validated with QMHub2 on OSU")
family("qchem")

depends_on("gcc/8.1.0")
depends_on("impi/2021.2.0")
depends_on("intel/2021.2.0")

local base = "/scratch/moriya/software/qchem7"
local aux = "/scratch/zhengpei/q-chem/qcaux"
local scratch = pathJoin("/scratch", os.getenv("USER"))

pushenv("QC", base)
pushenv("QCAUX", aux)
pushenv("QCSRC", base)
pushenv("QCBIN", pathJoin(base, "bin"))
pushenv("QCPROG", pathJoin(base, "exe", "qcprog.exe"))
pushenv("QCPLATFORM", "LINUX_Ix86_64")
pushenv("QCSCRATCH", scratch)

-- Runtime additions observed from this installation's qchem.setup.sh.
-- Path operations retain the compiler and MPI dependencies loaded above.
pushenv("RUNCPP", "/lib/cpp")
prepend_path("LD_LIBRARY_PATH", "/opt/boost/1.81.0/gcc-7.3.0/lib")
append_path("PATH", pathJoin(base, "bin", "perl"))
append_path("PATH", pathJoin(base, "bin", "mpi"))
append_path("PATH", pathJoin(base, "exe"))
append_path("PATH", pathJoin(base, "util"))
prepend_path("PATH", pathJoin(base, "bin"))

