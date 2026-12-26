# RuBa Forever

Extras for the [Naowh Forever](https://github.com/naowh-gaming/NaowhForever) addon for WoW Forever.
This is unofficial: it isn't made or supported by the Naowh Forever team, so please report problems here, not there.

## Features

Everything starts switched off.

- **Bag Text:** your own size and color for the text at the bottom of the NF Bags window: your gold, any
  balances you track, and the Bag Worth line if your version of NF has it.

## Install

1. Install Naowh Forever.
2. Download the zip from this repo's Releases page and unzip it into `Interface/AddOns`.
3. Restart the game.

Type `/nf` and pick **RuBa Forever** in the sidebar, or type `/rbforever`.
If you turn it off in NF's list of modules, turn it back on from the game's AddOns list.

## Development

- `Bridge.lua` adds the settings page and checks that the parts of NF a feature needs are there.
- `tests/run.lua` runs with Lua 5.1 from this folder; set `NF` to a Naowh Forever checkout to test against its real files.
- `tools/build.sh` builds the zip from the last commit.
