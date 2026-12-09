# Cimarron

This site tree selects Van's shared Cimarron software. Programs are installed
under `/scratch/van/Programs`, Python environments under
`/scratch/van/shared_envs`, and the shared repository clone at
`/scratch/van/github/PL888`. These definitions are specific to Cimarron.

## Load the site

After Cimarron's module system is initialized, select this site explicitly in
your shell or Slurm script:

```bash
source /scratch/van/github/PL888/modulefiles/set_modules.sh
set_modules cim
```

This adds `sites/cim/apps` and `sites/cim/conda` to `MODULEPATH`. The compatibility
path `modulefiles/cim` points to `sites/cim`. Site selection does not install
software, activate Conda, submit jobs, or initialize PL888's full shell setup.
Do not run the repository setup scripts to enable these modules.

## QM/MM stack

```bash
module purge
module load sander/26 qchem/7.0 qmhub2
# Alternatively, select qmhub2-mlpui instead of qmhub2.
```

`qchem/7` aliases `qchem/7.0`; loading `qchem` selects 7.0. Use
`module unload qchem/7.0` to unload the canonical module. The Q-Chem build
uses GNU OpenMP, with MPI disabled. Its auxiliary data are installed in
`/scratch/van/Programs/qchem/7.0/qcaux_7.0`. `sander` and `sander.MPI` come from
separate AmberTools 26 configurations, linked against serial and MPI PLUMED
2.9.4 respectively. A standalone `plumed` module cannot change Sander's compiled
kernel. Select `plumed/2.9.4-serial` or `plumed/2.9.4-mpi` for standalone use.

QMHub modules select executables without Conda activation or global library
overrides. Deactivate an existing Conda environment before loading either
selector. The standard `qmhub` command enters an isolated Python launcher that
requires native helPME. Both environments use Python 3.12.13, NumPy 2.4.6 and
SciPy 1.17.1. Source pins are QMHub `4cde6ecc` for `qmhub2` and `b5c26ff` with
MLPUI `fae948d` for `qmhub2-mlpui`. The latter uses PyTorch 2.11.0+cu128;
`cuda/12.8.1` is the selected toolkit for CUDA compilation.
For MLPUI CUDA jobs, load `qmhub2-mlpui` and request a typed GPU, such as
`--gres=gpu:h100:1`, `--gres=gpu:l40s:1`, or `--gres=gpu:rtx6000:1`.

The [16-core Slurm example](examples/qmmm16.slurm) requests one node, 16 MPI
ranks and one physical core per rank. Sander, PLUMED and the QMHub parent each
use one thread. Rank zero launches Q-Chem with 16 OpenMP workers while the other
MPI ranks wait and yield. The launchers verify the real Slurm CPU budget, cgroup and
affinity; insufficient resources cause an error. Keep `QCTHREADS=1` in the
parent and set `QM_QCHEM_THREADS=16` for the electronic child. Do not overwrite
Slurm's resource variables to bypass these checks.

Run simulations in your own writable directory. Q-Chem scratch and Python/ML
caches must also be writable by the user running the job; shared installations
are read-only for the group. Validation coverage and limitations belong in the
deployment report, separately from successful compilation.

See the [deployment validation record](VALIDATION.md) for pinned revisions,
Slurm job IDs, checks, and workflow limits. Water transport, mapped forces,
and short MTS/SINR tests passed for both selectors. The preserved I-PpoI WTP
entry point calls an absent `QMMM.from_file` API, and its MTS configuration
passes an unquoted `pm6` value that the GNU-built SQM namelist rejects. Those
unchanged workflows failed; installing these modules does not release them
for production. Selected enzyme QM-boundary derivatives passed, while an
MM-boundary derivative remains unverified because a displacement changes the
near-field selection. Full enzyme gradients have not been established.

## Sharing and jobs

The shared directories are owned by `van:ok001`. Van is the sole writer;
`ok001` members receive read access and directory traversal, with no access for
other users. Setgid directories and inherited group permissions preserve this
access for new files. Membership in `ok001` is sufficient even when a user's
default group differs. Run calculations in your own writable work directory.
The [peer import check](examples/peer-access.slurm) lets an `ok001` member test
module loading and isolated imports in their own Slurm job. It starts no
simulation; testing under Van alone does not establish execution by another UID.

Submit compilation and non-CAS jobs with `--account=sa-pi1-zyang2-1`; submit CAS
calculations with `--account=sa-pi1-rrajan-1`. Each user must be authorized for
the selected account. Software can be used under either authorized account,
regardless of the account used to build it. Specify the partition, time, CPUs,
memory, and any typed GPU request explicitly in each job. Run builds and
calculations on allocated compute nodes, not the login node.
