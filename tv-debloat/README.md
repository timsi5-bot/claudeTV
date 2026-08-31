# TV debloat toolkit — Hisense 65A6BG (Google TV)

Run everything below **on your own computer** (not in a cloud/remote Claude
Code session — it needs to reach the TV on your home network). Paste the
terminal output back into the chat any time you want help reading it or
deciding the next batch.

## Why this differs from generic "Android TV debloat" guides

Most guides online (including the TCL-flavored one this toolkit started
from) hardcode package names like `com.tcl.suspension` for the
Inputs/Source panel. Those are TCL-specific and **do not exist on a
Hisense TV**. There is no reliable public list of Hisense's equivalent
package names, so this toolkit makes you identify them live on your own
device (`find-candidates.sh`) before anything gets touched, and only
hardcodes the packages that are genuinely universal across every
Google-TV-certified device (`protected-packages.txt`).

## 0. Install adb

- **Windows**: download [platform-tools](https://developer.android.com/tools/releases/platform-tools),
  unzip it, add the folder to your PATH.
- **macOS**: `brew install android-platform-tools`
- **Linux**: `sudo apt install adb` (Debian/Ubuntu) or your distro's equivalent package.

Scripts here use bash — on Windows, run them from Git Bash (installed with
Git for Windows) or WSL. If you'd rather not, every script is a thin
wrapper around one or two `adb` commands, printed in each script file, so
you can always run those commands directly in PowerShell/cmd instead.

## 1. Connect

```
adb connect 192.168.1.100:5555
```

The TV will show an **"Allow debugging from this computer?"** popup —
approve it on the TV screen, then re-run the command above.

If instead the TV's "Wireless debugging" screen shows a **pairing code**
(Android 11+ flow), pair first:

```
adb pair 192.168.1.100:<pairing-port-shown-on-tv>
```
Enter the 6-digit code when prompted, then run `adb connect` as above.

Verify: `adb devices` should list `192.168.1.100:5555   device` (not
`unauthorized` or `offline`).

## 2. Measure "before"

```
cd tv-debloat/scripts
./measure.sh before
```

Saves memory info and package lists to `measurements/before-<timestamp>/`.

## 3. Find this TV's critical + junk candidates

```
./find-candidates.sh
```

This prints two lists pulled from the TV's **real, live** package names:

- **Likely CRITICAL** — check every one of these. If you find the
  Hisense equivalent of the Inputs/Source panel, the Bluetooth/RCU remote
  service, or the HDMI input service, add it to
  `../protected-packages.txt` before doing anything else.
- **Likely JUNK** — candidates for group 1 (ads, recommendations, demos,
  telemetry, unused voice/setup apps). Still needs your sign-off.

Paste both lists back in the chat if you want help sorting them into the
three groups (junk / depends on you / untouchable) — I'll cross-reference
names I recognize from stock Google TV / AOSP.

## 4. Disable in batches of ≤10

Create a text file with package names, one per line (blank lines and
`#comments` are ignored), e.g. `batch1.txt`:

```
com.google.android.tvrecommendations
com.google.android.videos
```

Then:

```
./disable-batch.sh batch1.txt
```

It refuses anything on the protected list, asks for confirmation, disables
with `pm disable-user --user 0` (never uninstall), and logs every change
to `../kapatilanlar.txt` with the exact undo command.

**After each batch, test on the actual remote/TV before running the next
one:**
- Inputs/Source button opens the input menu
- You can switch to an HDMI input
- Netflix opens
- YouTube opens
- Sound works
- The on-screen keyboard appears (e.g. tap the YouTube search box)

If something breaks: `./undo-last-batch.sh`, then re-test one package at a
time.

## 5. Speed tweaks

```
./tweaks.sh          # halves animation scales, trims up to 500M of cache
./tweaks.sh 1G        # or specify how much cache to free
```

## 6. Reboot and measure "after"

```
adb -s 192.168.1.100:5555 reboot
# wait for the TV to fully restart, then reconnect:
adb connect 192.168.1.100:5555
./measure.sh after
```

## 7. Replace the home screen with FLauncher

1. On the TV, install **FLauncher** from the Play Store yourself.
2. Open it once, and when prompted set it as the Home app (or: TV Settings
   → Apps → See all apps → FLauncher → "Set as Home app").
3. Confirm it's active:
   ```
   ./check-default-launcher.sh
   ```
4. Only once that confirms FLauncher, disable the old launcher:
   ```
   echo com.google.android.apps.tv.launcherx > batch-launcher.txt
   ./disable-batch.sh batch-launcher.txt
   ```
5. Reboot and confirm again:
   ```
   adb -s 192.168.1.100:5555 reboot
   adb connect 192.168.1.100:5555
   ./check-default-launcher.sh
   ```

## Undo everything

```
./undo-all.sh
```

Re-enables every package this toolkit ever disabled, based on
`../kapatilanlar.txt`.

## Files

- `tv.conf` — TV IP/port
- `protected-packages.txt` — never-disable list (edit in step 3)
- `kapatilanlar.txt` — append-only log of every disable/re-enable, with undo commands
- `DEBLOAT-LOG.md` — narrative log: what, why, when (fill in as you go)
- `measurements/` — before/after `dumpsys meminfo` and package list snapshots
- `scripts/` — see above
