# KakaoTalk Command Reference

## Wine Setup

```bash
bash scripts/UpdateWine4Debian.bash
```

Installs required packages, stores the WineHQ archive key in `/etc/apt/keyrings`, adds the WineHQ repository for the detected Debian codename, or the Ubuntu base codename on Ubuntu and its derivatives (Linux Mint and others), updates apt metadata, and installs `winehq-stable`.

The script removes `winehq.list` and the `winehq-*.sources` files in `/etc/apt/sources.list.d/`, then stores the source file of the detected codename. WineHQ entries under other names stay. It stops before it changes the APT setup when `/etc/os-release` gives no codename or the source file of the codename cannot be downloaded; on a system without `wget`, it installs `wget` first.

---

## Makefile Inspection

```bash
make help
```

Shows available Makefile targets.

```bash
make vars
```

Prints active Makefile variables.

```bash
make vars FILTER=APP
```

Prints active Makefile variables with names beginning with `APP`.

```bash
make check
```

Runs Bash syntax validation, runs ShellCheck when available, and verifies Makefile variable inspection.

---

## Installer Workflow

```bash
make get
```

Runs the backup step and downloads `KakaoTalk_Setup.exe`.

```bash
make setup
```

Runs the full install workflow.

```bash
make upgrade
```

Downloads the installer, applies Wine font configuration, stops KakaoTalk if it is running (which also closes every other program in the same Wine prefix), and runs the installer.

```bash
make install
```

Runs the downloaded installer through Wine.

---

## Wine Font Configuration

```bash
make conf
```

Updates `MS Shell Dlg` and `MS Shell Dlg 2` in the Wine registry file.

```bash
make conf.show
```

Shows the Wine shell font entries.

---

## Runtime Control

```bash
make start
```

Starts KakaoTalk through `kakaotalk.bash`.

```bash
make stop
```

Closes the running KakaoTalk process by ending the Wine session, so KakaoTalk keeps its login. Every other program running in the same Wine prefix is closed too. If it does not close in 30 seconds, it is killed.

```bash
make uninstall
```

Runs the KakaoTalk uninstaller through Wine.

---

## Direct Wrapper Commands

```bash
bash kakaotalk.bash start
```

```bash
KAKAOTALK_LANG=en bash kakaotalk.bash start
```

Sets the KakaoTalk UI language (`ko`, `en` or `ja`) in `pref.ini` before starting. The file is only edited while KakaoTalk is stopped.

```bash
bash kakaotalk.bash stop
```

```bash
bash kakaotalk.bash restart
```

`stop` and `restart` end the Wine session, so every other program running in the same Wine prefix is closed too.

```bash
bash kakaotalk.bash uninstall
```

```bash
bash kakaotalk.bash ip
```

```bash
bash kakaotalk.bash dbg
```

---

## Maintenance

```bash
make clean
```

Removes the downloaded KakaoTalk installer.

```bash
make backup
```

Renames an existing installer with the version extracted from `ChangeLogs_en.md`.

---

## Makefile Wrappers

```bash
make start
```

Equivalent to:

```bash
bash kakaotalk.bash start
```

```bash
make stop
```

Equivalent to:

```bash
bash kakaotalk.bash stop
```

```bash
make uninstall
```

Equivalent to:

```bash
bash kakaotalk.bash uninstall
```
