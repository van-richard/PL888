# Cimarron

This site tree is the foundation for shared Cimarron modules. No application or
Conda environment modules have been installed here yet. Software installations
belong under `/scratch/van/Programs`; the shared repository clone belongs at
`/scratch/van/github/PL888`.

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

## Sharing and jobs

The shared directories are owned by `van:ok001`. Van is the sole writer;
`ok001` members receive read access and directory traversal, with no access for
other users. Setgid directories and inherited group permissions preserve this
access for new files. Membership in `ok001` is sufficient even when a user's
default group differs. Run calculations in your own writable work directory.

Submit compilation and non-CAS jobs with `--account=sa-pi1-zyang2-1`; submit CAS
calculations with `--account=sa-pi1-rrajan-1`. Each user must be authorized for
the selected account. Software can be used under either authorized account,
regardless of the account used to build it. Specify the partition, time, CPUs,
memory, and any typed GPU request explicitly in each job. Run builds and
calculations on allocated compute nodes, not the login node.
