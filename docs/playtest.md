# HH-002 · Verification

[Requirements](requirements.md) · [Rebuild instructions](../lua/README.md)

## Offline checks passed

Rojo 7.6.1 built the XML place. Lune 0.10.1 executed 3,167 checks. The run covered all 27 three-door routes, 162 wrong-choice branches, all eight stamp subsets on both legs, 12 door prompts, four exhibit prompts, 639 anchored parts and five packaged Luau sources. Lune deserialized the place, matched the embedded sources against the files and compiled them. It also checked the central aisle and cross-lane bounds and rebound the saved models without adding duplicates.

These checks do not simulate an avatar, network, camera, user input or the Roblox rendering engine.

## Studio acceptance still pending

Record the build commit, device, result and any reproduction steps for each check.

- [ ] **Spawn and movement · H01/H02.** Open the place and press F5. Confirm a safe lobby spawn, legible signs and a clear path to all doors. Try A → C → B.
- [ ] **Mirror and hint · H03/H04.** In 03, confirm the route is hidden. Try A twice, waiting a second between attempts. Stay in 03 and receive a B hint. Use B → C → A to finish.
- [ ] **Missing guest · H10.** Ring the bell. Inspect the ledger twice and check for one stamp. Find the seed in 02 and the clock in 03. Return normally for the Guest 000 message. Check that the second player sees no stamps. In a new round skip the ledger until the return leg.
- [ ] **Replay · H05.** Check the ticket and a count of one. Complete A → A → A in both directions. Expect two checkouts.
- [ ] **Two clients · H06/H07.** Use Studio's Server & Clients mode with two players. Send one through A and leave the other in 00. Confirm only the first player moves. Test rapid input and independent checkouts.
- [ ] **Respawn · H08.** Reset the character in 02 and finish the same route. Leave and reconnect. Expect a new guest session.
- [ ] **Touch · H09.** Use the device emulator in phone portrait and landscape. Verify prompt reach, labels, text wrapping, camera clearance and a full checkout without a keyboard. Repeat on a physical phone when a private test is available.
- [ ] **Release gate.** Check the Output window for errors, observe new-player completion time, and resolve any blocker before inviting testers.

[Studio testing modes](https://create.roblox.com/docs/studio/testing-modes) · [Proximity prompts](https://create.roblox.com/docs/ui/proximity-prompts)
