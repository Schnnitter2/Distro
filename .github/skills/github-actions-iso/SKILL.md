---
name: github-actions-iso
description: Build, validate, and publish AetherOS ISO images with GitHub Actions.
---

# AetherOS GitHub Actions ISO build

Use this skill when editing `.github/workflows/build-iso.yml` or the ISO publication
pipeline.

## Build workflow

- Run the ISO build on `ubuntu-24.04` in a privileged Arch Linux Docker container.
  Run `mkarchiso` inside the container and write outputs to the workflow workspace,
  not to the Codespaces host's root filesystem.
- Expose a `workflow_dispatch` choice input named `bootloader` with `grub` and
  `systemd-boot` options. Pass the selected value as `BOOTLOADER` and validate it
  before building.
- Run profile and shell checks before the ISO build. Do not use the privileged
  container for untrusted pull-request code or grant it write access to repository
  contents.

## Artifacts and releases

- Generate `SHA256SUMS.txt` for the completed ISO and upload it with the ISO as a
  GitHub Actions artifact.
- Publish GitHub Releases only for an intentional release tag or an explicitly
  approved release workflow. Give the release step only the permissions it needs;
  never expose release credentials to pull-request builds.
- GitHub release assets have per-file size limits. If an ISO exceeds the limit, split
  it into numbered parts and publish reassembly instructions plus checksums for both
  the parts and reconstructed ISO.
- Verify that the uploaded ISO and checksum correspond to the same build and that
  the checksum can be validated after download.
