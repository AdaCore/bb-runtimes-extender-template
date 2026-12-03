#!/usr/bin/env bash
set -euo pipefail

selected_target=${1:-all}
case "$selected_target" in
    all|example-aster-a9|example-birch-m3) ;;
    *)
        printf 'Usage: %s [all|example-aster-a9|example-birch-m3]\n' "$0" >&2
        exit 2
        ;;
esac

: "${GNAT_ARM_ELF_VERSION:?Set GNAT_ARM_ELF_VERSION to the GNAT ARM ELF version}"

run() {
    printf '\033[1m'
    printf '%q ' "$@"
    printf '\033[0m\n'
    "$@"
}

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
bb_runtimes=${BB_RUNTIMES:-"$PWD/../bb-runtimes"}
prefix=$(mktemp -d)
trap 'rm --recursive --force -- "$prefix"' EXIT

run alr --non-interactive install --prefix="$prefix" \
    "gnat_arm_elf=$GNAT_ARM_ELF_VERSION" gprbuild
export PATH="$prefix/bin:$PATH"
installed_runtimes="$prefix/arm-eabi/lib/gnat"

run python -m pip install "$bb_runtimes/support/rts_prebuilder_project" \
    "$bb_runtimes/support/bb_runtimes_targets_gen" .

build_runtime() {
    local target=$1 profile=$2 RUNTIME_SOURCES_FROM_GNAT_INSTALL_DIR=$3
    run python prebuild.py "$target" \
        --profiles "$profile" \
        --source-search-path "$PWD/src" \
        --source-search-path "$bb_runtimes/src" \
        --source-search-path "$RUNTIME_SOURCES_FROM_GNAT_INSTALL_DIR" \
        --output-dir generated \
        --overwrite || return

    # GNAT 16.1 reports -gnatwc for the Cortex-M3 runtime's s-dorepr.adb:102.
    local runtime_name=${4:-"$profile-$target"}
    run python "generated/$runtime_name/build.py" --build-flags="-cargs:Ada -gnatwC"
}

result=0
if [[ $selected_target == all || $selected_target == example-birch-m3 ]]; then
    build_runtime example-birch-m3 light "$installed_runtimes/light-cortex-m3" \
        birch-m3-custom-example-birch-m3 || result=1
fi

if [[ $selected_target == all || $selected_target == example-aster-a9 ]]; then
    for profile in light light-tasking embedded; do
        build_runtime example-aster-a9 "$profile" "$installed_runtimes/$profile-zynq7000" || result=1
    done
fi
exit "$result"
