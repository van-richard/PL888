# Cimarron deployment validation

Campaign: `20261208T210946Z`. This report records completed Cimarron
Slurm checks collected locally. The Python/native components, synthetic GPU
calculations, PLUMED/Sander builds, Q-Chem build (`60077`), and native Q-Chem
water checks (`60065`) have the results below. Candidate module checks (`60092`)
and a modeled group-access audit (`60070`) also completed. **The combined QM/MM
stack has not received an overall scientific pass.** After the approved
PLUMED precision correction (`60117`/`60119`), fresh water job `60123` passed
all 32 required stack checks. The original coarse-PME full-force diagnostic
still fails. Refined high-level water job `60125` also passed. I-PpoI job `60124`
completed before final publication or activation. Its terminal result is
**COMPLETE_WITH_FAILURES**, with production held. This source snapshot precedes
canonical activation; subsequent module/access receipts are retained in the
central deployment provenance. Neither module validation nor the access model
establishes execution by another user's UID.

All jobs listed here used the non-CAS account `sa-pi1-zyang2-1`. Compilation and
calculations ran on allocated compute nodes. Repository source, proprietary
program archives, scientific input files, and model checkpoints are not
distributed with this report.

## Installed identities

| Component | Exact version or source identity |
| --- | --- |
| Baseline QMHub, `/scratch/van/shared_envs/qmhub2` | `4cde6eccc8b44d39e8c080034c637b345cfceb6f`; package `1.0.0+223.g4cde6ec` |
| MLPUI QMHub, `/scratch/van/shared_envs/qmhub2-mlpui` | `b5c26ffb65b138a44d0373adfa3bdfe28c7a5fc1`; package `1.0.0+234.gb5c26ff` |
| MLPUI | `fae948d1c8d78889a27cba9d213ffaac620f03ca`; package `0.1.0` |
| Python / NumPy / SciPy, both environments | `3.12.13` / `2.4.6` / `1.17.1` |
| MLPUI dependencies | PyTorch `2.11.0+cu128`, torch-geometric `2.8.1`, e3nn `0.4.4`, opt-einsum-fx `0.1.4` |
| Native helPME | `00d1e3d3fe54e2b1b2e0df753f3393ed9ac7a19e`, built for CPython 3.12 with GNU 13.4.0 and pybind11 2.12.0 |
| FFTW | `3.3.10`, shared single/double/long-double libraries; double-precision OpenMP and pthread libraries; no MPI |
| PLUMED | `2.9.4`, separate serial and OpenMPI prefixes under `/scratch/van/Programs/plumed/2.9.4` |
| Sander | AmberTools 26 archive SHA256 `5d46eef3c2bb7d5bf9e8c0c38add34406ea67e3f0e4097ac9d11d8a544538c9c` |
| Sander patches | GNU QMHub interface, SQM, SINR, and restraint-output flushing from QMHub revision `b5c26ffb65b138a44d0373adfa3bdfe28c7a5fc1` |
| Build/runtime tools recorded for Sander | GNU `13.4.0`, OpenMPI `4.1.8-gcc`, CMake `3.31.11`, sequential MKL `2025.3` |

The same native helPME binary was installed in both environments. Its SHA256 is
`5861e62f72f9695c5cc0ad1f68e1f9226066896b5e4755ee62dfedaf3c6953e7`.
The native Python-discovery patch changes include-directory, site-packages,
and ABI-suffix discovery; it does not change native numerical routines.

## Completed CPU and native checks

| Check | Slurm jobs | Recorded outcome and scope |
| --- | --- | --- |
| Shared FFTW, environment creation, native compilation | `60051` | Installed the pinned dependencies and native extension; FFTW single/double/long-double stages completed |
| Installed-package validation and final environment sealing | `60062`, `60063` | Both profiles reached `CPU_VALIDATED`; installed source identities and dependency origins were checked, with Python user-site disabled |
| Baseline QMHub unit suite | `60062` | 120 passed out of 121 collected, 0 failures/errors, 1 exact source-tree-only test classified as not applicable; no unexpected skips |
| MLPUI-profile QMHub unit suite | `60062` | 123 passed out of 124 collected, 0 failures/errors, the same 1 exact source-tree-only exception; no unexpected skips |
| Additional MLPUI analytic/synthetic checkpoint tests | `60062` | 14 passed, 0 failures/errors/skips |
| Native PME numerical oracle, both profiles | `60062`; MLPUI repeated in GPU jobs | Nontrivial reciprocal potentials/derivatives agree with coordinate finite differences and an independent reciprocal Fourier sum |

The native oracle's largest absolute finite-difference discrepancy was
`5.7210e-12`; its largest discrepancy from the independent Fourier sum was
`4.3289e-9`, in the oracle's test units. These are small periodic electrostatic
test-system results, rather than Q-Chem or enzyme gradient results. The baseline
receipt verified 47 QMHub runtime Python files; the MLPUI profile verified 48
QMHub runtime files and 145 MLPUI source files. Both recorded successful
`pip check`, and dependency imports came from the selected environment.

The sole allowed exception is
`test_source_tree_helpmelib_extension_available_when_requested`. It requests an
extension inside a source checkout through `QMHUB_REQUIRE_SOURCE_HELPME=1`.
These checks exercise the installed wheel and its independently verified native
extension instead. All other skips remain errors in the deployment runner.
The first strict runner rejected that exception; the subsequent change affected
diagnostic classification and retained attempt records, without changing the
scientific package or native binary. A further permissions traversal encountered
a test-created FIFO in old test records; the final environment state was reached
in job `60063`. Earlier attempt records were preserved.

## Completed CUDA and MLPUI checks

All three jobs loaded CUDA toolkit `12.8.1` and used PyTorch's CUDA `12.8`
runtime. Each compiled and executed a CUDA kernel, exercised analytic CUDA
autograd, checked the Python neighbor-list implementation, and performed actual
CUDA inference with two synthetic float64 checkpoints: `qeq_charge` and
`tensornet_qmmm`.

