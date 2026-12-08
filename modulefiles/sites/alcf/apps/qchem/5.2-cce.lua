--- Point to package 
local PkgDir = "/lus/eagle/projects/EnzymeSim/Programs"
local Pkg    = "qchem/5.2"
local Base   = tostring(pathJoin(PkgDir, Pkg))
local exe    = "build-cray"

--- module load
depends_on("PrgEnv-gnu/8.5.0")

--- From setqc.sh
setenv(        "QC", pathJoin(Base, "trunk"))
setenv(     "QCAUX", pathJoin(Base, "qcaux"))
setenv(     "QCEXE", pathJoin(Base, "trunk", exe))
setenv( "QCSCRATCH", pathJoin("/tmp", os.getenv("USER")))
setenv("QCPLATFORM", "LINUX_Ix86_64")
setenv(    "RUNCPP", pathJoin("lib", "cpp"))

---$QCLOCALSCR"
---cmd = "mkdir -p $QCSCRATCH"
---execute {cmd = cmd, modeA = {"load"}}


--- from qchem.setup.sh
prepend_path("PATH", pathJoin(Base, "trunk/bin"))
prepend_path("PATH", pathJoin(Base, "trunk/bin/perl"))
prepend_path("PATH", pathJoin(Base, "trunk/bin/mpi"))
prepend_path("PATH", pathJoin(os.getenv("QCEXE")))
prepend_path("PATH", pathJoin(Base, "trunk/util"))

set_alias(     "qc", "cd $QC")
set_alias("aimdman", "cd $QC/aimdman")
set_alias( "drvman", "cd $QC/drvman")
set_alias( "libgen", "cd $QC/libgen")
set_alias( "libint", "cd $QC/libint")
set_alias( "liblas", "cd $QC/liblas")
set_alias( "oepman", "cd $QC/oepman")
set_alias("progman", "cd $QC/progman")
set_alias( "scfman", "cd $QC/scfman")
set_alias( "setman", "cd $QC/setman")

-- unload
cmd = "unset QC QCAUX QCEXE QCPLATFORM QCSCRATCH RUNCPP"
execute{cmd=cmd, modeA={"unload"}}

if (mode() == {'unload'}) then
    remove_path("PATH", pathJoin(Base, "trunk/bin"        ))
    remove_path("PATH", pathJoin(Base, "trunk/bin/perl"   ))
    remove_path("PATH", pathJoin(Base, "trunk/bin/mpi"    ))
    remove_path("PATH", pathJoin(Base, "trunk", exe))
    remove_path("PATH", pathJoin(Base, "trunk/util"       ))
end


--- Description of software (`module whatis [module name]`)
whatis('QChem 5.2')

--- Examples: How to use package (`module help [module name]`)
help([[

Examples

Running QChem    
    qchem -nt 8 qchem.inp qchem.out

Save scratch files:
    qchem -nt 8 qchem.inp qchem.out scratch

]])

family('qchem')
