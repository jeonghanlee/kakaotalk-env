#!/usr/bin/env bash
#
#  Copyright (c) 2021           Jeong Han Lee
#
#  The program is free software: you can redistribute
#  it and/or modify it under the terms of the GNU General Public License
#  as published by the Free Software Foundation, either version 2 of the
#  License, or any newer version.
#
#  This program is distributed in the hope that it will be useful, but WITHOUT
#  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
#  FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License for
#  more details.
#
#  You should have received a copy of the GNU General Public License along with
#  this program. If not, see https://www.gnu.org/licenses/gpl-2.0.txt
#
#   author  : Jeong Han Lee
#   email   : jeonghan.lee@gmail.com
#   version : 0.0.3

set -euo pipefail


function os_field
{
    local key="$1"

    perl -ne "print \$1 if /^${key}=\"?([^\"\n]*)\"?/" /etc/os-release
}


# Print "<distro> <codename>" for the WineHQ repository.
# Ubuntu derivatives (Linux Mint, Pop!_OS, Zorin, ...) use the Ubuntu base codename,
# because WineHQ has no repository for their own codenames (e.g. Mint "zena").
function which_os
{
    local id id_like codename distro

    if [[ ! -s /etc/os-release ]]; then
        printf "%s\n" "Cannot read /etc/os-release" >&2
        return 1
    fi

    id="$(os_field ID)"
    id_like="$(os_field ID_LIKE)"

    if [[ "$id" == "ubuntu" || " ${id_like} " == *" ubuntu "* ]]; then
        distro="ubuntu"
        codename="$(os_field UBUNTU_CODENAME)"
        [[ -n "$codename" ]] || codename="$(os_field VERSION_CODENAME)"
    else
        distro="debian"
        codename="$(os_field VERSION_CODENAME)"
    fi

    if [[ -z "$codename" ]]; then
        printf "%s\n" "Cannot detect the distribution codename in /etc/os-release" >&2
        return 1
    fi

    printf "%s %s\n" "$distro" "$codename"
}


# Download the WineHQ source file of the detected release into $3.
# A codename that WineHQ does not publish ends here, before the APT setup changes.
function fetch_sources
{
    local distro="$1" codename="$2" target="$3"
    local url="https://dl.winehq.org/wine-builds/${distro}/dists/${codename}/winehq-${codename}.sources"
    local status=0

    wget -qO "${target}" "${url}" || status=$?

    # wget exit status 8: the server answered with an error response.
    if [[ "${status}" -eq 8 ]]; then
        printf "The server returned an error for %s\n" "${url}" >&2
        printf "WineHQ may not publish a repository for %s %s\n" "${distro}" "${codename}" >&2
    elif [[ "${status}" -ne 0 ]]; then
        printf "Cannot download %s (wget exit status %s)\n" "${url}" "${status}" >&2
    fi

    return "${status}"
}


OS_INFO="$(which_os)"
read -r DISTRO DEB <<< "${OS_INFO}"
printf ">>> WineHQ repository: %s %s\n" "${DISTRO}" "${DEB}"


command -v wget > /dev/null || sudo apt install -y wget ca-certificates

SOURCES_TMP="$(mktemp)"
trap 'rm -f "${SOURCES_TMP}"' EXIT
fetch_sources "${DISTRO}" "${DEB}" "${SOURCES_TMP}"

sudo apt install -y make wget gnupg fonts-nanum fonts-nanum-eco fonts-nanum-extra

sudo dpkg --add-architecture i386

sudo mkdir -pm755 /etc/apt/keyrings
# The key is stored in binary form, because apt 3.2 on Ubuntu 26.04 ignores an armored key file.
wget -qO - https://dl.winehq.org/wine-builds/winehq.key | sudo gpg --dearmor --yes -o /etc/apt/keyrings/winehq-archive.key -
# Replace the WineHQ source files: a release upgrade leaves the previous one behind.
sudo rm -f /etc/apt/sources.list.d/winehq.list /etc/apt/sources.list.d/winehq-*.sources
sudo install -m 644 "${SOURCES_TMP}" "/etc/apt/sources.list.d/winehq-${DEB}.sources"

sudo apt update -y
sudo apt install --install-recommends winehq-stable

printf ">>> Please check the following Wine version\n"
wine --version