| GPU | Job | Compute capability | Kernel, analytic autograd, neighbors, synthetic checkpoints |
| --- | --- | --- | --- |
| NVIDIA H100 PCIe | `60056` | 9.0 | PASS |
| NVIDIA L40S | `60057` | 8.9 | PASS |
| Quadro RTX 6000 | `60058` | 7.5 | PASS |

Both synthetic models used one layer, embedding dimension 16, eight radial
basis functions, and a 4 Å cutoff. Each model made 65 CUDA forward calls per
GPU, including displaced evaluations. The checks covered QM force signs,
MM-position energy derivatives, scalar MM potential from charge derivatives,
and the potential's spatial derivative. The largest absolute discrepancies
across the three GPUs were:

| Synthetic model | QM force vs. `-dE/dR`, eV/Å | MM-position `dE/dr` vs. `Q × gesp`, eV/Å | Scalar potential vs. `dE/dQ`, eV/e | Potential gradient, eV/(e Å) |
| --- | --- | --- | --- | --- |
| `qeq_charge` | `3.144e-10` | `3.290e-10` | `2.292e-10` | `4.018e-11` |
| `tensornet_qmmm` | `8.225e-12` | `3.450e-12` | `3.611e-12` | `7.919e-14` |

CPU/GPU output comparisons also passed; their largest absolute component
discrepancy was below `1.8e-15` in each output's respective units. These checks
validate execution, derivatives, and unit/sign conventions for the synthetic
fixtures. **No trained weights were used, and no trained-model accuracy or
I-PpoI MLP potential accuracy was validated.**

## Completed PLUMED and Sander build checks

PLUMED's final receipt, job `60053`, records successful serial and MPI-enabled
installations. Each standalone driver reproduced an analytic three-atom
distance/restraint example: distance 1.3 Å, bias energy 4.5 kcal/mol, and forces
of ±30 kcal/(mol Å). Maximum force error was `3.553e-15` kcal/(mol Å). Library
dependencies and the serial/MPI configuration were checked. The MPI-enabled
standalone driver check used one process; it does not establish a multi-rank
QM/MM integration result.

Sander job `60047` built separate serial and MPI runtime closures, each with its
matching PLUMED variant, and recorded resolved installed library dependencies.
No optional internal-link scratch patch was applied. Installed executable hashes
before the precision correction were:

| Executable | SHA256 |
| --- | --- |
| Serial `sander` | `316413ac0cacbb61f7c0a0713b398baa02c3f542bf785caff5ebddaf73173550` |
| Serial `sqm` | `5932acac5c97f613a59be178e8dc12a23779dfcad23682ac2856dc31dbb1e2b2` |
| MPI `sander.MPI` | `b09c623632425beb39d94667fda52781fe0a6948ac376aceece0e4d3e9e7116f` |

This is a compilation/linkage result. It does not by itself validate Sander's
QMHub transport, mapped forces, MTS/SINR, or a production trajectory.

The approved precision candidate built in job `60117`; guarded update job
`60119` then replaced only the serial and MPI Sander executables. Three
PLUMED-interface constants now use double-precision Fortran literals:
`4.184d0`, `0.1d0`, and `1.0d0/18.2223d0`. All other source lines and the
original compiler, MPI, PLUMED, and sequential-MKL settings were retained.
Exact original binary/ACL backups were verified; SQM, non-target runtime
files, permissions, and the original build receipt remained unchanged. The
installation-time update receipt records **INSTALLED_NOT_QUALIFIED**;
subsequent qualification is reported below. Its SHA256 is
`eb359e611a7fc782abfa66b0a47656937e637bce0be30af3a7ad348caa7ed6aa`.

| Corrected executable | SHA256 |
| --- | --- |
| Serial `sander` | `522e396d08746a45abe473b82e5515c74a46cc8252cfa12bebb8eeeb9880707a` |
| MPI `sander.MPI` | `1106fd28e73ffe533326b58f607931e304ed624a9b9bd03a33088c6bb3c6285c` |

## Q-Chem build and runtime closure

Job `60077` completed the clean GNU 13.4.0 Q-Chem build in 53 min 15 s and
recorded `PASS_BUILD_ONLY`. The installation is
`/scratch/van/Programs/qchem/7.0`, including its `qcaux_7.0` directory. The
reviewed release configuration enables OpenMP and shared libraries, disables
Q-Chem MPI and CUDA, and uses `-march=x86-64-v3 -mtune=generic`. Its numerical
dependencies are the GNU LP64/threaded static MKL libraries from
`/opt/intel/2025.3.1/prebuilt/mkl/2025.3`, serial shared HDF5 1.14.6, and the
private shared FFTW 3.3.10 installation. The runtime policy keeps MKL at one
thread while permitting a 16-thread Q-Chem OpenMP child; actual worker-count
and scientific checks require the subsequent native-water results.

The installed `exe/qcprog.exe` SHA256 is
`ddf76259cd9ee2b44748c7f1da64f70998630b7de89cfc68b4e24110ea9bb487`.
The closure receipt checked 165 installed ELF artifacts with `readelf` and
`ldd`. All dependencies resolved. GNU OpenMP (`libgomp.so.1`), Fortran, C++,
quadmath, and GCC support libraries resolve under
`/opt/gcc/13.4.0/gcc/lib64`; HDF5 resolves to
`/opt/hdf5/1.14.6/gcc/lib/libhdf5.so.310`; FFTW resolves under
`/scratch/van/Programs/fftw/3.3.10/lib`. The closure also includes the operating
system's Boost 1.75 filesystem, regex, and system libraries under `/lib64`;
no private Boost installation was built. No missing library, MPI library,
Intel OpenMP runtime, source/build directory, home-directory, or Conda path
appeared in the recorded dependency resolution or runtime search paths.

