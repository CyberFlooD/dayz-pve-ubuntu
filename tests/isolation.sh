#!/bin/bash
# Checks the generated isolation rules on a throwaway virtual network.
# Run after simulate.sh, which creates the dayz account and /etc/dayz-isolation.nft.
set -euo pipefail
[ "${CI:-}" = true ] || { echo "CI only (CI=true)." >&2; exit 1; }
if [ "${1:-}" != inside ]; then
  exec unshare --net --mount --pid --fork --mount-proc bash "$0" inside
fi
mount -t tmpfs tmpfs /run
ip link set lo up
ip netns add lan
ip link add v0 type veth peer name v1
ip link set v1 netns lan
ip addr add 192.168.77.2/24 dev v0; ip link set v0 up
ip -n lan addr add 192.168.77.50/24 dev v1; ip -n lan link set v1 up
ip addr add 198.51.100.1/24 dev v0
ip -n lan addr add 198.51.100.50/24 dev v1

ip netns exec lan python3 -c "
import socket
s = socket.socket(); s.bind(('0.0.0.0', 80)); s.listen()
while True: s.accept()[0].close()" &
runuser -u dayz -- python3 -c "
import socket
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); s.bind(('0.0.0.0', 2302))
d, a = s.recvfrom(99); s.sendto(b'pong', a)" &
sleep 2

reach() { runuser -u dayz -- python3 -c "import socket,sys; socket.create_connection((sys.argv[1], 80), 3)" "$1" 2>/dev/null; }
pass() { echo "ok   $1"; }
fail() { echo "FAIL $1"; exit 1; }

reach 192.168.77.50 || fail "test network is broken"
nft -f /etc/dayz-isolation.nft
nft -f /etc/dayz-isolation.nft
if reach 192.168.77.50; then fail "dayz can reach the local network"; else pass "dayz is blocked from the local network"; fi
reach 198.51.100.50 && pass "dayz can still reach the Internet" || fail "Internet blocked"
python3 -c "import socket; socket.create_connection(('192.168.77.50', 80), 3)" && pass "other accounts are unaffected" || fail "other accounts blocked"
ip netns exec lan python3 -c "
import socket
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); s.settimeout(3)
s.sendto(b'x', ('192.168.77.2', 2302)); assert s.recvfrom(9)[0] == b'pong'" && pass "local players can still join" || fail "local player blocked"
