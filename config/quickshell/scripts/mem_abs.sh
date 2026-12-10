#!/usr/bin/env bash
# Memory absolute usage: "5.4G / 62G"
free -h --si | awk '/^Mem:/ {gsub("i","",$2); gsub("i","",$3); print $3 " / " $2}'
