"""Parse the actual target config without starting archinstall's disk operations."""
import sys
from pathlib import Path
from archinstall.lib.args import ArchConfigHandler
from archinstall.lib.bootloader.utils import validate_bootloader_layout

target = Path(sys.argv.pop(1))
cfg = ArchConfigHandler().config
layout = cfg.disk_config
if not layout or len(layout.device_modifications) != 1:
    sys.exit("Expected exactly one disk")
disk = layout.device_modifications[0]
if Path(disk.device_path) != target or not disk.wipe or len(disk.partitions) != 2:
    sys.exit("Unexpected disk layout")
if not layout.disk_encryption or not layout.disk_encryption.encryption_password or disk.partitions[1] not in layout.disk_encryption.partitions:
    sys.exit("Missing root encryption")
if not cfg.auth_config or not any(u.sudo for u in cfg.auth_config.users):
    sys.exit("Missing administrator")
if not cfg.bootloader_config or not disk.get_boot_partition():
    sys.exit("Missing EFI boot configuration")
if failure := validate_bootloader_layout(cfg.bootloader_config, layout):
    sys.exit(failure.description)
