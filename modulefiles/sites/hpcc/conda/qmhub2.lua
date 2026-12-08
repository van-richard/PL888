-- HPCC-only QM/MM compatibility policy; Q-Chem 6.1 is retired.
if mode() == "load" and (isloaded("qchem/6.1")) then
    LmodError("HPCC Q-Chem 6.1 was retired because its build lacks native scalar ESP file 1521.0 required by QMHub. Use the default qchem/7.0 with sander/26 and qmhub2, or explicitly select the qchem/6.3 fallback.")
end
conflict("qchem/6.1")
whatis("HPCC QM/MM policy: qchem/6.1 retired; default qchem/7.0; fallback qchem/6.3.")
help([[HPCC Q-Chem 6.1 was retired because its build lacks native scalar ESP file 1521.0 required by QMHub. Use the default qchem/7.0 with sander/26 and qmhub2, or explicitly select the qchem/6.3 fallback.]])

local base = pathJoin("/home/van/Programs/miniforge3")
local env  = tostring(myModuleName())

--- load 
cmd=table.concat({"source ", pathJoin(base, "bin/activate "..env)})
execute{cmd=cmd, modeA={"load"}}

--- unload
if (mode() == "unload") then
    remove_path("PATH", pathJoin(base, "condabin"))
end

cmd = "conda deactivate; "..
    "unset CONDA_EXE; "..
    "unset CONDA_PYTHON_EXE; "..
    "unset CONDA_SHLVL; "..
    "unset _CE_CONDA"
execute{cmd=cmd, modeA={"unload"}}

family('conda')
