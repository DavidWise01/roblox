# HH-002 · The missing guest

[Home](../README.md) · [Luau](../lua/) · [Playtest checklist](playtest.md)

**Working design for the first prototype.** The goal is to discover whether remembering a route through rearranged doors is fun. The reverse sequence, room count and hints are starting choices, open to revision.

## Player promise

You check into a hotel with three doors. Every time you leave a room, the hotel remembers your choice. On the mirror floor it asks you to remember, too.

A new player should be able to finish one round on a phone without a tutorial, audio or chat. Aim for a two-minute first checkout. Test that target with new players before treating it as achieved.

## What counts as a playable round

| ID | Requirement | Acceptance example |
| --- | --- | --- |
| H01 | Arrive in Room 00 with an objective and three labeled doors. | A/X, B/Y and C/Z can be distinguished without color. |
| H02 | Record three choices, allowing repeats. Shift each door one position per room. | A, A, C reaches 03. Door A occupies a different slot in each adjacent room. |
| H03 | In 03, conceal the path and ask for its reverse. | Only C, A, A returns that guest to the lobby. |
| H04 | Let guests recover from a mistake. | A miss keeps the current room. A second miss in that room names the right door. A correct choice clears the hint. |
| H05 | Mark checkout once and support immediate replay. | Show the completed route and increment the guest's count once. The next door starts a fresh route. |
| H06 | Isolate guest progress within the same server. | Two guests can choose different routes without moving or scoring for each other. |
| H07 | Validate entry on the server. | Ignore stale room IDs, unknown doors, dead characters, requests farther than 10 studs and repeat triggers in the 0.45-second cooldown. Prompt range is 8 studs. |
| H08 | Preserve the current route across character respawns. | Reset the avatar in 02 and return to 02. Leaving the server ends that guest's session. |
| H09 | Support touch and keyboard interaction. | The objective clears the device inset. Each door exposes a native prompt. No typing or precise jumping is required. |
| H10 | Offer an optional mystery that leaves the reverse puzzle intact. | Collect one stamp per exhibit in 01–03. All three unlock a secret checkout message. Repeats do not score. Reset on checkout. |

## Scope and ownership

- **GEOMETRIA** assigns the door layout. The prototype rotates three labeled doors across four shared physical rooms. It uses no external models.
- **AKASHA** stores each guest's three outbound choices, current room, return direction, misses, per-run stamps, latest completed ticket and checkout total in server memory.
- **HEGOMON** decides which entries count. Player input requests entry. Server code determines the next room and score.

The current game does not run the hardware simulator or use real fractal calculations. The only persistent artifact is the project itself. The first release gate is a successful desktop, touch and two-player playtest. Keep distribution private until the owner chooses to release.

## Design backlog

| Proposed milestone | Question to answer | Smallest useful test |
| --- | --- | --- |
| HH-003 · Three powers | Can each door teach one rule? | Mandelbrot repeats a chamber at another scale. Julia changes its layout from a seed. Josephson opens on a visible pulse with a generous timing window. |
| HH-004 · Infinite corridor | Can the hotel feel endless with bounded resources? | Generate room descriptions from a seed and route, recycle unused geometry and reproduce the same room on return. |
| HH-005 · Shared floor | Should arrivals affect other guests? | Try an optional two-player room with coordinated switches. Keep solo checkout available. |
| HH-006 · Guest book | What should survive a new session? | Consider saving only completed tickets and best runs. Define limits, data recovery and an offline fallback before enabling storage. |

## Decisions for a later design session

- Cozy mystery, eerie exploration, or survival?
- Should every player see the same room numbers after a new arrival?
- Should a perfect return unlock a hidden fourth entrance?

These questions do not block the mirror-floor prototype.
