help([[
Sets up OSCER QMMM environment equivalent to sourcing oscer.qmmm.env:
- Loads intel/2020a toolchain
- Sets UCX/MPI tuning and threads from SLURM_NTASKS_PER_NODE
- Exposes SANDER launcher string

Usage in Slurm:
    module use $HOME/modulefiles
    module load 23-panxl
]])

whatis("QMMM intel/2020a + Amber20")
whatis("Sets UCX/MPI knobs; threads from SLURM_NTASKS_PER_NODE")
whatis("Defines $SANDER launcher for sander.MPI via Slurm bootstrap")

-- ---- Constants / paths
local Base = tostring("/home/panxl/amber20")

-- ---- Compiler/toolchain
load("intel/2020a")   -- mirrors: module load intel/2020a


-- ---- & Amber: import their env the right way
-- Why: Source shell scripts and import the resulting env changes.
setenv(         "AMBERHOME"         , Base)
prepend_path(   "PATH"              , pathJoin(Base, "bin"))
prepend_path(   "LD_LIBRARY_PATH"   , pathJoin(Base, "lib"))
prepend_path(   "LD_LIBRARY_PATH"   , pathJoin(Base, "/opt/oscer/software/imkl/2020.1.217-iimpi-2020a/mkl/lib/intel64"))
pushenv(         "PERL5LIB"          , pathJoin(Base, "lib/perl"))
pushenv("PYTHONPATH", pathJoin(Base, "lib/python3.8/site-packages"))
pushenv("QUICK_BASIS", pathJoin(Base, "AmberTools/src/quick/basis"))

-- ---- Fabric & MPI knobs
setenv("UCX_TLS", "all")
setenv("I_MPI_PIN", "0")
setenv("I_MPI_THREAD_YIELD", "3")
setenv("I_MPI_THREAD_SLEEP", "200")
setenv("I_MPI_OFI_PROVIDER", "verbs")

-- ---- Threads: follow the Slurm layout (fallback=1 if unset)
local nthreads = os.getenv("SLURM_NTASKS_PER_NODE") or "1"
setenv("MKL_NUM_THREADS", nthreads)
setenv("OMP_NUM_THREADS", nthreads)

-- ---- Convenience: SANDER launcher (string var)
-- local sander_cmd = "mpiexec.hydra -bootstrap slurm -n " .. nthreads .. " sander.MPI"
-- setenv("SANDER", sander_cmd)

----- ---- Friendly summary (load only)
---if (mode() == "load") then
---  execute{ cmd = "date", modeA = { "load" } }
---  local msg = string.format([[
---# of Threads:
---    MKL: %s
---    OMP: %s
---
---sander: %s
---]], nthreads, nthreads, sander_cmd)
---  -- print to stderr so it shows in Slurm logs reliably
---  io.stderr:write(msg .. "\n")
---  execute{ cmd = "date", modeA = { "load" } }
---end
---
family('amber')
