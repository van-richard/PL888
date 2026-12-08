# Modulefile provenance

The December 8, 2026 reconciliation collected complete physical modulefile trees
before changing them. Each machine is authoritative for its own site, including
uncommitted and untracked definitions, symlinks, defaults, and intentional
deletions. A recorded Git HEAD identifies the source clone's base; it does not
imply its module tree was clean. Other sites' copies in that clone are not used
to replace their authoritative definitions.

## Collected sources

Collection identifier: `20261208T161727Z` (UTC). Archives and original metadata
are retained outside the published repository; the hashes below identify the
original `modulefiles.tar.gz` archives, not the final imported site trees.

| Site | Source host and physical source | Source Git HEAD | Imported directory |
| --- | --- | --- | --- |
| Lynnx | `lynnx`: `/home/van/github/PL888/modulefiles/sites/lynnx` | `188f020842a8a5016810cdd23d8ba41836f7ffd0` | `sites/lynnx` |
| OSU/Pete | `login01.cluster`: `/home/van/github/PL888/modulefiles/sites/pete` | `1152a92426bf944e2e20bef317990e25b75555c0` | `sites/pete` |
| OU/OSCER | `sooner2.oscer.ou.edu`: `/home/van/github/PL888/modulefiles/oscer` | `056cf9d22a25de2668ec276bda25d7f9b7627141` | `sites/oscer` |
| Brandeis/HPCC | `hpcc.brandeis.edu`: `/home/van/github/PL888/modulefiles/sites/hpcc` | `bffbf3560de38f8be38ccc4435f55fe034e0d143` | `sites/hpcc` |
| ALCF/Polaris/Crux | `polaris-login-04`: `/lus/eagle/projects/EnzymeSim/modulefiles` | No Git repository at collection | `sites/alcf` |

| Site | Original archive SHA-256 |
| --- | --- |
| Lynnx | `69cf9b5967e9ddedfbbf938d8ee39fca2ef3d4e2122dbc14da12247353647549` |
| Pete | `d842106e9315bfbf26f4ccc3d9be977fea278a539ff71b0382a7df48df026899` |
| OSCER | `7de4ad38632710dae167e3c2675df845441900776912bd6f37d1d3ea328fecef` |
| HPCC | `8c1ea7044a2102530f3cc3b0c958725d28c32497d5303cf45ac5df3060868084` |
| ALCF | `f88897bef4fc2307c7d3e2156f67c07ead25671455615b530f75fc0440487f20` |

## Reconciliation rules

- Import each authoritative site's live definitions and supporting initialization
  helpers. Preserve relative symlinks and include their required templates.
- Map OSCER's older physical `oscer` directory into `sites/oscer`, retaining the
  flat layout and top-level `oscer` compatibility link.
- Import the shared ALCF tree once into `sites/alcf`; `polaris` and `crux` are
  repository compatibility aliases, while the initial external deployment
  remains at its existing physical location.
- Shared Conda templates were byte-identical in the Lynnx, Pete, and HPCC
  snapshots and remain shared. Import `share-pete.sh`, `share-hpcc.sh`, and
  `examples/wepy-pete.md` from their live source trees.
- Omit `*.bak-*`, `*.bak`, and `.qmhub2-deployment.json` from the published tree;
  retain them in the original archives. The source archive hashes include these
  omitted files.
- Preserve Pete's live deletion of `apps/apps`. Its pre-existing `conda/conda`
  self-referential symlink remains for this behavior-preserving import; it is
  not a valid module directory and should not be followed recursively.
- Keep functional cleanup and software/environment rebuilds separate from this
  reconciliation. Source traceability and syntax checks do not establish that
  installed software runs correctly; target-machine validation is required.

## Preserved validation limitations

- `sites/alcf/conda/qmhub-cray.lua` has a Lua syntax error at line 12,
  identical to the collected live file. The separate pre-existing
  `containers/miniforge3-base.lua` example also remains invalid. Neither was
  repaired as part of this behavior-preserving import.
- On Lynnx's Lmod 8.7.34, `module show qmhub2` and
  `module show qmhub2-mlpui` fail when formatting their boolean `pushenv`
  argument. Both selectors load and unload successfully; this display issue
  also exists in the collected source.
- Imported files retain their original whitespace. Git whitespace diagnostics
  for those files describe the source snapshots, rather than new formatting.

Representative Q-Chem, QMHub, and Sander modules loaded and unloaded
successfully in disposable shells on Lynnx, Pete, OSCER, HPCC, Polaris, and
Crux. These checks did not submit jobs or run scientific workloads.

See [README.md](README.md) for the review, deployment, and rollback workflow.
Deployment status belongs in the per-machine rollout record; this file describes
collection provenance only.
