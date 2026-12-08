--- Variables
local PkgDir = "/scratch/van/Programs"
local Pkg = "pmemd26"
local Base = tostring(pathJoin(PkgDir, Pkg))

local TargetCompiler = 'gcc/11.2.0'
local TargetMPI      = 'openmpi-4.1.1/gcc'

--- Load 
load(TargetCompiler)
load(TargetMPI)

--- From `amber.sh` ($LMOD_DIR/sh_to_modulefile /path/to/amber.sh > 23.lua)
setenv(         "AMBERHOME"         , Base)
prepend_path(   "LD_LIBRARY_PATH"   , pathJoin(Base, "lib"))
prepend_path(   "LD_LIBRARY_PATH"   , pathJoin(Base, "opt/intel/oneapi/mkl/2021.2.0/lib/intel64"))
prepend_path(   "PATH"              , pathJoin(Base, "bin"))

--- unload
if (mode() == "unload") then
    unsetenv( "AMBERHOME")
    remove_path(   "LD_LIBRARY_PATH"   , pathJoin(Base, "lib"))
    remove_path(   "LD_LIBRARY_PATH"   , pathJoin(Base, "opt/intel/oneapi/mkl/2021.2.0/lib/intel64"))
    remove_path(   "PATH"              , pathJoin(Base, "bin"))
end

--- Description of software (`module whatis [module name]`)
whatis('\
Name: pmemd26 \
')


--- Examples: How to use package (`module help [module name]`)
help([[
Example usage (Note: Only in `interactive` or SLURM script!):

]])

family('amber')
