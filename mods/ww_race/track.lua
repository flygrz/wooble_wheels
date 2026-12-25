return function(sim)
local ids = {}
for _, name in ipairs({"road", "grass", "rail", "marker", "finish", "bridge", "river", "oil",
		"flower_rose", "flower_dandelion_yellow", "flower_geranium", "flower_viola", "flower_tulip",
		"tree", "leaves", "jungle_tree", "jungle_leaves", "earth", "cliff", "trail", "dirt", "dry_grass",
		"sand", "desert_sand", "shrub", "cobble", "stone_brick", "clay_brick",
		"castle_window", "castle_banner", "dark_road", "obsidian", "lava", "mese_lamp",
		"aquarium_water", "aquarium_glass", "aquarium_frame", "coral_cyan", "coral_orange", "coral_pink",
		"coral_green", "parasol_red", "parasol_blue", "farm_soil", "farm_door",
		"farm_roof", "farm_fence", "farm_puddle", "straw_bale", "tractor_red",
		"crop_wheat", "crop_carrot", "crop_pumpkin", "wild_grain", "hay"}) do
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
			elseif sim.on_oil(x, z, sim.tracks.meadow) then
				return ids.oil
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

local function base_scenery(x, y, z, dinosaur, column)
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

-- The volcano and its selva are outside the dinosaur course's inner boundary.
local volcano = {x = 94, z = 24, radius = 15, crater_radius = 4, height = 25}
volcano.base = desert_height(volcano.x, volcano.z)
local selva = {x = volcano.x, z = volcano.z, radius = 30}

local function volcano_column(x, z)
	local dx, dz = x - volcano.x, z - volcano.z
	local distance = math.sqrt(dx * dx + dz * dz)
	if distance > volcano.radius then return nil end
	local base = desert_height(x, z)
	local height
	if distance <= volcano.crater_radius then
		height = volcano.base + volcano.height - 4
	else
		local slope = (distance - volcano.crater_radius)
			/ (volcano.radius - volcano.crater_radius)
		height = math.max(base, volcano.base
			+ math.floor(volcano.height * (1 - slope)))
	end
	return {distance = distance, dx = dx, dz = dz, base = base,
		height = height, crater = distance <= volcano.crater_radius}
end

local function volcano_scenery(x, y, z, column)
	if y > column.height then return air end
	if column.crater then
		if y == column.height then return ids.lava end
		return ids.obsidian
	end
	if y == column.height then
		local stream = (column.dx > 0 and math.abs(column.dz) <= 1)
			or (column.dz > 0 and math.abs(column.dx) <= 1)
		if stream and column.distance > volcano.crater_radius + 1
				and column.distance < volcano.radius - 2 then
			return ids.lava
		end
		return ids.obsidian
	end
	if y >= column.height - 2 then return ids.cliff end
	return ids.obsidian
end

local volcano_vents = {
	{x = volcano.x, z = volcano.z},
	{x = volcano.x + 7, z = volcano.z},
	{x = volcano.x, z = volcano.z + 7},
}
for _, vent in ipairs(volcano_vents) do
	local column = volcano_column(vent.x, vent.z)
	vent.y = column.height + 1
end

local function selva_column(x, z)
	-- Keep the complete ring beyond the inner course boundary.
	if math.abs(x) <= 62 and math.abs(z) <= 54 then return nil end
	local dx, dz = x - selva.x, z - selva.z
	if dx * dx + dz * dz > selva.radius * selva.radius or volcano_column(x, z) then
		return nil
	end
	local spacing = 10
	local tx = math.floor((x + spacing / 2) / spacing) * spacing
	local tz = math.floor((z + spacing / 2) / spacing) * spacing
	local tree_dx, tree_dz = tx - selva.x, tz - selva.z
	local tree_height = desert_height(tx, tz)
	local tree = tree_dx * tree_dx + tree_dz * tree_dz <= selva.radius * selva.radius
		and not volcano_column(tx, tz)
		and (math.abs(tx) > 62 or math.abs(tz) > 54)
		and (tx * 3 + tz * 5) % 7 ~= 0 and tree_height < 18
	return {height = desert_height(x, z), tx = tx, tz = tz,
		tree_height = tree_height, tree = tree}
end

