# Customize the game

## With a few questions

```bash
sudo dayzctl config   # name, players, password, day and night, view
sudo dayzctl loot     # amount of loot by category
```

`dayzctl loot` always starts from the original file, so multipliers never stack. Answer `1` everywhere to go back to normal loot. Above `2`, the CPU will feel it.

## By hand

The files are in `/home/dayz/server/mpmissions/dayzOffline.chernarusplus/`.

| File | What it controls |
|---|---|
| `db/types.xml` | Amount and rarity of each item (`nominal` and `min`) |
| `db/globals.xml` | Number of zombies (`ZombieMaxCount`) and animals (`AnimalMaxCount`) |
| `db/events.xml` | Vehicles, helicopter crashes, hordes |
| `cfggameplay.json` | Stamina, building, base damage |
| `init.c` | Starting gear |
| `expansion/settings/AIPatrolSettings.json` | AI patrols |

Back up, stop, edit, start:

```bash
sudo dayzctl backup
sudo dayzctl stop
sudo -u dayz nano /home/dayz/server/mpmissions/dayzOffline.chernarusplus/db/globals.xml
sudo dayzctl start
```

## Player versus player damage

Players can still shoot each other: PvE is a rule between friends. Some admins report that anti-PvP mods can also stop the AI from hurting players.
