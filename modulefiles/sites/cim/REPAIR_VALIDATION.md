# Cimarron follow-up validation, December 9, 2026

This records completed scientific candidate qualification before publication,
active-source promotion, public module activation and archive cleanup. It
supplements [the original deployment record](VALIDATION.md); historical failures
are retained. Both selectors pass the scoped derivative/workflow checks and
100-step startup. Later deployment outcomes belong to separate receipts under
`/scratch/van/Programs/share/cim-deployments/20261209T174403Z`; none is claimed
as completed by this scientific snapshot.

The baseline packages remain QMHub `4cde6ecc` for `qmhub2` and `b5c26ff` with
MLPUI `fae948d` for `qmhub2-mlpui`. The reviewed candidate overlay changes three
Python files: SQM method serialization and LREC selection/switching. Installed
package metadata retains the baseline version; published repair commits and
per-file hashes must be recorded separately in deployment provenance. Neither
the diagnostic candidate launcher nor a test observer is intended for promotion.

## What changed

SQM's `qm_theory` is a Fortran character value. The GNU-built executable rejects
bare `pm6`; the corrected template writes `'pm6'`, preserving valid existing
quotes, the PM6 model, numeric controls and original input files. Separately,
LREC now selects sites to its actual support boundary rather than dropping
nonzero-weight sites `1e-5 Å` early. The stable switching form is explicitly zero
outside support. This change can alter near-cutoff results and trajectories;
cutoff values, projection/link equations, signs, units and production Ewald
settings remain unchanged. The demonstrated old synthetic gradient difference
was `4.95e-10 Hartree/bohr`, already below the `1e-5` campaign criterion.

The tested production layout is 16 Sander MPI ranks sharing 16 physical cores;
rank zero launches a 16-thread Q-Chem child while other ranks wait and yield.
The two QMHub environments use Python 3.12 and native helPME. Their Q-Chem/SQM
checks do not validate a neural-network potential merely because one selector
includes MLPUI. No new compiler or backend binary is installed by these repairs.

## Completed qualification and deployment boundary

| Check | Completed evidence | Scope and limits |
|---|---|---|
| Installed regressions and native PME | 60335, both selectors | 34 focused tests per environment and actual native PME execution; no direct-Ewald fallback. |
| Water transport and MTS/SINR | 60354, both selectors | Six cases each: serial, MPI16 modes 0/1/2, serial/MPI six-step MTS/SINR. The 192 physical atoms export only 3 QM plus 12 selected MM entries; transport parity is zero. FIFO ordering is inferred, with no per-step archived text. |
| Historical-frame reprocessing | 60347, both selectors | Matching atoms, link atoms, coordinates and cell export. |
| I-PpoI MTS/SINR | 60353, both selectors | All six observer/integration steps, finite energies, coordinates, velocities, restraints, updated SINR/restart state and implemented MTS combination. This is short startup, not equilibration. |
| Unchanged legacy TP | 60373, both selectors | Fresh saved energy/gradient cache and native scratch parity. Original B3LYP/6-31G*, SCF9, no explicit D3; positive wrapped-coordinate QM-subset gradients remain labelled. |
| Selected enzyme derivatives | 60343, completed component records | Fine errors and step-size corrections satisfy `1e-5 Hartree/bohr`; MM382-x remains `UNVERIFIED` because membership changes. Separate cutoff/rank/noise continuation 60408 passes matching model/profile energy/full-gradient response, without rewriting this historical verdict. |
| Separate actual cutoff response | 60408, four passing reports and independent raw review | 36 identity-replayed plus 16 new endpoints, stable rank 68, maximum fine error `3.343e-8 Hartree/bohr`, full physical-gradient limit gap `9.409e-8 Hartree/bohr`, energy jump `3.638e-11 Hartree`; unchanged criteria and original failures retained. |
| Extended enzyme derivatives | 60343, four final reports | Five additional x components each: near MM4662, switching MM1019, far MM60028, O409 and Mg6229. Both models/selectors pass unchanged `1e-5` fine-error and step-correction criteria; maximum fine error `9.56e-8 Hartree/bohr`, correction `7.91e-8`. Support/rank unchanged in these stencils. |
| Paired WTP pilot | 60343, independent raw-product audit | Three accepted pairs per selector, windows 00/20/41; all 12 native endpoints have raw-scratch/cache parity and bound source/runtime identities. Only 3 of 23,100 frames per selector are present; no full-data PMF. |
| Incomplete-data combination/inventory | 60359, final MBAR | Passed with zero electronic calculations; 3 pairs present, 23,097 missing per selector, no fit/production PMF. Its preserved inventory-only analysis revision is separate from the final uncertainty/output gates. |
| Exact shared MBAR environment | 60348, final prefix | Python3.9.20/PyMBAR3.0.5/NumPy2.0.2/SciPy1.13.1, 27 Conda artifacts, 50 wheels and two exact custom files, with loader and deterministic fixture checks. Public module activation belongs to the subsequent deployment phase. |
| Final paired-analysis gates | 60376, final MBAR | All 19 synthetic numerical/join/CLI tests passed without electronic calculations. Unsupported or incomplete data produce no normal PMF products. |
| Separate 100-step pilot | 60411, both selectors and independent reviews | Each 100 steps at dt = 0.001 ps is 0.1 ps. All observer/integration steps, finite full trajectory/restart/SINR state, native outputs and implemented MTS combination checked. |
| Active source, publication and public selectors | Separate subsequent deployment phase | Exact source promotion, published-commit module sync, clean imports/native PME/MBAR, unload behavior and sharing checks. |

