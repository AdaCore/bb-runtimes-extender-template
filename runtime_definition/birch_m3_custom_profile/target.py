from pathlib import Path
from typing import override

from bb_runtimes_targets_gen.targets.arm.cortexm import ArmV7MTarget
from rts_prebuilder.abstract_infrastructure import (
    AbstractTarget,
    Loader,
    Profile,
    SourcesAndFlagsComponent,
)

from .profile import birch_m3_custom_profile


class BirchM3BoardSupport(SourcesAndFlagsComponent):
    @override
    def contribute(self, target: AbstractTarget, profile: Profile) -> None:
        self.add_gnat_sources(
            "birch_m3_custom_profile/example_board.ads",
            "birch_m3_custom_profile/a-elchha.adb",
            "birch_m3_custom_profile/s-textio.adb",
            "birch_m3_custom_profile/s-macres.adb",
            "birch_m3_custom_profile/setup_board.ads",
            "birch_m3_custom_profile/setup_board.adb",
            "birch_m3_custom_profile/start-ram.S",
            "birch_m3_custom_profile/unsupported_operation.ads",
            "birch_m3_custom_profile/unsupported_operation.adb",
            "arm/src/breakpoint_handler-cortexm.S",
        )
        self.add_runtime_switches(
            common_switches=("-mcpu=cortex-m3", "-mthumb", "-mfloat-abi=soft")
        )
        self.add_app_switches(
            common_switches=(
                "-mlittle-endian",
                "-mthumb",
                "-mfloat-abi=soft",
                "-mcpu=cortex-m3",
            )
        )
        self.add_loaders(
            Loader("RAM", linker_scripts=(Path("birch_m3_custom_profile/ram.ld"),)),
        )


class BirchM3Target(ArmV7MTarget):
    def __init__(self) -> None:
        super().__init__()
        self.add_dependency(BirchM3BoardSupport())

    @property
    @override
    def has_fpu(self) -> bool:
        return True

    @property
    @override
    def has_single_precision_fpu(self) -> bool:
        return False

    @property
    @override
    def name(self) -> str:
        return "example-birch-m3"

    @property
    @override
    def profiles(self) -> list[Profile]:
        return [birch_m3_custom_profile()]
