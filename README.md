# bb-runtimes extender template

[![Build with Alire](https://github.com/zakaria1193-adacore/bb-runtimes-extender-template/actions/workflows/cortex-m.yml/badge.svg?branch=main)](https://github.com/zakaria1193-adacore/bb-runtimes-extender-template/actions/workflows/cortex-m.yml)

This template shows two ways to extend [bb-runtimes](https://github.com/AdaCore/bb-runtimes).
Follow the [guide to extending bb-runtimes with your own target](https://bb-runtimes.readthedocs.io/en/latest/user_guides/extending_with_your_own_target.html).

> [!WARNING]
> Use the [release/bb-runtimes-restructuring branch of bb-runtimes](https://github.com/AdaCore/bb-runtimes/tree/release/bb-runtimes-restructuring)
> until it is merged into `master`.

The examples use the fictional board names Aster A9 and Birch M3. Start with
Aster A9 to see how to add a board support package (BSP) to standard runtime
profiles. Use Birch M3 to see how to define a runtime profile and select its
sources.

- **Simple BSP extension.**
  [`example-aster-a9`](runtime_definition/aster_a9_simple_bsp/target.py)
  extends `CortexARTarget` with its own
  [UART1 console](src/aster_a9_simple_bsp/s-textio.adb). It reuses startup and
  interrupt sources from the upstream Zynq-7000 BSP. It selects the standard
  Light, Light-Tasking, and Embedded profiles.
- **Advanced profile extension.**
  [`example-birch-m3`](runtime_definition/birch_m3_custom_profile/target.py)
  starts with ARMv7-M support. It supplies the board setup, RAM startup code,
  and linker script. It also overrides the runtime's console, reset, and
  last-chance handler sources. Its
  [custom profile](runtime_definition/birch_m3_custom_profile/profile.py)
  selects the runtime sources directly and adds `custom_feature.ads`.
  The `base_profile="light"` setting identifies its runtime family. The board
  and profile sources are in [src/birch_m3_custom_profile](src/birch_m3_custom_profile).

## Adapt the template

Adapt the target for your board. For the custom example, adapt the board support
stubs, startup code, and linker script as well.

Edit the target you want to adapt.
Register your targets in [prebuild.py](prebuild.py).

## Requirements

- Python 3.12 or later, with `pip` and `venv`.
- A bb-runtimes checkout on the branch listed above.
- An ARM ELF GNAT toolchain and GPRbuild for the examples.
  You can use GNAT Pro or install the toolchain with Alire.
  Use the toolchain's compiler to build the generated runtimes.
  Give the prebuilder the matching runtime directories from that same
  installation so it can reuse their source files.

## Install

Run these commands from this repository, with a sibling `bb-runtimes` checkout.
If you already have a virtual environment with Python 3.12 or later, activate
it and skip the two commands that use `.venv`.

```sh
export BB_RUNTIMES="$(cd ../bb-runtimes && pwd)"
python3 -m venv .venv
. .venv/bin/activate
python -m pip install "$BB_RUNTIMES/support/rts_prebuilder_project" \
    "$BB_RUNTIMES/support/bb_runtimes_targets_gen" .
```

## Set up the ARM toolchain

### GNAT Pro

Add the GNAT Pro and GPRbuild `bin` directories to `PATH`.
Set `RUNTIME_SOURCES_FROM_GNAT_INSTALL_DIR` to the installed `light-cortex-m3`
runtime directory.

```sh
GNAT_PRO="$HOME/install/gnatpro-arm-elf"
export RUNTIME_SOURCES_FROM_GNAT_INSTALL_DIR="$GNAT_PRO/arm-eabi/lib/gnat/light-cortex-m3"
```

### Alire

Use Alire 2.1 or later to install the ARM ELF compiler and GPRbuild.

```sh
ALIRE_PREFIX="$HOME/my_repos/toolchains/arm-elf"
alr install --prefix="$ALIRE_PREFIX" gnat_arm_elf=16.1.0 gprbuild
export PATH="$ALIRE_PREFIX/bin:$PATH"
export RUNTIME_SOURCES_FROM_GNAT_INSTALL_DIR="$ALIRE_PREFIX/arm-eabi/lib/gnat/light-cortex-m3"
```

## Generate and build the Birch M3 custom profile

```sh
python prebuild.py example-birch-m3 \
    --source-search-path "$PWD/src" \
    --source-search-path "$BB_RUNTIMES/src" \
    --source-search-path "$RUNTIME_SOURCES_FROM_GNAT_INSTALL_DIR" \
    --output-dir generated
```

Add `--overwrite` to regenerate an existing output directory.

Build with the selected compiler and GPRbuild on `PATH`:

```sh
python generated/birch-m3-custom-example-birch-m3/build.py
```

## Generate and build a standard profile

The Aster A9 example uses the three standard profile definitions from
bb-runtimes. Set `profile` to `light`, `light-tasking`, or `embedded`.
Pass the installed Zynq-7000 runtime directory for the selected profile to
`--source-search-path`.

```sh
profile=light
aster_runtime_sources="${RUNTIME_SOURCES_FROM_GNAT_INSTALL_DIR%/*}/$profile-zynq7000"
python prebuild.py example-aster-a9 \
    --profiles "$profile" \
    --source-search-path "$PWD/src" \
    --source-search-path "$BB_RUNTIMES/src" \
    --source-search-path "$aster_runtime_sources" \
    --output-dir generated
python "generated/$profile-example-aster-a9/build.py"
```

## GNAT 16.1 build warning

If GNAT 16.1 reports a constant-condition warning in `s-dorepr.adb`, the
bb-runtimes `-gnatg` build setting treats it as an error. The
[CI build script](ci/build-cortex-m.sh) passes `-gnatwC` to every runtime build
for both examples.

## CI demo

The [GitHub Actions workflow](.github/workflows/cortex-m.yml) runs one job for
the Birch M3 custom profile and another for the three Aster A9 profiles. Run
the same script locally with Python 3.12 or later and Alire 2.1 or later on
`PATH`.

```sh
GNAT_ARM_ELF_VERSION=16.1.0 ./ci/build-cortex-m.sh
```

Pass `example-aster-a9` or `example-birch-m3` to build one example locally.
Set `BB_RUNTIMES` if the checkout is outside `../bb-runtimes`. You can also
call the script from GitLab CI.
