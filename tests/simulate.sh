#!/bin/bash
# Runs the whole journey with a fake Steam, systemd and firewall.
# Changes the machine (dayz account, /etc, /usr/local): CI or throwaway container only.
set -euo pipefail
[ "${CI:-}" = true ] || { echo "CI only (CI=true)." >&2; exit 1; }
[ "$(id -u)" -eq 0 ] || { echo "root required" >&2; exit 1; }

ROOT=$(cd "$(dirname "$0")/.." && pwd)
T=$(mktemp -d); chmod 755 "$T"
S=/home/dayz/server
# shellcheck disable=SC2034  # used in check()
M=$S/mpmissions/dayzOffline.chernarusplus

stub() { cat > "$T/$1"; chmod +x "$T/$1"; }
for c in apt-get journalctl; do printf '#!/bin/bash\necho "[%s] $*"\n' "$c" | stub "$c"; done
printf '#!/bin/bash\n[ "$1" = status ] && echo "Status: inactive" || echo "[ufw] $*"\n' | stub ufw
printf '#!/bin/bash\n[ "$4" = default ] && echo "default via 192.168.1.1 dev eth0" || echo "192.168.1.0/24 proto kernel"\n' | stub ip
stub systemctl <<'STUB'
#!/bin/bash
case "$1" in
  cat) exit 1 ;;
  start|restart)
    mkdir -p /home/dayz/server/profiles/ExpansionMod/Settings
    f=/home/dayz/server/profiles/ExpansionMod/Settings/AISettings.json
    if grep -q ExpAI /home/dayz/server/start.sh && [ ! -e $f ]; then echo '{"AccuracyMin":0.35,"AccuracyMax":0.95}' > $f; fi
    chown -R dayz:dayz /home/dayz/server/profiles ;;
esac
exit 0
STUB
stub curl <<STUB
#!/bin/bash
case "\$*" in
  *raw.githubusercontent.com*) cp "$ROOT/dayzctl" "\${@: -1}" ;;
  *ipify*) echo 203.0.113.10 ;;
  *) exit 22 ;;
esac
STUB

id dayz >/dev/null 2>&1 || adduser --disabled-password --gecos "" dayz >/dev/null
rm -rf "$S" /var/backups/dayz; mkdir -p /home/dayz/steamcmd
cat > /home/dayz/steamcmd/steamcmd.sh <<'STUB'
#!/bin/bash
cd ~/server
if [[ "$*" == *"app_update 223350"* ]]; then
  cp /bin/true DayZServer
  printf 'hostname = "EXAMPLE";  // name\npassword = "";\nmaxPlayers = 60;\ninstanceId = 1;\nclass Missions\n{\n};\n' > serverDZ.cfg
  m=mpmissions/dayzOffline.chernarusplus; mkdir -p $m/db
  [ -e $m/cfggameplay.json ] || echo '{"GeneralData":{},"PlayerData":{"StaminaData":{}}}' > $m/cfggameplay.json
  [ -e $m/db/types.xml ] || echo '<types><type name="AKM"><nominal>8</nominal><min>5</min><category name="weapons"/></type><type name="Zero"><nominal>0</nominal><min>0</min><category name="weapons"/></type><type name="Sac"><nominal>10</nominal><min>4</min><category name="containers"/></type></types>' > $m/db/types.xml
fi
for i in 1559212036 2545327648 1564026768 2291785308 2792982069; do
  if [[ "$*" == *$i* ]]; then mkdir -p steamapps/workshop/content/221100/$i/keys; touch steamapps/workshop/content/221100/$i/keys/$i.bikey; fi
done
exit 5
STUB
chmod +x /home/dayz/steamcmd/steamcmd.sh; chown -R dayz:dayz /home/dayz

python3 -c "
import socket
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); s.bind(('127.0.0.1', 27016))
while True:
    d, a = s.recvfrom(999); s.sendto(b'x', a)" &
SRV=$!
trap 'kill $SRV; rm -rf "$T"' EXIT

run() { script -qec "env PATH=$T:$PATH LANG=C.UTF-8 $*" /dev/null; }
check() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; exit 1; fi; }
D=/usr/local/sbin/dayzctl

# name, players (invalid then valid), short password then auto, steam, bad id then good, cockpit, firewall, mods
printf "Test d'Été\n99\n8\nab\n\nlogin1\n123\n76561198000000000\nn\ny\ny\n" | run "bash -c 'cat $ROOT/install.sh | bash'" > "$T/out" || { cat "$T/out"; exit 1; }
[ -z "${VERBOSE:-}" ] || cat "$T/out"
check "one-line install"  'grep -q "SEND THIS TO YOUR FRIENDS" "$T/out"'
check "name and players"             'grep -qx "hostname = \"Test d.Été\";" $S/serverDZ.cfg && grep -qx "maxPlayers = 8;" $S/serverDZ.cfg'
check "no duplicate settings"    '[ "$(grep -c "^password =" $S/serverDZ.cfg)" = 1 ]'
check "password displayed"       'grep -qF "$(sed -nE "s/^password = .(.*).;/\1/p" $S/serverDZ.cfg)" "$T/out"'
check "private configuration"       '[ "$(stat -c "%a %U" $S/serverDZ.cfg)" = "600 dayz" ]'
check "mods and keys"               'grep -q "@CF;@Dabs;@COT;@ExpCore;@ExpAI" $S/start.sh && [ "$(ls $S/keys | wc -l)" = 5 ]'
check "AI accuracy lowered"   'grep -q "\"AccuracyMax\": 0.5" $S/profiles/ExpansionMod/Settings/AISettings.json'
check "admin rights"               '[ -e $S/profiles/PermissionsFramework/Players/76561198000000000.json ]'
check "firewall"                   'grep -q "\[ufw\] allow 2302:2304/udp" "$T/out" && grep -q "from 192.168.1.0/24 to any port 22" "$T/out"'

printf '2\n0\n1,5\n\n\n\n\n' | run "$D loot" >/dev/null
printf '2\n1.5\n\n\n\n\n' | run "$D loot" >/dev/null
check "loot does not stack"            'grep -q "<nominal>16</nominal>" $M/db/types.xml && grep -q "<nominal>0</nominal>" $M/db/types.xml'

run "$D backup" >/dev/null
A=$(ls /var/backups/dayz)
printf 'Other name\n6\nLoup2026\n6\n\nn\n' | run "$D config" >/dev/null
check "config"                     'grep -q "Other name" $S/serverDZ.cfg && grep -qx "disable3rdPerson = 1;" $S/serverDZ.cfg'
printf 'login1\n' | run "$D update" >/dev/null
check "update keeps config" 'grep -q "Other name" $S/serverDZ.cfg'
printf 'y\n' | run "$D restore $A" >/dev/null
check "restore"               'grep -q "Test d.Été" $S/serverDZ.cfg && [ "$(stat -c %U $M)" = dayz ]'
run "bash $ROOT/install.sh" > "$T/out"
check "safe reinstall" 'grep -q "nothing changed" "$T/out" && grep -q "Test d.Été" $S/serverDZ.cfg'
run "$D isolate on" > "$T/out"
check "network isolation" 'grep -q "cannot reach your local network" "$T/out" && nft -c -f /etc/dayz-isolation.nft'
run "$D info" >/dev/null; run "$D status" >/dev/null
if run "$D admin 123" >/dev/null; then echo "FAIL invalid admin accepted"; exit 1; fi
echo "All tests passed."
