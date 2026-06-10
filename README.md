# zmk_firmware

Custom ZMK user config for a `nice_nano`-based 30-key keyboard.

This repo contains the keyboard-specific configuration and helper files, not a vendored copy of the full ZMK/Zephyr workspace. The local source checkouts under `zmk/`, `zephyr/`, and `modules/` are excluded because they are upstream dependencies and make the repository impractically large.

## What Is Here

- `build.yaml`: GitHub Actions build matrix entry for the default `test30` shield.
- `.github/workflows/build.yml`: workflow that builds the config with the upstream ZMK reusable workflow.
- `config/west.yml`: west manifest that points at `zmkfirmware/zmk`.
- `config/boards/shields/test30/`: main shield definition and default keymap.
- `config/boards/shields/test30_row23swap/`: diagnostic variant with row 2 and row 3 GPIOs swapped.
- `scripts/flash_nicenano_test30.sh`: flashes the default `test30` UF2.
- `scripts/flash_nicenano_row23swap.sh`: flashes the `test30_row23swap` UF2.

## Relevant Files

### Default shield

- `config/boards/shields/test30/test30.overlay`: matrix GPIO wiring.
- `config/boards/shields/test30/test30.keymap`: default key bindings.
- `config/boards/shields/test30/test30.conf`: board-level ZMK settings.
- `config/boards/shields/test30/test30.zmk.yml`: ZMK metadata.

### Row swap test shield

- `config/boards/shields/test30_row23swap/test30_row23swap.overlay`: same matrix with `P0.22` and `P0.24` swapped between row 2 and row 3.
- `config/boards/shields/test30_row23swap/test30_row23swap.keymap`: test keymap for the swapped-row variant.
- `config/boards/shields/test30_row23swap/test30_row23swap.conf`: board-level ZMK settings.
- `config/boards/shields/test30_row23swap/test30_row23swap.zmk.yml`: ZMK metadata.

## Local Build Commands

These commands assume a local west workspace where this repo is the workspace root and upstream ZMK has already been fetched.

Build the default `test30` firmware:

```bash
.venv/bin/west build -p always -s zmk/app -d build/test30-local -b nice_nano -- \
  -DSHIELD=test30 \
  -DZMK_CONFIG=$PWD/config
```

Build the row-swapped diagnostic firmware:

```bash
.venv/bin/west build -p always -s zmk/app -d build/test30-row23swap -b nice_nano -- \
  -DSHIELD=test30_row23swap \
  -DZMK_CONFIG=$PWD/config \
  -DZEPHYR_SDK_INSTALL_DIR=/home/matar/zephyr-sdk-0.16.8
```

The resulting UF2 files are:

- `build/test30-local/zephyr/zmk.uf2`
- `build/test30-row23swap/zephyr/zmk.uf2`

## Flashing

If the controller shows up as a mounted UF2 volume, you can copy the UF2 directly:

```bash
cp build/test30-local/zephyr/zmk.uf2 /mnt/
```

Or use the helper scripts in this repo, which mount the device and copy the UF2:

Default firmware:

```bash
./scripts/flash_nicenano_test30.sh /dev/sdb
```

Row-swapped test firmware:

```bash
./scripts/flash_nicenano_row23swap.sh /dev/sdb
```

Both scripts default to `/dev/sdb` and mount the device at `/mnt/nicenano`.

## Notes

- `test30` is the main shield.
- `test30_row23swap` exists to test whether the physical keyboard has row 2 and row 3 wired opposite to the original overlay.
- The workflow in `.github/workflows/build.yml` should build the default config from `build.yaml` on GitHub.

