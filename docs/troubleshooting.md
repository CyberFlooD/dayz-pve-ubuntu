# Troubleshooting

Start with `sudo dayzctl status`, then `sudo dayzctl logs`.

| Symptom | Likely cause | Fix |
|---|---|---|
| Kicked while mods are being installed | The server restarts several times | Wait for the final summary |
| Kicked with a mod or signature message | Your mods differ from the server's | Join through the DayZ launcher and accept the mods |
| Kicked with a version message | Game or server out of date | Update DayZ, then run `sudo dayzctl update` |
| Works at home, not for your friends | Router or shared IPv4 | See [port-forwarding.md](port-forwarding.md) |
| `No subscription` | Steam account without DayZ | Use an account that owns the game |
| Stutters | One CPU core maxed out, or memory full | Lower zombies and loot, see [customize.md](customize.md) |

## The Y key does not open the admin menu

1. Press `End` first.
2. Check that your rights exist:
   ```bash
   sudo ls /home/dayz/server/profiles/PermissionsFramework/Players
   ```
3. If a file with a long name appeared after you joined, COT is using your GUID. Make sure it is yours, then use that name without `.json`:
   ```bash
   sudo dayzctl admin YOUR_GUID
   ```

To find your SteamID64 in Steam, click your display name, then *Account details*.

## Cockpit says "Cannot refresh cache whilst offline"

Cockpit thinks it is offline when NetworkManager does not manage the network. Install packages from the command line with `sudo apt install`.

## A mod needs a service on the local network

DayZ cannot reach your local network by default. If a mod needs a local database, for example, you can turn the isolation off:

```bash
sudo dayzctl isolate off
```

## Run without mods

```bash
sudo dayzctl stop
sudo -u dayz sed -i 's/^MODS=.*/MODS=""/' /home/dayz/server/start.sh
sudo dayzctl start
```

## Uninstall everything

This permanently deletes the server, backups included:

```bash
sudo systemctl disable --now dayz dayz-isolation
sudo rm -f /etc/dayz-isolation.nft /etc/systemd/system/dayz-isolation.service
sudo rm -f /etc/systemd/system/dayz.service /etc/cron.d/dayz-backup /usr/local/sbin/dayzctl
sudo systemctl daemon-reload
sudo deluser --remove-home dayz
sudo rm -rf /var/backups/dayz
```