The preceding build, job `60064`, stopped during C compilation after 19 min
38 s. The site module had added a bare C++ standard-header directory to
`CPATH`, so a C99 `complex.h` include selected the C++ compatibility header
and failed on `bits/c++config.h`. Compute-node probe `60076` reproduced that
failure with the module environment and passed after clearing the implicit
include paths. The clean rebuild clears implicit search variables **after**
loading the modules, records their before/after values, and requires a C99
compile-and-run smoke check before configuring Q-Chem. The failed build tree
and checkpoints were preserved, and job `60077` used a fresh object tree.

This correction changed build-environment handling only. The two previously
reviewed GNU portability fixes (QInts arena alignment and MKL thread policy)
and the CMake BLAS/RPATH adaptation were retained unchanged; no further
scientific-source change was introduced. The final source verification
checked 152,945 files containing 5,923,992,474 regular-file bytes. Compilation
and resolved linkage do not establish successful SCF execution, scratch-file
extraction, gradient accuracy, 1/16-thread agreement, or QM/MM workflow
integration. Job `60065` completed the native-water checks reported below;
Amber QM/MM integration has scoped passes and unresolved failures reported below.

| Q-Chem receipt | SHA256 |
| --- | --- |
| `evidence/qchem/build-result.json` | `0c4a07812640a957789c84f4213bb900a8e61ac6fcd9230df606065f114827f9` |
| `evidence/qchem/runtime-closure.json` | `0e37fce33bdd3b6e834e223257da162426add0ecf02eaa7c923b2e651bb85ac9` |
| `evidence/qchem/patched-source-verification.json` | `c34f6909f9899ee3661541547b44f5c589541d4e2e7e2be9b7383fa60165662d` |
| `evidence/header-probe-60076/result.json` | `fcb920eb12c04a9ca7f41471953f63ec269dd7fb0bfe7102bcbca15f17da1ab9` |

## Completed native Q-Chem water checks

Job `60065` completed 278 independent native Q-Chem calculations in 11 min
26 s and recorded `PASS`. It used the installed executable identified above,
6-31G*, matched FORCE/SP controls, SCF convergence 10, threshold 14, the
99/590 integration grid, and disabled incremental DFT. The fixtures were
isolated water and water embedded in three fixed external charges. This
coverage does not include rebuilt periodic QMHub embedding, Amber force
mapping, or enzyme gradients.

All 63 distinct Cartesian components passed the fine-step and step-size-change
gates, using central differences at 0.003 and 0.001 bohr: 126 component/step
combinations. Maximum absolute errors and absolute coarse-to-fine changes,
both in Hartree/bohr, were:

| Fixture / method / differentiated positions | Components | Fine-step error | Step-size change | Required limit for each |
| --- | --- | --- | --- | --- |
| Gas / HF / QM | 9 | `1.2044e-7` | `9.6323e-7` | `1e-6` |
| Gas / B3LYP / QM | 9 | `1.1138e-7` | `8.9100e-7` | `1e-5` |
| Gas / B3LYP-D3(BJ) / QM | 9 | `1.1146e-7` | `8.9150e-7` | `1e-5` |
| Embedded / B3LYP / QM | 9 | `1.1249e-7` | `9.0035e-7` | `1e-5` |
| Embedded / B3LYP-D3(BJ) / QM | 9 | `1.1251e-7` | `9.0092e-7` | `1e-5` |
| Embedded / B3LYP / external sites | 9 | `1.3374e-9` | `6.5513e-9` | `1e-5` |
| Embedded / B3LYP-D3(BJ) / external sites | 9 | `1.3090e-9` | `6.5820e-9` | `1e-5` |

The raw report retains two coarse-step HF entries as `TRUNCATION_LIMITED`
(worst error `1.0837e-6` Hartree/bohr), alongside 124 component/step entries
marked `PASS`. Their fine-step errors and coarse-to-fine changes satisfy the
unchanged acceptance limits above. There were no failed native calculations
or missing Cartesian components. All four reflection checks passed, with
maximum energy difference `7.1055e-14` Hartree and gradient discrepancy
`6.4393e-15` Hartree/bohr. A separate isolated-dispersion check covered 27
components using slot 35 of `99.0` and the D3-minus-B3LYP analytic gradient;
maximum error was `2.4005e-10` and step-size change `1.9197e-9` Hartree/bohr,
both below `1e-8`.

Five input-identical one-/16-thread baseline pairs passed. Independent
`/proc` observations saw the electronic Q-Chem process reach 16 OS threads
in each parallel baseline and one thread in each serial reference; the
separate initial probe process remained single-threaded. Launch receipts
confirmed MKL at one thread and child affinities inside the Slurm cgroup.
The maximum one-/16-thread difference was `1.2790e-13` Hartree in energy and
`1.1160e-11` Hartree/bohr in gradients, against limits of `1e-8` and `1e-7`,
respectively. This establishes observed threading and numerical agreement
for these inputs, without measuring parallel speedup.

The three B3LYP scalar external-site potentials agreed with charge-value
energy derivatives using charge steps 0.0003 and 0.0001 e. Maximum error was
`1.7348e-9` Hartree/e and step-size change `5.2107e-10` Hartree/e, below the
`1e-6` limit. Both installed QMHub readers reproduced the preserved new
Q-Chem scratch bit for bit: energy from zero-based slot 1 of `99.0`, analytic
QM gradients from `131.0`, scalar potentials from `1521.0`, and electric
fields from `329.0`. The checked three-atom/three-site sample contained 9
gradient, 3 potential, and 9 field doubles. QMHub transposes atom/site-major
triples into its coordinate-major arrays and negates the field for its
potential-gradient convention; the fixed-charge energy derivative is
`-q × field`. These signs and ordering were independently checked against
the copied raw bytes and the finite-difference results.

Each profile also passed all 16 preserved modern/legacy parser cases,
including authentic `5001.0/5002.0` output, synthetic legacy extra leading
rows with trailing MM rows, modern-pair preference, complete legacy fallback
when the modern pair is incomplete, malformed-output rejection, and zero-MM
handling. These are parser replays, not new legacy-version calculations.
Finite differences here validate Q-Chem's native derivatives; they are not
the gradient source used by the production QMHub reader.

