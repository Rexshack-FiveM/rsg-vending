# rsg-vending
Usable vending machines for the RSG FiveM framework (GTA V Enhanced). Every drink, water, coffee, snack and cigarette machine that stands on the map sells real items, with stock that refills over time.

## How it works
1. Aim at a machine with rsg-target (hold Left Alt) and choose **Vending machine**. Without rsg-target: walk up to it and press E.
2. Choose a product and how many, and press **Buy**. You pay in cash.
3. Your character takes the product out of the machine, with the game's own animation and sounds. It is in your pockets right away, so nothing is lost when you walk off or press X.
4. Eat, drink or open it from the inventory.

| Machine | Sells (price before the economy's multiplier and tax) |
|---|---|
| eCola | eCola $5, water $6 |
| Sprunk | Sprunk $5, water $6 |
| Newer drinks machine | eCola $5, Sprunk $5, water $6 |
| Water | water $6 |
| Coffee | coffee $5, hot chocolate $5 |
| Snacks | crisps $4, chocolate bar $4, sweets $3 |
| Cigarettes | pack of 20 cigarettes $12 |

A full machine has 10 of each product. One of each comes back every 6 minutes.

## Install
1. Put `rsg-vending` in `resources` and add `ensure rsg-vending` after `rsg-inventory` in server.cfg. It has no tables.
2. Needs rsg-core and rsg-inventory 2.25.0 (for the pictures). Optional: rsg-target, rsg-economy, rsg-police, rsg-smoking (cigarettes).
3. The seven new items are added to rsg-inventory by themselves.

Settings: `shared/config.lua`.

## Discord log
Channel `vending`: `set rsg_webhook_vending "https://discord.com/api/webhooks/..."` in server.cfg (or the default `set rsg_webhook`). Logged: purchases of $25 or more (`Config.LogSales`, `Config.LogMinimum`).

Not tested in game yet; see "To check in game" in DOCS.md.

## 1.0.1: clean-up
Unused code is gone. Nothing works differently.

## 1.0.2: targeting
Every machine near the player now has a target zone in the shape of its own model, so aiming anywhere at it works. Before, it only worked when the game reported which map object was hit and that it was not broken. The reach is 2.5 m instead of 1.8 m (`Config.Distance`).

## 1.1.0: cigarette machine
The cigarette machines on the map (`prop_vend_fags_01`) sell packs of cigarettes (`cigarette_pack`, 25 g) for $12 before the economy's multiplier and tax. The pack is the item of rsg-smoking: open it for 20 cigarettes. Without rsg-smoking the pack cannot be opened.

## Support
- https://buymeacoffee.com/rexshack
- https://rexshack.tebex.store

## License
Copyright (C) 2026 RexShack. Released under the [GNU General Public License v3.0](LICENSE) (GPLv3).
