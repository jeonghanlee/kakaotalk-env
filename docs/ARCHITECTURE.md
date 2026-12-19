# kakaotalk-env Architecture

## Scope

This document covers the repository structure, setup flow, Wine runtime paths, and Makefile variable scoping for KakaoTalk installation through Wine.

**Out of scope:** KakaoTalk account management, KakaoTalk protocol behavior, and Wine internals.

## Overview

`kakaotalk-env` provides a small Makefile-driven workflow and Bash wrapper for installing, starting, stopping, and uninstalling KakaoTalk under Wine on Debian, Ubuntu, and Ubuntu-based Linux systems such as Linux Mint.

## Provisioning Flow

```text
scripts/UpdateWine4Debian.bash
        |
        v
WineHQ repository + required font packages
        |
        v
make setup
        |
        +--> download KakaoTalk_Setup.exe
        +--> update Wine shell font mapping
        +--> stop running KakaoTalk process
        +--> run installer through wine
```

## Directory Structure

```text
kakaotalk-env/
├── Makefile                         # Entry point
├── configure/
│   ├── CONFIG                       # Configuration aggregator
│   ├── RELEASE                      # Project identity and upstream URL
│   ├── CONFIG_SITE                  # Site-overridable runtime settings
│   ├── CONFIG_VARS                  # Derived tool variables
│   ├── RULES                        # Rule aggregator
│   ├── RULES_FUNC                   # Shared Makefile controls
│   ├── RULES_KAKAOTALK              # KakaoTalk workflow targets
│   └── RULES_VARS                   # Variable inspection targets
├── kakaotalk.bash                   # Runtime start, stop, uninstall wrapper
├── scripts/
│   └── UpdateWine4Debian.bash       # WineHQ setup helper (Debian, Ubuntu)
├── docs/                            # Technical documentation
└── images/                          # Setup screenshots
```

## Network / Inventory

| Endpoint | Purpose | Source |
| --- | --- | --- |
| `https://app-pc.kakaocdn.net/talk/win32/KakaoTalk_Setup.exe` | KakaoTalk installer download | `configure/RELEASE` |
| `https://dl.winehq.org/wine-builds/winehq.key` | WineHQ archive key | `scripts/UpdateWine4Debian.bash` |
| `https://dl.winehq.org/wine-builds/<distro>/dists/<codename>/winehq-<codename>.sources` | WineHQ source file, `<distro>` is `debian` or `ubuntu` | `scripts/UpdateWine4Debian.bash` |

## Component Architecture

| Component | Responsibility |
| --- | --- |
| `Makefile` | Defines `TOP` and includes `configure/CONFIG` and `configure/RULES` |
| `configure/RELEASE` | Defines installer name, source URL, and source version label |
| `configure/CONFIG_SITE` | Defines Wine registry path, default font, and changelog filename |
| `configure/CONFIG_VARS` | Defines derived paths such as the KakaoTalk wrapper script |
| `configure/RULES_KAKAOTALK` | Implements download, install, font configuration, process control, and cleanup targets |
| `configure/RULES_VARS` | Prints active Makefile variables for inspection |
| `kakaotalk.bash` | Finds the installed Wine path and controls KakaoTalk runtime commands |
| `scripts/UpdateWine4Debian.bash` | Installs WineHQ repository configuration and required Debian packages |

## OS / Platform Differences

| Concern | `scripts/UpdateWine4Debian.bash` |
| --- | --- |
| WineHQ source selection | From `/etc/os-release`: `debian` repository with `VERSION_CODENAME`; on Ubuntu and its derivatives (`ID` or `ID_LIKE`), `ubuntu` repository with `UBUNTU_CODENAME` |
| Unpublished codename | Stops when the source file cannot be downloaded, before the APT setup changes |
| Repository source file | `winehq.list` and `winehq-*.sources` are replaced by one `winehq-<codename>.sources`; entries under other names stay |
| Repository key handling | `/etc/apt/keyrings`, key stored in binary form with `gpg --dearmor` |

## Variable Scoping

| Scope | File | Contents |
| --- | --- | --- |
| Project identity | `configure/RELEASE` | `APPNAME`, `SRC_BASE_URL`, `SRC_NAME`, `SRC_URL`, `SRC_VERSION` |
| Site overrides | `configure/CONFIG_SITE` | `WINE_CFG`, `DEFAULT_FONT`, `MD_FILE` |
| Derived variables | `configure/CONFIG_VARS` | `KAKAOTALK_CTL` |
| Rule controls | `configure/RULES_FUNC` | `QUIET`, optional `DEBUG_SHELL` behavior |
| Workflow rules | `configure/RULES_KAKAOTALK` | `help`, `setup`, `upgrade`, `get`, `conf`, `install`, `start`, `stop` |