local function selva_scenery(x, y, z, column)
	if y <= column.height then
		if y == column.height then return ids.grass end
		return ids.earth
	end
	if column.tree then
		local dx, dz, dy = math.abs(x - column.tx), math.abs(z - column.tz),
			y - column.tree_height
		if dx == 0 and dz == 0 and dy >= 1 and dy <= 7 then
			return ids.jungle_tree
		elseif dy >= 6 and dy <= 9
				and ((dx <= 3 and dz <= 1) or (dz <= 3 and dx <= 1)) then
			return ids.jungle_leaves
		end
	end
	if y == column.height + 1 and (x * 17 + z * 11) % 13 == 0 then
		if (x + z) % 2 == 0 then return ids.shrub end
		return flowers[(math.abs(x * 31 + z * 17) % #flowers) + 1]
	end
	return air
end

local function scenery(x, y, z, dinosaur, column)
	if dinosaur then
		local volcano_info = volcano_column(x, z)
		if volcano_info then return volcano_scenery(x, y, z, volcano_info) end
		local selva_info = selva_column(x, z)
		if selva_info then return selva_scenery(x, y, z, selva_info) end
	end
	return base_scenery(x, y, z, dinosaur, column)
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

local coral = {ids.coral_cyan, ids.coral_orange, ids.coral_pink, ids.coral_green}
local coral_ids = {}
for _, id in ipairs(coral) do coral_ids[id] = true end

local function coral_height(x, z)
	return 24 + math.abs(x * 13 + z * 7) % 25
end

local function aquapark_blocked(x, z)
	return sim.curve_distance_squared(x, z, sim.tracks.aquapark) > 49
end

local function legacy_aquapark_tile(x, y, z, def, column)
	if math.abs(x) > 66 or math.abs(z) > 62 then
		return base_scenery(x, y, z, true, column)
	end
	local distance = column and column.distance or sim.curve_distance_squared(x, z, def)
	if y < 0 then return ids.sand end
	if y == 0 then
		if distance <= 36 then
			for i, gate in ipairs(def.gates) do
				if x == (gate.axis == "x" and gate.value or x)
					and z == (gate.axis == "z" and gate.value or z)
					and math.abs((gate.other == "x" and x or z) - gate.center) <= 5 then
					return i == #def.gates and ids.finish or ids.marker
				end
			end
			return ids.road
		end
		return ids.sand
	end
	if z >= 16 then
		if distance <= 64 then
			if y == 7 then return ids.aquarium_glass end
			return y > 7 and y <= 14 and ids.aquarium_water or air
		end
		if distance <= 81 and y <= 7 then return ids.aquarium_glass end
		if y <= 14 then
			local cx, cz = math.floor((x + 4) / 9) * 9, math.floor((z + 4) / 9) * 9
			local dx, dz = math.abs(x - cx), math.abs(z - cz)
			if distance > 144 and dx <= 1 and dz <= 1
				and y <= (dx + dz == 0 and 3 or dx + dz == 1 and 2 or 1) then
				return coral[(math.abs(cx / 9 + cz / 9) % #coral) + 1]
			end
			return ids.aquarium_water
		end
		return air
	end
	local cx, cz = math.floor((x + 6) / 12) * 12, math.floor((z + 6) / 12) * 12
	local dx, dz = math.abs(x - cx), math.abs(z - cz)
	if distance > 144 and (cx + cz) % 24 == 0 then
		if dx == 0 and dz == 0 and y <= 3 then return ids.rail end
		if dx <= 2 and dz <= 2 and y == 4 then
			return (cx + cz) % 48 == 0 and ids.parasol_red or ids.parasol_blue
		end
	end
	return air
end

local function aquapark_column(x, z, def)
	if math.abs(x) > 66 or math.abs(z) > 62 then return {distance = math.huge} end
	return {distance = sim.curve_distance_squared(x, z, def)}
end

local function aquapark_tile(x, y, z, def, column)
	local distance = (column or aquapark_column(x, z, def)).distance
	if y < 0 then return ids.sand end
	if y == 0 then
		if distance <= 36 then
			for i, gate in ipairs(def.gates) do
				if x == (gate.axis == "x" and gate.value or x)
					and z == (gate.axis == "z" and gate.value or z)
					and math.abs((gate.other == "x" and x or z) - gate.center) <= 5 then
					return i == #def.gates and ids.finish or ids.marker
				end
			end
			return ids.road
		end
		local cx, cz = math.floor((x + 4) / 9) * 9, math.floor((z + 4) / 9) * 9
		if distance > 144 and math.abs(x - cx) <= 1 and math.abs(z - cz) <= 1 then
			return coral[(math.abs(cx / 9 + cz / 9) % #coral) + 1]
		end
		return ids.sand
	end
	if distance <= 64 then
		if y == 7 then return ids.aquarium_glass end
		return y > 7 and y <= 14 and ids.aquarium_water or air
	end
	if distance <= 81 and y <= 7 then
		return (y == 1 or y == 7) and ids.aquarium_frame or ids.aquarium_glass
	end
	return y <= 14 and ids.aquarium_water or air
end

local farm_buildings = {
	{kind = "farmhouse", x = 0, z = -65, w = 18, d = 14, h = 9},
	{kind = "horse_stable", x = 82, z = -20, w = 20, d = 14, h = 7},
	{kind = "cow_stable", x = -82, z = 20, w = 20, d = 14, h = 7},
	{kind = "chicken_coop", x = 0, z = 65, w = 12, d = 10, h = 5},
}

local farm_corrals = {
	{kind = "horse", x = 82, z = 5, w = 20, d = 14, gate = "south"},
	{kind = "cow", x = -82, z = -5, w = 20, d = 14, gate = "north"},
	{kind = "chicken", x = 0, z = 78, w = 18, d = 8, gate = "south"},
}

local farm_fields = {
	{x = -45, z = 60, w = 24, d = 16, crop = "wheat"},
	{x = 45, z = 60, w = 24, d = 16, crop = "carrot"},
	{x = 0, z = 5, w = 20, d = 12, crop = "pumpkin"},
}

local farm_tractor = {x = 45, z = -65}
-- Twelve bales, evenly spaced around the loop and alternating road edges.
local farm_bales = {
	{x = -20, z = -86}, {x = 27, z = -94}, {x = 79, z = -63},
	{x = 113, z = -21}, {x = 97, z = 39}, {x = 73, z = 78},
	{x = 28, z = 85}, {x = -35, z = 93}, {x = -79, z = 63},
	{x = -113, z = 21}, {x = -97, z = -39}, {x = -73, z = -78},
}
local farm_trees = {
	{x = -125, z = -105}, {x = 125, z = -105},
	{x = -130, z = 105}, {x = 130, z = 105},
	{x = -135, z = 0}, {x = 135, z = 0},
	{x = 0, z = 115}, {x = 0, z = -115},
}

local farm_animals = {}
local function add_farm_animal_group(name, size, points)
	for _, point in ipairs(points) do
		farm_animals[#farm_animals + 1] = {
			name = name, x = point[1], z = point[2], y = 0.5, size = size,
			yaw = point[3] or 0,
		}
	end
end
add_farm_animal_group("horse", 12, {
	{76, 0, 0}, {86, 0, 1.6}, {76, 8, 3.1}, {86, 8, -1.6},
})
add_farm_animal_group("cow", 12, {
	{-86, -8, 0}, {-76, -8, 1.6}, {-86, 0, 3.1}, {-76, 0, -1.6},
})
add_farm_animal_group("chicken", 8, {
	{-6, 76, 0}, {0, 76, 1.6}, {6, 76, 3.1}, {-6, 80, 0},
	{0, 80, 1.6}, {6, 80, 3.1}, {-3, 78, -1.6}, {3, 78, 1.6},
})

local function farm_building_at(x, z)
	for _, building in ipairs(farm_buildings) do
		if math.abs(x - building.x) <= building.w / 2
				and math.abs(z - building.z) <= building.d / 2 then
			return building
		end
	end
	return nil
end

local function farm_field_at(x, z)
	for _, field in ipairs(farm_fields) do
		local dx, dz = x - field.x, z - field.z
		if math.abs(dx) <= field.w / 2 and math.abs(dz) <= field.d / 2 then
			return field, dx, dz
		end
	end
	return nil
end

local function farm_corral_at(x, z)
	for _, corral in ipairs(farm_corrals) do
		local dx, dz = x - corral.x, z - corral.z
		if math.abs(dx) <= corral.w / 2 and math.abs(dz) <= corral.d / 2 then
			return corral, dx, dz
		end
	end
	return nil
end

local function farm_column(x, z, def)
	return {distance = sim.curve_distance_squared(x, z, def)}
end

local function farm_structure(x, y, z)
	local building = farm_building_at(x, z)
	if building then
		local dx, dz = x - building.x, z - building.z
		local hw, hd = building.w / 2, building.d / 2
		if y >= 1 and y <= building.h then
			if math.abs(dx) == hw or math.abs(dz) == hd then
				local door = dz == -hd and ((building.kind == "farmhouse" and math.abs(dx) <= 1)
					or (building.kind ~= "farmhouse" and math.abs(dx) <= 3))
				if door and y <= (building.kind == "farmhouse" and 3 or 4) then
					return ids.farm_door
				end
				if y >= 3 and y <= 4 and ((math.abs(dx) == hw and z % 4 == 0)
						or (math.abs(dz) == hd and x % 4 == 0)) then
					return ids.castle_window
				end
				return building.kind == "farmhouse" and ids.clay_brick or ids.bridge
			end
			if building.kind ~= "farmhouse" and y == 1 and (x + z) % 7 == 0 then
				return ids.hay
			end
			return air
		end
		if y > building.h and y <= building.h + 4
				and math.abs(dx) <= hw + 1 and math.abs(dz) <= hd + 1 then
			local roof_y = building.h + 1 + math.floor((hw - math.abs(dx)) / 3)
			if y == building.h + 1 or y == roof_y then return ids.farm_roof end
			return air
		end
	end

	local tx, tz = x - farm_tractor.x, z - farm_tractor.z
	if math.abs(tx) <= 4 and math.abs(tz) <= 3 and y >= 1 and y <= 5 then
		if (math.abs(tx) >= 3 and math.abs(tz) >= 2 and y <= 2) then
			return ids.obsidian
		end
		if y == 1 and math.abs(tx) <= 2 and math.abs(tz) <= 2 then return ids.farm_door end
		if y == 2 and math.abs(tx) <= 2 and math.abs(tz) <= 2 then return ids.tractor_red end
		if y >= 3 and y <= 4 and math.abs(tx) <= 1 and math.abs(tz) <= 1 then
			if y == 4 or math.abs(tx) == 1 or math.abs(tz) == 1 then return ids.castle_window end
		end
		if y == 5 and math.abs(tx) <= 2 and math.abs(tz) <= 2 then return ids.farm_roof end
		if tx == 2 and tz == -2 and y == 3 then return ids.obsidian end
		return air
	end

	for _, tree in ipairs(farm_trees) do
		local dx, dz = math.abs(x - tree.x), math.abs(z - tree.z)
		if dx == 0 and dz == 0 and y >= 1 and y <= 5 then return ids.tree end
		if dx <= 2 and dz <= 2 and y >= 4 and y <= 7
				and dx + dz + math.abs(y - 5) <= 5 then return ids.leaves end
	end
	return nil
end

local function farm_forest_tile(x, y, z, distance)
	if x > -120 or math.abs(z) > 108 or distance <= 81 then return nil end
	local tx, tz = math.floor(x / 12 + 0.5) * 12, math.floor(z / 12 + 0.5) * 12
	local dx, dz = math.abs(x - tx), math.abs(z - tz)
	local height = 5 + (math.abs(tx * 3 + tz * 5) % 4)
	if dx == 0 and dz == 0 and y >= 1 and y <= height then return ids.tree end
	if dx <= 2 and dz <= 2 and y >= height - 2 and y <= height + 2
			and dx + dz + math.abs(y - height) <= 4 then return ids.leaves end
	if y == 1 and (x * 17 + z * 11) % 37 == 0 then return ids.shrub end
	return nil
end

local function farm_bale_blocked(x, z)
	for _, bale in ipairs(farm_bales) do
		local dx, dz = x - bale.x, z - bale.z
		if dx * dx + dz * dz <= 1.44 then return true end
	end
	return false
end

local function farm_blocked(x, z)
	for _, building in ipairs(farm_buildings) do
		if math.abs(x - building.x) <= building.w / 2 + 1.1
				and math.abs(z - building.z) <= building.d / 2 + 1.1 then return true end
	end
	return math.abs(x - farm_tractor.x) <= 5 and math.abs(z - farm_tractor.z) <= 4
end

local function farm_wild_plant_at(x, y, z)
	local gx, gz = math.floor(x / 12 + 0.5) * 12, math.floor(z / 12 + 0.5) * 12
	local dx, dz = math.abs(x - gx), math.abs(z - gz)
	local patch = math.abs(gx * 31 + gz * 17) % 5
	if patch < 2 and dx <= 2 and dz <= 2 then
		if y == 1 or (y == 2 and (dx + dz) % 2 == 0) then return ids.wild_grain end
	end
	if y == 1 and (x * 17 + z * 11) % 31 == 0 then return ids.shrub end
	return nil
end

local function farm_tile(x, y, z, def, column, legacy)
	local distance = (column or farm_column(x, z, def)).distance
	if y < 0 then return ids.earth end
	if y == 0 then
		if distance <= 36 then
			for i, gate in ipairs(def.gates) do
				if x == (gate.axis == "x" and gate.value or x)
						and z == (gate.axis == "z" and gate.value or z)
						and math.abs((gate.other == "x" and x or z) - gate.center) <= 5 then
					return i == #def.gates and ids.finish or ids.marker
				end
			end
			if not legacy and sim.on_water(x, z, def) then return ids.farm_puddle end
			return ids.trail
		end
		if not legacy then
			if farm_building_at(x, z) then return ids.cobble end
			if farm_corral_at(x, z) then return ids.grass end
			if farm_field_at(x, z) then return ids.farm_soil end
			if math.abs(x - farm_tractor.x) <= 4 and math.abs(z - farm_tractor.z) <= 3 then
				return ids.farm_soil
			end
		end
		return ids.grass
	end
	if legacy then return air end
	local structure = farm_structure(x, y, z)
	if structure ~= nil then return structure end
	local forest = farm_forest_tile(x, y, z, distance)
	if forest ~= nil then return forest end
	if y == 1 then
		for _, bale in ipairs(farm_bales) do
			if x == bale.x and z == bale.z then return ids.straw_bale end
		end
	end
	local corral, corral_dx, corral_dz = farm_corral_at(x, z)
	if corral and y == 1 then
		local border = math.abs(corral_dx) == corral.w / 2 or math.abs(corral_dz) == corral.d / 2
		local gate_side = (corral.gate == "south" and corral_dz == -corral.d / 2)
			or (corral.gate == "north" and corral_dz == corral.d / 2)
		if border and not (gate_side and math.abs(corral_dx) <= 2) then
			return ids.farm_fence
		end
	end
	local field, dx, dz = farm_field_at(x, z)
	if field and y >= 1 and y <= 2 then
		local border = math.abs(dx) == field.w / 2 or math.abs(dz) == field.d / 2
		if y == 1 and border and (x + z) % 4 ~= 0 then return ids.farm_fence end
		if not border then
			if field.crop == "pumpkin" then
				if y == 1 and dx % 3 == 0 and dz % 3 == 0 then return ids.crop_pumpkin end
				if (dx + dz) % 2 == 0 then return ids.crop_carrot end
			elseif dz % 2 == 0 then
				return ids["crop_" .. field.crop]
			end
		end
	end
	if y == 1 and distance > 36 and ((math.abs(x) == 118 and math.abs(z) <= 94)
			or (math.abs(z) == 94 and math.abs(x) <= 118)) and (x + z) % 4 ~= 0 then
		return ids.rail
	end
	if y >= 1 and y <= 2 and distance > 49 and not corral and not field
			and x > -120 and math.abs(x) < 118 and math.abs(z) < 94 then
		local wild = farm_wild_plant_at(x, y, z)
		if wild then return wild end
	end
	return air
end

local function course_tile(x, y, z, name, column)
	local def = sim.tracks[name]
	if name == "farm" then return farm_tile(x, y, z, def, column) end
	if name == "aquapark" then return aquapark_tile(x, y, z, def, column) end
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

-- The pre-volcano Dinosaur Valley terrain, used only by the migration below.
local function legacy_dinosaur_tile(x, y, z, def, column)
	if math.abs(x) > 62 or math.abs(z) > 54 then
		return base_scenery(x, y, z, true, column)
	end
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
	end
	return air
end

minetest.register_on_generated(function(minp, maxp)
	if maxp.y < -2 or minp.y > 36 then return end
	for name, def in pairs(sim.tracks) do
		local bound_x, bound_z = def.bounds_x or 112, def.bounds_z or 112
		if maxp.z >= -bound_z and minp.z <= bound_z
				and maxp.x >= def.offset - bound_x and minp.x <= def.offset + bound_x then
			local vm, emin, emax = minetest.get_mapgen_object("voxelmanip")
			local area = VoxelArea:new({MinEdge = emin, MaxEdge = emax})
			local data = vm:get_data()
			local param2 = name == "aquapark" and vm:get_param2_data()
			for z = math.max(minp.z, -bound_z), math.min(maxp.z, bound_z) do
				for x = math.max(minp.x, def.offset - bound_x), math.min(maxp.x, def.offset + bound_x) do
					local local_x = x - def.offset
					local column
					local dinosaur, castle, monster = name == "dinosaur", name == "castle", name == "monster"
					if name == "aquapark" then
						column = aquapark_column(local_x, z, def)
					elseif name == "farm" then
						column = farm_column(local_x, z, def)
					elseif math.abs(local_x) > (monster and 66 or (dinosaur or castle) and 62 or 45)
						or math.abs(z) > (monster and 62 or castle and 57 or dinosaur and 54 or 40) then
						column = monster and monster_height(local_x, z)
							or castle and castle_column(local_x, z)
							or scenery_column(local_x, z, dinosaur)
					end
					for y = math.max(minp.y, -2), math.min(maxp.y, 36) do
						local index = area:index(x, y, z)
						local id = course_tile(local_x, y, z, name, column)
						data[index] = id
						if param2 then
							param2[index] = y == 0 and coral_ids[id] and coral_height(local_x, z) or 0
						end
					end
				end
			end
			vm:set_data(data)
			if param2 then vm:set_param2_data(param2) end
			vm:calc_lighting()
			vm:write_to_map()
		end
	end
end)

local aquapark_migrations, migration_seen = {}, {}
local migration_storage = minetest.get_mod_storage()
minetest.register_lbm({
	label = "Upgrade existing Aquapark Reef terrain",
	name = "ww_race:upgrade_aquapark_v2",
	nodenames = {"ww_race:sand", "ww_race:desert_sand", "ww_race:cliff",
		"ww_race:road", "ww_race:marker", "ww_race:finish"},
	run_at_every_load = true,
	action = function(pos)
		local offset = sim.tracks.aquapark.offset
		if pos.y ~= 0 or math.abs(pos.x - offset) > 112 or math.abs(pos.z) > 112 then return end
		local bx, bz = math.floor(pos.x / 16), math.floor(pos.z / 16)
		local key = ("aquapark_v2:%d:%d"):format(bx, bz)
		if migration_seen[key] then return end
		migration_seen[key] = true
		if migration_storage:get_int(key) == 0 then
			aquapark_migrations[#aquapark_migrations + 1] = {bx = bx, bz = bz, key = key}
		end
	end,
})

local function upgrade_aquapark(job, minp, maxp)
	local def = sim.tracks.aquapark
	local vm = VoxelManip()
	local emin, emax = vm:read_from_map(minp, maxp)
	local area = VoxelArea:new({MinEdge = emin, MaxEdge = emax})
	local data, param2 = vm:get_data(), vm:get_param2_data()
	local changed = false
	for z = minp.z, maxp.z do
		for x = minp.x, maxp.x do
			local local_x = x - def.offset
			local column = aquapark_column(local_x, z, def)
			local old_column = (math.abs(local_x) > 66 or math.abs(z) > 62)
				and scenery_column(local_x, z, true) or column
			for y = minp.y, maxp.y do
				local index = area:index(x, y, z)
				if param2[index] == 0
					and data[index] == legacy_aquapark_tile(local_x, y, z, def, old_column) then
					local replacement = aquapark_tile(local_x, y, z, def, column)
					if replacement ~= data[index] then
						data[index] = replacement
						param2[index] = y == 0 and coral_ids[replacement] and coral_height(local_x, z) or 0
						changed = true
					end
				end
			end
		end
	end
	if changed then
		vm:set_data(data)
		vm:set_param2_data(param2)
		vm:write_to_map()
	end
	vm:close()
	migration_storage:set_int(job.key, 1)
end

minetest.register_globalstep(function()
	local job = table.remove(aquapark_migrations, 1)
	if not job then return end
	local offset = sim.tracks.aquapark.offset
	local minp = {x = math.max(job.bx * 16, offset - 112), y = -2, z = math.max(job.bz * 16, -112)}
	local maxp = {x = math.min(job.bx * 16 + 15, offset + 112), y = 36, z = math.min(job.bz * 16 + 15, 112)}
	upgrade_aquapark(job, minp, maxp)
end)

-- Upgrade farm chunks generated before the later scenery and hazard additions.
-- Only original terrain is replaced; nodes changed by players are preserved.
local farm_migrations, farm_migration_seen = {}, {}
local farm_migration_storage = minetest.get_mod_storage()
minetest.register_lbm({
	label = "Upgrade existing Farm Finale terrain",
	name = "ww_race:upgrade_farm_v1",
	nodenames = {"ww_race:trail", "ww_race:road", "ww_race:grass", "ww_race:dirt",
		"ww_race:farm_soil", "ww_race:cobble", "ww_race:earth", "ww_race:sand"},
	run_at_every_load = true,
	action = function(pos)
		local offset = sim.tracks.farm.offset
		if pos.y ~= 0 or math.abs(pos.x - offset) > 150 or math.abs(pos.z) > 130 then
			return
		end
		local bx, bz = math.floor(pos.x / 16), math.floor(pos.z / 16)
		local key = ("farm_v1:%d:%d"):format(bx, bz)
		if farm_migration_seen[key] then return end
		farm_migration_seen[key] = true
		if farm_migration_storage:get_int(key) == 0 then
			-- Recently loaded blocks are upgraded first, so nearby racing terrain improves immediately.
			table.insert(farm_migrations, 1, {bx = bx, bz = bz, key = key})
		end
	end,
})

local function upgrade_farm(job, minp, maxp)
	local def = sim.tracks.farm
	local vm = VoxelManip()
	local emin, emax = vm:read_from_map(minp, maxp)
	local area = VoxelArea:new({MinEdge = emin, MaxEdge = emax})
	local data = vm:get_data()
	local changed = false
	for z = minp.z, maxp.z do
		for x = minp.x, maxp.x do
			local local_x = x - def.offset
			local column = farm_column(local_x, z, def)
			for y = minp.y, maxp.y do
				local index = area:index(x, y, z)
				if data[index] == farm_tile(local_x, y, z, def, column, true) then
					local replacement = farm_tile(local_x, y, z, def, column, false)
					if replacement ~= data[index] then
						data[index] = replacement
						changed = true
					end
				end
			end
		end
	end
	if changed then
		vm:set_data(data)
		vm:write_to_map()
	end
	vm:close()
	farm_migration_storage:set_int(job.key, 1)
end

minetest.register_globalstep(function()
	local job = table.remove(farm_migrations, 1)
	if not job then return end
	local offset = sim.tracks.farm.offset
	local minp = {x = math.max(job.bx * 16, offset - 150), y = -2, z = math.max(job.bz * 16, -130)}
	local maxp = {x = math.min(job.bx * 16 + 15, offset + 150), y = 16,
		z = math.min(job.bz * 16 + 15, 130)}
	upgrade_farm(job, minp, maxp)
end)

-- Upgrade old Dinosaur Valley chunks without overwriting player changes.
local dinosaur_migrations, dinosaur_migration_seen = {}, {}
local dinosaur_migration_storage = minetest.get_mod_storage()
minetest.register_lbm({
	label = "Upgrade existing Dinosaur Valley terrain",
	name = "ww_race:upgrade_dinosaur_v1",
	nodenames = {"ww_race:sand", "ww_race:desert_sand", "ww_race:cliff",
		"ww_race:trail", "ww_race:road", "ww_race:marker", "ww_race:finish",
		"ww_race:grass", "ww_race:earth", "ww_race:dirt"},
	run_at_every_load = true,
	action = function(pos)
		local def = sim.tracks.dinosaur
		if pos.y ~= 0 or math.abs(pos.x - def.offset) > (def.bounds_x or 112)
				or math.abs(pos.z) > (def.bounds_z or 112) then return end
		local bx, bz = math.floor(pos.x / 16), math.floor(pos.z / 16)
		local key = ("dinosaur_v1:%d:%d"):format(bx, bz)
		if dinosaur_migration_seen[key] then return end
		dinosaur_migration_seen[key] = true
		if dinosaur_migration_storage:get_int(key) == 0 then
			table.insert(dinosaur_migrations, 1, {bx = bx, bz = bz, key = key})
		end
	end,
})

local function upgrade_dinosaur(job, minp, maxp)
	local def = sim.tracks.dinosaur
	local vm = VoxelManip()
	local emin, emax = vm:read_from_map(minp, maxp)
	local area = VoxelArea:new({MinEdge = emin, MaxEdge = emax})
	local data = vm:get_data()
	local changed = false
	for z = minp.z, maxp.z do
		for x = minp.x, maxp.x do
			local local_x = x - def.offset
			local column
			if math.abs(local_x) > 62 or math.abs(z) > 54 then
				column = scenery_column(local_x, z, true)
			end
			for y = minp.y, maxp.y do
				local index = area:index(x, y, z)
				if data[index] == legacy_dinosaur_tile(local_x, y, z, def, column) then
					local replacement = course_tile(local_x, y, z, "dinosaur", column)
					if replacement ~= data[index] then
						data[index] = replacement
						changed = true
					end
				end
			end
		end
	end
	if changed then
		vm:set_data(data)
		vm:write_to_map()
	end
	vm:close()
	dinosaur_migration_storage:set_int(job.key, 1)
end

minetest.register_globalstep(function()
	local job = table.remove(dinosaur_migrations, 1)
	if not job then return end
	local def = sim.tracks.dinosaur
	local bound_x, bound_z = def.bounds_x or 112, def.bounds_z or 112
	local minp = {x = math.max(job.bx * 16, def.offset - bound_x), y = -2,
		z = math.max(job.bz * 16, -bound_z)}
	local maxp = {x = math.min(job.bx * 16 + 15, def.offset + bound_x), y = 36,
		z = math.min(job.bz * 16 + 15, bound_z)}
	upgrade_dinosaur(job, minp, maxp)
end)

local surrounding_dinosaurs = {
	{name = "brontosaurus", x = -5, z = -66, size = 100, yaw = 0},
	{name = "triceratops", x = 70, z = -10, size = 95, yaw = 1.6},
	{name = "trex", x = 10, z = 66, size = 110, yaw = 3.1},
	{name = "brontosaurus", x = -69, z = 8, size = 100, yaw = -1.5},
}
for _, dinosaur in ipairs(surrounding_dinosaurs) do
	dinosaur.y = desert_height(dinosaur.x, dinosaur.z) + 0.5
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

local aquapark_fish = {}
local fish_species = {"clownfish", "blue_tang", "angelfish"}
local aquapark_curve = sim.tracks.aquapark.curve
for i = 1, #aquapark_curve, 10 do
	local point, next_point = aquapark_curve[i], aquapark_curve[i % #aquapark_curve + 1]
	local dx, dz = next_point.x - point.x, next_point.z - point.z
	local length = math.sqrt(dx * dx + dz * dz)
	for _, side in ipairs({-1, 1}) do
		local x = math.floor(point.x - side * dz / length * 13 + 0.5)
		local z = math.floor(point.z + side * dx / length * 13 + 0.5)
		if sim.curve_distance_squared(x, z, sim.tracks.aquapark) > 144 then
			aquapark_fish[#aquapark_fish + 1] = {
				name = fish_species[(#aquapark_fish % #fish_species) + 1],
				x = x, z = z, y = 4 + (#aquapark_fish % 3), size = 45,
				yaw = math.atan2(-dx, dz),
			}
		end
	end
end

local function place_arrows(name)
	local def = sim.tracks[name]
	for _, arrow in ipairs(def.arrows) do
		local attempts = 0
		local function load()
			attempts = attempts + 1
			local minp = {x = def.offset + arrow.x - 1, y = 0, z = arrow.z - 1}
			local maxp = {x = def.offset + arrow.x + 1, y = 1, z = arrow.z + 1}
			minetest.emerge_area(minp, maxp, function(_, _, remaining)
				if remaining ~= 0 then return end
				minetest.after(0, function()
					local cells, unloaded, changed = {}, false, false
					local surface = "ww_race:" .. arrow.surface
					local marker_name = "ww_race:direction_arrow_" .. arrow.direction
					local marker_pos = {x = def.offset + arrow.x, y = 1, z = arrow.z}
					for dz = -1, 1 do
						for dx = -1, 1 do
							local pos = {x = def.offset + arrow.x + dx, y = 0, z = arrow.z + dz}
							local node = minetest.get_node_or_nil(pos)
							local legacy = ("ww_race:arrow_%s_%s_%d_%d")
								:format(arrow.surface, arrow.direction, dx + 1, 1 - dz)
							if not node or node.name == "ignore" then
								unloaded = true
							elseif node.name ~= surface and node.name ~= legacy then
								changed = true
							else
								cells[#cells + 1] = {pos = pos, current = node.name}
							end
						end
					end
					local marker = minetest.get_node_or_nil(marker_pos)
					if not marker or marker.name == "ignore" then
						unloaded = true
					elseif marker.name ~= "air" and marker.name ~= marker_name then
						changed = true
					end
					if unloaded then
						if attempts < 5 then
							minetest.after(0.25, load)
						else
							minetest.log("error", "[ww_race] Could not load direction marking on " .. name)
						end
					elseif changed then
						minetest.log("warning", "[ww_race] Skipped direction marking on " .. name
							.. " because the road or space above it was changed")
					else
						for _, cell in ipairs(cells) do
							if cell.current ~= surface then
								minetest.swap_node(cell.pos, {name = surface})
							end
						end
						if marker.name ~= marker_name then
							minetest.swap_node(marker_pos, {name = marker_name})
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
	minetest.swap_node(pos, {name = "ww_race:dirt"})
	return true
end

local function restore_dirt_mark(pos, node)
	node = node or minetest.get_node_or_nil(pos)
	if not node or node.name ~= "ww_race:dirt" then return false end
	minetest.swap_node(pos, {name = "ww_race:grass"})
	return true
end

minetest.register_lbm({
	label = "Restore grass under old kart tracks",
	name = "ww_race:restore_dirt_track_marks",
	nodenames = {"ww_race:dirt"},
	run_at_every_load = true,
	action = restore_dirt_mark,
})

return {tile = tile, course_tile = course_tile, hill_height = hill_height,
	desert_height = desert_height, surrounding_dinosaurs = surrounding_dinosaurs,
	volcano = volcano, volcano_vents = volcano_vents, selva = selva,
	castle_animals = castle_animals, castle_blocked = castle_blocked,
	monster_lamps = monster_lamps, monster_spectators = monster_spectators,
	aquapark_fish = aquapark_fish, aquapark_blocked = aquapark_blocked,
	farm_buildings = farm_buildings, farm_fields = farm_fields, farm_corrals = farm_corrals,
	farm_tractor = farm_tractor, farm_animals = farm_animals, farm_bales = farm_bales,
	farm_blocked = farm_blocked, farm_bale_blocked = farm_bale_blocked,
	restore_dirt_mark = restore_dirt_mark,
	place_arrows = place_arrows, mark_grass_as_dirt = mark_grass_as_dirt}
end
