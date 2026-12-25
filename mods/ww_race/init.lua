local path = minetest.get_modpath("ww_race")
local sim = dofile(path .. "/simulation.lua")
local audio = dofile(path .. "/audio.lua")(minetest, minetest.get_mod_storage())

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
node("dirt", "Dirt track", "default_dirt.png")
node("road", "Road", "default_stone.png")
node("oil", "Oil slick", "default_coal_block.png^[colorize:#211b2b:150")
node("rail", "Guardrail", "default_wood.png")
node("marker", "Checkpoint", "default_steel_block.png^[colorize:#ffd43b:110")
node("finish", "Finish line", "default_steel_block.png")
node("bridge", "Bridge planks", "default_wood.png")
node("tree", "Tree trunk", "default_tree.png")
node("jungle_tree", "Jungle trunk", "default_jungletree.png")
for name, texture in pairs({leaves = "default_leaves.png", jungle_leaves = "default_jungleleaves.png"}) do
	minetest.register_node("ww_race:" .. name, {
		description = "Tree leaves", drawtype = "allfaces", tiles = {texture},
		use_texture_alpha = "clip", paramtype = "light", is_ground_content = false,
		groups = {unbreakable = 1}, drop = "",
	})
end
node("earth", "Earth", "default_dirt.png")
node("cliff", "Cliff", "default_desert_stone.png")
node("trail", "Dinosaur trail", "default_dirt.png")
node("cobble", "Cobblestone", "default_cobble.png")
node("stone_brick", "Stone brick", "default_stone_brick.png")
node("clay_brick", "Clay brick", "default_clay_brick.png")
node("castle_window", "Castle window", "default_glass.png^[colorize:#294c6b:120")
node("castle_banner", "Castle banner", "default_wood.png^[colorize:#a52a35:190")
local dark_road_texture = "default_stone_brick.png^[colorize:#777399:90"
node("dark_road", "Volcanic road", dark_road_texture)
node("obsidian", "Volcanic rock", "default_obsidian.png")
local voidwater_texture = "default_river_water.png^[colorize:#793cc2:160^[opacity:220"
minetest.register_node("ww_race:lava", {
	description = "Lava", drawtype = "glasslike", tiles = {voidwater_texture},
	use_texture_alpha = "blend", light_source = 12, paramtype = "light",
	sunlight_propagates = true, groups = {unbreakable = 1}, drop = "",
	is_ground_content = false,
})
for name, def in pairs({
	mese_lamp = {description = "Mese lamp", texture = "default_meselamp.png", light = 14},
}) do
	minetest.register_node("ww_race:" .. name, {
		description = def.description, tiles = {def.texture}, light_source = def.light,
		paramtype = "light", groups = {unbreakable = 1}, drop = "", is_ground_content = false,
	})
end
for surface, texture in pairs({road = "default_stone.png", trail = "default_dirt.png",
		cobble = "default_cobble.png", dark_road = dark_road_texture}) do
	-- Keep saved 3x3 markers readable until place_arrows migrates them to decals.
	for _, direction in ipairs({"east", "west"}) do
		for row = 0, 2 do
			for column = 0, 2 do
				minetest.register_node(("ww_race:arrow_%s_%s_%d_%d"):format(surface, direction, column, row), {
					description = "Legacy track direction marking",
					tiles = {texture},
					groups = {unbreakable = 1}, drop = "", is_ground_content = false,
				})
			end
		end
	end
end
for _, direction in ipairs({"east", "west"}) do
	local arrow = "ww_direction_arrow.png"
	if direction == "east" then arrow = arrow .. "^[transformFX" end
	minetest.register_node("ww_race:direction_arrow_" .. direction, {
		description = "Track direction marking",
		drawtype = "mesh", mesh = "ww_direction_arrow.obj",
		tiles = {{name = arrow, backface_culling = false}},
		use_texture_alpha = "blend", paramtype = "light", sunlight_propagates = true,
		walkable = false, pointable = false, diggable = false, buildable_to = true,
		groups = {unbreakable = 1}, drop = "", is_ground_content = false,
	})
end
node("dry_grass", "Dry grass", "default_dry_grass.png")
node("sand", "Sand", "default_sand.png")
node("desert_sand", "Desert sand", "default_desert_sand.png")
minetest.register_node("ww_race:shrub", {
	description = "Desert shrub", drawtype = "plantlike", tiles = {"default_dry_shrub.png"},
	paramtype = "light", sunlight_propagates = true, walkable = false, pointable = false,
	groups = {unbreakable = 1},
})
minetest.register_node("ww_race:river", {
	description = "River", drawtype = "glasslike", tiles = {"default_river_water.png"},
	use_texture_alpha = "blend", paramtype = "light", sunlight_propagates = true,
	walkable = false, pointable = false, groups = {unbreakable = 1},
})
minetest.register_node("ww_race:aquarium_water", {
	description = "Aquarium water", drawtype = "liquid",
	tiles = {
		{name = "default_river_water.png^[colorize:#238ee8:70^[opacity:100", backface_culling = false},
		{name = "default_river_water.png^[colorize:#238ee8:70^[opacity:100", backface_culling = true},
	},
	use_texture_alpha = "blend", paramtype = "light", sunlight_propagates = true,
	walkable = false, pointable = false, diggable = false, is_ground_content = false,
	liquidtype = "source", liquid_alternative_source = "ww_race:aquarium_water",
	liquid_alternative_flowing = "ww_race:aquarium_water",
	liquid_range = 0, liquid_renewable = false, groups = {water = 3, liquid = 3, unbreakable = 1},
})
minetest.register_node("ww_race:aquarium_glass", {
	description = "Aquarium glass", drawtype = "glasslike",
	tiles = {"default_glass_detail.png"},
	use_texture_alpha = "clip", paramtype = "light", sunlight_propagates = true,
	groups = {unbreakable = 1}, drop = "", is_ground_content = false,
})
node("aquarium_frame", "Aquarium frame", "default_steel_block.png")
for _, color in ipairs({"cyan", "orange", "pink", "green"}) do
	minetest.register_node("ww_race:coral_" .. color, {
		description = "Coral", drawtype = "plantlike_rooted", tiles = {"default_sand.png"},
		special_tiles = {{name = "default_coral_" .. color .. ".png", tileable_vertical = true}},
		paramtype = "light", paramtype2 = "leveled", sunlight_propagates = true, pointable = false,
		groups = {unbreakable = 1}, drop = "",
	})
