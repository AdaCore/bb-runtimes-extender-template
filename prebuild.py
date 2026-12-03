from bb_runtimes_targets_gen.concrete_infrastructure.engine_interface import (
    engine_interface,
)
from rts_prebuilder.engine import RuntimePrebuilderCLI

from runtime_definition.aster_a9_simple_bsp.target import AsterA9Target
from runtime_definition.birch_m3_custom_profile.target import BirchM3Target


def main() -> None:
    engine_interface.self_register()
    RuntimePrebuilderCLI.register_targets(
        AsterA9Target(),
        BirchM3Target(),
    ).run()


if __name__ == "__main__":
    main()
