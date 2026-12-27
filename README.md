# Wobble Wheels

[![ContentDB](https://content.luanti.org/packages/flygrz/wooble_wheels/shields/title/)](https://content.luanti.org/packages/flygrz/wooble_wheels/)
[![ContentDB](https://content.luanti.org/packages/flygrz/wooble_wheels/shields/downloads/)](https://content.luanti.org/packages/flygrz/wooble_wheels/)

A small Luanti kart-racing prototype: six drivers, six tracks, three laps,
and an optional local computer opponent. Flower Meadow crosses a river on two
bridges; Dinosaur Valley winds through a desert with palms, mesas, a smoking
volcano surrounded by selva and large dinosaur spectators. Castle Circuit winds
around a castle, with pigs and donkeys beside the road and a village in the
countryside. Monster Hollow winds past glowing purple water, lamps and friendly
monsters at night. Aquapark Reef winds through a glass tunnel beneath a tropical
aquarium filled with coral and fish.
Farm Finale is a twice-length farm circuit with a farmhouse, horse and cow
stables, populated corrals, dense crop fields, a western forest, wild grain,
puddles, twelve straw bales and a tractor.

For detailed installation, controls and multiplayer instructions, see the
[user manual](docs/USER_MANUAL.md). See [CHANGELOG.md](CHANGELOG.md) for
project changes.

## Play

Install Luanti 5.17 or newer for built-in gamepad support. On Ubuntu with the
[official stable PPA](https://www.luanti.org/downloads/) configured, install
the `minetest` package to get the current Luanti release. If Ubuntu's `luanti`
package is already installed, remove it first; both packages own the same
desktop launcher file, and removing `luanti` does not remove user worlds:

```sh
sudo apt remove luanti
sudo apt update
sudo apt install minetest
```

Put this repository in your Luanti user games directory as `wooble_wheels`
(on Linux: `~/.minetest/games/wooble_wheels`), start Luanti, select
**Wobble Wheels**, create a new world and play it in single-player mode. Use a
new world rather than an existing game world.
After the world loads, choose Riley, Mittens, Knight Rowan, Moss the Monster,
Finn the Frog or Henrietta the Chicken, then Flower Meadow, Dinosaur Valley,
Castle Circuit, Monster Hollow, Aquapark Reef or Farm Finale.

- Hold **W** to accelerate. Release to slow down.
- Hold **S** (Luanti's **Backward** key) to slow down and reverse at a limited
  speed; holding W and S together cancels the throttle.
- Use **A/D** to steer.
- Your race starts as soon as you enter the track. Each player starts
  independently, so late joiners can begin without interrupting other racers.
- The race starts in rear-facing third-person view. Press **C** (Luanti's
  default camera key) to cycle camera modes, including the front-facing,
  180-degree view.
- Follow the yellow `NEXT` marker through the checkpoint stripes in order.
  Cross the silver finish stripe to complete each lap.
- Follow the painted arrows. A **WRONG WAY!** warning appears if you drive
  against the course direction; turn around to continue.
- Press **E** (the Luanti auxiliary key) to restart the race at any time.
- Press **Z** (Luanti's default **Zoom** key) to pause or resume your race.
  Other players continue racing. You can also type **/pause** in chat.
- Press **V** (the default **Toggle minimap** key) to show or hide the minimap.
- Type **/tracks** in chat to choose a different course (race host only).
- Type **/drivers** in chat to change your driver without restarting.
- Type **/recover** to return to your last safe track position without
  resetting your lap or race time.
- Type **/bot** during a race to add or remove a local bot on that track. It
  has a random name above its blue kart, a monster driver, varied cornering,
  changing pace, and randomly selects one of six distinct racing routes when
  spawned. Each route uses a different sequence of subtle line changes around
  the course.
- Type **/audio** to set music and effects/ambience volumes independently.
  Settings are saved per player; select 0 to mute either.
- **Escape** opens Luanti's pause menu in single-player.

These are Luanti's default key bindings. For arrow keys or a controller, map
the desired inputs to **Forward**, **Backward**, **Left**, and **Right** in
Luanti's Controls settings. Controller bindings depend on the device and
platform. Map a controller button to **Zoom** to pause or resume from the
controller.
Luanti 5.17 adds built-in gamepad controls for gameplay, but gamepads cannot
navigate menus; use a keyboard for menus.

### Gamepad not detected in the Luanti Snap

If Kubuntu detects your gamepad but Luanti does not, and Luanti was installed
as a Snap, its joystick permission may not be connected. Check with
`snap connections luanti`; if the `joystick` row has no slot, connect it:

```sh
sudo snap connect luanti:joystick
```

Restart Luanti afterward. This step is only needed for the Snap package.

Driving on grass, desert sand, in the river or over Monster Hollow's glowing
water slows the kart. Grass
blocks crossed by karts become dirt and revert to grass when their map blocks
are loaded again, including after a world restart. Water kicks up splashes,
and entering the glowing water gives a brief harmless bubble effect. Flower
Meadow has a visible oil slick: steering grip is reduced briefly, with a
`SLIPPERY!` warning.
The bridges are full-speed road. The outer boundary keeps the kart on the
course; use **/recover** if you get stuck, or restart if you want to return to
the start. Recovery preserves your lap and time. Race progress and time are
local to each player and reset on reconnect. Castle walls and towers
block karts, while their gateways remain open. This prototype supports
keyboard play alone or together on a local server. One local bot can race on
each track; each player starts their race immediately and can restart without
resetting other racers. Touch is not implemented. Collisions briefly
slow and wobble karts, with a `BUMP!` warning.
Monster Hollow's glowing water is harmless, and its night sky and lighting apply only
to players on that course; other players can still race in daylight.
The entire Aquapark course runs through a glass tunnel, with water, coral and
swimming fish outside. Its walls keep karts on the course. Previously generated
Aquapark terrain is upgraded as it loads; nodes changed by players are left
alone when they differ from the original terrain.
Dinosaur Valley also has an outside-course volcano with a lava crater, lava
streams and three active smoke fountains, surrounded by dense selva. Previously
generated Dinosaur Valley terrain is upgraded as it loads without overwriting
player changes.
Farm Finale is about twice as long as the other courses. Its farmhouse, horse
stable, cow stable, chicken coop, populated corrals, dense crop rows, western
forest and tractor are beside the racing line; the buildings and tractor have
collision protection. Wild grain and shrubs fill otherwise empty grass away from
the road. Puddles slow karts and make splashes. Twelve straw bales are distributed
around the course and cause a brief bump and wobble.

Each track has background music and occasional ambient sounds; Aquapark Reef
and Farm Finale share Flower Meadow's music, with a chicken call at the farm.
The engine plays while moving, with cues for starts, laps, finishing and driving
the wrong way. Music plays during races; Luanti's own sound settings also
control the overall output.

### Play together on one computer

The repository includes a desktop runner for starting and stopping a local
Wobble Wheels server and up to two player instances. It uses the Snap
installation at `/snap/bin/luanti`, saves temporary player configs under
`~/wobble-clients`, and lets each player choose a name and keyboard or game
controller assignment.

Launch it with:

```sh
cd ~/repos/wooble_wheels
./run_local_multiplayer.sh
```

Requirements are Python 3, PyQt6 and the X11 tools `xprop` and `xwininfo`.
On Ubuntu or Kubuntu they can be installed with:

```sh
sudo apt install python3-pyqt6 x11-utils
```

The runner's **Start** button launches the server and enabled players,
**Stop** terminates the processes started by the runner, and **Kill all
Luanti** force-kills all Luanti processes as a recovery action for instances
left by an earlier launcher. If X11 window PID information is available, the
runner adds `Luanti - <player name>` to each player's title bar.

Run a local server in a terminal (use a new world, not a single-player world
that is already open). Keep the test world and client configs in non-hidden
paths under your home directory: Snap's normal home permission cannot read
hidden paths such as `~/.minetest`. Background gamepad input is not available
in upstream Luanti yet. To use it, build Luanti from the
[`background-gamepad-input` branch in the flygrz/luanti fork](https://github.com/flygrz/luanti/tree/background-gamepad-input),
then set `allow_background_input = true` in the gamepad client's config below.
The option is off by default, so other clients keep their usual focus behavior.

```sh
mkdir -p "$HOME/wobble-worlds/wobble-together" "$HOME/wobble-clients"
printf 'bind_address = 127.0.0.1\nserver_announce = false\n' > "$HOME/wobble-clients/server.conf"
cat > "$HOME/wobble-clients/player1.conf" <<'EOF'
keymap_forward = SYSTEM_SCANCODE_26
keymap_backward = SYSTEM_SCANCODE_22
keymap_left = SYSTEM_SCANCODE_4
keymap_right = SYSTEM_SCANCODE_7
keymap_aux1 = SYSTEM_SCANCODE_8
EOF
cat > "$HOME/wobble-clients/player2.conf" <<'EOF'
keymap_forward = GAMEPAD_BUTTON_0
keymap_backward = GAMEPAD_AXIS_PLUS_1
keymap_left = GAMEPAD_AXIS_MINUS_0
keymap_right = GAMEPAD_AXIS_PLUS_0
keymap_aux1 =
allow_background_input = true
EOF
luanti --server --gameid wooble_wheels --world "$HOME/wobble-worlds/wobble-together" \
  --config "$HOME/wobble-clients/server.conf" --port 31001
```

In two other terminals, start one client each:

```sh
luanti --go --address 127.0.0.1 --port 31001 --name Racer1 --config "$HOME/wobble-clients/player1.conf"
luanti --go --address 127.0.0.1 --port 31001 --name Racer2 \
  --config "$HOME/wobble-clients/player2.conf"
```

The first player to join becomes race host and chooses the course. Later
players select a driver and automatically join the host's open track; they
are not shown track selection. If the host leaves, another racer takes over.
Existing races remain independent if the host later changes tracks. The HUD
ranks human racers and the optional bot on the same track. Each player starts
immediately after joining and can restart their own race without changing
other players' laps or timers. Karts block one another, slow down briefly on
contact, and play a short cue. By default,
each Luanti client clears
input when it loses focus. With `allow_background_input` enabled for player2,
that client continues processing gamepad input while another window is focused.
Stop the server with Ctrl+C when finished.

The example player2 config uses the 8BitDo Zero 2's A button to accelerate and
its left stick for steering and reverse; other controllers may need different
`GAMEPAD_BUTTON` or `GAMEPAD_AXIS` values. The branch setting also enables
SDL's background joystick events. Use the keyboard to navigate menus, since
Luanti menus still require the focused window.

The courses generate in separate areas of the world. Direction markings are
added to existing courses when selected, without replacing altered road
sections. If a previously explored world already generated these areas as
empty terrain, create a new Wobble Wheels world.

## Development and testing

The initial supported target is Linux desktop with Luanti 5.17 or newer.
Other platforms have not yet been validated as release targets. The game has
no external mod dependencies.

With Luanti and Python 3 installed, run the deterministic in-game tests in an
isolated temporary user directory and world:

```sh
python3 tools/run_tests.py
```

The runner exits non-zero on test failure and removes its temporary world.
Never enable `ww_run_tests` in your normal configuration: it shuts down the
server after testing.

Check that every distributed model, texture, sound and menu image is named in
the attribution manifest:

```sh
python3 tools/check_asset_credits.py
```

Both commands are also available as tasks in VS Code. See
[contribution guidance](CONTRIBUTING.md) before making changes.

For the interactive two-client integration test, link `tests/multiplayer` as
`worldmods/ww_multiplayer_test` in a disposable world, then start a local
server for that world and connect clients named `Racer1` and `Racer2`.
Choose Riley and Mittens respectively, and select Dinosaur Valley as Racer1;
Racer2 should join Dinosaur Valley after choosing Mittens without selecting a
track. Drive Racer1 forward, change Racer2 to Riley with `/drivers`, switch
Racer1 to Flower Meadow with `/tracks`, then disconnect Racer2. The server logs
`[ww_multiplayer_test] passed` and shuts down when all checks pass.
To test Castle Circuit instead, set `ww_test_castle = true` on the test
server, choose Knight Rowan for Racer1 and Mittens for Racer2, select Castle
Circuit as Racer1, then drive Racer1 forward, press **E** to restart, switch
Racer1 to Flower Meadow and disconnect Racer2.
For Monster Hollow, set `ww_test_monster = true`, choose Moss for Racer1 and
Riley for Racer2, select Monster Hollow as Racer1, then switch Racer1 to
Flower Meadow and disconnect Racer2. This also checks the independent night
sky and lights.
For Aquapark Reef, set `ww_test_aquapark = true`, choose Finn for Racer1 and
Riley for Racer2, select Aquapark Reef, change Racer1 to Riley, switch Racer1
to Flower Meadow and disconnect Racer2. This checks the frog's seating and
changing drivers without disturbing the other player.

## Credits and AI disclosure

The cart, Riley, icon and scenery use Minetest Game assets; Knight Rowan uses
3D Armor textures, Mittens, Finn, Henrietta, the pigs, farm animals and aquarium
fish use Animalia models, the donkeys are from Mobs Andes (CC BY-SA 4.0), and the
monster model is from Mobs Monster.
The dinosaur models are by WeaponGuy and Quaternius (CC0). The volcano and
selva reuse Minetest Game textures under CC BY-SA 3.0; smoke uses Ferk's CC0
`default_item_smoke.png`. Music by Eric Skiff and sound effects from Luanti mods
are credited individually in the
[asset credits](docs/ASSET_CREDITS.md) and [licenses](LICENSE.md).
AI assisted in planning and writing the prototype code and documentation;
a human maintainer should review and test these contributions before release.
The icon is a composite of existing textures made with AI-assisted code; no
AI image or model generator was used.
