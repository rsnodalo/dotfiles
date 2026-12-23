# QMK userspace: GMMK Pro

My keyboard firmware, kept as a [QMK external userspace](https://docs.qmk.fm/newbs_external_userspace).
`bootstrap.sh` installs the QMK CLI, compilers and `~/qmk_firmware`, then points
QMK here (`qmk config user.overlay_dir=…/dotfiles/qmk`).

```
qmk/
├── qmk.json                                   # build target: gmmk/pro/rev1/ansi (my board)
└── keyboards/gmmk/pro/keymaps/rsnodalo/
    ├── keymap.c                               # the keymap (ANSI layout)
    └── rules.mk                               # feature flags
```

The keymap sits at `gmmk/pro/`, not under a revision, so rev1 and rev2 both
build from the same file. It's the ANSI layout. ISO boards need their own copy.

## Which board do I have?

All GMMK Pro variants report the same USB ID, so check two things:

- **Layout:** ANSI has a wide, short Enter. ISO has a tall Enter and a short left Shift.
- **Revision:** rev1 uses an STM32 chip, rev2 a WestBerry WB32. Put the board in
  bootloader mode (below) and run
  `system_profiler SPUSBDataType | grep -i -A3 bootloader`. If it shows
  `STM32 BOOTLOADER`, it's rev1. Otherwise it's rev2. With the stock Glorious
  firmware, the Glorious CORE app also tells you: firmware `v0045` is rev1,
  `v0008` is rev2.

## Build and flash

```sh
qmk userspace-compile      # build every target in qmk.json -> *.bin here
qmk flash                  # build + flash (defaults: gmmk/pro/rev1/ansi, rsnodalo)
```

My board is rev1 (STM32). For a rev2 board, use `qmk flash -kb gmmk/pro/rev2/ansi`.
`qmk flash` waits until the keyboard is in bootloader mode:

- **Running this QMK keymap:** press **Fn + \\**.
- **Running the stock Glorious firmware:** hold **Space + B** while plugging in the cable.
- **Either way:** hold **Esc** while plugging in. This also resets saved settings.

To leave bootloader mode without flashing, unplug and replug the cable.

## Change the keymap

Edit `keymap.c`. Key codes are listed at <https://docs.qmk.fm/keycodes>. Then
run `qmk userspace-compile` to check it builds, and `qmk flash` to install it.

To update QMK itself, run `qmk git-submodule` and `git -C ~/qmk_firmware pull`.
To update the CLI, re-run the installer (`curl -fsSL https://install.qmk.fm | sh`).
