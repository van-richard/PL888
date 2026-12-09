# Modules

PL888 keeps the authoritative module definitions for each site in `sites/`.
Software prefixes, dependencies, and scheduler settings in these files belong to
that site; they are not portable installation instructions. The December 2026
reconciliation preserves each site's live definitions, including its defaults
and intentional deletions. See [PROVENANCE.md](PROVENANCE.md) for the sources.

| Site | Canonical directory | Existing compatibility paths |
| --- | --- | --- |
| Lynnx | `sites/lynnx/{apps,conda}` | `lynnx` |
| OSU/Pete | `sites/pete/{apps,conda}` | `pete`, plus `softwares` and `conda_environments` within the site |
| OU/OSCER | `sites/oscer` (flat module tree) | `oscer` |
| Brandeis/HPCC | `sites/hpcc/{apps,conda}` | `hpcc` |
| ALCF/Polaris/Crux | `sites/alcf/{apps,conda}` | `polaris`, `crux` |
| Cimarron | `sites/cim/{apps,conda}` | `cim` |

`templates/` holds shared Conda definitions referenced by site symlinks. Preserve
those targets when copying a site tree. `examples/` and `containers/` are
separate examples, rather than directories enabled by the site loader.

## Loading modules

Existing `module use` commands can stay as they are: compatibility symlinks keep
the old repository paths available. Existing shell startup files do not need to
change for this reconciliation.

For explicit site selection after the machine's module system is initialized:

```bash
source /path/to/PL888/modulefiles/set_modules.sh
set_modules pete
```

Accepted names are `lynnx`, `pete`, `oscer`, `hpcc`, `alcf`, `polaris`, `crux`, and `cim`.
`polaris` and `crux` select the same ALCF tree. `set_modules` exports `MACHINE`,
replaces this repository's site paths in `MODULEPATH`, and adds the selected
site's paths. OSCER uses its flat directory; the other sites use `apps` and
`conda`. It does not activate Conda or install software.

`modules.sh` remains a compatibility wrapper. It honors `MACHINE`, otherwise it
recognizes only a hostname exactly matching a supported site name. Set the site
explicitly on cluster login nodes with names such as `login01`. Pete and HPCC
also retain their live `share-pete.sh` and `share-hpcc.sh` initialization helpers.

The imported sites use different Conda mechanisms. Some modules run activation
hooks; others adjust paths reversibly. Inspect the selected definition and its
site requirements before combining modules or using an already active Conda
environment. The reconciliation does not standardize these behaviors.

## Cimarron foundation

Cimarron's shared clone is `/scratch/van/github/PL888`; software installations
belong under `/scratch/van/Programs`. Select its initially empty module tree
with `set_modules cim`. See [the Cimarron site notes](sites/cim/README.md) for
shared-group permissions, explicit loading, and Slurm billing accounts.

## ALCF deployment

Polaris and Crux share `/lus/eagle/projects/EnzymeSim/modulefiles`. Keep that
physical directory and its existing `apps`, `conda`, and `setup.sh` paths intact.
The versioned source is `modulefiles/sites/alcf` in the shared clone at
`/lus/eagle/projects/EnzymeSim/PL888`; deploy its contents to the existing module
directory after validation. Both machines therefore use one deployment.

The retained ALCF `setup.sh` uses the external deployment paths. Continue to
source the deployed copy, including after `module reset` in PBS jobs. The
PLUMED build helper is a separately invoked maintenance tool; updating module
source does not authorize or require rebuilding installed software.

## Updating and rolling back

1. Collect current site files and Git revisions before reconciling. Archive the
   complete module trees with permissions, symlinks, and checksum manifests,
   together with staged, unstaged, and untracked changes. Keep these backups
   outside the published module tree.
2. Reconcile each site's live changes on a `codex/` branch on Lynnx. Keep site
   imports reviewable and preserve module names, defaults, dependencies, and
   installed prefixes unless a separate behavior change is intended. Preserve
   unrelated local edits separately.
3. Validate shell syntax and ShellCheck findings, Lua syntax, symlink/default
   targets, and differences against the collected snapshots. Open a draft PR,
   review it, and publish one resulting commit through GitHub.
4. Before deploying, compare each machine with its collected snapshot again.
   Reconcile any new module edits first. Record the target commit and previous
   revision, and retain complete rollback snapshots. Do not overwrite or reset
   unrelated work to make an update succeed.
5. Stage the published commit while jobs run. Activate changes only in a
   confirmed safe window that accounts for running and queued jobs using the
   affected stacks. Do not change environments or modulefiles underneath
   production jobs, or cancel/hold jobs as part of routine deployment.
6. Update each clone to that same commit and restore only unrelated local
   edits, resolving conflicts explicitly. With older Git on Pete and HPCC,
   enter the repository with `cd` before commands rather than using `git -C`.
   A Git bundle transferred from Lynnx can supply the published commit when
   direct GitHub access is unavailable. Deploy the ALCF tree separately as
   described above, recording its source commit and deployed checksums.
7. In disposable shells on each target, check discovery through the existing
   paths, default versions, dependencies, and representative load/unload
   behavior. Confirm matching clone revisions and tracked modulefiles; report
   retained unrelated changes separately. Restore the previous site snapshot
   and revision if validation fails before continuing the rollout.

A published source commit is not proof of a completed deployment. Keep the
per-machine revision, checksum, validation, and rollback records with the
rollout record. Future changes follow the same direction: Lynnx branch → review
→ GitHub → deployment of a recorded commit.