| Native-water receipt | SHA256 |
| --- | --- |
| `evidence/native-water/result.json` | `64eab07852352f632caea9823ec430663e804f64ce8bbe9ec30d1baa829cc3af` |
| `evidence/native-water/thread-parity.json` | `b628de04f4854fbb5b4cc356c87988cc2b120b7eae838c32a721d4265a1c8db3` |
| `evidence/native-water/scalar-esp.json` | `0e2e82c801ade6d52875f3cf5e62d65606d0a30be3fd8cb480380a55e6ac58b1` |
| `w/readers-baseline/qmhub2/result.json` | `5997afa61e97c84cd27c896eafa12041f8c234b0853c4c19213d882d6cd58948` |
| `w/readers-baseline/qmhub2-mlpui/result.json` | `9627259b7bec1e1798f379657800d42e70629dca22dd666b7abb34daf1665433` |
| `w/legacy-reader-baseline/qmhub2/summary.json` | `83a2dfec058840a588abb3fc7adb5a796fc9757bc184d581d34fc73644c942e6` |
| `w/legacy-reader-baseline/qmhub2-mlpui/summary.json` | `655dbff7a1be5925d0835f0fbe3cad699530e554374da4f8710395c996d9d08c` |

## Shared 16-core scheduling prerequisite

Job `60043` tested a purpose-built MPI/OpenMP scheduling probe with 16 MPI ranks
and one Slurm CPU per rank, requesting physical cores with
`--hint=nomultithread`. All ranks saw the allocated set of 16 physical cores.
With `--bind-to none` and `mpi_yield_when_idle=1`, rank zero started 16 OpenMP
workers while the other ranks waited with low measured CPU use. The child and
all 16 ranks returned zero.

This establishes the tested scheduler/affinity mechanism for sharing the same
16-core allocation between a rank-zero electronic child and waiting MPI ranks.
It was a synthetic probe, not Q-Chem or Sander. The native and integration
water results elsewhere in this report separately record actual Q-Chem and Sander execution.
The probe also recorded an ignored OpenMPI `openib` component warning about
`libosmcomp.so.19`; it completed successfully without that component.

## Completed candidate module and modeled access checks

Job `60092` recorded `PASS` for 12 candidate-module combinations: both QMHub
profiles, the load spellings `qchem`, `qchem/7`, and `qchem/7.0`, and both
Q-Chem/QMHub load orders. Each combination exercised the real isolated QMHub
main/preflight and installed imports, ignored deliberate current-directory
Python shadows, preserved parent thread settings, and restored the recorded
parent environment after unloading. Two additional cases preserved existing
user cache paths. The active-Conda refusal and both standalone PLUMED selectors
also passed. This job ran no scientific calculations.

All three Q-Chem load spellings resolved to the registered module `qchem/7.0`.
The successful checks unloaded that canonical name:

```bash
module unload qmhub2 qchem/7.0 sander/26
# Use qmhub2-mlpui in the first position when that profile is loaded.
```

Unloading the spelling `qchem/7` did not remove the registered `qchem/7.0`
module in the preserved job `60091`; unload-by-alias is not claimed to pass.
The earlier cache-restoration failure (`60059`) is also retained. The selector
fix balances cache `pushenv` calls between load and unload while preserving
existing user values; the `60092` result verifies that correction. These are
candidate-tree checks, so the published canonical module paths still require
their own validation after publication.

Job `60070` recorded `PASS_MODELED_POSIX_GROUP_ACCESS` for ten installed
program/environment/source trees and 1,666 recorded access paths. It checked
`ok001` ownership, POSIX ACLs, group readability, directory traversal,
executable access, and absence of peer write permission, modeling eight peer
group members. No failures, unresolved modeled access checks, or dangling
runtime links were reported. Private shared files and directories retained
no access for users outside the group; system-path traversal was assessed
using each path's actual ACL.

The audit used POSIX ACLs and group membership; it did not impersonate another
UID or run a peer's imports or simulation. Thus membership in `ok001` is the
modeled access requirement even when a peer's primary group differs, while
actual execution from another account remains **UNVERIFIED**. The final
canonical module tree and post-publication metadata still need the planned
follow-up audit. Users must run calculations and keep scratch/caches in their
own writable directories.

| Module/access receipt | SHA256 |
| --- | --- |
| `evidence/modules-60092/result.json` | `5104fbd5b2e67a8b49a9c548c4f31143a53feae1f052a88aecca314c16c4c53e` |
| `evidence/shared-permissions-prepublication-60070.json` | `a351cb8f16679214512f66d608fd5e992c12e87aca375274124c06a2091acc9b` |

## Water QM/MM checks on the original Sander build

Job `60104` completed the water integration matrix on the recorded original
Sander binaries. Both QMHub profiles passed serial and 16-rank transport with
communication modes 0, 1, and 2; the force arrays agreed across those transports.
Actual Q-Chem launches requested 16 workers with serial MKL, and the saved raw
`99.0`, `131.0`, `1521.0`, and `329.0` files were captured before QMHub parsed them.
These checks used a separate 192-atom, 64-water periodic transport fixture,
with three QM atoms. Its first two waters and scientific controls match the
original six-atom fixture. The original six-atom 16-rank failure in job `60075`
remains a failure: Amber allocated neighbor-list capacity 2 where rank 11 needed
3, before the QM backend ran. The larger fixture does not relabel that result.

The original six-atom fixture was retained for independent selected periodic
QMHub energy derivatives and registered high-minus-dummy Amber force transfer.
For physical QM atom 1-x, the fine-step derivative error was
`1.44556e-8 Hartree/bohr` and the coarse-to-fine change `1.16550e-7`; for MM
atom 4-x, these were `3.44889e-11` and `8.28967e-10`. Both profiles passed the
unchanged `1e-5` criterion. These displacements rebuilt the periodic QMHub
embedding. They exclude Amber's classical potential. Comparing the actual
one-step Amber force difference against the corresponding QMHub gradients
passed over all 18 components, with maximum error `8.00749e-10 Hartree/bohr`,
consistent with the force file's single-precision quantization.