end
for _, color in ipairs({"red", "blue"}) do
	local tint = color == "red" and "#ed5261" or "#36b9d1"
	node("parasol_" .. color, "Aquapark parasol", "default_wood.png^[colorize:" .. tint .. ":180")
end
node("farm_soil", "Farm soil", "default_dirt.png^[colorize:#6b4428:100")
node("farm_door", "Farm door", "default_wood.png^[colorize:#7a4a28:150")
node("farm_roof", "Farm roof", "default_clay_brick.png^[colorize:#b85438:150")
node("tractor_red", "Tractor body", "default_steel_block.png^[colorize:#d94b3d:150")
node("hay", "Hay", "default_dry_grass.png^[colorize:#d9b44a:180")
node("straw_bale", "Straw bale", "default_dry_grass.png^[colorize:#e0b84f:180")
minetest.register_node("ww_race:farm_puddle", {
	description = "Puddle", drawtype = "glasslike",
	tiles = {"default_river_water.png^[colorize:#4aa8d8:80"},
	use_texture_alpha = "blend", paramtype = "light", sunlight_propagates = true,
	walkable = false, pointable = false, groups = {unbreakable = 1}, drop = "",
})
minetest.register_node("ww_race:farm_fence", {
	description = "Corral fence", drawtype = "nodebox", tiles = {"default_wood.png"},
	paramtype = "light", sunlight_propagates = true,
	node_box = {type = "fixed", fixed = {
		{-0.5, -0.5, -0.5, -0.35, 0.5, -0.35},
		{0.35, -0.5, -0.5, 0.5, 0.5, -0.35},
		{-0.5, -0.5, 0.35, -0.35, 0.5, 0.5},
		{0.35, -0.5, 0.35, 0.5, 0.5, 0.5},
		{-0.5, -0.2, -0.1, 0.5, 0, 0.1},
		{-0.5, 0.25, -0.1, 0.5, 0.45, 0.1},
		{-0.1, -0.2, -0.5, 0.1, 0, 0.5},
		{-0.1, 0.25, -0.5, 0.1, 0.45, 0.5},
	}},
	walkable = false, pointable = false, diggable = false, buildable_to = true,
	groups = {unbreakable = 1}, drop = "",
})
node("crop_pumpkin", "Pumpkin", "default_clay_brick.png^[colorize:#e58b2a:180")
for crop, tint in pairs({wheat = "#e7c34a", carrot = "#e88b3a"}) do
	minetest.register_node("ww_race:crop_" .. crop, {
		description = "Farm crop", drawtype = "plantlike",
		tiles = {"default_dry_grass.png^[colorize:" .. tint .. ":160"},
		paramtype = "light", sunlight_propagates = true, walkable = false, pointable = false,
		groups = {unbreakable = 1}, drop = "",
	})
end
minetest.register_node("ww_race:wild_grain", {
	description = "Wild grain", drawtype = "plantlike",
	tiles = {"default_dry_grass.png^[colorize:#c2b84a:150"}, visual_scale = 1.5,
	paramtype = "light", sunlight_propagates = true, walkable = false, pointable = false,
	groups = {unbreakable = 1}, drop = "",
})
local flowers = {"rose", "dandelion_yellow", "geranium", "viola", "tulip"}
for _, flower in ipairs(flowers) do
	minetest.register_node("ww_race:flower_" .. flower, {
		description = "Meadow flower", drawtype = "plantlike",
		tiles = {"flowers_" .. flower .. ".png"}, inventory_image = "flowers_" .. flower .. ".png",
		visual_scale = 1.8, paramtype = "light", sunlight_propagates = true,
		walkable = false, pointable = false, groups = {unbreakable = 1},
	})
end
local track = dofile(path .. "/track.lua")(sim)

for _, dinosaur in ipairs({
	{name = "triceratops", size = 75},
	{name = "trex", size = 75},
	{name = "brontosaurus", size = 80},
}) do
	minetest.register_entity("ww_race:" .. dinosaur.name, {
		initial_properties = {
			physical = false, pointable = false, static_save = false, visual = "mesh",
			mesh = "ww_" .. dinosaur.name .. ".obj",
			textures = {"ww_" .. dinosaur.name .. ".png"},
			visual_size = {x = dinosaur.size, y = dinosaur.size},
		},
	})
end

for _, animal in ipairs({
	{name = "pig", mesh = "animalia_pig.b3d", texture = "animalia_pig_1.png",
		size = 10, first = 1, last = 60, speed = 20},
	{name = "donkey", mesh = "donkey.gltf", texture = "texture_donkey.png",
		size = 6, first = 3, last = 4, speed = 1, slots = 11},
	{name = "horse", mesh = "animalia_horse.b3d", texture = "animalia_horse_1.png",
		size = 10, first = 1, last = 59, speed = 10},
	{name = "cow", mesh = "animalia_cow.b3d", texture = "animalia_cow_1.png",
		size = 10, first = 1, last = 59, speed = 10},
	{name = "chicken", mesh = "animalia_chicken.b3d", texture = "animalia_chicken_1.png",
		size = 6, first = 1, last = 39, speed = 20},
}) do
	local textures = {}
	for i = 1, animal.slots or 1 do textures[i] = animal.texture end
	minetest.register_entity("ww_race:" .. animal.name, {
		initial_properties = {
			physical = false, pointable = false, static_save = false, visual = "mesh",
			mesh = animal.mesh, textures = textures,
			visual_size = {x = animal.size, y = animal.size},
		},
		on_activate = function(self)
			self.object:set_animation({x = animal.first, y = animal.last}, animal.speed, 0, true)
		end,
	})
