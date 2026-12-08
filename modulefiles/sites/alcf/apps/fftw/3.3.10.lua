--- Point to package 
local PkgDir = "/lus/eagle/projects/EnzymeSim/Programs"
local Pkg    = "fftw/3.3.10"
local Base   = tostring(pathJoin(PkgDir, Pkg))

--- From `amber.sh` ($LMOD_DIR/sh_to_modulefile /path/to/amber.sh > 23.lua)
setenv("FFTW_ROOT", pathJoin(Base))
prepend_path("PATH", pathJoin(Base))
prepend_path("PATH", pathJoin(Base, "lib"))
prepend_path("LD_LIBRARY_PATH", pathJoin(Base, "lib"))
prepend_path("PATH", pathJoin(Base, "include"))

if (mode() == "unload") then
    unsetenv("FFTW_ROOT", Base)
    remove_path("PATH", pathJoin(Base))
    remove_path("PATH", pathJoin(Base, "lib"))
    remove_path("PATH", pathJoin(Base, "include"))
end

--- Description of software (`module whatis [module name]`)
whatis('fftw/3.3.10')

--- Examples: How to use package (`module help [module name]`)
---help([[]])

