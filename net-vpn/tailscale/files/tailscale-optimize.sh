#!/bin/sh
# Optimize network for Tailscale UDP GRO forwarding
# See: https://tailscale.com/s/ethtool-config-udp-gro

NETDEV=$(ip -o route get 8.8.8.8 | cut -f 5 -d " ")

if [ -n "$NETDEV" ]; then
	ethtool -K "$NETDEV" rx-udp-gro-forwarding on rx-gro-list off
fi
