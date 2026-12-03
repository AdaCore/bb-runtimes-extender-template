from pathlib import Path
from typing import override

from bb_runtimes_targets_gen.concrete_infrastructure import (
    embedded_profile,
    light_profile,
    light_tasking_profile,
)
from bb_runtimes_targets_gen.targets.arm.cortexar import CortexARTarget
from rts_prebuilder.abstract_infrastructure import AbstractTarget, Loader, Profile


class AsterA9Target(CortexARTarget):
    @property
    @override
    def name(self) -> str:
        return "example-aster-a9"

    @property
    @override
    def has_huge_memory(self) -> bool:
        return True

    @property
    @override
    def profiles(self) -> list[Profile]:
        return [
            light_profile(self, Path("system-xi-arm.ads")),
            light_tasking_profile(self, Path("system-xi-arm-gic-sfp.ads")),
            embedded_profile(self, Path("system-xi-arm-gic-full.ads")),
        ]

    @override
    def contribute(self, target: AbstractTarget, profile: Profile) -> None:
        self.add_app_switches(
            common_switches=(
                "-mlittle-endian",
                "-mfloat-abi=hard",
                "-mcpu=cortex-a9",
                "-mfpu=vfpv3",
                "-marm",
                "-mno-unaligned-access",
            ),
        )
        self.add_gnat_sources(
            "arm/zynq/start-ram.S",
            "arm/zynq/memmap.inc",
            "shared/s-macres__zynq.adb",
            "aster_a9_simple_bsp/aster_a9.ads",
            "aster_a9_simple_bsp/s-textio.adb",
        )
        self.add_gnarl_sources(
            "arm/armgic_irqtrap.s",
            "shared/a-intnam__zynq.ads",
            "shared/s-bbpara__cortexa9.ads",
            "shared/s-armgic__400.ads",
            "shared/s-armgic__400.adb",
            "shared/s-bbbosu__cortexa9.adb",
            "shared/s-bbcppr__armgic.adb",
        )
        self.add_loaders(Loader("RAM", linker_scripts=(Path("arm/zynq/ram.ld"),)))