The unchanged 94,853-atom, four-chain initial SINR state is used in the enzyme
six-step and 100-step startup checks. Each final run is only 0.1 ps; neither
establishes equilibration or long-run stability. Logged temperatures are checked
for finite values under SINR's noncanonical velocity convention, not for a value of exactly 300 K. The selected
periodic QMHub derivatives rebuild embedding and link geometry, but exclude the
complete Amber classical potential and do not cover all 204 QM/link components
or every enzyme coordinate.

## Earlier numerical failures remain visible

The original six-atom full-potential water finite-difference comparison failed
at about `2.93e-4 Hartree/bohr`. It was supported execution, not an unavailable
feature. Projection and classical/dummy controls implicate the coarse PME setup;
removing projection alone still leaves a residual near `3e-5`. The separate
full high-Q-Chem diagnostic in 60125 passed at `3.31e-9` with jointly refined
mesh/order/direct-sum tolerance and `netfrc=0`. Those controls do not isolate a
mesh-only cause, change production settings or prove enzyme force accuracy.
The old tiny-water MPI16 neighbor-capacity failure is also retained; the added
192-atom fixture qualifies the intended transport matrix.

The preceding deployment's PLUMED correction is separate. Three unit literals
were made double precision after default-real rounding caused a measurable
physical distance/bias error. The physical oracle was retained. Install 60119
and fresh qualification 60123 passed all 32 required checks: serial/MPI16 errors
were `2.66e-15 Å` in distance, `1.67e-16 kcal/mol` in bias and zero in observed
charge. Source/build provenance establishes the energy-literal correction;
float32 force output cannot independently resolve its old rounding. These
already-qualified Sander binaries are unchanged in this campaign.

## How to interpret and use the results

QMHub reads analytic QM gradients from Q-Chem `131.0`; production gradients are
not generated by finite difference. Energy comes from `99.0`, and modern MM
potential/field data come from `1521.0/329.0` with field-sign conversion. Legacy
`5001.0/5002.0` support is separately replayed. Parser/cache parity, rebuilt
physical derivatives, Amber mapping and finite-length simulation checks have
different scopes. MTS kick combinations are not finite-differenced against an
instantaneous kick energy.

Public module qualification belongs to a separate deployment phase. The intended
command sequence below is not an activation result from this validation snapshot:

```bash
module purge
source /scratch/van/github/PL888/modulefiles/set_modules.sh
set_modules cim
module load mbar
```

Deactivate Conda first. MBAR is an independent Python3.9 analysis environment
whose public selector is intended to need no manually loaded compiler; this
module-alone behavior still requires its separate qualification. Its unchanged
custom helper has SHA256
`d336f350ad8e88923ad0960f630426c143f83333d4015fb0014ca5e6dccc5d06`.
Use the same helper beta consistently and convert Hartree once with
`627.48981 kcal/mol`. Keep simulation, analysis and cache output in your own
writable directory. Shared installations are `van:ok001`, with Van as sole
writer; another authorized Slurm account can use them. Metadata/ACL checks alone
do not establish execution as another UID.

Publication, active-source promotion and module/sharing qualification have
separate deployment receipts after scientific qualification. This snapshot
does not claim those actions have occurred. The qualification ledger includes
20 terminal allocations and all failed attempts: 17,391 node-seconds
(4.8308 node-hours) of 28,800. Subsequent deployment/archive time must also be
accounted under the cap; it is outside this snapshot.
This snapshot releases neither 42-window production jobs nor the full
23,100-frame paired collection. The latter needs 46,200 endpoint evaluations per
chosen environment and a separately approved budget. Short runs and operational
overlap/uncertainty gates do not establish long-run stability or full PMF
convergence. Tests run in Slurm using `sa-pi1-zyang2-1`, under the shared
eight-node-hour cap; CAS accounting remains separate.
