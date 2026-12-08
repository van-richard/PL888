help([[
AmberTools26 sander and sander.MPI, with the pinned QMHub/SQM/SINR integration
and OU's PLUMED 2.9.2 runtime kernel. Select qmhub2 or qmhub2-mlpui separately
when running external QMHub calculations. The public Sander launchers enforce
single-threaded Sander, PLUMED, and QMHub execution; MPI remains available.
This module does not select Python or change the shell's thread settings.
The serial/MPI executables include the validated dynamic link-capacity repair.
Generic QM/cap lifecycle checks, authentic I-PpoI initialization, and optimized
analytic boundary energy/force finite differences passed on OU. This is not
a Q-Chem energy/gradient validation. Repair/build provenance: /home/van/Programs/sander26/share/sander26-link-capacity-20261117/provenance.json.
]])

whatis("Patched AmberTools26 Sander: serial/MPI, QMHub, and PLUMED")
conflict("sander")
depends_on("GCC/13.2.0", "OpenMPI/4.1.6-GCC-13.2.0", "imkl/2023.2.0")

local prefix = "/home/van/Programs/sander26"
local kernel = "/opt/oscer/software-el9/PLUMED/2.9.2-foss-2023b/lib/libplumedKernel.so"
if mode() == "load" then
    for _, binary in ipairs({"sander", "sander.MPI"}) do
        if not isFile(pathJoin(prefix, "bin", binary)) then
            LmodError("Sander launcher is missing: " .. pathJoin(prefix, "bin", binary))
        end
    end
    if not isFile(kernel) then
        LmodError("OU PLUMED runtime kernel is missing: " .. kernel)
    end
end

prepend_path("PATH", pathJoin(prefix, "bin"))
pushenv("AMBERHOME", prefix)
pushenv("PLUMED_KERNEL", kernel)
