--- Point to package 
local PkgDir = "/lus/eagle/projects/EnzymeSim/Programs"
local Pkg    = "plumed-2.9.4"
local Base   = tostring(pathJoin(PkgDir, Pkg))
---local Ver    = "1.82.0-gcc12"
---local Base   = tostring(pathJoin(PkgDir, Pkg, Ver))

setenv("PLUMED_ROOT", pathJoin(Base))
prepend_path("LD_LIBRARY_PATH", pathJoin(Base, "lib"))
prepend_path("PATH", pathJoin(Base, "bin"))
prepend_path("CPLUS_INCLUDE_PATH", pathJoin(Base, "include"))
setenv("PLUMED_KERNEL", pathJoin(Base, "lib", "libplumedKernel.so"))

if (mode() == "unload") then
    unsetenv("PLUMED_ROOT", Base)
    remove_path("LD_LIBRARY_PATH", pathJoin(Base, "lib"))
    remove_path("PATH", pathJoin(Base, "bin"))
    remove_path("CPLUS_INCLUDE_PATH", pathJoin(Base, "include"))
    unsetenv("PLUMED_KERNEL", pathJoin(Base, "lib", "libplumedKernel.so"))
end

--- Description of software (`module whatis [module name]`)
whatis('plumed/2.9.4')

--- Examples: How to use package (`module help [module name]`)
---help([[]])
