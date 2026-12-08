help([[
Q-Chem 6.3.1 built locally with GNU compilers, OpenMP, and OpenBLAS.

This Lua modulefile requires Lmod. To enable the installed Lmod in Bash:
    source /opt/apps/lmod/lmod/8.7.34/init/bash
    module load qchem/6.3
]])

whatis("Q-Chem 6.3.1")
whatis("Local GNU/OpenMP/OpenBLAS build")
conflict("qchem")

local base = "/home/van/Programs/qchem/6.3"

setenv("QC", base)
setenv("QCAUX", "/home/van/Programs/qchem/qcaux-6.3")
setenv("QCPLATFORM", "LINUX_Ix86_64")
setenv("QCSCRATCH", pathJoin("/tmp", os.getenv("USER")))
setenv("RUNCPP", "/usr/bin/cpp")

prepend_path("PATH", pathJoin(base, "bin"))
prepend_path("PATH", pathJoin(base, "bin", "perl"))
prepend_path("PATH", pathJoin(base, "bin", "mpi"))
prepend_path("PATH", pathJoin(base, "exe"))
prepend_path("PATH", pathJoin(base, "util"))

set_alias("qc", "cd $QC")
set_alias("aimdman", "cd $QC/aimdman")
set_alias("drvman", "cd $QC/drvman")
set_alias("libgen", "cd $QC/libgen")
set_alias("libint", "cd $QC/libint")
set_alias("liblas", "cd $QC/liblas")
set_alias("progman", "cd $QC/progman")
set_alias("scfman", "cd $QC/scfman")
set_alias("setman", "cd $QC/setman")
