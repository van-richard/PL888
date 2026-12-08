local prefix = "/lus/eagle/projects/EnzymeSim/Programs/sander/26-shared-20261201"
local runtime = "/lus/eagle/projects/EnzymeSim/Programs/qmmm-runtime/20261201"
depends_on("plumed/2.9.4-mpi-shared")
conflict("sander", "amber")

if mode() == "load" then
    for _, binary in ipairs({"sander", "sander.MPI"}) do
        if not isFile(pathJoin(prefix, "bin", binary)) then
            LmodError("Shared Sander is missing: " .. pathJoin(prefix, "bin", binary))
        end
    end
    if not isFile(pathJoin(runtime, "bin", "run-qmmm-alcf")) then
        LmodError("The CPU-sharing launcher is missing: " .. runtime)
    end
end
prepend_path("PATH", pathJoin(prefix, "bin"))
prepend_path("PATH", pathJoin(runtime, "bin"))
pushenv("AMBERHOME", prefix)
pushenv("ALCF_QMMM_WRAPPER_DIR", pathJoin(runtime, "libexec", "cpu-handoff"))
whatis("Sander26: shared Crux/Polaris MPI QM/MM + PLUMED, with a serial reference binary")
help([[
Production entry point: MPI Sander and OpenMP Q-Chem on one PBS compute node.
Load qchem/7-shared and qmhub2 (or qmhub2-mlpui), then run:
    run-qmmm-alcf --cores 16 -- -O -i md.in -o md.out -p system.prmtop -c system.rst7
The launcher reuses the same 16 physical cores during the MM and QM phases.
Use --dry-run before the Sander arguments to inspect placement. Thread settings
belong to launcher children, not the interactive shell. Serial sander remains
available for reference calculations; the shared PLUMED kernel supports both.
PLUMED bias energy is reported separately in COLVAR, outside Amber's potential.
]])
