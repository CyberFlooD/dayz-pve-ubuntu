<p align="center">
  <img src="assets/banner.png" alt="DayZ PvE: your own co-op server, at home, in a single command. AI survivors, co-op, protected bases, admin tools" width="100%">
</p>

<h1 align="center">DayZ dedicated server installer for Ubuntu Linux</h1>

<p align="center">
  <a href="https://github.com/CyberFlooD/dayz-pve-ubuntu/actions/workflows/ci.yml"><img src="https://github.com/CyberFlooD/dayz-pve-ubuntu/actions/workflows/ci.yml/badge.svg" alt="Tests"></a>
  <img src="https://img.shields.io/badge/tested%20on-Ubuntu%2022.04%20%7C%2026-f58a2c?logo=ubuntu&logoColor=white" alt="Tested on Ubuntu 22.04 and 26">
  <img src="https://img.shields.io/badge/DayZ-Steam-15292a?logo=steam&logoColor=white" alt="DayZ on Steam">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-7fd08a" alt="MIT license"></a>
</p>

<p align="center">
  <b>Set up a private DayZ PvE server with AI survivors on your own Linux machine.</b><br>
  Answer a few questions, get the address and password to send to your friends.
</p>

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/CyberFlooD/dayz-pve-ubuntu/main/install.sh | sudo bash
```

<p align="center"><img src="assets/install.png" alt="Preview of the guided setup" width="760"></p>

The script stops whenever it needs something from you: server name, player count, password, Steam account. When it is done, it shows what to send to your friends:

<p align="center"><img src="assets/info.png" alt="Preview of the summary to send to friends" width="760"></p>

> [!IMPORTANT]
> One step is left to you: [forward 4 UDP ports on your router](docs/port-forwarding.md).

<details>
<summary><b>Read the script before running it</b> (always a good idea with <code>curl | sudo bash</code>)</summary>

```bash
git clone https://github.com/CyberFlooD/dayz-pve-ubuntu.git
cd dayz-pve-ubuntu
less dayzctl
sudo ./dayzctl install
```

To use a pinned version instead of the latest one:

```bash
curl -fsSL https://raw.githubusercontent.com/CyberFlooD/dayz-pve-ubuntu/v1.1.0/install.sh | sudo DAYZ_REF=v1.1.0 bash
```
</details>

## Requirements

| | Minimum | Recommended with AI |
|---|---|---|
| **System** | Ubuntu 22.04, 64-bit Intel or AMD CPU | Ubuntu 26 |
| **Memory** | 8 GB | 12 GB |
| **Free disk space** | 25 GB | 60 GB |
| **Steam account** | that owns DayZ | same |

Tested with real installs on Ubuntu 22.04 and Ubuntu 26.

Players need DayZ **on Steam**. Consoles and the Microsoft Store version cannot join this server.

## What you get

- 🐺 **Real PvE**: AI survivor patrols to fight, with toned-down accuracy
- 🏕️ **Protected bases**: walls, tents and crates cannot be destroyed
- 🎒 **Loot your way**: more weapons or food, without editing 10,000 lines of XML
- 🛠️ **In-game admin menu**: teleport, healing, items, weather
- 💾 **Nightly backups** at 5 AM, kept for 14 days
- 🔒 **Isolated server**: DayZ runs without `sudo` and cannot reach the other devices on your network

## Manage your server

The installer adds the `dayzctl` command:

| Command | What it does |
|---|---|
| `sudo dayzctl info` | Show the address and password to send to friends |
| `sudo dayzctl status` | Show server state, memory and disk |
| `sudo dayzctl config` | Change name, players, password, day and night, view |
| `sudo dayzctl mods` | Install the AI survivors and admin tools |
| `sudo dayzctl loot` | Set the amount of loot by category |
| `sudo dayzctl admin STEAMID64` | Grant in-game admin rights |
| `sudo dayzctl isolate on` or `off` | Keep DayZ out of your local network (on by default) |
| `sudo dayzctl start`, `stop`, `restart` | Start, stop, restart |
| `sudo dayzctl logs` | Follow the live log |
| `sudo dayzctl backup` | Back up now |
| `sudo dayzctl restore FILE` | Go back to a backup |
| `sudo dayzctl update` | Update the game and mods |

**In-game admin menu:** press `End` to enable it, then `Y` to open it.

## How it works

```mermaid
flowchart LR
  A[Your friends<br>DayZ on Steam] -->|UDP 2302 to 2304<br>UDP 27016| B[Your router]
  subgraph Home
    B --> C[Ubuntu server<br>dayz account, no sudo]
    D[Your PC] -->|SSH, Cockpit<br>local network only| C
  end
