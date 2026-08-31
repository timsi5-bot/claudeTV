# Debloat log — Hisense 65A6BG (192.168.1.100)

## Setup
- [ ] adb installed
- [ ] `adb connect 192.168.1.100:5555` authorized
- [ ] "before" measurement taken (`measurements/before-*/`)
- [ ] `find-candidates.sh` run, Hisense critical packages identified and
      added to `protected-packages.txt`

## Batches

<!-- Copy this block per batch. -->
### Batch N — YYYY-MM-DD
- Packages disabled:
  - `pkg.name.one` — what this was, why disabled
  - `pkg.name.two` — what this was, why disabled
- Undo command for this batch: `adb -s 192.168.1.100:5555 shell pm enable pkg.name.one` (and so on — also see `kapatilanlar.txt`)
- Test after batch: Inputs/Source [ ] · HDMI [ ] · Netflix [ ] · YouTube [ ] · Sound [ ] · Keyboard [ ]
- Result: OK / broke something (what, and how it was fixed)

## Speed tweaks
- [ ] Animation scales halved (`tweaks.sh`)
- [ ] Caches trimmed (`tweaks.sh`)

## Home screen
- [ ] FLauncher installed manually via Play Store
- [ ] FLauncher set as Home, confirmed via `check-default-launcher.sh`
- [ ] `com.google.android.apps.tv.launcherx` disabled
- [ ] Confirmed FLauncher still active after reboot

## Final measurement
- [ ] "after" measurement taken (`measurements/after-*/`)
- Before/after RAM table: (fill in from meminfo.txt "Total RAM" / "Free RAM" / "Used RAM")

| | Before | After |
|---|---|---|
| Total RAM | | |
| Used RAM | | |
| Free RAM | | |
| System packages | | |
| Disabled packages | | |

## Undo everything
```
cd tv-debloat/scripts && ./undo-all.sh
```
