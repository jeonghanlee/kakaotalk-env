#!/usr/bin/env bash
#
#  Copyright (c) 2019 - 2023  Jeong Han Lee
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
#   version : 0.0.7

set -euo pipefail

declare -g SC_SCRIPT

SC_SCRIPT="$(realpath "$0")"

declare -gr version="0.0.7"

declare -gr WinePrefix="${WINEPREFIX:-${HOME}/.wine}"
declare -gr ProgramFiles1="${WinePrefix}/drive_c/Program Files"
declare -gr ProgramFiles2="${WinePrefix}/drive_c/Program Files (x86)"
declare -gr KakaoPref="${WinePrefix}/drive_c/users/${USER}/AppData/Local/Kakao/KakaoTalk/pref.ini"

declare -gr KakaoTalk="/Kakao/KakaoTalk"
declare -gr KakaoTalkPath1="${ProgramFiles1}${KakaoTalk}"
declare -gr KakaoTalkPath2="${ProgramFiles2}${KakaoTalk}"

function pushdd { builtin pushd "$@" > /dev/null || exit 1; }
function popdd  { builtin popd > /dev/null || exit 1; }

function die {
    local message="$1"

    printf "%s%s: %s\n" "$SC_SCRIPT" "${version:+ (${version})}" "$message" >&2
    exit 1
}

function get_kakaotalk_path {
    if [[ -d "${KakaoTalkPath1}" ]]; then
        printf "%s\n" "${KakaoTalkPath1}"
        return 0
    fi

    if [[ -d "${KakaoTalkPath2}" ]]; then
        printf "%s\n" "${KakaoTalkPath2}"
        return 0
    fi

    return 1
}

function get_ip
{
    local realip

    realip="$(ip -4 route get 8.8.8.8 | awk '{print $7; exit}')"
    printf "Real IP address %s\n" "$realip"
}


# Set the KakaoTalk UI language (ko, en or ja) before starting.
# KakaoTalk rewrites pref.ini while it runs, so only edit it when it is stopped.
function set_language
{
    local lang="${KAKAOTALK_LANG:-}"

    [[ -n "$lang" ]] || return 0
    [[ "$lang" =~ ^(ko|en|ja)$ ]] || die "KAKAOTALK_LANG must be ko, en or ja"
    [[ -f "${KakaoPref}" ]] || return 0
    pgrep -x KakaoTalk.exe > /dev/null && return 0

    if grep -q '^LANG = ' "${KakaoPref}"; then
        sed -i "s/^LANG = [a-z]*/LANG = ${lang}/" "${KakaoPref}"
    else
        sed -i "s/\\[KAKAO_TALK\\]\\r\\?$/&\\nLANG = ${lang}\\r/" "${KakaoPref}"
    fi
}


function start_kakaotalk
{
    local target

    set_language

    if ! target="$(get_kakaotalk_path)"; then
        die "There is no path for KakaoTalk"
    fi

    pushdd "${target}"
        wine KakaoTalk.exe &
    popdd
}


function uninstall_kakaotalk
{
    local target

    if ! target="$(get_kakaotalk_path)"; then
        die "There is no path for KakaoTalk"
    fi

    pushdd "${target}"
        wine uninstall.exe &
    popdd
}


function stop_kakaotalk
{
    local name="KakaoTalk.exe"
    local pid

    if ! pid="$(pgrep -x "$name")"; then
        printf ">> Wine %s application is not running\n" "$name"
        return 0
    fi

    # Killing the process makes KakaoTalk ask for phone authentication again on
    # the next start. Ending the Wine session closes it like a Windows shutdown.
    printf ">> Wine %s application was found with PID %s\n" "$name" "${pid}"
    printf "%s\n" "   Closing the running application ...."
    wineboot --end-session --shutdown > /dev/null 2>&1 || true

    for _ in $(seq 1 30); do
        pgrep -x "$name" > /dev/null || return 0
        sleep 1
    done

    printf "%s\n" "   It did not close in 30 seconds, killing it ...."
    pkill -9 -x "$name"
}


## Interesting..
function winedbg_stop_kakaotalk
{
    local name="KakaoTalk.exe"
    local hex_wid
  
    hex_wid="$(winedbg --command "info proc" | awk -v name="$name" '$0 ~ name {print $1}')"
    printf "%s\n" "$hex_wid"
}

case "${1:-}" in
    start)
        start_kakaotalk
        ;;
    stop)
        stop_kakaotalk
        ;;
    restart)
        stop_kakaotalk
        start_kakaotalk
        ;;
    uninstall)
        uninstall_kakaotalk
        ;;
    ip)
        get_ip
        ;;
    dbg)
        winedbg_stop_kakaotalk
        ;;
     *)
        printf "Usage: %s {start|stop|restart|uninstall|ip|dbg}\n" "$0"
        exit 2
esac

exit 0