end

for _, fish in ipairs({
	{name = "clownfish", mesh = "animalia_clownfish.b3d", texture = "animalia_clownfish.png"},
	{name = "blue_tang", mesh = "animalia_clownfish.b3d", texture = "animalia_blue_tang.png"},
	{name = "angelfish", mesh = "animalia_angelfish.b3d", texture = "animalia_angelfish.png"},
}) do
	minetest.register_entity("ww_race:" .. fish.name, {
		initial_properties = {
			physical = false, pointable = false, static_save = false, visual = "mesh",
			mesh = fish.mesh, textures = {fish.texture}, visual_size = {x = 45, y = 45}, glow = 3,
		},
		on_activate = function(self)
			self.origin = self.object:get_pos()
			self.swim_time = (self.origin.x + self.origin.z) % 10
			self.swim_update = 0
			self.object:set_animation({x = 1, y = 20}, 20, 0, true)
		end,
		on_step = function(self, dt)
			self.swim_time = self.swim_time + dt
			self.swim_update = self.swim_update + dt
			if self.swim_update < 0.2 then return end
			self.swim_update = 0
			local t, origin = self.swim_time, self.origin
			self.object:move_to({
				x = origin.x + math.sin(t * 0.5) * 0.8,
				y = origin.y + math.sin(t * 0.7) * 0.4,
				z = origin.z + math.cos(t * 0.5) * 0.8,
			}, true)
		end,
	})
end

minetest.register_entity("ww_race:monster_spectator", {
	initial_properties = {
		physical = false, pointable = false, static_save = false, visual = "mesh",
		mesh = "mobs_mese_monster.b3d", textures = {"mobs_mese_monster_green.png"},
		visual_size = {x = 9, y = 9}, glow = 4,
	},
	on_activate = function(self)
		self.object:set_animation({x = 60, y = 83}, 18, 0, true)
	end,
})

minetest.register_entity("ww_race:kart", {
	initial_properties = {
		physical = false, pointable = false, static_save = false,
		visual = "mesh", mesh = "carts_cart.b3d",
		textures = {"carts_cart.png^[colorize:#cc2222:120"},
		visual_size = {x = 1.5, y = 1.5},
	},
})

minetest.register_entity("ww_race:bot_driver", {
	initial_properties = {
		physical = false, pointable = false, static_save = false,
		visual = "mesh", mesh = "mobs_mese_monster.b3d",
		textures = {"mobs_mese_monster_purple.png"},
		visual_size = {x = 5, y = 5},
	},
	on_activate = function(self)
		self.object:set_animation({x = 60, y = 83}, 18, 0, true)
	end,
})

minetest.register_entity("ww_race:part", {
	initial_properties = {
		physical = false, pointable = false, static_save = false,
		visual = "cube",
	},
})

local players = {}
local bots = {}
local joining = {}
local selected_drivers = {}
local sceneries = {}
local volcano_spawners = {}

local function stop_volcano_smoke()
	for _, id in ipairs(volcano_spawners) do
		minetest.delete_particlespawner(id)
	end
	volcano_spawners = {}
end