All four serial/MPI, two-profile six-step MTS/SINR runs completed in `60104`,
but their diagnostic checks incorrectly expected `sqm.out` to survive parsing.
QMBase caches and deletes that output normally. A test-only observer saved the
real standalone SQM input/output before returning to the unchanged reader.
The targeted job `60105` repeated only those four cases, with identical mdin,
QMHub configuration, fixture, and installed runtimes. All four passed, each
with five high-level Q-Chem calls, four converged SQM calls, finite low-level
energies/gradients/ESP, and the source-defined inner/kick launch pattern.
These are short startup checks, not finite differences of an MTS kick energy.
The original reports and failed assertions remain preserved. The composite
report retains every other `60104` result and remains **FAIL**.

Two independent checks prevent an overall scientific pass:

| Check on original build | Result |
| --- | --- |
| Compiled serial and MPI Sander/PLUMED distance-restraint bias | **FAIL** at the unchanged physical-coordinate criterion: bias error `1.47521489e-7 kcal/mol` and distance error `4.91738326e-8 Angstrom`, each above `1e-8`; force error `6.95650e-7 kcal/mol/Angstrom` passes its `1e-5` criterion |
| Native Amber `debugf`, MM atom 4, all three axes, both profiles | **FAIL**: maximum fine-step discrepancy `2.92627e-4 Hartree/bohr` versus `1e-5`; step-size correction about `3.54e-9` |
| Genuine zero-step external force transfer | **UNVERIFIED**: an output file exists, but the high-minus-dummy external force difference is zero |

The PLUMED bias discrepancy is independently reproduced by Amber's default-real
unit literal `0.1` promoted to double precision: it predicts the saved COLVAR
distance within `1.34e-15 Angstrom` and its bias within `3.34e-16 kcal/mol`.
The subsequently approved correction changes only the length, energy, and
charge conversion literals to `d0` precision. Its build, guarded installation,
and fresh passing PLUMED checks are recorded separately below. It does not
address the separate native-force discrepancy.

The native-force failure is a numerical comparison failure, not an unsupported
compiled facility. The successful `debug3`/`debug4` process rows establish
execution only. The recorded `native_debugf.status` is `FAIL` and
`native_debugf_supported` is false. Raw displaced Q-Chem energies independently
reproduce the mapped QM contribution, while the remaining Amber/classical
contribution needs isolation. Amber's reciprocal net-force projection accounts
for much, but not all, of the discrepancy; it is not a complete diagnosis.
Job `60106` subsequently repeated the native comparisons with the Dummy
backend and with purely classical Amber. All four controls completed without
Q-Chem or SQM calls. The Dummy maximum fine-step error was
`2.92626522e-4 Hartree/bohr`, reproducing the high-level result; the classical
maximum was `6.43314269e-4`. Both remain **FAIL** at the unchanged `1e-5`
criterion. This isolates the discrepancy from the Q-Chem backend, while the
remaining Amber contribution is examined by the separate accuracy controls below.

Native Amber water finite differences initially failed at MM atom 4 (job 60104;
maximum 2.93×10⁻⁴ Hartree/bohr). The same discrepancy persisted with the Dummy
backend, and pure classical Amber also failed (job 60106), showing that Q-Chem was
not required to produce it. Diagnostic job 60109 left all production inputs and
installed software unchanged: disabling Amber’s mean-force projection reduced the
maximum errors to 3.03×10⁻⁵ (Dummy) and 3.19×10⁻⁵ (classical) Hartree/bohr, which
still fail the 10⁻⁵ criterion. With projection disabled and a jointly refined 64³ PME
grid, order 6, and direct-space tolerance 10⁻¹⁰, both controls passed all three fine-
step errors and step-size corrections (maxima 3.61×10⁻⁹ and 3.62×10⁻⁹ Hartree/bohr).
This separates the force-projection contribution from a residual sensitive to the
joint Ewald accuracy settings; it does not isolate grid, order, or tolerance
individually. No new electronic calculations were used in job `60109`. A separate full
Q-Chem/Amber refined diagnostic passed in job `60125`, as described below;
the original failures remain recorded.

No numerical criterion or production input was changed. The explicit,
approved three-literal PLUMED correction is the only new numerical source
change in this phase; QMHub and its APIs remain unchanged. Publication and
activation were held until the I-PpoI tests finished. Production remains
held pending review of scientific coverage and workflow failures.

| Water receipt | SHA256 |
| --- | --- |
| Original `60104` terminal report | `fe76550cd7d3551fc22016beef5e4755d7b17c3787ce30ef4df1f9cd5495e8e9` |
| Composite `60104` + targeted `60105` report | `edaf265333075793638544ce7ff3da8e4f3cc586f29556ff9ad3d8e72091a0c3` |

## Fresh water qualification after the approved correction

Job `60123` completed in 9 min 57 s and recorded
`PASS_REQUIRED_STACK_CHECKS`: all 32 mandatory checks passed using the two
corrected Sander ELF identities above. Both profiles passed serial and
16-rank communication modes 0/1/2, selected rebuilt periodic QMHub energy
response, registered one-step high-minus-dummy force mapping, and serial/MPI
six-step MTS/SINR startup. Each of the four SINR cases captured five Q-Chem
calls and four converged standalone SQM calls before the readers consumed
scratch. Transport force parity was exact. Selected periodic fine-step errors
were at most `1.45551e-8 Hartree/bohr`, with step-size change at most
`1.16501e-7`; mapped-force error was at most `8.00749e-10 Hartree/bohr`.

The compiled serial and 16-rank PLUMED physical bias checks now pass their
unchanged thresholds: distance error `2.66454e-15 Angstrom`, bias error
`1.66533e-16 kcal/mol`, and force-increment error
`6.95650e-7 kcal/mol/Angstrom`. A non-biasing native `DUMPMASSCHARGE`
observation returned `-0.834 e` for both selected classical oxygens,
matching stored topology `CHARGE / 18.2223` with zero recorded error against
`1e-12 e`. The energy conversion is traced through exact corrected source,
build identity, and force regression; the single-precision force file does
not independently resolve the old energy-literal roundoff.

