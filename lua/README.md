# Hilbert Hotel · Lua

Roblox uses Luau, a language derived from Lua. This folder is the source of truth for the Studio place.

| File | Responsibility |
| --- | --- |
| [Route.luau](server/Route.luau) | Door identities, route rules, checkouts and hints |
| [Rooms.luau](server/Rooms.luau) | Four generated rooms, trim, signs, lighting and prompts |
| [Interiors.luau](server/Interiors.luau) | Furniture, lights, landmark props and four investigation prompts |
| [bake.luau](bake.luau) | Build-time room geometry and lobby edit camera |
| [Hotel.server.luau](server/Hotel.server.luau) | Guest sessions, distance checks, respawn and movement |
| [Jacobi.luau](client/Jacobi.luau) | GA-009 observations, Jacobi coordinates and immutable register entries |
| [JacobiRooms.luau](client/JacobiRooms.luau) | Maps four register entries onto the room shells, vaults and lights for each player |
| [JacobiPanel.client.luau](client/JacobiPanel.client.luau) | Input preview, admission and room history for each player session |
| [HotelHUD.client.luau](client/HotelHUD.client.luau) | The guest's ticket, status and clue text |
| [check.luau](tests/check.luau) | Offline route, geometry, compilation and package checks |

The server owns progress. The client displays three attributes and animates floating pages and fireflies. The tests stay outside the generated place. No third-party modules load in the game.

## Rebuild

From the repository root with [Rojo](https://rojo.space/) and [Lune](https://lune-org.github.io/docs/) on your path, run these commands.

```sh
rojo build -o HilbertHotel.rbxlx
lune run lua/bake.luau
lune run lua/tests/check.luau
```

Commit changed scripts and the rebuilt place together. The source comparison catches stale scripts. [Studio checks](../docs/playtest.md) cover engine behavior.


## Applying the update in Studio

Open the rebuilt place for the full edit view. To keep unrelated local edits, first save a separate copy. Sync all four server sources under `ServerScriptService/Hotel` and the HUD under `StarterPlayer/StarterPlayerScripts` together. If the place has no `Workspace/HilbertHotel` folder, the server creates the furnished rooms on Play. An existing baked folder is reused, so for future interior updates refresh that folder from the rebuilt place too. Avoid stacking another copy on top of old hotel models.
