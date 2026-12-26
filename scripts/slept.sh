#!/bin/sh
# slept.sh FROM [TO]   Says when this Mac slept between two times ("2026-12-26 23:40:04", TO is now if left out), from
# the system's own log. Prints nothing if it didn't, and on Linux. A test that ran meanwhile may have had no network,
# also in the seconds between two sleeps, or a disk that stood still.
[ "$(uname)" = Darwin ] || exit 0
pmset -g log 2>/dev/null | awk -v from="$1" -v to="${2:-$(date '+%Y-%m-%d %H:%M:%S')}" '
    function seconds(t,  p) { split(t, p, ":"); return p[1] * 3600 + p[2] * 60 + p[3] }
    function woke(at, day,  s) {
        if (asleep == "") return
        # Only the part within the two times counts.
        if (day " " at > from) {
            s = seconds(at) - seconds(asleep); if (day != slept_on) s += 86400
            lines = lines "  " asleep " to " at ", " power "\n"; total += s; times++
        }
        asleep = ""
    }
    $1 !~ /^20[0-9][0-9]-/ { next }
    { now = $1 " " $2 }
    now > to { if (asleep != "") woke(substr(to, 12), substr(to, 1, 10)); exit }
    $4 == "Wake" && $5 != "Requests" || $4 == "DarkWake" { woke($2, $1) }
    $4 == "Sleep" && /Entering Sleep state/ {
        asleep = $2; slept_on = $1; power = /Using AC/ ? "on mains power" : "on battery"
        if (now < from) { asleep = substr(from, 12); slept_on = substr(from, 1, 10) }
    }
    END { if (times) printf "This Mac slept %d times, about %d s together:\n%s", times, total, lines }'