This operational gate does not waive the original native Amber coarse-PME
full-potential gradient failure. The fresh report repeats that failure in
both profiles (maxima `2.92626e-4 Hartree/bohr`) and retains genuine zero-step
external-force transfer as **UNVERIFIED**. The original six-atom, 16-rank
neighbor-capacity failure remains separate from the larger transport fixture.
I-PpoI admission binds this exact water receipt, the explicit update receipt,
and the current installed executable hashes.

| Fresh water receipt | SHA256 |
| --- | --- |
| `evidence/water-plumed-60123/result.json` | `c3f3d23acc4f8ad26a1f2b834321b2a506a419be9ade46c47c3cc952aa47ddc3` |

## Refined full Q-Chem/Amber water diagnostic

Job `60125` ran four native Amber `debugf` cases: both profiles at
`0.001` and `0.0001 Angstrom` steps. All 64 Q-Chem calls used matched
B3LYP/6-31G* FORCE controls (SCF convergence 10, threshold 14, grid 99/590,
incremental DFT disabled), with raw scratch captured before parsing. Each
16-call case retained ten identical center inputs and six Cartesian
displacements. Native Amber output confirmed the separate diagnostic Ewald
controls: projection disabled, grid 64 cubed, order 6, and direct-space
tolerance `1e-10`.

Both environments passed full-potential MM-atom-4 x/y/z comparisons. Maximum
fine-step error was `3.31427e-9 Hartree/bohr`; maximum Richardson correction
was `3.61701e-9`, both below the unchanged `1e-5` criterion. This extends the
Dummy/classical isolation to the actual Q-Chem/Amber calculation. It supports
a numerical limitation of the original coarse tiny fixture; it does not
validate every PME setting, distinguish mesh/order/tolerance individually,
change production settings, or establish enzyme full-potential gradients.
The original coarse-PME failure remains a separate failed result.

The terminal report `evidence/refined-high-60125/result.json` has SHA256
`a5fddb5ee309ff978a7a514aa225930d7d7ba79c4e773300dc1450d684042d7e`.

## I-PpoI workflow campaign

Job `60124` completed in 1 h 13 min 04 s on `n02`, using one eight-hour
allocation with sixteen physical
cores, 64 GiB, a 44-Q-Chem-attempt ceiling, and a ten-minute collection reserve.
Startup, failure handling, and electronic calculations share that deadline.
The preserved frame is the original window-00 trajectory's frame 1 at 0.6 ps:
94,853 physical atoms, 64 physical QM atoms plus four link hydrogens, charge
+1 and singlet. Reprocessing exports 68 QM/link rows and 94,785 exchange MM
rows; the selected electronic embedding contains 1,502 effective external
charges. These are distinct atom/site counts.

Both profiles passed dummy/save-input reprocessing. Each exported two identical
exchange frames with zero recorded QM/MM coordinate differences, preserving
atom/link ordering, cell, charges, and historical-frame correspondence. This
validates frame export only; it does not perform an electronic calculation.

Both unchanged TP scripts completed B3LYP/6-31gd, SCF convergence 9, without an
explicit dispersion request. The saved energy shape is `(1, 1)` and gradient
shape `(1, 3, 68)`. Independent comparison found exact agreement with captured
QMHub energies and **positive raw wrapped-coordinate gradients**. Files named
`_forces.npy` are not negative forces. Their maximum difference from the public
input-coordinate gradient is about `2.36625e-7 Hartree/bohr`; input-coordinate
certification remains false. TP execution and saved-array parity do not certify
all 204 Cartesian derivatives independently.

Both unchanged WTP entry points fail before an electronic call with
`AttributeError: type object 'QMMM' has no attribute 'from_file'`. The script's
zero-reference-energy placeholder is a further static limitation, not a
validated thermodynamic reweighting result. TP success is not a WTP pass.

Both production-settings MTS/SINR attempts reach finite Amber steps 1 and 2
at 0.601 and 0.602 ps, including finite external QM energies and nonzero
umbrella restraints. Each records two rank-zero Q-Chem launches requesting 16
OpenMP threads and serial MKL. Standalone SQM then rejects the retained
unquoted `pm6` value with `Cannot match namelist object name pm6` and exits
with code 2. Neither completes a low-level evaluation or the six-step
MTS/SINR test; no enzyme inner/kick combination or low-Hamiltonian gradient
pass is claimed. The copied SINR state and scientific inputs remain unchanged.

The failure detector originally watched `sqm.out`, but GNU's namelist fatal
was written to `launch.log`, leaving MPI/FIFO peers waiting. A separately
reviewed compute-step watcher verified the two exact failed launch groups,
job/account/node/cgroup, ownership, parent commands, and stable process
identities before sending SIGTERM. Both selected groups stopped, with no
selected-group survivors and no SIGKILL. The allocation continued; sealed
helpers, inputs, and installations were not modified. Its receipt has SHA256
`3f837c23ff487663395e3e8561561f07804735be30652de6cf09e0958eca6141`.
The waiting time counts against the original eight-hour allocation.

Registered one-step high-minus-dummy Amber force mapping passed for both
profiles at bitwise-identical physical coordinates and matched exchange
geometry. Independent reconstruction of all four link-atom Jacobians checked
all 284,559 physical Cartesian components per profile. Maximum error was
`8.30075e-9 Hartree/bohr`; the conservative float32 storage rounding bound was
`1.28682e-8`, below the unchanged `1e-5` tolerance. Reconstructed projected
gradients agreed within `6.94e-18 Hartree/bohr`. This checks force transfer at
one geometry; it is separate from full-potential finite differences and MTS.

Both rebuilt-periodic tests used physical-coordinate displacements at
`0.003/0.001 bohr`, rebuilding embedding and link geometry at every endpoint.
Each profile completed nine electronic calculations: one center and eight
endpoints. The unchanged numerical criterion is `1e-5 Hartree/bohr` for both
the fine-step error and the Richardson step-size correction.

