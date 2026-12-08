help([[
Q-Chem 6.3 module using Moriya's qchem_default installation on OSU.

Run the installed launcher with an explicit thread count and a unique save name:
  qchem -save -nt N qchem.inp qchem.out unique_run

Choose N to match the cores available to your calculation. This module sets
QCSCRATCH to /scratch/$USER on every load and restores its prior value on unload.
Loading the module does not create directories or set calculation thread counts.
]])

whatis("Q-Chem 6.3 module from Moriya (qchem_default)")
family("qchem")
depends_on("intel/2021.2.0")

local Root = "/scratch/moriya/software/qchem_default"

pushenv("QC", Root)
pushenv("QCSRC", Root)
pushenv("QCBIN", pathJoin(Root, "bin"))
pushenv("QCPROG", pathJoin(Root, "exe", "qcprog.exe"))
pushenv("QCAUX", "/home/chance/software/qcaux")
pushenv("QCPLATFORM", "LINUX_Ix86_64")
pushenv("RUNCPP", "/lib/cpp")
pushenv("QCSCRATCH", pathJoin("/scratch", os.getenv("USER")))

prepend_path("PATH", pathJoin(Root, "bin"))
append_path("PATH", pathJoin(Root, "bin", "perl"))
append_path("PATH", pathJoin(Root, "bin", "mpi"))
append_path("PATH", pathJoin(Root, "exe"))
append_path("PATH", pathJoin(Root, "util"))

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
