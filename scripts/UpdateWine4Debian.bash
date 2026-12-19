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

declare -g SC_SCRIPT

SC_SCRIPT="$(realpath "$0")"
SC_TOP="${SC_SCRIPT%/*}"

function pushdd { builtin pushd "$@" > /dev/null || exit 1; }
function popdd  { builtin popd > /dev/null || exit 1; }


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


OS_INFO="$(which_os)"
read -r DISTRO DEB <<< "${OS_INFO}"
printf ">>> WineHQ repository: %s %s\n" "${DISTRO}" "${DEB}"


sudo apt install -y make wget gnupg fonts-nanum fonts-nanum-eco fonts-nanum-extra

sudo dpkg --add-architecture i386

pushdd "${SC_TOP}"
sudo mkdir -pm755 /etc/apt/keyrings
# The key is stored in binary form, because apt 3.2 on Ubuntu 26.04 ignores an armored key file.
wget -qO - https://dl.winehq.org/wine-builds/winehq.key | sudo gpg --dearmor --yes -o /etc/apt/keyrings/winehq-archive.key -
if [[ -f "/etc/apt/sources.list.d/winehq.list" ]]; then
    sudo rm -f /etc/apt/sources.list.d/winehq.list
fi
sudo wget -NP /etc/apt/sources.list.d/ https://dl.winehq.org/wine-builds/"${DISTRO}"/dists/"${DEB}"/winehq-"${DEB}".sources
popdd

sudo apt update -y
sudo apt install --install-recommends winehq-stable

printf ">>> Please check the following Wine version\n"
wine --version
