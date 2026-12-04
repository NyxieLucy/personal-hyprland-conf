#!/usr/bin/env bash
if pgrep -x "hyprsunset" > /dev/null; then
    pkill -x hyprsunset
else
    hyprsunset -t 2500 &
    disown
fi
