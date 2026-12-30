# restore-partitions

An OpenWrt package for recording extra disk partitions and recreating missing partition-table 
entries on first boot after a sysupgrade. It is intended for devices with a GPT boot disk and 
additional data partitions whose contents should be retained.

## How it works

- On installation to a running system, the package generates `/etc/partitions.conf` from the boot disk's `sfdisk` dump.
- Before a sysupgrade, the upgrade hook refreshes the file when `SAVE_CONFIG=1`.
- On first boot, the UCI defaults script reads the saved entries, skips entries already present 
by device name, and appends missing entries with `sfdisk`. It then attempts to update the kernel's 
partition view with `partx`, falling back to `partprobe`.

The snapshot excludes partition numbers 1, 2, and 128. It stores partition-table entries only. 
The scripts do not format filesystems or back up partition contents.

## Installation

Add this directory to an OpenWrt package feed, update and install the feed, then select `restore-partitions` 
under Utilities in `make menuconfig`. Build it with the OpenWrt build system, for example with 
`make package/restore-partitions/compile`.

The package declares dependencies on `sfdisk` and `partx-utils`. The configuration file is 
registered as a package conffile so it can be preserved across upgrades.

## GitHub Actions builds

Pushing a Git tag builds the package using the official OpenWrt SDKs for
`aarch64_cortex-a72`, `aarch64_cortex-a53`, and `x86_64`. The workflow currently
pins OpenWrt 24.10.0 and 25.12.6. Each build uploads a separate workflow artifact
named `restore-partitions-<release>-<arch>`.

OpenWrt 24.10 produces `.ipk` packages and 25.12 produces `.apk` packages.
Package versions come from `PKG_VERSION` and `PKG_RELEASE` in `Makefile`.
Update those fields before tagging when publishing a new package version.
The workflow checks SDK downloads against pinned SHA-256 checksums.

## Usage

On the device, inspect the saved entries:

```sh
cat /etc/partitions.conf
```

Regenerate the snapshot from the detected boot disk:

```sh
generate-partitions-conf
```

To specify a disk and output file explicitly:

```sh
generate-partitions-conf /dev/mmcblk0 /tmp/partitions.conf
```

Boot-disk detection uses OpenWrt's upgrade helpers when available and falls back to `/dev/nvme0n1`. 
Regeneration overwrites the output file. Review the disk and saved entries before upgrading, and keep a 
separate backup of important data. Restoration changes the partition table and assumes the saved device 
names and disk layout still match the target device. The scripts do not validate GPT layout or report 
`sfdisk` failures to the caller.

## Files

| File | Purpose |
| --- | --- |
| `Makefile` | OpenWrt package definition and installation hooks |
| `files/generate-partitions-conf` | Generates the partition snapshot |
| `files/00-snapshot-partitions.sh` | Sysupgrade snapshot hook |
| `files/90-restore-partitions` | First-boot restoration script |
| `files/partitions.conf` | Empty placeholder; the snapshot is generated on the device |
