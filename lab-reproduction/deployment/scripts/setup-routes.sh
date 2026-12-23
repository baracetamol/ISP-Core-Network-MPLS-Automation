#!/usr/bin/env bash
# Run as root only on the isolated AUTO-SRV or MON-SRV. Does not change default route.
set -euo pipefail
[[ $EUID == 0 ]] || { echo "Run with sudo"; exit 1; }
[[ $# == 2 && $1 =~ ^[a-zA-Z0-9_.:-]+$ && ( $2 == 192.168.245.136 || $2 == 192.168.245.146 ) ]] || { echo "Usage: sudo setup-routes.sh INTERFACE 192.168.245.136-or-.146"; exit 1; }
dev=$1 src=$2 gw=192.168.245.143
ip -o -4 addr show dev "$dev" | awk -v s="$src/24" '$4==s{found=1} END{exit !found}' || { echo "Expected isolated lab address missing"; exit 1; }
prefixes=(10.0.0.0/24 10.100.0.0/30 10.100.0.4/30 10.255.0.0/24 172.16.0.2/32 172.16.0.6/32 172.16.0.10/32 172.16.0.14/32)
for p in "${prefixes[@]}"; do
    old=$(ip -4 route show exact "$p")
    [[ -z $old || ( $old == *"via $gw dev $dev"* && $old != *$'\n'* ) ]] || { echo "Conflicting route: $p"; exit 1; }
done
for p in "${prefixes[@]}"; do ip -4 route replace "$p" via "$gw" dev "$dev" src "$src"; done
