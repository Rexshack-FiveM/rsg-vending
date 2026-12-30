# rsg-vending documentation

> **For FiveM for GTA V Enhanced only.** Nothing here has been tested in game.

## Overview
The machines are part of the game's map, so there is no list of places: every machine of a known model works where it stands. The models, the spot where the player stands, the taking animation, the moment the can is in the hand and the sound bank come from the game's own vending machine scripts (`ob_vend1`, `ob_vend2`).

## Requirements
rsg-core, rsg-inventory. Optional: rsg-target (without it a prompt and the E key), rsg-economy (prices, tax, demand), rsg-police (a cuffed player cannot use a machine; a player in jail can), rsg-smoking (opens the packs of the cigarette machine).

## Settings (`shared/config.lua`)
| Setting | Meaning |
|---|---|
| `UseTarget`, `Distance` | rsg-target or a prompt; metres from the machine |
| `PayWith` | `cash` or `bank` |
| `MaxStock`, `RefillMinutes` | pieces of each product in a full machine; one piece of each comes back this often |
| `MaxMachines` | how many machines the server remembers. The one used longest ago is forgotten first, and is full again |
| `Machines` | the kinds of machine: `models` and `items` (`item`, `price`, `prop` in the hand). At most `MaxStock` pieces in one purchase |
| `Items` | item definitions that are added when they are missing |
| `LogSales`, `LogMinimum` | Discord log |

To sell something else, add a line to `items` with the name of any item in rsg-inventory. A new kind of machine also needs `kind_<name>` in the 10 locales. A product shows its label from `item_<name>` in the locales, or else the label of the item.

## Items
| Item | Weight | Effect |
|---|---|---|
| `ecola`, `sprunk` | 350 g | thirst +20 |
| `coffee` | 250 g | thirst +15 |
| `hot_chocolate` | 250 g | thirst +12, hunger +5 |
| `crisps` | 50 g | hunger +10 |
| `chocolate_bar` | 50 g | hunger +12 |
| `sweets` | 45 g | hunger +6 |

`water` is the item rsg-inventory already has. The pictures are in `rsg-inventory/html/images`. By hand: `rsg-inventory/sql/add-vending.sql`.

## Stock
Shared by all players, for each machine and each product, and kept in memory: after a restart of the resource every machine is full.

## Money
Prices go through rsg-economy (`shop`, with sales tax). Reasons: `shop:vending` and `refund:vending`. When the price went up while the page was open, the new price is shown first and nothing is bought.

## Security
The server decides price, stock and what a machine sells, and checks distance, money, room in the pockets, and that the player is alive, on foot and not cuffed. It cannot see map objects, so it has to believe the player's game that a machine stands there. A cheater could buy without a machine, but always pays the normal price.

## Commands, exports, database
None.

## Discord log
Channel `vending`: `set rsg_webhook_vending "<url>"`. Event: `purchase`. Switches: `Config.LogSales`, `Config.LogMinimum`.

## To check in game
- The player stands right in front of each kind of machine. The two coffee models `p_ld_coffee_vend_01` and `p_ld_coffee_vend_s` and the snack model `prop_vend_snak_01_tu` are not in the game's vending script.
- Bottle, cup, crisps, chocolate, sweets and the pack of cigarettes in the hand while taking them out: the game only does this with cans.
- Drinking a can from the inventory (the game's drinking animation, 3.5 seconds), and how the cup, crisps and sweets sit in the hand.
- The sounds of the machine.
- That the game's own "Press E to buy a soda" does not show up as well.

## 1.0.1: clean-up
Unused code is gone. Nothing works differently.

## 1.0.2: targeting
Every machine near the player now has a target zone in the shape of its own model, so aiming anywhere at it works. Before, it only worked when the game reported which map object was hit and that it was not broken. The reach is 2.5 m instead of 1.8 m (`Config.Distance`).

## 1.1.0: cigarette machine
The cigarette machines on the map (`prop_vend_fags_01`) sell packs of cigarettes (`cigarette_pack`, 25 g) for $12 before the economy's multiplier and tax. The pack is the item of rsg-smoking: open it for 20 cigarettes. Without rsg-smoking the pack cannot be opened.

## Support
- https://buymeacoffee.com/rexshack
- https://rexshack.tebex.store
