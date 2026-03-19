# corsair-gbpc-keyfix

Fixes the Backquote / IntlBackslash key swap on Corsair ISO keyboards (e.g. K70 RGB MK.2) when using macOS **British PC (GBPC)** layout.

## Problem

The Corsair K70 ISO keycaps are printed for standard British, but GBPC swaps the top-left key and ISO extra key:

| Position | Keycap label | GBPC output (wrong) |
|---|---|---|
| Top-left (left of `1`) | `` ` `` `¬` | `\` `\|` |
| Right of Left Shift | `\` `\|` | `` ` `` `¬` |

## Fix

Swaps HID scan codes `Backquote` (0x35) and `IntlBackslash` (0x64) before macOS interprets them, so GBPC output matches keycap labels.

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/ajorpheus/corsair-gbpc-keyfix/main/install.sh | bash
```

## Uninstall

```bash
curl -fsSL https://raw.githubusercontent.com/ajorpheus/corsair-gbpc-keyfix/main/install.sh | bash -s -- --uninstall
```

## Verify

```bash
hidutil property --get UserKeyMapping
```

## Notes

- Applies to **all** keyboards, not just the Corsair. If you have a keyboard where these keys are already correct, the remap will swap them incorrectly on that device.
- Uses a launchd agent, so the remap persists across reboots.
- Works on both Apple Silicon and Intel Macs.