local function start_volcano_smoke()
	if #volcano_spawners > 0 then return end
	local offset = sim.tracks.dinosaur.offset
	for _, vent in ipairs(track.volcano_vents) do
		local pos = {x = offset + vent.x, y = vent.y, z = vent.z}
		local id = minetest.add_particlespawner({
			amount = 6, time = 0,
			minpos = {x = pos.x - 0.6, y = pos.y, z = pos.z - 0.6},
			maxpos = {x = pos.x + 0.6, y = pos.y + 0.4, z = pos.z + 0.6},
			minvel = {x = -0.8, y = 3.5, z = -0.8},
			maxvel = {x = 0.8, y = 6.5, z = 0.8},
			minacc = {x = -0.12, y = 0.1, z = -0.12},
			maxacc = {x = 0.12, y = 0.35, z = 0.12},
			minexptime = 2.5, maxexptime = 4.5,
			minsize = 1.5, maxsize = 3.5,
			collisiondetection = false, vertical = false,
			texture = "default_item_smoke.png", glow = 2,
		})
		if id and id >= 0 then volcano_spawners[#volcano_spawners + 1] = id end
	end
end

local kart_collision_radius = 2.5
local race_host, open_track
local bot_names = {"Pip", "Dash", "Bumble", "Skipper", "Zippy", "Tinker", "Waffles", "Comet"}
local knight_texture = "character.png^3d_armor_helmet_steel.png^3d_armor_chestplate_steel.png"
	.. "^3d_armor_leggings_steel.png^3d_armor_boots_steel.png"
local drivers = {
	human = {mesh = "character.b3d", texture = "character.png",
		size = 1, frame = 81},
	cat = {mesh = "animalia_cat.b3d", texture = "animalia_cat_1.png",
		size = 14, frame = 135},
	knight = {mesh = "character.b3d", texture = knight_texture, size = 1, frame = 81},
	monster = {mesh = "mobs_mese_monster.b3d", texture = "mobs_mese_monster_purple.png",
		size = 5, frame = 60, glow = 3},
	frog = {mesh = "animalia_frog.b3d", texture = "animalia_tree_frog.png",
		size = 15, frame = 1, attach_y = -1},
	chicken = {mesh = "animalia_chicken.b3d", texture = "animalia_chicken_1.png",
		size = 10, frame = 1, attach_y = -2},
}

local function remove_bot(track_name)
	local bot = bots[track_name]
	if not bot then return end
	if bot.driver then bot.driver:remove() end
	for _, part in ipairs(bot.parts) do part:remove() end
	if bot.kart then bot.kart:remove() end
	bots[track_name] = nil
end

local function random_bot_name()
	local available = {}
	for _, candidate in ipairs(bot_names) do
		local used = false
		for _, bot in pairs(bots) do
			if bot.name == candidate then used = true break end
		end
		if not used then available[#available + 1] = candidate end
	end
	return available[math.random(#available)]
end

local function cleanup(name)
	local session = players[name]
	if not session then return end
	audio.stop(name)
	for _, part in ipairs(session.parts) do part:remove() end
	if session.kart then session.kart:remove() end
	local player = minetest.get_player_by_name(name)
	if player then
		player:hud_remove(session.hud)
		player:hud_remove(session.waypoint)
		player:hud_remove(session.warning)
		player:hud_set_flags(session.hud_flags)
		player:override_day_night_ratio(1)
		player:set_sky()
		player:set_sun()
	end
	players[name] = nil
	local in_use = false
	for _, other in pairs(players) do
		if other.track_name == session.track_name then in_use = true break end
	end
	if not in_use then remove_bot(session.track_name) end
	local scenery = sceneries[session.track_name]
	if scenery then
		if not in_use then
			for _, decoration in ipairs(scenery) do
				if decoration.object then decoration.object:remove() end
			end
			sceneries[session.track_name] = nil
		end
	end
	if session.track_name == "dinosaur" and not in_use then
		stop_volcano_smoke()
	end
end

local function apply_driver(player, driver)
	player:set_properties({
		visual = "mesh", mesh = driver.mesh, textures = {driver.texture},
		visual_size = {x = driver.size, y = driver.size}, glow = driver.glow or 0, pointable = false,
	})
	local pose = {x = driver.frame, y = driver.frame}
	player:set_animation(pose, 0, 0, false)
	player:set_local_animation(pose, pose, pose, pose, 0)
	local session = players[player:get_player_name()]
	if session then
		player:set_attach(session.kart, "", {x = 0, y = driver.attach_y or -4.5, z = 0},
			{x = 0, y = 0, z = 0})
	end
end

local function add_kart_parts(kart, parts, owner)
	local function add_part(pos, size, texture)
		local part = minetest.add_entity(kart:get_pos(), "ww_race:part")
		if not part then
			minetest.log("error", "[ww_race] Could not create a kart part for " .. owner)
			return
		end
		part:set_properties({visual_size = size, textures = {
			texture, texture, texture, texture, texture, texture,
		}})
		part:set_attach(kart, "", pos, {x = 0, y = 0, z = 0})
		table.insert(parts, part)
	end
	for _, x in ipairs({-8, 8}) do
		for _, z in ipairs({-6, 6}) do
			add_part({x = x, y = -4, z = z}, {x = 0.36, y = 0.62, z = 0.62},
				"default_coal_block.png")
			add_part({x = x * 1.24, y = -4, z = z}, {x = 0.06, y = 0.25, z = 0.25},
				"default_steel_block.png")
		end
	end
	for _, z in ipairs({-10, 10}) do
		add_part({x = 0, y = -4, z = z}, {x = 1.9, y = 0.18, z = 0.18},
			"default_steel_block.png")
	end
	add_part({x = 0, y = -1, z = 7}, {x = 1.15, y = 0.22, z = 0.55},
		"default_steel_block.png^[colorize:#e52b2b:150")
end

local function update_scenery(track_name)
	local scenery = sceneries[track_name]
	if not scenery then return end
	for _, decoration in ipairs(scenery) do
		local definition, pos = decoration.definition, decoration.pos
		if not decoration.pending and not (decoration.object and decoration.object:get_pos()) then
			-- The farm has a small fixed herd; load it with the course so corrals stay populated.
			local nearby = track_name == "farm"
			if not nearby then
				for _, session in pairs(players) do
					local kart_pos = session.kart:get_pos()
					if session.track_name == track_name and kart_pos and vector.distance(kart_pos, pos) <= 48 then
						nearby = true
						break
					end
				end
			end
			if nearby then
				decoration.pending = true
				decoration.attempts = decoration.attempts + 1
				minetest.emerge_area(pos, pos, function(_, action)
					minetest.after(0, function()
						if sceneries[track_name] ~= scenery then return end
						decoration.pending = false
						local ground = minetest.get_node_or_nil(pos)
						if action ~= minetest.EMERGE_ERRORED and ground and ground.name ~= "ignore" then
							local object = minetest.add_entity(pos, "ww_race:" .. definition.name)
							if object then
								object:set_properties({visual_size = {x = definition.size, y = definition.size}})
								object:set_yaw(definition.yaw)
								decoration.object, decoration.attempts = object, 0
								return
							end
						end
						if decoration.attempts < 5 and action ~= minetest.EMERGE_ERRORED then
							minetest.after(0.25, function() update_scenery(track_name) end)
						else
							minetest.log("error", "[ww_race] Could not load " .. definition.name)
							decoration.attempts = 0
						end
					end)
				end)
			end
		end
	end
end

local function start_scenery(track_name)
	if sceneries[track_name] then return end
	local definitions
	if track_name == "dinosaur" then
		definitions = {
			{name = "triceratops", x = -14, z = 1, y = 0.5, size = 75, yaw = -1.5},
			{name = "trex", x = 15, z = 4, y = 0.5, size = 75, yaw = 1.5},
			{name = "brontosaurus", x = 0, z = 0, y = 0.5, size = 80, yaw = 1},
		}
		for _, dinosaur in ipairs(track.surrounding_dinosaurs) do
			table.insert(definitions, dinosaur)
		end
	elseif track_name == "castle" then
		definitions = track.castle_animals
	elseif track_name == "monster" then
		definitions = track.monster_spectators
	elseif track_name == "aquapark" then
		definitions = track.aquapark_fish
	elseif track_name == "farm" then
		definitions = track.farm_animals
	else
		return
	end
	local scenery = {}
	sceneries[track_name] = scenery
	for _, definition in ipairs(definitions) do
		table.insert(scenery, {
			definition = definition, attempts = 0,
			pos = {x = sim.tracks[track_name].offset + definition.x, y = definition.y, z = definition.z},
		})
	end
	if track_name == "dinosaur" then start_volcano_smoke() end
	update_scenery(track_name)
end

local function hud_text(state, rank, racers)
	rank, racers = rank or 1, racers or 1
	if state.finished then
		return ("FINISH!  %.1f seconds\nPLACE %d / %d\nPress E to race again")
			:format(state.elapsed, rank, racers)
	end
	if state.phase == "paused" then
		return "PAUSED\nPress Z to resume\nE: restart   /recover: return to track"
	end
	return ("LAP %d / 3   |   %.1f s\nPLACE %d / %d   |   Next: %s\nW: go   A / D: steer   Z: pause   E: restart")
		:format(state.lap, state.elapsed, rank, racers, state.track.gates[state.gate].label)
end

local function kart_rotation(state)
	local wobble = state.wobble_time or 0
	local roll = wobble > 0 and math.sin((0.7 - wobble) * 18) * 0.12 or 0
	return {x = 0, y = state.yaw, z = roll}
end

local function reset(player, session)
	audio.reset(player:get_player_name())
	session.state = sim.new(session.track_name)
	local state = session.state
	state.z = state.z + session.lane
	state.last_safe = {x = state.x, z = state.z, yaw = state.yaw}
	session.surface = sim.surface_at(state.x, state.z, state.track)
	session.kart:set_pos({x = state.x + state.track.offset, y = 1.1, z = state.z})
	session.kart:set_yaw(state.yaw)
	player:set_look_horizontal(state.yaw)
	player:hud_change(session.hud, "text", hud_text(state, session.rank, session.racers))
	player:hud_change(session.warning, "text", "")
	session.warning_text = ""
	local gate = state.track.gates[state.gate]
	player:hud_change(session.waypoint, "world_pos",
		{x = state.track.offset + (gate.axis == "x" and gate.value or gate.center), y = 3,
			z = gate.axis == "z" and gate.value or gate.center})
	player:hud_change(session.waypoint, "name", "NEXT")
end

local function movement_blocker(name, state, track_name)
	return function(x, z)
		if track_name == "castle" and track.castle_blocked(x, z) then return true end
		if track_name == "aquapark" and track.aquapark_blocked(x, z) then return true end
		if track_name == "farm" and track.farm_bale_blocked(x, z) then
			state.collision_pending = true
			if name ~= "~local_bot" and state.phase == "racing" then audio.collision(name) end
			return true, "kart"
		end
		if track_name == "farm" and track.farm_blocked(x, z) then return true end
		local others = {}
		for other_name, session in pairs(players) do
			if other_name ~= name and session.track_name == track_name then
				others[#others + 1] = {state = session.state, name = other_name}
			end
		end
		for other_track, bot in pairs(bots) do
			if other_track == track_name and bot.state ~= state then
				others[#others + 1] = {state = bot.state}
			end
		end
		local other = sim.kart_collision(x, z, others, kart_collision_radius)
		if not other then return false end
		state.collision_pending = true
		other.state.collision_pending = true
		if name ~= "~local_bot" and state.phase == "racing" then audio.collision(name) end
		if other.name and other.state.phase == "racing" then audio.collision(other.name) end
		return true, "kart"
	end
end

local function start(player, track_name)
	local name = player:get_player_name()
	if not race_host then race_host, open_track = name, track_name end
	cleanup(name)
	local state = sim.new(track_name)
	local occupied = {}
	for _, other in pairs(players) do
		if other.track_name == track_name then occupied[other.lane] = true end
	end
	if bots[track_name] then occupied[bots[track_name].lane] = true end
	local lane = 0
	for _, candidate in ipairs({0, 3, -3}) do
		if not occupied[candidate] then lane = candidate break end
	end
	state.z = state.z + lane
	state.last_safe = {x = state.x, z = state.z, yaw = state.yaw}
	local kart = minetest.add_entity({x = state.x + state.track.offset, y = 1.1, z = state.z}, "ww_race:kart")
	if not kart then
		minetest.log("error", "[ww_race] Could not create kart for " .. name)
		minetest.chat_send_player(name, "Could not create your kart. Please reconnect.")
		return
	end
	local session = {kart = kart, parts = {}, track_name = track_name, lane = lane,
		state = state, restart_down = false,
		surface = sim.surface_at(state.x, state.z, state.track),
		surface_effect_time = 0, dirt_mark_time = 0, rank = 1, racers = 1,
		hud_flags = player:hud_get_flags()}
	players[name] = session
	add_kart_parts(kart, session.parts, name)
	if track_name == "monster" then
		player:override_day_night_ratio(0.45)
		player:set_sky({type = "plain", base_color = "#211d35", clouds = false})
		player:set_sun({visible = false, sunrise_visible = false})
	else
		player:override_day_night_ratio(1)
		player:set_sky()
		player:set_sun()
	end
	track.place_arrows(track_name)
	apply_driver(player, drivers[selected_drivers[name]])
	player:set_camera({mode = "third"})
	minetest.after(0.1, function()
		if players[name] ~= session then return end
		local current_player = minetest.get_player_by_name(name)
		if current_player then current_player:set_camera({mode = "any"}) end
	end)
	player:set_look_vertical(0.25)
	player:set_eye_offset({x = 0, y = 0, z = 0}, {x = 0, y = 8, z = 0})
	player:hud_set_flags({hotbar = false, healthbar = false, breathbar = false,
		minimap = true, crosshair = false, wielditem = false})
	session.hud = player:hud_add({
		type = "text", position = {x = 0.5, y = 0.03},
		alignment = {x = 0, y = 1}, number = 0xFFFFFF,
		text = hud_text(session.state), scale = {x = 100, y = 100},
	})
	session.waypoint = player:hud_add({
		type = "waypoint", name = "NEXT", number = 0xFFFF00,
		world_pos = {x = state.track.offset + 20, y = 3, z = state.track.start_z}, precision = 0,
	})
	session.warning = player:hud_add({
		type = "text", position = {x = 0.5, y = 0.25},
		alignment = {x = 0, y = 0}, number = 0xFFFF00,
		text = "", scale = {x = 100, y = 100},
	})
	reset(player, session)
	start_scenery(track_name)
	audio.start(name, track_name)
end

local function add_bot(track_name)
	local occupied = {}
	for _, session in pairs(players) do
		if session.track_name == track_name then occupied[session.lane] = true end
	end
	if bots[track_name] then occupied[bots[track_name].lane] = true end
	local lane
	for _, candidate in ipairs({0, 3, -3}) do
		if not occupied[candidate] then lane = candidate break end
	end
	if lane == nil then return false, "No starting lane is available for a bot." end

	local bot = sim.new_bot(track_name, lane)
	local state = bot.state
	local kart = minetest.add_entity(
		{x = state.x + state.track.offset, y = 1.1, z = state.z}, "ww_race:kart")
	if not kart then
		minetest.log("error", "[ww_race] Could not create a bot kart on " .. track_name)
		return false, "Could not create the local bot."
	end
	local parts = {}
	add_kart_parts(kart, parts, "local bot")
	kart:set_yaw(state.yaw)
	local driver = minetest.add_entity(kart:get_pos(), "ww_race:bot_driver")
	if not driver then
		for _, part in ipairs(parts) do part:remove() end
		kart:remove()
		minetest.log("error", "[ww_race] Could not create the local bot driver on " .. track_name)
		return false, "Could not create the local bot driver."
	end
	driver:set_attach(kart, "", {x = 0, y = -4.5, z = 0}, {x = 0, y = 0, z = 0})
	bot.name, bot.track_name, bot.lane = random_bot_name(), track_name, lane
	kart:set_properties({
		textures = {"carts_cart.png^[colorize:#3678d4:140"},
		nametag = bot.name, nametag_color = "#c8e8ff",
	})
	bot.kart, bot.parts, bot.driver = kart, parts, driver
	bot.rank, bot.racers = 1, 1
	bots[track_name] = bot
	return true, "Local bot joined this track. Type /bot again to remove it."
end

local function show_drivers(player)
	minetest.show_formspec(player:get_player_name(), "ww_race:drivers",
		"formspec_version[4]size[10,9.8]label[0.6,0.4;Choose your driver]"
		.. "model[1,0.9;3.5,2.4;human_preview;character.b3d;character.png;0,180;false;false;81,81;0]"
		.. "model[5.5,0.9;3.5,2.4;cat_preview;animalia_cat.b3d;animalia_cat_1.png;0,180;false;false;135,135;0]"
		.. "button_exit[0.6,3.4;4.2,0.9;human;Riley]"
		.. "button_exit[5.2,3.4;4.2,0.9;cat;Mittens]"
		.. "model[1,4.5;3.5,2;knight_preview;character.b3d;" .. knight_texture
		.. ";0,180;false;false;81,81;0]"
		.. "button_exit[0.6,6.6;4.2,0.9;knight;Knight Rowan]"
		.. "model[5.5,4.5;3.5,2;monster_preview;mobs_mese_monster.b3d;"
		.. "mobs_mese_monster_purple.png;0,180;false;false;60,60;0]"
		.. "button_exit[5.2,6.6;4.2,0.9;monster;Moss the Monster]"
		.. "model[0.7,7.3;1.8,1.4;frog_preview;animalia_frog.b3d;"
		.. "animalia_tree_frog.png;0,180;false;false;1,1;0]"
		.. "model[5.5,7.3;1.8,1.4;chicken_preview;animalia_chicken.b3d;"
		.. "animalia_chicken_1.png;0,180;false;false;1,1;0]"
		.. "button_exit[0.6,8.6;4.2,0.9;frog;Finn the Frog]"
		.. "button_exit[5.2,8.6;4.2,0.9;chicken;Henrietta]")
end

local function show_menu(player)
	minetest.show_formspec(player:get_player_name(), "ww_race:tracks",
		"formspec_version[4]size[10,7]label[0.6,0.5;Choose a track]"
		.. "button_exit[0.6,1.3;4.2,1.2;meadow;Flower Meadow]"
		.. "button_exit[5.2,1.3;4.2,1.2;dinosaur;Dinosaur Valley]"
		.. "button_exit[0.6,3;4.2,1.2;castle;Castle Circuit]"
		.. "button_exit[5.2,3;4.2,1.2;monster;Monster Hollow]"
		.. "button_exit[0.6,4.7;4.2,1.2;aquapark;Aquapark Reef]"
		.. "button_exit[5.2,4.7;4.2,1.2;farm;Farm Finale]"
		.. "label[0.6,6.4;As race host, choose the open track for everyone.]")
end

local function choose_track(player, track_name)
	local name = player:get_player_name()
	assert(sim.tracks[track_name], "Unknown track: " .. tostring(track_name))
	if not selected_drivers[name] then
		show_drivers(player)
		return
	end
	if race_host and race_host ~= name then
		track_name = open_track
		if not track_name then
			return false, "The race host has not selected a track yet."
		end
	else
		race_host = name
		open_track = track_name
	end
	cleanup(name)
	local request = {attempts = 0}
	joining[name] = request
	local def = sim.tracks[track_name]
	local spawn_ground = {x = def.offset - 5, y = 0, z = def.start_z}
	local spawn_min = {x = spawn_ground.x, y = 0, z = def.start_z - 3}
	local spawn_max = {x = spawn_ground.x, y = 0, z = def.start_z + 3}
	local function load_spawn()
		if joining[name] ~= request then return end
		request.attempts = request.attempts + 1
		local failed = false
		minetest.emerge_area(spawn_min, spawn_max, function(_, action, remaining)
			if action == minetest.EMERGE_ERRORED then failed = true end
			if remaining ~= 0 then return end
			minetest.after(0, function()
				if joining[name] ~= request then return end
				local current = minetest.get_player_by_name(name)
				if not current then return end
				local ground = minetest.get_node_or_nil(spawn_ground)
				local first_lane = minetest.get_node_or_nil(spawn_min)
				local last_lane = minetest.get_node_or_nil(spawn_max)
				local lanes_loaded = first_lane and first_lane.name ~= "ignore"
					and last_lane and last_lane.name ~= "ignore"
				local expected = "ww_race:" .. def.surface
				if not failed and lanes_loaded and ground and ground.name == expected then
					joining[name] = nil
					start(current, track_name)
				elseif not failed and request.attempts < 5 then
					minetest.after(0.25, load_spawn)
				else
					joining[name] = nil
					minetest.log("error", "[ww_race] Could not generate track for " .. name)
					if name == race_host then
						minetest.chat_send_player(name, "Could not load the track. Please choose another track or retry.")
						show_menu(current)
					else
						minetest.chat_send_player(name,
							"Could not load the host's track. Ask the race host to retry.")
					end
				end
			end)
		end)
	end
	load_spawn()
end

local function continue_joining(player)
	if open_track then
		choose_track(player, open_track)
	else
		show_menu(player)
	end
end

minetest.register_on_joinplayer(function(player)
	if not race_host then race_host = player:get_player_name() end
	player:override_day_night_ratio(1)
	player:set_physics_override({gravity = 0, speed = 0, jump = 0})
	show_drivers(player)
end)

minetest.register_on_player_receive_fields(function(player, formname, fields)
	local name = player:get_player_name()
	if formname == "ww_race:audio" then
		audio.receive(name, fields)
		return true
	end
	if formname == "ww_race:drivers" then
		local choice = fields.human and "human" or fields.cat and "cat" or fields.knight and "knight"
			or fields.monster and "monster" or fields.frog and "frog" or fields.chicken and "chicken"
		if choice then
			selected_drivers[name] = choice
			if players[name] then
				apply_driver(player, drivers[choice])
			else
				continue_joining(player)
			end
		elseif fields.quit and not players[name] then
			minetest.after(0.1, function()
				local current = minetest.get_player_by_name(name)
				if current and not players[name] and not joining[name] then
					if selected_drivers[name] then continue_joining(current) else show_drivers(current) end
				end
			end)
		end
		return true
	end
	if formname ~= "ww_race:tracks" then return end
	if fields.meadow then
		choose_track(player, "meadow")
	elseif fields.dinosaur then
		choose_track(player, "dinosaur")
	elseif fields.castle then
		choose_track(player, "castle")
	elseif fields.monster then
		choose_track(player, "monster")
	elseif fields.aquapark then
		choose_track(player, "aquapark")
	elseif fields.farm then
		choose_track(player, "farm")
	elseif fields.quit and not players[player:get_player_name()] then
		local name = player:get_player_name()
		minetest.after(0.1, function()
			local current = minetest.get_player_by_name(name)
			if current and not players[name] and not joining[name] then continue_joining(current) end
		end)
	end
	return true
end)

minetest.register_chatcommand("tracks", {
	description = "Choose the track as race host",
	func = function(name)
		local player = minetest.get_player_by_name(name)
		if not player then return false, "Player not found." end
		if race_host and race_host ~= name then
			return false, "Only the race host can choose a track."
		end
		joining[name] = nil
		if selected_drivers[name] then show_menu(player) else show_drivers(player) end
		return true
	end,
})

minetest.register_chatcommand("drivers", {
	description = "Choose a driver",
	func = function(name)
		local player = minetest.get_player_by_name(name)
		if not player then return false, "Player not found." end
		joining[name] = nil
		show_drivers(player)
		return true
	end,
})

minetest.register_chatcommand("bot", {
	description = "Toggle a local bot on your current track",
	func = function(name)
		local session = players[name]
		if not session then return false, "Start a race before adding a bot." end
		local bot = bots[session.track_name]
		if bot then
			remove_bot(session.track_name)
			return true, "Local bot removed."
		end
		return add_bot(session.track_name)
	end,
})

minetest.register_chatcommand("audio", {
	description = "Adjust music and sound effects",
	func = function(name)
		audio.show(name)
		return true
	end,
})

minetest.register_chatcommand("pause", {
	description = "Pause or resume your race",
	func = function(name)
		local session = players[name]
		if not session then return false, "Start a race before pausing." end
		local paused = sim.toggle_pause(session.state)
		if paused == nil then return false, "A finished race cannot be paused." end
		return true, paused and "Race paused." or "Race resumed."
	end,
})

minetest.register_chatcommand("recover", {
	description = "Return your kart to its last safe track position",
	func = function(name)
		local session = players[name]
		if not session then return false, "Start a race before recovering." end
		if not sim.recover(session.state) then
			return false, "A finished race cannot be recovered."
		end
		session.surface = sim.surface_at(session.state.x, session.state.z, session.state.track)
		return true, "Kart recovered. Lap and race time are unchanged."
	end,
})

minetest.register_on_leaveplayer(function(player)
	local name = player:get_player_name()
	joining[name] = nil
	cleanup(name)
	selected_drivers[name] = nil
	if race_host == name then
		race_host, open_track = nil, nil
		for next_host, session in pairs(players) do
			race_host, open_track = next_host, session.track_name
			break
		end
	end
end)

local scenery_timer = 0
local function add_track_particle(name, pos, velocity, texture, expiration, size, glow)
	minetest.add_particle({
		pos = pos, velocity = velocity, acceleration = {x = 0, y = -2, z = 0},
		expirationtime = expiration, size = size, collisiondetection = false,
		vertical = false, texture = texture, glow = glow or 0, playername = name,
	})
end

local function surface_effect(name, session, state, surface, previous_surface, dt)
	local world_x = state.x + state.track.offset
	local world_z = state.z
	if surface == "grass" and state.speed >= 1.5 then
		session.dirt_mark_time = session.dirt_mark_time - dt
		if session.dirt_mark_time <= 0 then
			track.mark_grass_as_dirt({x = math.floor(world_x), y = 0, z = math.floor(world_z)})
			session.dirt_mark_time = 0.2
		end
	end

	if surface == "lava" and previous_surface ~= "lava" then
		local rear_x = world_x + math.sin(state.yaw) * 2
		local rear_z = world_z - math.cos(state.yaw) * 2
		for i = -2, 2 do
			add_track_particle(name, {x = rear_x, y = 1.1, z = rear_z},
				{x = i * 1.4, y = 2.5 + math.abs(i) * 0.5, z = -i * 1.2},
				voidwater_texture, 0.45, 1.2, 12)
		end
		return
	end
	if surface == "oil" and previous_surface ~= "oil" then
		for i = -1, 1 do
			add_track_particle(name, {x = world_x, y = 0.25, z = world_z},
				{x = i * 0.7, y = 0.8, z = -i * 0.4},
				"default_coal_block.png", 0.35, 0.6)
		end
		return
	end

	if surface ~= "water" and surface ~= "grass" then return end
	session.surface_effect_time = session.surface_effect_time - dt
	if session.surface_effect_time > 0 or state.speed < 1.5 then return end
	session.surface_effect_time = 0.18
	local rear_x = world_x + math.sin(state.yaw) * 2
	local rear_z = world_z - math.cos(state.yaw) * 2
	if surface == "water" then
		for i = -1, 1, 2 do
			add_track_particle(name, {x = rear_x, y = 0.3, z = rear_z},
				{x = i * 1.1, y = 1.6, z = -i * 0.6}, "default_river_water.png", 0.4, 0.8)
		end
	else
		add_track_particle(name, {x = rear_x, y = 0.8, z = rear_z},
			{x = math.sin(state.yaw) * 0.8, y = 1.2, z = -math.cos(state.yaw) * 0.8},
			"default_dirt.png", 0.45, 1)
	end
end

local function update_race_ranks()
	local races = {}
	for name, session in pairs(players) do
		local entries = races[session.track_name] or {}
		entries[#entries + 1] = {name = name, state = session.state, session = session}
		races[session.track_name] = entries
	end
	for track_name, bot in pairs(bots) do
		local entries = races[track_name] or {}
		entries[#entries + 1] = {name = "~local_bot", state = bot.state, session = bot}
		races[track_name] = entries
	end
	for _, entries in pairs(races) do
		local ranked = sim.rank(entries)
		for rank, entry in ipairs(ranked) do
			local session = entry.session
			session.rank, session.racers = rank, #ranked
		end
	end
end

minetest.register_globalstep(function(dt)
	for name, session in pairs(players) do
		local player = minetest.get_player_by_name(name)
		if player then
			local controls = player:get_player_control()
			if controls.aux1 and not session.restart_down then reset(player, session) end
			session.restart_down = controls.aux1
			if controls.zoom and not session.pause_down then
				sim.toggle_pause(session.state)
			end
			session.pause_down = controls.zoom
			local previous_gate = session.state.gate
			local previous_lap = session.state.lap
			local was_finished = session.state.finished
			local was_wrong_way = session.state.wrong_way
			local previous_surface = session.surface
			sim.step(session.state, controls, dt,
				movement_blocker(name, session.state, session.track_name))
			local state = session.state
			local surface = sim.surface_at(state.x, state.z, state.track)
			state.surface = surface
			audio.step(name, state, {
				lap = previous_lap, finished = was_finished, wrong_way = was_wrong_way,
				surface = previous_surface,
			}, dt)
			if state.phase ~= "paused" then
				surface_effect(name, session, state, surface, previous_surface, dt)
			end
			session.surface = surface
			session.kart:set_pos({x = state.x + state.track.offset, y = 1.1, z = state.z})
			session.kart:set_rotation(kart_rotation(state))
			player:set_look_horizontal(state.yaw)
			local warning = state.wrong_way and "WRONG WAY!\nTurn around"
				or (state.wobble_time or 0) > 0 and "BUMP!"
				or (state.oil_time or 0) > 0 and "SLIPPERY!" or ""
			if warning ~= session.warning_text then
				session.warning_text = warning
				player:hud_change(session.warning, "text", warning)
			end
			if state.gate ~= previous_gate or state.finished ~= was_finished then
				local gate = state.track.gates[state.gate]
				player:hud_change(session.waypoint, "world_pos",
					{x = state.track.offset + (gate.axis == "x" and gate.value or gate.center), y = 3,
						z = gate.axis == "z" and gate.value or gate.center})
				player:hud_change(session.waypoint, "name", state.finished and "" or "NEXT")
			end
		end
	end
	for track_name, bot in pairs(bots) do
		sim.step_bot(bot, dt, movement_blocker("~local_bot", bot.state, track_name))
		bot.kart:set_pos({
			x = bot.state.x + bot.state.track.offset, y = 1.1, z = bot.state.z,
		})
		bot.kart:set_rotation(kart_rotation(bot.state))
	end
	local racer_states = {}
	for _, session in pairs(players) do racer_states[#racer_states + 1] = session.state end
	for _, bot in pairs(bots) do racer_states[#racer_states + 1] = bot.state end
	sim.slow_collisions(racer_states, dt)
	update_race_ranks()
	for name, session in pairs(players) do
		local player = minetest.get_player_by_name(name)
		if player then
			player:hud_change(session.hud, "text",
				hud_text(session.state, session.rank, session.racers))
		end
	end
	scenery_timer = scenery_timer + dt
	if scenery_timer >= 2 then
		scenery_timer = 0
		for track_name in pairs(sceneries) do update_scenery(track_name) end
	end
end)

if minetest.settings:get_bool("ww_run_tests", false) then
	start_volcano_smoke()
	assert(#volcano_spawners == #track.volcano_vents, "volcano smoke spawners were not created")
	dofile(path .. "/../../tests/simulation.lua")(sim, track)
	dofile(path .. "/../../tests/track.lua")(track, sim)
	dofile(path .. "/../../tests/audio.lua")(dofile(path .. "/audio.lua"))
	minetest.log("action", "[ww_race] Simulation, track and audio tests passed")
	minetest.request_shutdown("Tests passed", false, 0)
end
