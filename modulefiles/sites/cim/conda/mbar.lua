help([[
Cimarron shared MBAR environment reproducing Lynnx Python 3.9.20, PyMBAR 3.0.5,
NumPy 2.0.2, SciPy 1.13.1 and Van's exact one-dimensional mbar_pmf helper.
This selects executables without Conda activation. Run analysis and caches
in your own writable directory. The environment is read-only for ok001.
]])
whatis("Cimarron MBAR: exact Lynnx package pins and mbar_pmf")
conflict("qmhub", "qmhub2", "qmhub2-mlpui")
local prefix = "/scratch/van/shared_envs/mbar"
if mode() == "load" then
    if (os.getenv("CONDA_PREFIX") or "") ~= "" then
        LmodError("Deactivate the active Conda environment before loading mbar.")
    end
    if not isFile(pathJoin(prefix, "bin", "python")) then
        LmodError("The shared mbar environment is missing.")
    end
end
prepend_path("PATH", pathJoin(prefix, "bin"))
pushenv("PYTHONNOUSERSITE", "1")
pushenv("PYTHONDONTWRITEBYTECODE", "1")
pushenv("PYTHONPATH", false)
local user = os.getenv("USER") or ""
if user ~= "" then
    local cache = pathJoin(os.getenv("SLURM_TMPDIR") or pathJoin("/scratch", user),
                           ".cache", "mbar", os.getenv("SLURM_JOB_ID") or "interactive")
    for name, leaf in pairs({XDG_CACHE_HOME="xdg", MPLCONFIGDIR="matplotlib", IPYTHONDIR="ipython"}) do
        local existing = os.getenv(name) or ""
        pushenv(name, existing ~= "" and existing or pathJoin(cache, leaf))
    end
end
