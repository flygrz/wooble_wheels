local path = minetest.get_modpath("ww_race")
local sim = dofile(path .. "/simulation.lua")

minetest.register_alias("mapgen_singlenode", "air")
minetest.set_mapgen_setting("mg_name", "singlenode", true)
minetest.set_mapgen_setting("flags", "nolight", true)

local function node(name, description, texture)
	minetest.register_node("ww_race:" .. name, {
		description = description, tiles = {texture}, groups = {unbreakable = 1},
		drop = "", is_ground_content = false,
	})
end
node("grass", "Grass", "default_grass.png")
node("road", "Road", "default_stone.png")
node("rail", "Guardrail", "default_wood.png")
node("marker", "Checkpoint", "default_steel_block.png^[colorize:#ffd43b:110")
node("finish", "Finish line", "default_steel_block.png")
dofile(path .. "/track.lua")

minetest.register_entity("ww_race:kart", {
	initial_properties = {
		physical = false, pointable = false, static_save = false,
		visual = "mesh", mesh = "carts_cart.b3d", textures = {"carts_cart.png"},
		visual_size = {x = 1.5, y = 1.5},
	},
})

minetest.register_entity("ww_race:wheel", {
	initial_properties = {
		physical = false, pointable = false, static_save = false,
		visual = "cube", visual_size = {x = 0.4, y = 0.4},
		textures = {
			"default_stone.png^[colorize:#111111:200", "default_stone.png^[colorize:#111111:200",
			"default_stone.png^[colorize:#111111:200", "default_stone.png^[colorize:#111111:200",
			"default_stone.png^[colorize:#111111:200", "default_stone.png^[colorize:#111111:200",
		},
	},
})

local players = {}
local joining = {}

local function cleanup(name)
	local session = players[name]
	if not session then return end
	for _, wheel in ipairs(session.wheels) do wheel:remove() end
	if session.kart then session.kart:remove() end
	players[name] = nil
end

local function hud_text(state)
	if state.finished then
		return ("FINISH!  %.1f seconds\nPress E to race again"):format(state.elapsed)
	end
	return ("LAP %d / 3   |   %.1f s\nNext: %s\nW: go   A / D: steer   E: restart (defaults)")
		:format(state.lap, state.elapsed, sim.gates[state.gate].label)
end

local function reset(player, session)
	session.state = sim.new()
	local state = session.state
	session.kart:set_pos({x = state.x, y = 1.1, z = state.z})
	session.kart:set_yaw(state.yaw)
	player:set_look_horizontal(state.yaw)
	player:hud_change(session.hud, "text", hud_text(state))
	local gate = sim.gates[state.gate]
	player:hud_change(session.waypoint, "world_pos",
		{x = gate.axis == "x" and gate.value or gate.center, y = 3,
			z = gate.axis == "z" and gate.value or gate.center})
	player:hud_change(session.waypoint, "name", "NEXT")
end