| Profile | Physical component | Fine-step error, Hartree/bohr | Step-size correction, Hartree/bohr | Verdict |
| --- | --- | --- | --- | --- |
| `qmhub2` | QM385-x | `6.91330e-8` | `1.03152e-7` | PASS |
| `qmhub2-mlpui` | QM385-x | `7.55007e-8` | `1.01428e-7` | PASS |
| `qmhub2` | MM382-x | `1.55616e-8` | `1.96110e-9` | UNVERIFIED: selection change |
| `qmhub2-mlpui` | MM382-x | `2.42017e-8` | `3.45798e-9` | UNVERIFIED: selection change |

Both MM-boundary tests have small numerical errors but remain **UNVERIFIED**:
the coarse negative displacement changes the near-field selection from
1,502 to 1,503 sites. The projection rank stays 68.

Independent reconstruction identifies the sole changed site as physical Amber
atom 3121, ASP158 CG (zero-based exchange index 3154). Rebuilding the first link hydrogen
at the displaced QM385/MM382 boundary changes that site's effective distance
from `10.000433923` to `9.999910098 Angstrom`, crossing the implemented
`9.99999 Angstrom` threshold. Reconstructed geometry and distances agree with
the saved arrays within `6e-15 Angstrom`. This establishes a selection change;
it does not establish an energy discontinuity or justify waiving the continuity
gate. Both model verdicts remain **UNVERIFIED** despite passing numerical error
magnitudes.

The separate frozen-embedding native check completed twelve electronic
calculations with matched FORCE/SP controls (SCF 10, threshold 14, grid 99/590,
incremental DFT disabled). It tests historical QM7-y: physical Amber atom 391,
DA13 C8. Effective external charges stay fixed at all displaced endpoints;
this is a separate Hamiltonian from rebuilt periodic QMHub response.

| Native method | Fine-step error, Hartree/bohr | Step-size correction, Hartree/bohr | FORCE minus SP center energy, Hartree | Verdict |
| --- | --- | --- | --- | --- |
| B3LYP | `2.20525e-7` | `2.24153e-7` | `6.36647e-12` | PASS |
| B3LYP-D3(BJ) | `2.10071e-7` | `2.14357e-7` | `-1.45520e-11` | PASS |

Both satisfy the unchanged `1e-5 Hartree/bohr` limits and `1e-9 Hartree`
FORCE/SP agreement gate. Actual saved `99.0` energies and `131.0` gradients
support the comparisons. This common native backend check ran under `qmhub2`;
it was not repeated or counted as a second `qmhub2-mlpui` calculation.

The model centers use byte-identical Q-Chem inputs across profiles. Independently
read scratch contains 36 energy doubles, 204 QM-gradient doubles, 1,502 scalar
potentials and 4,506 field doubles, all finite. Cross-profile center differences
are at most `1.54614e-11 Hartree` in energy and `4.39925e-12 Hartree/bohr` in
native gradients. These are numerical agreement results, not byte-identical
scratch files.

| I-PpoI workflow | `qmhub2` | `qmhub2-mlpui` |
| --- | --- | --- |
| Frame export | PASS | PASS |
| TP execution and saved-array parity | PASS, scoped positive wrapped gradients | PASS, same scope |
| Unchanged WTP entry point | FAIL: missing API | FAIL: missing API |
| Unchanged six-step MTS/SINR | FAIL: unquoted PM6 | FAIL: unquoted PM6 |
| Registered Amber force mapping | PASS, one geometry | PASS, one geometry |
| Rebuilt periodic model | UNVERIFIED: MM cutoff crossing; QM sample passes | UNVERIFIED: same crossing; QM sample passes |
| Frozen-embedding QM7-y, both native methods | PASS | Common backend; not repeated |

All 13 requested coverage entries reached terminal verdicts: seven scoped
passes, four workflow failures and two unverified model results. The controller
records **COMPLETE_WITH_FAILURES**; Slurm records `FAILED`, exit `2:0`, because
the controller returns nonzero for those retained failures. It used 40 of the
44 allowed Q-Chem attempts, without an allocation extension. Final checks
verified unchanged inputs, sealed helpers and water/update qualification.
No scientific repair or production submission was performed.

Native Amber full-potential enzyme finite differences, boundary y/z, near/
switching/far MM response, O409-x, Mg6229-x, extended QM/link/external-charge
components, complete 204-component gradients and a production trajectory
remain **UNVERIFIED / NOT COVERED**. A six-step MTS formula/low-gradient result
is unavailable after the SQM failure. Neither the frozen native derivative
passes nor the mapped-force pass fills those gaps.

The terminal `work/ippoi/result.json` SHA256 is
`706cb958370bcae61e8b4cfa1074c7d1a5dd72b38e4392ab324632634fccdc4b`.

## Integration and access coverage

| Area | Current verdict |
| --- | --- |
| Q-Chem 7.0 build/runtime closure | PASS_BUILD_ONLY, job `60077` |
| Native water derivatives, 1/16-thread parity, actual child worker count | PASS for the native-water fixtures, job `60065` |
| Modern `99.0`, `131.0`, `1521.0/329.0` scratch capture and installed-reader comparisons; preserved legacy pair replay | PASS for the native-water/parser fixtures, job `60065` |
| Both QMHub profiles with serial/16-rank Sander, selected periodic QMHub response, force transfer, short MTS/SINR | PASS for required operational checks on corrected ELFs, job `60123`; scientific limitations remain separate |
| Corrected compiled Sander/PLUMED physical bias and charge units | PASS, job `60123`; original-build failure retained |
| Native Amber coarse-PME full-potential water derivatives | FAIL, including fresh repeat `60123`; separate refined full-high water diagnostic PASS in `60125` |
| I-PpoI frame export, TP, mapping | PASS for the stated scopes in job `60124` |
| I-PpoI unchanged WTP and six-step MTS/SINR | FAIL, both profiles; API and SQM namelist errors |
| I-PpoI selected rebuilt/frozen derivatives | QM385-x and frozen QM7-y PASS; MM382-x UNVERIFIED for selection change; full gradients not established |
| Candidate module alias/load-order/isolation matrix, canonical unload, cache preservation | PASS, job `60092`; unload-by-alias is not claimed |
| Published canonical module paths | To be checked after activation; consult central deployment receipts, separate from this preactivation source snapshot |
| Prepublication modeled `ok001` read/traverse audit | PASS_MODELED_POSIX_GROUP_ACCESS, job `60070` |
| Final post-publication access audit and execution by another user's UID | Audit follows activation and is retained centrally; another-UID execution remains UNVERIFIED |
| Full enzyme gradient validation and production release | NOT ESTABLISHED; production remains held |

