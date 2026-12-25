# Wobble Wheels User Manual

Wobble Wheels is a child-friendly Luanti kart-racing game. Choose a driver and
a course, then complete three laps by following the route markers. Races start
as soon as each player joins; there is no shared start countdown.

## Requirements and installation

- Luanti 5.17 or newer.
- Linux desktop is the initial supported platform.
- Keyboard and gamepad input are supported. Touch controls are not included.

Install the game in Luanti's games directory as `wooble_wheels`, then start
Luanti, select **Wobble Wheels**, create a new world, and enter it. On Linux,
the usual user games directory is `~/.minetest/games/wooble_wheels`. Use a new
world rather than an existing game world.

The game generates its courses in separate areas of the world. If those areas
were previously generated as empty terrain, create a new Wobble Wheels world.

## Starting a race

1. Choose one of the six drivers.
2. The race host chooses a course. In single-player, you are the host.
3. Join the course and start driving immediately.

In a multiplayer game, the first player to join becomes the race host and
selects the open course. Later players choose a driver and join that course
without choosing a track. The host can use `/tracks` to change the open course;
players already racing keep their own race progress.

Each race has three laps. Follow the yellow `NEXT` marker through the
checkpoint stripes in order, then cross the silver finish stripe. The HUD
shows your lap, elapsed time, place, and the next checkpoint. Painted arrows
show the direction of travel. If `WRONG WAY!` appears, turn around and rejoin
the route.

## Controls

These are Luanti's default keyboard bindings:

| Action | Key | Description |
| --- | --- | --- |
| Accelerate | W | Hold to accelerate. Releasing slows the kart. |
| Slow/reverse | S | Hold to slow down; reverse is limited. W and S together cancel the throttle. |
| Steer | A / D | Steer left or right. |
| Restart | E (Auxiliary) | Restart your own race at any time. |
| Pause/resume | Z (Zoom) | Pause or resume your race. Other players continue. |
| Change camera | C | Cycle camera modes, including the front-facing 180-degree view. |
| Minimap | V | Show or hide the minimap. |

Remap controls in Luanti's Controls settings. For a controller, bind its
buttons or axes to **Forward**, **Backward**, **Left**, **Right**, **Auxiliary**
and **Zoom**. Controller bindings depend on the device and platform. Luanti
menus require the focused window and are navigated with a keyboard.

### Two local players

Wobble Wheels uses two separate Luanti clients, not split-screen. Run a server
and then connect two clients to it. Use a new world and separate client
configuration files. This Linux example uses port `31001` and shows keyboard
and 8BitDo Zero 2 bindings:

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

The documented background-gamepad setup requires the
[`background-gamepad-input` Luanti branch](https://github.com/flygrz/luanti/tree/background-gamepad-input)
and `allow_background_input = true` in the gamepad client's configuration,
as shown. Upstream Luanti does not currently provide that background input
behavior. Keep the option off for other clients unless they need it.

## Courses and drivers

The six courses are:

- **Flower Meadow** — a compact course with two bridges over a river.
- **Dinosaur Valley** — a desert trail with palms, mesas and dinosaur
  spectators, plus an outside-course volcano with active smoke fountains and a
  surrounding selva.
- **Castle Circuit** — a winding route around a castle and nearby village.
- **Monster Hollow** — a nighttime course with glowing purple water and
  friendly monster spectators. The water is harmless.
- **Aquapark Reef** — a glass tunnel beneath an aquarium with coral and fish.
- **Farm Finale** — a longer farm circuit with stables, corrals, crop fields,
  puddles, straw bales and a tractor.

Choose from Riley, Mittens, Knight Rowan, Moss the Monster, Finn the Frog, and
Henrietta the Chicken. Use `/drivers` to change your appearance without
restarting or affecting your race.

## Commands

| Command | Use |
| --- | --- |
| `/tracks` | Open track selection (race host only). |
| `/drivers` | Choose a different driver. |
| `/pause` | Pause or resume your own race. |
| `/recover` | Return to your last safe track position without resetting lap or time. |
| `/bot` | Add or remove one local bot on your current track. |
| `/audio` | Set music and effects/ambience volumes independently. |

The bot has a random name, varies its pace and racing line, and selects among
six distinct routes. Each track can have one local bot.

## Driving and track behavior

Driving on grass, desert sand, in water, or over Monster Hollow's glowing
water slows the kart. The
Flower Meadow oil slick briefly reduces steering grip. Contact with other
karts or Farm Finale straw bales causes a brief slowdown and wobble. Use
`/recover` if you get stuck; it preserves lap and elapsed time. Press E to
restart from the start instead.

Castle walls and towers, the Aquapark tunnel, and the Farm Finale buildings and
tractor have collision protection. The bridges in Flower Meadow are full-speed
road. Aquapark Reef and Monster Hollow have course-specific scenery and lighting.

## Audio

Open `/audio` to adjust music and effects/ambience separately. Settings are
saved per player; set either bus to 0 to mute it. Luanti's sound settings
control the overall output.

## Troubleshooting

- **The track does not appear:** create a new Wobble Wheels world if the
  course areas were already generated as empty terrain.
- **The kart is stuck:** type `/recover` to return to the last safe position,
  or press E to restart.
- **The gamepad is not detected in the Luanti Snap:** check
  `snap connections luanti`. If its `joystick` slot is disconnected, run
  `sudo snap connect luanti:joystick` and restart Luanti.
- **The background gamepad stops when another window is focused:** upstream
  Luanti clears input when a client loses focus. The background gamepad
  instructions above require the documented Luanti branch and setting.
- **A race or world seems to reset:** race progress and time are local to each
  player and reset on reconnect. World terrain remains in the selected world.

## Credits and disclosure

The game's code and original assets are MIT-licensed. Third-party media has
separate licenses and attributions; see [LICENSE.md](../LICENSE.md) and the
[asset credits](ASSET_CREDITS.md). AI assistance was used for planning,
code and documentation and is disclosed in the license and README.
