# Wobble Wheels

A small, single-player Luanti kart-racing prototype: one driver, one track,
three laps, and no opponents. The Flower Meadow course crosses a river on two
bridges. It uses existing Minetest Game media, including a customized
minecart as a temporary kart.

## Play

Install Luanti 5.12 or newer. Put this repository in your Luanti user games
directory as `wooble_wheels` (on Linux: `~/.minetest/games/wooble_wheels`),
start Luanti, select **Wobble Wheels**, create a new world and play it in
single-player mode. Use a new world rather than an existing game world.

- Hold **W** to accelerate. Release to slow down.
- Use **A/D** to steer.
- Follow the yellow `NEXT` marker through the checkpoint stripes in order.
  Cross the silver finish stripe to complete each lap.
- Press **E** (the Luanti auxiliary key) to restart the race at any time.
- **Escape** opens Luanti's pause menu in single-player.

These are Luanti's default key bindings. For arrow keys, assign **Forward**,
**Left**, and **Right** to the corresponding arrows in Luanti's Controls
settings; those bindings replace the WASD defaults.
Driving on grass or in the river slows the kart; the bridges are full-speed
road. The outer boundary keeps the kart on the
course; restart if you want to return to the start. Race progress and time
are local to the current session and reset on reconnect. This prototype is
for keyboard and single-player use; multiplayer, controllers, touch, audio,
opponents and track selection are not implemented.

Existing Wobble Wheels worlds automatically receive the new course on first
join. The update replaces nodes in the reserved course area (x/z -42 to 42,
y -2 to 1); other parts of the world are not changed.

## Development and testing

The game has no external mod dependencies. To run deterministic tests, create
a disposable world for this game, put `ww_run_tests = true` in a separate
Luanti configuration file, and run:

```sh
luanti --server --gameid wooble_wheels --world /path/to/disposable-world \
  --config /path/to/test.conf --logfile ''
```

The server logs `Simulation and track tests passed` and exits on success.
Never enable this setting in your normal configuration: it shuts down the server.

## Credits and AI disclosure

The cart, driver, icon and textures use Minetest Game assets; see
[asset credits](docs/ASSET_CREDITS.md) and [licenses](LICENSE.md).
AI assisted in planning and writing the prototype code and documentation;
a human maintainer should review and test these contributions before release.
The icon is a composite of existing textures made with AI-assisted code; no
AI image or model generator was used. No audio is included.