Build success, native/synthetic numerical checks, and workflow integration are
separate verdicts. Scientific rows above have terminal receipts. Postactivation module/access
checks are separate deployment actions recorded centrally. Failures, unsupported
features and uncovered components retain their own verdicts; this report
authorizes no production or umbrella-window submissions.

## Recorded validation commands

The following are the campaign's recorded Slurm invocations. Recipes and
scientific inputs will be retained in the private archive after verification;
they are not distributed in this module repository. Campaign scratch paths
will be removed only after verified retention;
a separate rerun requires fresh work paths and reviewed identity pins. The
ordinary user job layout is [examples/qmmm16.slurm](examples/qmmm16.slurm).

```bash
stage=/scratch/van/.cim-stack-20261208T210946Z
update="$stage/evidence/plumed-unit-update-60119/result.json"
update_sha=eb359e611a7fc782abfa66b0a47656937e637bce0be30af3a7ad348caa7ed6aa
water="$stage/evidence/water-plumed-60123/result.json"
water_sha=c3f3d23acc4f8ad26a1f2b834321b2a506a419be9ade46c47c3cc952aa47ddc3

export CIM_PLUMED_RUNTIME_OVERLAY="$update"
export CIM_PLUMED_RUNTIME_OVERLAY_SHA256="$update_sha"
export CIM_WATER_CODE_MANIFEST_SHA256=2969acb121511c9b6419abba90bc1de4ce3c0531180ba206154576a9dc199b0c
sbatch --chdir=/scratch/van "$stage/scripts/sander/water_plumed.slurm"

sbatch --chdir=/scratch/van "$stage/scripts/sander/refined_high.slurm" \
  dbd02cc81da953d38796e641b1e278b6c205e3d6eabc44396514a587d078fd3d \
  "$update" "$update_sha" "$water" "$water_sha"

sbatch --chdir=/scratch/van \
  --output="$stage/evidence/ippoi-%j.out" \
  --error="$stage/evidence/ippoi-%j.err" \
  "$stage/scripts/ippoi/campaign.slurm" \
  "$water" "$water_sha" "$update" "$update_sha"
```

The scripts declare `sa-pi1-zyang2-1`, one node, and sixteen physical cores.
The I-PpoI controller enforces its original deadline and call ledger; it refuses
an existing work tree. The separate failed-MD stop helper is incident-specific
and is not part of the normal workflow or a scientific repair.

## Evidence identity

The following locally collected JSON receipts support the completed results.
Paths are relative to campaign `20261208T210946Z`; they identify audit material,
not files distributed by this module repository. Build/test remnants are to be
archived locally and removed remotely only after archive verification, while
minimal deployment provenance remains under
`/scratch/van/Programs/share/cim-deployments/20261208T210946Z`.

| Receipt | SHA256 |
| --- | --- |
| `evidence/envs-state.json` | `5d958e63ac7094cb6a0a54892c3747e742c231603dde01ebadd84dd951c5ef86` |
| `evidence/envs-final/qmhub2/cpu.json` | `2bdd3fd01016119b9f4d942f99a3ac90df7298dacc964e90d9a1a2e1f5cbbca0` |
| `evidence/envs-final/qmhub2/tests/result.json` | `f56814bb01c314084d5b5efc6494a46b244aff3eb2ce6968ef86a7fbc7ef5198` |
| `evidence/envs-final/qmhub2/tests/pytest.xml` | `73402c50f5d1f041c0d422ed025e7a06c3815ea7b97d484b6ae30dfa5edc8333` |
| `evidence/envs-final/qmhub2-mlpui/cpu.json` | `1b9bdb8b325603ba97fa506a44e95a156d3b79571cc8b76353e7f4aa42db1e85` |
| `evidence/envs-final/qmhub2-mlpui/tests/result.json` | `8c8f853f7711356a6130ba5ff70bff8fcfbd6539ea46fff2330c47907868cd20` |
| `evidence/envs-final/qmhub2-mlpui/tests/pytest.xml` | `6564822d8d01a03b34a4702e580a51b2a461062c0638f9fe7c62d9a6aede494a` |
| `evidence/envs-final/qmhub2-mlpui/tests/ml-pytest.xml` | `363b7d2a2c36aafdcb55b91f98d8331728d763a88688586560761d1d9d1d48ba` |
| `evidence/gpu-h100-60056/gpu.json` | `9c4fa7298b8d8761bf5e15f8c01de9a88b7ee85e615fcc327c035d45ea9496aa` |
| `evidence/gpu-l40s-60057/gpu.json` | `b535ceac1cdf75c0e24a155691500f8dd9703082ed9e062c8da51c016d77357f` |
| `evidence/gpu-rtx6000-60058/gpu.json` | `50d43981a3e50f49e8dbf4f0cad4842d20b3eb6bb92130cde49256f971053d25` |
| `evidence/plumed-build-result.json` | `4082377a58042b9552f6ebd7d62baf57e9e7359d43efa4cd835881eba7f0aa66` |
| `evidence/sander-build-result.json` | `e6aa9ce48fa5d4864a197cf4b7df8d5335b345a7a717155f16d2d4abe2344ae8` |
| `evidence/affinity-60043.json` | `771b2d3d22ed10a655b611ac62494ba21d86241cb910f8434f56ce68b4ea56ef` |