local function start(player)
	local name = player:get_player_name()
	cleanup(name)
	local kart = minetest.add_entity({x = -5, y = 1.1, z = -22}, "ww_race:kart")
	if not kart then
		minetest.log("error", "[ww_race] Could not create kart for " .. name)
		minetest.chat_send_player(name, "Could not create your kart. Please reconnect.")
		return
	end
	local session = {kart = kart, wheels = {}, state = sim.new(), restart_down = false}
	players[name] = session
	for _, x in ipairs({-7, 7}) do
		for _, z in ipairs({-6, 6}) do
			local wheel = minetest.add_entity(kart:get_pos(), "ww_race:wheel")
			if wheel then
				wheel:set_attach(kart, "", {x = x, y = -5, z = z}, {x = 0, y = 0, z = 0})
				table.insert(session.wheels, wheel)
			else
				minetest.log("error", "[ww_race] Could not create a kart wheel for " .. name)
			end
		end
	end
	player:set_properties({
		visual = "mesh", mesh = "character.b3d", textures = {"character.png"},
		visual_size = {x = 1, y = 1}, pointable = false,
	})
	player:set_attach(kart, "", {x = 0, y = -4.5, z = 0}, {x = 0, y = 0, z = 0})
	player:set_animation({x = 81, y = 160}, 0, 0, false)
	player:set_local_animation({x = 81, y = 160}, {x = 81, y = 160},
		{x = 81, y = 160}, {x = 81, y = 160}, 0)
	player:set_camera({mode = "third"})
	player:set_look_vertical(0.25)
	player:set_eye_offset({x = 0, y = 0, z = 0}, {x = 0, y = 8, z = 0})
	player:hud_set_flags({hotbar = false, healthbar = false, breathbar = false,
		minimap = false, crosshair = false, wielditem = false})
	session.hud = player:hud_add({
		type = "text", position = {x = 0.5, y = 0.03},
		alignment = {x = 0, y = 1}, number = 0xFFFFFF,
		text = hud_text(session.state), scale = {x = 100, y = 100},
	})
	session.waypoint = player:hud_add({
		type = "waypoint", name = "NEXT", number = 0xFFFF00,
		world_pos = {x = 20, y = 3, z = -22}, precision = 0,
	})
	reset(player, session)
end

minetest.register_on_joinplayer(function(player)
	local name = player:get_player_name()
	local request = {attempts = 0}
	joining[name] = request
	player:override_day_night_ratio(1)
	local spawn_ground = {x = -5, y = 0, z = -22}
	local function load_spawn()
		if joining[name] ~= request then return end
		request.attempts = request.attempts + 1
		minetest.emerge_area(spawn_ground, spawn_ground, function(_, action)
			minetest.after(0, function()
				if joining[name] ~= request then return end
				local current = minetest.get_player_by_name(name)
				if not current then return end
				local ground = minetest.get_node_or_nil(spawn_ground)
				if action ~= minetest.EMERGE_ERRORED and ground and ground.name == "ww_race:road" then
					joining[name] = nil
					start(current)
				elseif action ~= minetest.EMERGE_ERRORED and request.attempts < 5 then
					minetest.after(0.25, load_spawn)
				else
					joining[name] = nil
					minetest.log("error", "[ww_race] Could not generate track for " .. name)
					minetest.chat_send_player(name, "Could not load the track. Please reconnect.")
				end
			end)
		end)
	end
	load_spawn()
end)

minetest.register_on_leaveplayer(function(player)
	joining[player:get_player_name()] = nil
	cleanup(player:get_player_name())
end)

minetest.register_globalstep(function(dt)
	for name, session in pairs(players) do
		local player = minetest.get_player_by_name(name)
		if player then
			local controls = player:get_player_control()
			if controls.aux1 and not session.restart_down then reset(player, session) end
			session.restart_down = controls.aux1
			local previous_gate = session.state.gate
			local was_finished = session.state.finished
			sim.step(session.state, controls, dt)
			local state = session.state
			session.kart:set_pos({x = state.x, y = 1.1, z = state.z})
			session.kart:set_yaw(state.yaw)
			player:set_look_horizontal(state.yaw)
			player:hud_change(session.hud, "text", hud_text(state))
			if state.gate ~= previous_gate or state.finished ~= was_finished then
				local gate = sim.gates[state.gate]
				player:hud_change(session.waypoint, "world_pos",
					{x = gate.axis == "x" and gate.value or gate.center, y = 3,
						z = gate.axis == "z" and gate.value or gate.center})
				player:hud_change(session.waypoint, "name", state.finished and "" or "NEXT")
			end
		end
	end
end)

if minetest.settings:get_bool("ww_run_tests", false) then
	dofile(path .. "/../../tests/simulation.lua")(sim)
	minetest.log("action", "[ww_race] Simulation tests passed")
	minetest.request_shutdown("Tests passed", false, 0)
end