```

## Documentation

- [Forward ports on your router](docs/port-forwarding.md), including shared IPv4 (CGNAT)
- [Customize the game](docs/customize.md): loot, zombies, AI, day and night
- [Troubleshooting](docs/troubleshooting.md): kicks, mods, admin menu, lag

## FAQ

### How do I host a DayZ server on Linux?

DayZ has a native Linux dedicated server, downloaded with SteamCMD. The command at the top of this page installs it on Ubuntu, configures it and runs it as a systemd service that starts with the machine.

### Which ports does a DayZ server use?

This setup uses UDP 2302 to 2304 for the game and UDP 27016 for Steam queries. [Forward these four ports](docs/port-forwarding.md) on your router so friends can join.

### How much RAM does a DayZ server need?

Plan for 8 GB, or 12 GB with the AI mods. On a real server running this mod set, DayZ alone used about 7.5 GB.

### Can I run it at home or on a VPS?

Both work. At home you need port forwarding and an IPv4 address that is not shared. On a VPS, open the same ports in the provider's firewall and check the memory first: 4 GB is not enough for the AI mods.

### Is it safe to host a DayZ server at home?

No server exposed to the Internet is risk-free. This setup opens four UDP ports only, runs the game without `sudo` and blocks it from your local network. Keep Ubuntu, the game and the mods up to date, and do not store anything sensitive on the machine.

### Can Xbox or PlayStation players join?

No. Only players with the Steam version of DayZ on PC can join.

### How do I add more loot, or change the number of zombies?

Run `sudo dayzctl loot` for loot. Zombies and animals are set in `globals.xml`: see [Customize the game](docs/customize.md).

## Installed mods

[CF](https://steamcommunity.com/sharedfiles/filedetails/?id=1559212036) ·
[Dabs Framework](https://steamcommunity.com/sharedfiles/filedetails/?id=2545327648) ·
[Community Online Tools](https://steamcommunity.com/sharedfiles/filedetails/?id=1564026768) ·
[DayZ-Expansion-Core](https://steamcommunity.com/sharedfiles/filedetails/?id=2291785308) ·
[DayZ-Expansion-AI](https://steamcommunity.com/sharedfiles/filedetails/?id=2792982069)

They are downloaded from the Steam Workshop with your own account and never redistributed here. Thanks to their authors.

## Security

- SteamCMD itself asks for your Steam password. The script never reads or stores it. SteamCMD does keep a session on the machine, inside the `dayz` account.
- The `dayz` account cannot start a connection to your local network. If a game or mod flaw is ever exploited, this makes it much harder to reach your other devices. An attacker who gains `root` could remove the rule, so a separate VLAN remains the stronger option.
- SSH is limited to your local network when the script enables the firewall.
- If `ufw` is inactive, the script lists the listening ports and asks before enabling it.
- Never forward SSH (22) or Cockpit (9090) on your router.

---

<p align="center">
  <sub>Fan project, not affiliated with Bohemia Interactive. DayZ is a trademark of Bohemia Interactive a.s.<br>
  By <a href="https://github.com/CyberFlooD">CyberFlooD</a>, under the <a href="LICENSE">MIT license</a>.</sub>
</p>
