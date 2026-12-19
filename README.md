# Hilbert Hotel

A Roblox memory game. The hotel remembers every door you take. Can you find your way back when the doors move?

[Lua folder](lua/) · [Game requirements](docs/requirements.md) · [Studio starter](HilbertHotel.rbxlx)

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
2. Open the file in [Roblox Studio](https://create.roblox.com/docs/studio/setup) and press **Play (F5)**. The hotel is built when the server starts. An empty edit view is expected.
3. Walk up to a door and use its interaction prompt. Follow the guest ticket at the top of the screen.

The place is a development build. It has passed [offline checks](docs/playtest.md) and still needs a Studio playtest. It has no live Roblox listing, purchases, external assets or cloud saves.

## What to decide next

Should a new guest change the hotel for everyone? The first build gives each guest an independent route through shared rooms. The [design backlog](docs/requirements.md#design-backlog) keeps the larger ideas open.
