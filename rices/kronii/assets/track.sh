#!/usr/bin/env bash
# track.sh 0|30: half an hour of the minute track in the bar. Passed minutes are gold, this one is lit.
while :; do
    printf -v m '%(%-M)T'; out=
    for ((i = $1; i < $1 + 30; i++)); do
        ((i % 5)) && mark=╵ || mark=│
        if ((i == m)); then color=33ccff; elif ((i < m)); then color=d8ab62; else color=4a4f6b; fi
        out+="<span color='#$color'>$mark</span>"
    done
    echo "$out"
    printf -v s '%(%-S)T'; sleep $((60 - s))
done
