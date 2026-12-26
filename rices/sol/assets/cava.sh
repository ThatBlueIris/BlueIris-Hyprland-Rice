#!/bin/sh
# Runs cava for shell/Cava.qml and ends it with the shell: when the shell stops or crashes, its end of our input closes.
command -v cava >/dev/null || exit 127
exec 3<&0
cava -p "${0%.sh}.conf" & c=$!
{ cat <&3 >/dev/null; kill $c; } 2>/dev/null &
trap 'kill $c' TERM INT
wait $c
