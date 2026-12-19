# Hilbert Hotel · Lua

Roblox uses Luau, a language derived from Lua. This folder is the source of truth for the Studio place.

| File | Responsibility |
| --- | --- |
| [Route.luau](server/Route.luau) | Door identities, route rules, checkouts and hints |
| [Rooms.luau](server/Rooms.luau) | Four generated rooms, trim, signs, lighting and prompts |
| [Hotel.server.luau](server/Hotel.server.luau) | Guest sessions, distance checks, respawn and movement |
| [HotelHUD.client.luau](client/HotelHUD.client.luau) | The guest's ticket, status and clue text |
| [check.luau](tests/check.luau) | Offline route, geometry, compilation and package checks |

The server owns progress. The client displays two attributes. The tests stay outside the generated place. No third-party modules load in the game.

## Rebuild

From the repository root with [Rojo](https://rojo.space/) and [Lune](https://lune-org.github.io/docs/) on your path, run these commands.

```sh
rojo build -o HilbertHotel.rbxlx
lune run lua/tests/check.luau
```

Commit changed scripts and the rebuilt place together. The source comparison catches stale scripts. [Studio checks](../docs/playtest.md) cover engine behavior.
