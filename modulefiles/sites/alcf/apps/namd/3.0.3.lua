-- Private Polaris netlrts-smp-CUDA build. Load in the NAMD child process.
local base = "/lus/eagle/projects/EnzymeSim/Programs/NAMD/3.0.3-netlrts-smp-cuda12.8.1-gnu14"

whatis("NAMD 3.0.3, Charm++ 8.0.0, GNU 14, CUDA 12.8.1, A100 GPU build")
help([[
Load with: module load namd/3.0.3
Executable: namd3 (in the installation root, not a bin/ subdirectory).
Run simulations only inside a GPU allocation. Gen-COMPAS uses the supplied
namd3_polaris.sh wrapper to load this module in the NAMD child process.
Keep the NAMD source tree and its FFTW/Tcl dependencies available.
]])

if mode() == "load" and not isFile(pathJoin(base, "namd3")) then
    LmodError("Missing NAMD executable: " .. pathJoin(base, "namd3"))
end
depends_on("PrgEnv-gnu/8.7.0")
depends_on("gcc-native/14")
depends_on("cudatoolkit-standalone/12.8.1")
depends_on("craype-x86-milan")
pushenv("NAMD_INSTALL", base)
prepend_path("PATH", base)
family("namd")
