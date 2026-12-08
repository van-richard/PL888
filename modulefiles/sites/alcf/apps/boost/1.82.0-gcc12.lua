--- Point to package 
local PkgDir = "/lus/eagle/projects/EnzymeSim/Programs"
local Pkg    = "boost"
local Ver    = "1.82.0-gcc12"
local Base   = tostring(pathJoin(PkgDir, Pkg, Ver))

setenv("BOOST_ROOT", pathJoin(Base))
prepend_path("LD_LIBRARY_PATH", pathJoin(Base, "lib"))
prepend_path("CPLUS_INCLUDE_PATH", pathJoin(Base, "include"))

if (mode() == "unload") then
    unsetenv("BOOST_ROOT", Base)
    remove_path("LD_LIBRARY_PATH", pathJoin(Base, "lib"))
    remove_path("CPLUS_INCLUDE_PATH", pathJoin(Base, "include"))
end

--- Description of software (`module whatis [module name]`)
whatis('boost/1.82.0 compiled with gcc-12')

--- Examples: How to use package (`module help [module name]`)
---help([[]])
