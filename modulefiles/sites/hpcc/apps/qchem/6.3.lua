-- Q-Chem 6.3 for the HPCC sander/26 + qmhub2 compiler/library stack.
local Base = "/home/van/Programs/qchem"
local Version = "6.3"
local Prefix = pathJoin(Base, Version)

load("gnu7/7.3.0")
load("openmpi3/3.1.0")
load("openblas/0.2.20")
load("share_modules/FFTW/3.3.8_gcc_dp")
load("boost/1.67.0")
load("share_modules/NETCDF/NETCDF4")
load("share_modules/HDF5/1.10.5_gcc")

setenv("QC", Prefix)
setenv("QCAUX", pathJoin(Base, "qcaux-6.3"))
setenv("QCPROG", pathJoin(Prefix, "exe", "qcprog.exe"))
setenv("QCSRC", Prefix)
setenv("QCBIN", pathJoin(Prefix, "bin"))
setenv("QCPLATFORM", "LINUX_Ix86_64")
setenv("QCSCRATCH", pathJoin("/tmp", os.getenv("USER")))
setenv("RUNCPP", "/lib/cpp")

-- Q-Chem's installed ELF RPATHs resolve its libraries from Prefix/lib.
-- External compiler/FFTW/HDF5 paths come from the matching dependency modules.
prepend_path("PATH", pathJoin(Prefix, "bin"))
prepend_path("PATH", pathJoin(Prefix, "bin", "perl"))
prepend_path("PATH", pathJoin(Prefix, "bin", "mpi"))
prepend_path("PATH", pathJoin(Prefix, "exe"))
prepend_path("PATH", pathJoin(Prefix, "util"))

set_alias("qc", "cd $QC")
set_alias("aimdman", "cd $QC/aimdman")
set_alias("drvman", "cd $QC/drvman")
set_alias("libgen", "cd $QC/libgen")
set_alias("libint", "cd $QC/libint")
set_alias("liblas", "cd $QC/liblas")
set_alias("oepman", "cd $QC/oepman")
set_alias("progman", "cd $QC/progman")
set_alias("scfman", "cd $QC/scfman")
set_alias("setman", "cd $QC/setman")

whatis("Q-Chem 6.3")
whatis("HPCC GNU 7.3 / OpenMP build for the sander/26 and qmhub2 stack")
whatis("DFT-D4 disabled after bundled D4/GNU7 OpenMP compile failure; D3 and D3(BJ) retained")
help([[
Q-Chem 6.3 with the GNU 7.3 and OpenMPI 3.1 dependency modules used by sander/26.
Q-Chem runs with OpenMP; the OpenMPI module maintains the shared stack.

DFT-D4 is disabled using --without-dftd4 because the bundled D4 code fails to
compile with GNU7 OpenMP. D3 and D3(BJ) support are retained. This feature choice
keeps the compiler stack matched to sander/26 and qmhub2.

Run in a compute allocation:
    qchem -nt 8 qchem.inp qchem.out
Retain native scratch files:
    qchem -save -nt 8 qchem.inp qchem.out scratch

For QM/MM load the complete stack:
    module load sander/26 qchem/6.3 qmhub2
Override QCSCRATCH inside the allocation when task-specific scratch is needed.
]])

family("qchem")
