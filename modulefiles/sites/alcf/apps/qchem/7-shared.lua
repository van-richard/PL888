local prefix = "/lus/eagle/projects/EnzymeSim/Programs/qchem/7-shared-20261201"
local auxiliary = "/lus/eagle/projects/EnzymeSim/Programs/qchem/qcaux-7.0-20261201"
local driver = pathJoin(prefix, "bin", "qchem")
conflict("qchem")

if mode() == "load" and not isFile(driver) then
    LmodError("The shared OpenMP Q-Chem7 driver is missing: " .. driver)
end
prepend_path("PATH", pathJoin(prefix, "bin"))
-- Expose conventional installation metadata for shell inspection and stack
-- diagnostics. The standalone driver still owns its child runtime settings.
pushenv("QC", prefix)
pushenv("QCAUX", auxiliary)
-- Ordinary standalone qchem stays available. Only run-qmmm-alcf descendants
-- prepend the affinity-restoring wrapper, avoiding nested MPI launches.
pushenv("QCHEM_REAL_EXECUTABLE", driver)
whatis("Q-Chem7: shared Crux/Polaris CPU OpenMP build; MPI disabled")
help([[
Standalone: qchem -nt 16 input.in output.out save
For MPI Sander / OpenMP Q-Chem CPU sharing, also load sander/26-shared and
qmhub2 or qmhub2-mlpui, then use run-qmmm-alcf --cores 16 -- [Sander arguments].
The standalone driver preserves explicit QCSCRATCH and existing license settings.
Use QCSCRATCH for node-local storage. QCLOCALSCR is rejected because this source
revision does not copy its native saved files back to the persistent directory.
]])
