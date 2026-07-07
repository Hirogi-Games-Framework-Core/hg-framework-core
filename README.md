# hg-framework-core

The Hirogi Games RP framework core — players, money, jobs, and persistence. Built on `hg-lib` and `hgpostgresql`.

## Setup

```
ensure hg-lib
ensure hgpostgresql
ensure hg-framework-core
```

The `players` table is created automatically on first start (same schema as `hg-core`'s persistence layer). Grant admin commands via ACE:

```
add_ace group.admin command.setjob allow
add_ace group.admin command.addmoney allow
add_ace group.admin command.removemoney allow
```

## Using the core from other resources

```lua
-- server
local HG = exports['hg-framework-core']:GetCoreObject()

local player = HG.Players[source]                       -- or exports['hg-framework-core']:GetPlayer(source)
player.AddMoney('cash', 100)
player.RemoveMoney('bank', 250)                          -- false if insufficient funds
player.SetJob('police', 2)
player.Notify('Welcome to the LSPD')
print(player.job.name, player.job.gradeLabel, player.money.cash)

AddEventHandler('hg-framework:server:playerLoaded', function(source, player) ... end)
AddEventHandler('hg-framework:server:playerUnloaded', function(source) ... end)
```

```lua
-- client
local data = exports['hg-framework-core']:GetPlayerData()
if exports['hg-framework-core']:IsLoaded() then ... end
```

## Lifecycle

1. `playerConnecting` rejects clients with no license identifier.
2. Once the client's session is active it fires `hg-framework:server:playerReady`; the server loads (or creates, with `Config.startingCash`/`startingBank`) the row, builds the player object, syncs `PlayerData` to the client, and spawns them at their saved position (or `Config.defaultSpawn`).
3. Clients report position every `Config.positionReportInterval`; every player autosaves every `Config.autosaveInterval` and again on disconnect.

## Jobs

`shared/jobs.lua` defines all jobs with real-world rank ladders: `unemployed`, `police` (LAPD-style Officer I → Chief of Police), `ambulance` (EMR → EMS Chief), `nursing` (CNA → Chief Nursing Officer), `doctor` (Medical Student → Chief of Medicine), `firefighter` (Probationary → Fire Chief), `airforce` (Airman Basic → General), `nationalguard` (Private → General), `iaa` (Officer Trainee → Director), `fbi` (New Agent Trainee → Director), `mechanic`, `taxi`, `news`. Each grade carries a `label` and `salary`.

## Commands

| Command | Permission | Behavior |
|---|---|---|
| `/setjob <id> <job> [grade]` | `command.setjob` | Assign a job/grade (validated against shared jobs) |
| `/addmoney <id> <cash\|bank> <amount>` | `command.addmoney` | Add money |
| `/removemoney <id> <cash\|bank> <amount>` | `command.removemoney` | Remove money (fails on insufficient funds) |
| `/job` | everyone | Shows your current job and rank |
