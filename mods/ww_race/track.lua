return function(sim)
local ids = {}
local dirt_storage = minetest.get_mod_storage()
local dirt_key_prefix = "track_dirt:"
for _, name in ipairs({"road", "grass", "rail", "marker", "finish", "bridge", "river",
		"flower_rose", "flower_dandelion_yellow", "flower_geranium", "flower_viola", "flower_tulip",
		"tree", "leaves", "jungle_tree", "jungle_leaves", "earth", "cliff", "trail", "dirt", "dry_grass",
		"sand", "desert_sand", "shrub", "cobble", "stone_brick", "clay_brick",
		"castle_window", "castle_banner", "dark_road", "obsidian", "lava", "mese_lamp"}) do
	ids[name] = minetest.get_content_id("ww_race:" .. name)
end
local air = minetest.get_content_id("air")
local flowers = {ids.flower_rose, ids.flower_dandelion_yellow, ids.flower_geranium,
	ids.flower_viola, ids.flower_tulip}

local function tile(x, y, z)
	local ax, az = math.abs(x), math.abs(z)
	local river = ax <= 4
	local road = ax <= 35 and az <= 27 and (ax >= 25 or az >= 17)
	if y == -2 then
		return river and ids.grass or air
	elseif y == -1 then
		return river and ids.river or air
	elseif y == 0 then
		if road then
			if (x == 20 and z >= -27 and z <= -17)
				or (z == 10 and x >= 25 and x <= 35)
				or (x == -20 and z >= 17 and z <= 27)
				or (z == -10 and x >= -35 and x <= -25) then
				return ids.marker
			elseif x == 0 and z >= -27 and z <= -17 then
				return ids.finish
			end
			return river and ids.bridge or ids.road
		end
		return river and air or ids.grass
	elseif y == 1 then
		if (ax == 37 and az <= 29) or (az == 29 and ax <= 37)
			or (river and (az == 16 or az == 28)) then
			return ids.rail
		end
		if not road and not river and (x * 13 + z * 7) % 11 == 0 then
			return flowers[(math.abs(x * 31 + z * 17) % #flowers) + 1]
		end
		return air
	end
end

local function paint(vm, emin, emax, minp, maxp)
	local area = VoxelArea:new({MinEdge = emin, MaxEdge = emax})
	local data = vm:get_data()
	for z = math.max(minp.z, -42), math.min(maxp.z, 42) do
		for y = math.max(minp.y, -2), math.min(maxp.y, 1) do
			for x = math.max(minp.x, -42), math.min(maxp.x, 42) do
				data[area:index(x, y, z)] = tile(x, y, z)
			end
		end
	end
	vm:set_data(data)
end

minetest.register_on_generated(function(minp, maxp)
	if minp.y > 1 or maxp.y < -2 or minp.x > 42 or maxp.x < -42
		or minp.z > 42 or maxp.z < -42 then return end
	local vm, emin, emax = minetest.get_mapgen_object("voxelmanip")
	paint(vm, emin, emax, minp, maxp)
	vm:calc_lighting()
	vm:write_to_map()
end)

local function hill_height(x, z)
	local h = 2
	for _, peak in ipairs({{-80, -75, 26}, {72, -78, 20}, {-76, 80, 21}, {80, 72, 29}}) do
		local dx, dz = x - peak[1], z - peak[2]
		h = math.max(h, peak[3] * math.exp(-(dx * dx + dz * dz) / 1100))
	end
	return math.floor(h)
end

local function desert_height(x, z)
	local height = 2 + math.floor((math.sin(x / 14) + math.cos(z / 18) + 2) * 1.5)
	for _, mesa in ipairs({{-85, -70, 21}, {80, -75, 25}, {-78, 82, 27}, {86, 74, 19}}) do
		local dx, dz = x - mesa[1], z - mesa[2]
		height = math.max(height, math.floor(mesa[3] * math.exp(-(dx * dx + dz * dz) / 750)))
	end
	return height
end

local function scenery_column(x, z, dinosaur)
	local spacing = dinosaur and 18 or 10
	local tx = math.floor((x + spacing / 2) / spacing) * spacing
	local tz = math.floor((z + spacing / 2) / spacing) * spacing
	local height_at = dinosaur and desert_height or hill_height
	return {height = height_at(x, z), tx = tx, tz = tz, tree_height = height_at(tx, tz)}
end

local function scenery(x, y, z, dinosaur, column)
	column = column or scenery_column(x, z, dinosaur)
	local height, tx, tz, tree_height = column.height, column.tx, column.tz, column.tree_height
	if y <= height then
		if dinosaur then
			if y == height then return ids.sand end
			if y < height - 3 then return ids.cliff end
			return ids.desert_sand
		end
		if y == height then return ids.grass end
		if y < height - 3 then return ids.road end
		return ids.earth
	end
	if dinosaur then
		if (math.abs(tx) >= 72 or math.abs(tz) >= 72)
			and (tx + 2 * tz) % 54 ~= 0 and tree_height < 15 then
			local dx, dz, dy = math.abs(x - tx), math.abs(z - tz), y - tree_height
			if dx == 0 and dz == 0 and dy >= 1 and dy <= 8 then
				return ids.jungle_tree
			elseif dy >= 7 and dy <= 9
				and ((dx <= 4 and dz <= 1) or (dz <= 4 and dx <= 1)) then
				return ids.jungle_leaves
			end
		end
		if y == height + 1 and (x * 17 + z * 11) % 61 == 0 then return ids.shrub end
		return air
	end
	if (math.abs(tx) >= 55 or math.abs(tz) >= 55)
		and (tx * 13 + tz * 7) % 30 ~= 0 and tree_height < 19 then
		local dx, dz, dy = math.abs(x - tx), math.abs(z - tz), y - tree_height
		if dx == 0 and dz == 0 and dy >= 1 and dy <= 5 then
			return ids.tree
		elseif dx <= 2 and dz <= 2 and dy >= 4 and dy <= 7
			and dx + dz + math.abs(dy - 5) <= 5 then
			return ids.leaves
		end
	end
	return air
end

local castle_houses = {
	{x = -82, z = -78}, {x = 80, z = -77}, {x = -82, z = 78},
	{x = 82, z = 78}, {x = 0, z = 88},
	{x = -78, z = 0}, {x = 78, z = 0}, {x = 0, z = -78},
}

local function castle_column(x, z)
	local house
	for _, candidate in ipairs(castle_houses) do
		if math.abs(x - candidate.x) <= 7 and math.abs(z - candidate.z) <= 7 then
			house = candidate
			break
		end
	end
	local function height_at(a, b)
		return 3 + math.floor((math.sin(a / 13) + math.cos(b / 17) + 2) * 1.5)
	end
	local tx = math.floor((x + 6) / 12) * 12
	local tz = math.floor((z + 6) / 12) * 12
	return {height = house and 3 or height_at(x, z), house = house,
		tx = tx, tz = tz, tree_height = height_at(tx, tz)}
end

local function castle_scenery(x, y, z, column)
	column = column or castle_column(x, z)
	local height, house = column.height, column.house
	if y <= height then
		if y == height then
			if x >= 70 and z >= -24 and z <= 20 and (x + z) % 4 < 2 then
				return ids.dry_grass
			end
			return ids.grass
		end
		return ids.earth
	end
	if house then
		local dx, dz, dy = math.abs(x - house.x), math.abs(z - house.z), y - height
		if dx <= 4 and dz <= 3 then
			if dy == 1 then return ids.bridge end
			if dy >= 2 and dy <= 5 and (dx == 4 or dz == 3) then
				if z == house.z - 3 and dx <= 1 and dy <= 4 then return air end
				if dz == 3 and dx == 2 and dy >= 3 and dy <= 4 then return ids.castle_window end
				return (dx == 4 or dy == 5) and ids.bridge or ids.stone_brick
			end
			if dx == 4 and dy > 5 and dy < 6 + math.max(0, 3 - dz) then return ids.bridge end
		end
		if dx <= 5 and dz <= 4 and dy == 6 + math.max(0, 3 - dz) then return ids.clay_brick end
		return air
	end
	local dx, dz, dy = math.abs(x - column.tx), math.abs(z - column.tz), y - column.tree_height
	if (math.abs(column.tx) >= 70 or math.abs(column.tz) >= 70)
			and (column.tx + column.tz) % 36 ~= 0 then
		if dx == 0 and dz == 0 and dy >= 1 and dy <= 5 then return ids.tree end
		if dx <= 2 and dz <= 2 and dy >= 4 and dy <= 7
				and dx + dz + math.abs(dy - 5) <= 5 then return ids.leaves end
	end
	return air
end

local function castle_structure(x, y, z)
	if math.abs(x) > 24 or math.abs(z) > 24 or y < 1 then return nil end
	for _, cx in ipairs({-19, 19}) do
		for _, cz in ipairs({-19, 19}) do
			local dx, dz = math.abs(x - cx), math.abs(z - cz)
			if dx <= 3 and dz <= 3 then
				if y <= 16 then return ids.stone_brick end
				if y == 17 and (dx == 3 or dz == 3) and (x + z) % 2 == 0 then
					return ids.stone_brick
				end
			end
			if x == cx and z == cz and y >= 18 and y <= 24 then return ids.rail end
			if x > cx and x <= cx + 3 and z == cz and y >= 21 and y <= 23 then
				return ids.castle_banner
			end
		end
	end
	local ax, az = math.abs(x), math.abs(z)
	if (ax == 19 and az <= 19) or (az == 19 and ax <= 19) then
		if z == -19 and ax <= 2 and y <= 4 then return air end
		if y <= 8 or (y == 9 and (x + z) % 3 ~= 0) then return ids.stone_brick end
	end
	if ax <= 9 and az <= 8 then
		if y <= 19 and (ax == 9 or az == 8) then
			if az == 8 and ax == 4 and y >= 9 and y <= 12 then return ids.castle_window end
			if z == -8 and ax <= 1 and y <= 4 then return air end
			return ids.stone_brick
		end
		if y == 19 then return ids.stone_brick end
		if y == 20 and (ax == 9 or az == 8) and (x + z) % 2 == 0 then return ids.cobble end
	end
	return nil
end

local function castle_blocked(x, z)
	local radius = 1.1
	if math.abs(x) > 24 + radius + 0.5 or math.abs(z) > 24 + radius + 0.5 then
		return false
	end
	for nx = math.floor(x - radius - 0.5), math.ceil(x + radius + 0.5) do
		for nz = math.floor(z - radius - 0.5), math.ceil(z + radius + 0.5) do
			local dx = math.max(math.abs(x - nx) - 0.5, 0)
			local dz = math.max(math.abs(z - nz) - 0.5, 0)
			if dx * dx + dz * dz < radius * radius then
				local node = castle_structure(nx, 1, nz)
				if node and node ~= air then return true end
			end
		end
	end
	return false
end

local function castle_tile(x, y, z, def)
	if y < 0 then return ids.earth end
	if y == 0 then
		if sim.on_road(x, z, def) then
			for i, gate in ipairs(def.gates) do
				if x == (gate.axis == "x" and gate.value or x)
						and z == (gate.axis == "z" and gate.value or z)
						and math.abs((gate.other == "x" and x or z) - gate.center) <= 5 then
					return i == #def.gates and ids.finish or ids.marker
				end
			end
			return ids.cobble
		end
		return math.abs(x) <= 19 and math.abs(z) <= 19 and ids.cobble or ids.grass
	end
	local building = castle_structure(x, y, z)
	if building then return building end
	if (math.abs(x) == 54 and math.abs(z) <= 51)
			or (math.abs(z) == 51 and math.abs(x) <= 54) then
		if y <= 3 or (y == 4 and (x + z) % 4 < 2) then return ids.cobble end
	end
	return air
end

local monster_lamps = {
	{x = -14, z = -31}, {x = 14, z = -30}, {x = 30, z = -22},
	{x = 25, z = 0}, {x = 31, z = 18}, {x = 18, z = 30},
	{x = -10, z = 31}, {x = -30, z = 23}, {x = -27, z = 2},
	{x = -33, z = -24},
}

local function monster_height(x, z)
	local h = 2 + math.floor((math.sin(x / 12) + math.cos(z / 15) + 2) * 1.5)
	for _, peak in ipairs({{-84, -80, 24}, {80, -78, 29}, {-80, 80, 30}, {84, 78, 25}}) do
		local dx, dz = x - peak[1], z - peak[2]
		h = math.max(h, math.floor(peak[3] * math.exp(-(dx * dx + dz * dz) / 650)))
	end
	return h
end

local function monster_scenery(x, y, z, height)
	height = height or monster_height(x, z)
	if y <= height then return ids.obsidian end
	local tx, tz = math.floor((x + 8) / 16) * 16, math.floor((z + 8) / 16) * 16
	if x == tx and z == tz and (tx + 2 * tz) % 48 ~= 0 and y <= height + 5 then
		return ids.stone_brick
	end
	return air
end

local function monster_tile(x, y, z, def)
	if y < 0 then return y == -1 and math.abs(x) <= 4 and ids.lava or ids.obsidian end
	if y == 0 then
		if sim.on_road(x, z, def) then
			for i, gate in ipairs(def.gates) do
				if x == (gate.axis == "x" and gate.value or x)
						and z == (gate.axis == "z" and gate.value or z)
						and math.abs((gate.other == "x" and x or z) - gate.center) <= 5 then
					return i == #def.gates and ids.finish or ids.marker
				end
			end
			return ids.dark_road
		end
		return sim.on_lava(x, z, def) and ids.lava or ids.obsidian
	end
	for _, lamp in ipairs(monster_lamps) do
		if x == lamp.x and z == lamp.z then
			if y <= 3 then return ids.stone_brick end
			if y == 4 then return ids.mese_lamp end
		end
	end
	return air
end

local function course_tile(x, y, z, name, column)
	local def = sim.tracks[name]
	local dinosaur = name == "dinosaur"
	local castle = name == "castle"
	local monster = name == "monster"
	local edge_x, edge_z = monster and 66 or (dinosaur or castle) and 62 or 45,
		monster and 62 or castle and 57 or dinosaur and 54 or 40
	if math.abs(x) > edge_x or math.abs(z) > edge_z then
		if monster then return monster_scenery(x, y, z, column) end
		if castle then return castle_scenery(x, y, z, column) end
		return scenery(x, y, z, name == "dinosaur", column)
	end
	if name == "meadow" then return tile(x, y, z) or air end
	if castle then return castle_tile(x, y, z, def) end
	if monster then return monster_tile(x, y, z, def) end
	if y == 0 then
		if sim.on_road(x, z, def) then
			for i, gate in ipairs(def.gates) do
				if x == (gate.axis == "x" and gate.value or x)
					and z == (gate.axis == "z" and gate.value or z)
					and math.abs((gate.other == "x" and x or z) - gate.center) <= 5 then
					return i == #def.gates and ids.finish or ids.marker
				end
			end
			return ids.trail
		end
		return ids.sand
	elseif y == 1 then
		if (math.abs(x) == 54 and math.abs(z) <= 48)
			or (math.abs(z) == 48 and math.abs(x) <= 54) then return ids.rail end
		if not sim.on_road(x, z, def) and (x * 17 + z * 11) % 37 == 0 then
			return ids.shrub
		end
		return air
	end
	return air
end

minetest.register_on_generated(function(minp, maxp)
	if maxp.y < -2 or minp.y > 36 or maxp.z < -112 or minp.z > 112 then return end
	for name, def in pairs(sim.tracks) do
		if maxp.x >= def.offset - 112 and minp.x <= def.offset + 112 then
			local vm, emin, emax = minetest.get_mapgen_object("voxelmanip")
			local area = VoxelArea:new({MinEdge = emin, MaxEdge = emax})
			local data = vm:get_data()
			for z = math.max(minp.z, -112), math.min(maxp.z, 112) do
				for x = math.max(minp.x, def.offset - 112), math.min(maxp.x, def.offset + 112) do
					local local_x = x - def.offset
					local column
					local dinosaur, castle, monster = name == "dinosaur", name == "castle", name == "monster"
					if math.abs(local_x) > (monster and 66 or (dinosaur or castle) and 62 or 45)
						or math.abs(z) > (monster and 62 or castle and 57 or dinosaur and 54 or 40) then
						column = monster and monster_height(local_x, z)
							or castle and castle_column(local_x, z)
							or scenery_column(local_x, z, dinosaur)
					end
					for y = math.max(minp.y, -2), math.min(maxp.y, 36) do
						data[area:index(x, y, z)] = course_tile(local_x, y, z, name, column)
					end
				end
			end
			vm:set_data(data)
			vm:calc_lighting()
			vm:write_to_map()
		end
	end
end)

local surrounding_dinosaurs = {
	{name = "brachiosaurus", x = -5, z = -66, size = 60, feet = 3.95 * 60 / 40, yaw = 0},
	{name = "triceratops", x = 70, z = -10, size = 45, feet = 1.1 * 45 / 23, yaw = 1.6},
	{name = "stegosaurus", x = 10, z = 66, size = 42, feet = 1.1 * 42 / 19, yaw = 3.1},
	{name = "brachiosaurus", x = -69, z = 8, size = 55, feet = 3.95 * 55 / 40, yaw = -1.5},
}
for _, dinosaur in ipairs(surrounding_dinosaurs) do
	dinosaur.y = desert_height(dinosaur.x, dinosaur.z) + 0.5 + dinosaur.feet
end

local castle_animals = {
	{name = "pig", x = -14, z = -29, y = 0.5, size = 10, yaw = 3.1},
	{name = "donkey", x = 9, z = -30, y = 0.5, size = 6, yaw = 0},
	{name = "pig", x = 30, z = -18, y = 0.5, size = 10, yaw = 1.6},
	{name = "donkey", x = 29, z = 6, y = 0.5, size = 6, yaw = -1.6},
	{name = "pig", x = 1, z = 26, y = 0.5, size = 10, yaw = 0},
	{name = "donkey", x = -29, z = 6, y = 0.5, size = 6, yaw = 1.6},
}

local monster_spectators = {
	{name = "monster_spectator", x = -17, z = -30, y = 1, size = 8, yaw = 0},
	{name = "monster_spectator", x = 20, z = -27, y = 1, size = 9, yaw = -0.5},
	{name = "monster_spectator", x = 24, z = 3, y = 1, size = 9, yaw = 1.5},
	{name = "monster_spectator", x = 12, z = 27, y = 1, size = 8, yaw = 3.1},
	{name = "monster_spectator", x = -25, z = 3, y = 1, size = 10, yaw = -1.5},
}

local function place_arrows(name)
	local def = sim.tracks[name]
	for _, arrow in ipairs(def.arrows) do
		local attempts = 0
		local function load()
			attempts = attempts + 1
			local minp = {x = def.offset + arrow.x - 1, y = 0, z = arrow.z - 1}
			local maxp = {x = def.offset + arrow.x + 1, y = 0, z = arrow.z + 1}
			minetest.emerge_area(minp, maxp, function(_, _, remaining)
				if remaining ~= 0 then return end
				minetest.after(0, function()
					local cells, unloaded, changed = {}, false, false
					for dz = -1, 1 do
						for dx = -1, 1 do
							local pos = {x = def.offset + arrow.x + dx, y = 0, z = arrow.z + dz}
							local node = minetest.get_node_or_nil(pos)
							local target = ("ww_race:arrow_%s_%s_%d_%d")
								:format(arrow.surface, arrow.direction, dx + 1, 1 - dz)
							if not node or node.name == "ignore" then
								unloaded = true
							elseif node.name ~= "ww_race:" .. arrow.surface and node.name ~= target then
								changed = true
							else
								cells[#cells + 1] = {pos = pos, name = target, current = node.name}
							end
						end
					end
					if unloaded then
						if attempts < 5 then
							minetest.after(0.25, load)
						else
							minetest.log("error", "[ww_race] Could not load direction marking on " .. name)
						end
					elseif changed then
						minetest.log("warning", "[ww_race] Skipped direction marking on " .. name
							.. " because the road was changed")
					else
						for _, cell in ipairs(cells) do
							if cell.current ~= cell.name then
								minetest.swap_node(cell.pos, {name = cell.name})
							end
						end
					end
				end)
			end)
		end
		load()
	end
end

local function mark_grass_as_dirt(pos)
	local node = minetest.get_node_or_nil(pos)
	if not node or node.name ~= "ww_race:grass" then return false end
	local key = dirt_key_prefix .. pos.x .. ":" .. pos.z
	dirt_storage:set_string(key, "1")
	minetest.swap_node(pos, {name = "ww_race:dirt"})
	return true
end

local function restore_dirt_mark(pos, key)
	local node = minetest.get_node_or_nil(pos)
	if not node or node.name == "ignore" then return false end
	if node.name == "ww_race:dirt" then
		minetest.swap_node(pos, {name = "ww_race:grass"})
	end
	dirt_storage:set_string(key, "")
	return true
end

local function restore_dirt_marks()
	local groups = {}
	for key, value in pairs(dirt_storage:to_table().fields) do
		local x, z = key:match("^" .. dirt_key_prefix .. "([%-]?%d+):([%-]?%d+)$")
		if value ~= "" and x and z then
			local pos = {x = tonumber(x), y = 0, z = tonumber(z)}
			local block_x, block_z = math.floor(pos.x / 16), math.floor(pos.z / 16)
			local block_key = block_x .. ":" .. block_z
			local group = groups[block_key]
			if not group then
				group = {block_x = block_x, block_z = block_z, marks = {}}
				groups[block_key] = group
			end
			group.marks[#group.marks + 1] = {key = key, pos = pos}
		end
	end

	for _, group in pairs(groups) do
		local minp = {x = group.block_x * 16, y = 0, z = group.block_z * 16}
		local maxp = {x = minp.x + 15, y = 0, z = minp.z + 15}
		local failed = false
		minetest.emerge_area(minp, maxp, function(_, action, remaining)
			if action == minetest.EMERGE_ERRORED then failed = true end
			if remaining ~= 0 then return end
			minetest.after(0, function()
				if failed then
					minetest.log("error", "[ww_race] Could not restore old grass track marks")
					return
				end
				for _, mark in ipairs(group.marks) do
					if not restore_dirt_mark(mark.pos, mark.key) then
						minetest.log("error", "[ww_race] Could not read an old grass track mark")
					end
				end
			end)
		end)
	end
end

minetest.register_on_mods_loaded(restore_dirt_marks)

return {tile = tile, course_tile = course_tile, hill_height = hill_height,
	desert_height = desert_height, surrounding_dinosaurs = surrounding_dinosaurs,
	castle_animals = castle_animals, castle_blocked = castle_blocked,
	monster_lamps = monster_lamps, monster_spectators = monster_spectators,
	restore_dirt_mark = restore_dirt_mark,
	place_arrows = place_arrows, mark_grass_as_dirt = mark_grass_as_dirt}
end
