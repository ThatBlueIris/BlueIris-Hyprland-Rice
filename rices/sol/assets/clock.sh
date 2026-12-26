#!/usr/bin/env bash
# The time in big characters for the lock screen, lit from the left like the planets. The shell draws the same in Theme.qml.
# The lock screen cuts spaces off the start of a text, so the gaps are no-break spaces.
date +%H:%M | awk '
BEGIN {
    split("01110 10001 10011 10101 11001 10001 01110|00100 01100 00100 00100 00100 00100 01110|01110 10001 00001 00110 01000 10000 11111|11110 00001 00001 01110 00001 00001 11110|00010 00110 01010 10010 11111 00010 00010|11111 10000 11110 00001 00001 10001 01110|00110 01000 10000 11110 10001 10001 01110|11111 00001 00010 00100 01000 01000 01000|01110 10001 10001 01110 10001 10001 01110|01110 10001 10001 01111 00001 00010 01100|0 1 0 0 0 1 0", glyph, "|")
    ramp = "@@%%%###**++"
}
{
    for (r = 1; r <= 7; r++) {
        bits = ""
        for (i = 1; i <= length($0); i++) {
            c = substr($0, i, 1); split(glyph[c == ":" ? 11 : c + 1], rows, " ")
            bits = bits (i > 1 ? "0" : "") rows[r]
        }
        n = length(bits) * 2; line = ""
        for (i = 0; i < n; i++) line = line (substr(bits, int(i / 2) + 1, 1) == "1" ? substr(ramp, int(i / n * 12) + 1, 1) : " ")
        gsub(/ /, "\302\240", line); print line
    }
}'
