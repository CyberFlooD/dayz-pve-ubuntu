# Forward ports on your router

Without this step, only people in your home can join the server.

## 1. Check that your IPv4 address is not shared

Some providers share one address between several customers (CGNAT). Port forwarding cannot work in that case.

Compare the address shown by `sudo dayzctl info` with the public IPv4 shown by your router. If they differ, ask your provider for a dedicated IPv4.

In France:

- **Orange:** in *Réseau > CGN*, tick "Ne pas mutualiser mon IPv4 avec d'autres utilisateurs".
- **Free:** request the "IP fixe V4 full-stack" option in your customer area.

## 2. Give the server a fixed local address

In your router's DHCP settings, reserve the address shown on the "From home" line of `sudo dayzctl info`.

## 3. Create the NAT/PAT rules

Point them to the server's local address, with the same internal and external port:

| Name | Port | Protocol |
|---|---|---|
| DayZ1 | 2302 | **UDP** |
| DayZ2 | 2303 | **UDP** |
| DayZ3 | 2304 | **UDP** |
| DayZSteam | 27016 | **UDP** |

Common mistakes: leaving TCP instead of UDP, or picking the wrong device.

> [!WARNING]
> Do not enable the DMZ, and never open port 22 (SSH) or port 9090 (Cockpit).

## 4. Test it

Ask a friend to join, or connect your PC through your phone's mobile data. Testing the public IP from home proves nothing: many routers block that path.

Your public IP may change, for example after a router restart. `sudo dayzctl info` always shows the current one.
