# Hilbert Hotel

A Roblox memory game. The hotel remembers every door you take. Can you find your way back when the doors move?

[Lua folder](lua/) · [Game requirements](docs/requirements.md) · [Studio starter](HilbertHotel.rbxlx)

## Jacobi register

Open **Jacobi** during play to try [GEOMETRIA GA-009](https://davidwise01.github.io/geometria/ga-009.html). Edit the Mandelbrot parameter, Julia seed or Josephson clock to preview the coordinates. Select **Admit to room 0** to save the observation. Earlier entries shift up one room and keep their IDs. Use **Older**, **Newer** or a room number to revisit them.

Each player starts with one observation and can hold 1,024 per session. Leaving clears the register. The four physical puzzle rooms keep their original numbers.

## HH-002 · The missing guest

![Reception, Endless Stacks, Night Garden and Mirror Hall](docs/rooms.jpg)

*Blender preview of the saved place geometry. Studio lighting, materials and framing may vary.*

Ring the brass bell at reception. Someone has checked in a day early, and the concierge is gone.

| Room | What to look for |
| --- | --- |
| 00 · Reception | A bell on the desk across from a stack of suitcases |
| 01 · Endless Stacks | Pages floating above an open guest ledger |
| 02 · Night Garden | A luminous seed among the petals, beyond the fireflies |
| 03 · Mirror Hall | A stopped clock under a wave of pendulums |

Inspect the ledger, seed and clock in one round for a secret checkout message. You can pick up a missed stamp on the way back. Each guest has a personal ticket. Door choices determine the return puzzle, while the rooms follow the same sequence on every run.

## Try a round in your head

You enter **A**, then **C**, then **B**. Room 03 is a mirror. The doors have traded places.

Your way home is **B → C → A**. A wrong door stays shut. Two misses reveal a clue. Check out in Room 00 and start another run.

## The three doors

| Door | Axis | Visual identity |
| --- | --- | --- |
| A · Mandelbrot | X | Amber |
| B · Julia | Y | Mint |
| C · Josephson | Z | Violet |

The prototype uses the three identities from [GEOMETRIA](https://davidwise01.github.io/geometria/ga-009.html). Future puzzles can give each one its own behavior.

## First playtest on a computer

1. Download [HilbertHotel.rbxlx](https://raw.githubusercontent.com/DavidWise01/roblox/main/HilbertHotel.rbxlx) with the extension intact.
2. Open the file in [Roblox Studio](https://create.roblox.com/docs/studio/setup) and press **Play (F5)**. The saved place includes all four rooms under `Workspace/HilbertHotel`.
3. Walk up to a door and use its interaction prompt. Follow the guest ticket at the bottom of the screen.

The place is a development build. It has passed [offline checks](docs/playtest.md) and still needs a Studio playtest. It has no live Roblox listing, purchases, external assets or cloud saves.

## What to decide next

Should a new guest change the hotel for everyone? The first build gives each guest an independent route through shared rooms. The [design backlog](docs/requirements.md#design-backlog) keeps the larger ideas open.
