return function(track, sim)
	local function expect(x, y, z, name)
		assert(minetest.get_name_from_content_id(track.tile(x, y, z)) == name,
			("unexpected track node at %d,%d,%d"):format(x, y, z))
	end
	local east_arrow = minetest.registered_nodes["ww_race:direction_arrow_east"].tiles[1].name
	local west_arrow = minetest.registered_nodes["ww_race:direction_arrow_west"].tiles[1].name
	assert(east_arrow == "ww_direction_arrow.png^[transformFX"
		and west_arrow == "ww_direction_arrow.png",
		"direction arrow textures do not match their track direction")
	for _, z in ipairs({-22, 22}) do
		expect(3, 0, z, "ww_race:bridge")
		expect(3, -1, z, "ww_race:river")
		assert(sim.on_road(3, z) and not sim.on_water(3, z), "bridge is not full-speed road")
	end
	expect(0, 0, -22, "ww_race:finish")
	expect(14, 0, -22, "ww_race:oil")
	expect(0, 0, 0, "air")
	expect(0, -1, 0, "ww_race:river")
	assert(sim.on_water(0, 0), "river is not a slow surface")
	expect(0, 1, -16, "ww_race:rail")
	assert(minetest.get_name_from_content_id(track.tile(-10, 1, -5)):find("ww_race:flower_", 1, true),
		"flower meadow missing")
	local function course(name, x, y, z, expected)
		assert(minetest.get_name_from_content_id(track.course_tile(x, y, z, name)) == expected,
			name .. " incorrect terrain at " .. x .. "," .. y .. "," .. z)
	end
	course("meadow", 3, 0, -22, "ww_race:bridge")
	course("meadow", 14, 0, -22, "ww_race:oil")
	course("dinosaur", -5, 0, -35, "ww_race:trail")
	course("dinosaur", 0, 0, -35, "ww_race:finish")
	course("dinosaur", 18, 0, -34, "ww_race:marker")
	course("dinosaur", 0, 0, 0, "ww_race:sand")
	course("dinosaur", 44, 0, -16, "ww_race:trail")
	course("dinosaur", 40, 0, 0, "ww_race:marker")
	course("castle", -5, 0, -40, "ww_race:cobble")
	course("castle", 0, 0, -40, "ww_race:finish")
	course("castle", 18, 0, -39, "ww_race:marker")
	course("castle", 9, 12, 0, "ww_race:stone_brick")
	course("castle", 19, 16, 19, "ww_race:stone_brick")
	course("castle", 54, 2, 0, "ww_race:cobble")
	course("castle", -80, 5, -81, "ww_race:stone_brick")
	course("castle", 80, 5, -3, "ww_race:stone_brick")
	course("castle", 80, 7, -3, "ww_race:castle_window")
	course("castle", 78, 12, 0, "ww_race:clay_brick")
	course("monster", -5, 0, -42, "ww_race:dark_road")
	course("monster", 0, 0, -42, "ww_race:finish")
	course("monster", 0, -1, -42, "ww_race:lava")
	course("monster", 0, 0, 0, "ww_race:lava")
	course("monster", 80, 0, 80, "ww_race:obsidian")
	course("aquapark", -5, 0, -42, "ww_race:road")
	course("aquapark", 0, 0, -42, "ww_race:finish")
	course("aquapark", 18, 0, -41, "ww_race:marker")
	course("aquapark", 7, 0, 42, "ww_race:road")
	for y = 1, 6 do course("aquapark", 7, y, 42, "air") end
	course("aquapark", 7, 7, 42, "ww_race:aquarium_glass")
	course("aquapark", 7, 8, 42, "ww_race:aquarium_water")
	course("aquapark", 7, 14, 42, "ww_race:aquarium_water")
	course("aquapark", 7, 15, 42, "air")
	course("aquapark", 7, 3, 51, "ww_race:aquarium_glass")
	course("aquapark", 7, 4, 54, "ww_race:aquarium_water")
	course("aquapark", 0, 0, 27, "ww_race:coral_green")
	course("aquapark", 0, 1, 27, "ww_race:aquarium_water")
	course("aquapark", 44, 7, 15, "ww_race:aquarium_glass")
	course("aquapark", 44, 7, 16, "ww_race:aquarium_glass")
	local water = minetest.registered_nodes["ww_race:aquarium_water"]
	assert(water.drawtype == "liquid" and water.liquidtype == "source"
		and water.liquid_alternative_source == "ww_race:aquarium_water"
		and water.liquid_alternative_flowing == "ww_race:aquarium_water" and water.liquid_range == 0
		and water.groups.water and water.groups.liquid, "aquarium water is not stationary source water")
	assert(minetest.registered_nodes["ww_race:aquarium_glass"].drawtype == "glasslike",
		"aquarium glass has obstructive block frames")
	for _, color in ipairs({"cyan", "orange", "pink", "green"}) do
		local plant = minetest.registered_nodes["ww_race:coral_" .. color]
		assert(plant.drawtype == "plantlike_rooted" and plant.paramtype2 == "leveled",
			"coral does not grow inside the surrounding water")
	end
	for _, point in ipairs(sim.tracks.aquapark.curve) do
		local x, z = math.floor(point.x + 0.5), math.floor(point.z + 0.5)
		for y = 1, 6 do course("aquapark", x, y, z, "air") end
		course("aquapark", x, 7, z, "ww_race:aquarium_glass")
		course("aquapark", x, 8, z, "ww_race:aquarium_water")
		course("aquapark", x, 14, z, "ww_race:aquarium_water")
		assert(not track.aquapark_blocked(x, z), "aquarium collision blocks the track")
	end
	assert(not track.aquapark_blocked(7, 42) and track.aquapark_blocked(7, 51)
		and track.aquapark_blocked(7, 15) and track.aquapark_blocked(7, -29),
		"aquarium collision boundaries are incorrect")
	local fish_species = {}
	for _, fish in ipairs(track.aquapark_fish) do
		fish_species[fish.name] = true
		for dx = -1, 1 do
			for dz = -1, 1 do
				course("aquapark", fish.x + dx, fish.y, fish.z + dz, "ww_race:aquarium_water")
			end
		end
		local entity = minetest.registered_entities["ww_race:" .. fish.name]
		assert(entity and entity.on_step, "aquarium fish is not registered or cannot swim")
	end
	assert(fish_species.clownfish and fish_species.blue_tang and fish_species.angelfish,
		"aquarium fish varieties missing")
	for i, point in ipairs(sim.tracks.aquapark.curve) do
		local next_point = sim.tracks.aquapark.curve[i % #sim.tracks.aquapark.curve + 1]
		local dx, dz = next_point.x - point.x, next_point.z - point.z
		local left, right = false, false
		for _, fish in ipairs(track.aquapark_fish) do
			local fx, fz = fish.x - point.x, fish.z - point.z
			if fx * fx + fz * fz < 30 * 30 then
				left = left or dx * fz - dz * fx > 0
				right = right or dx * fz - dz * fx < 0
			end
		end
		assert(left and right, "fish are not visible on both sides of the whole loop")
	end
	local function curve_length(def)
		local total = 0
		for i, point in ipairs(def.curve) do
			local next_point = def.curve[i % #def.curve + 1]
			total = total + math.sqrt((next_point.x - point.x) ^ 2 + (next_point.z - point.z) ^ 2)
		end
		return total
	end
	local farm_length = curve_length(sim.tracks.farm)
	local other_length, other_count = 0, 0
	for name, def in pairs(sim.tracks) do
		if name ~= "farm" and def.curve then
			other_length = other_length + curve_length(def)
			other_count = other_count + 1
		end
	end
	local average_length = other_length / other_count
	assert(farm_length >= average_length * 1.8 and farm_length <= average_length * 2.2,
		"farm finale is not approximately twice the other track lengths")
	course("farm", -5, 0, -90, "ww_race:trail")
	course("farm", 0, 0, -90, "ww_race:finish")
	course("farm", 35, 0, -88, "ww_race:marker")
	course("farm", 0, 0, -65, "ww_race:cobble")
	course("farm", 0, 1, -72, "ww_race:farm_door")
	course("farm", 82, 1, -27, "ww_race:farm_door")
	course("farm", -82, 1, 13, "ww_race:farm_door")
	course("farm", 0, 1, 60, "ww_race:farm_door")
	course("farm", 45, 2, -65, "ww_race:tractor_red")
	course("farm", 48, 1, -63, "ww_race:obsidian")
	local farm_crops, crop_count = {}, 0
	for _, field in ipairs(track.farm_fields) do
		course("farm", field.x, 0, field.z, "ww_race:farm_soil")
		for y = 1, 2 do
			for x = field.x - field.w / 2, field.x + field.w / 2 do
				for z = field.z - field.d / 2, field.z + field.d / 2 do
					local name = minetest.get_name_from_content_id(track.course_tile(x, y, z, "farm"))
					if name:find("ww_race:crop_", 1, true) then
						farm_crops[name] = true
						crop_count = crop_count + 1
					end
				end
			end
		end
	end
	assert(farm_crops["ww_race:crop_wheat"] and farm_crops["ww_race:crop_carrot"]
		and farm_crops["ww_race:crop_pumpkin"], "farm crop varieties missing")
	assert(crop_count >= 200, "farm fields are too sparse")
	for _, corral in ipairs(track.farm_corrals) do
		course("farm", corral.x, 1, corral.z, "air")
		course("farm", corral.x - corral.w / 2, 1, corral.z - corral.d / 2, "ww_race:farm_fence")
		local animals = 0
		for _, animal in ipairs(track.farm_animals) do
			if math.abs(animal.x - corral.x) <= corral.w / 2
					and math.abs(animal.z - corral.z) <= corral.d / 2 then
				animals = animals + 1
			end
		end
		assert(animals >= 4, corral.kind .. " corral needs a visible herd")
	end
	assert(#track.farm_animals >= 16, "farm herd is too small")
	for _, patch in ipairs(sim.tracks.farm.puddles) do
		course("farm", patch.x, 0, patch.z, "ww_race:farm_puddle")
	end
	assert(#track.farm_bales == 12, "farm should have twelve straw bales")
	local bale_quadrants, minimum_bale_spacing = {}, math.huge
	for i, bale in ipairs(track.farm_bales) do
		assert(sim.on_road(bale.x, bale.z, sim.tracks.farm), "straw bale is off the road")
		assert(track.farm_bale_blocked(bale.x, bale.z), "straw bale has no collision")
		course("farm", bale.x, 1, bale.z, "ww_race:straw_bale")
		bale_quadrants[(bale.x < 0 and 2 or 1) + (bale.z < 0 and 0 or 2)] = true
		for j = i + 1, #track.farm_bales do
			local other = track.farm_bales[j]
			minimum_bale_spacing = math.min(minimum_bale_spacing,
				math.sqrt((other.x - bale.x) ^ 2 + (other.z - bale.z) ^ 2))
		end
	end
	local quadrant_count = 0
	for _ in pairs(bale_quadrants) do quadrant_count = quadrant_count + 1 end
	assert(quadrant_count == 4 and minimum_bale_spacing >= 30,
		"straw bales are clustered instead of distributed around the track")
	course("farm", -120, 1, 0, "ww_race:tree")
	course("farm", -122, 4, 0, "ww_race:leaves")
	local wild_grain = 0
	for x = -110, 110, 2 do
		for z = -90, 90, 2 do
			local column = {distance = sim.curve_distance_squared(x, z, sim.tracks.farm)}
			for y = 1, 2 do
				local name = minetest.get_name_from_content_id(track.course_tile(x, y, z, "farm", column))
				if name == "ww_race:wild_grain" then
					wild_grain = wild_grain + 1
					assert(column.distance > 36, "wild grain grew on the road")
				end
			end
		end
	end
	assert(wild_grain > 100, "open grass needs more wild grain")
	for _, building in ipairs(track.farm_buildings) do
		assert(not sim.on_road(building.x, building.z, sim.tracks.farm),
			"farm building overlaps the road")
		assert(track.farm_blocked(building.x, building.z), "farm building has no collision")
	end
	for _, point in ipairs(sim.tracks.farm.curve) do
		local x, z = math.floor(point.x + 0.5), math.floor(point.z + 0.5)
		assert(not track.farm_blocked(x, z), "farm collision blocks the road")
		for y = 1, 3 do course("farm", x, y, z, "air") end
	end
	local farm_species = {}
	for _, animal in ipairs(track.farm_animals) do
		farm_species[animal.name] = true
		assert(not sim.on_road(animal.x, animal.z, sim.tracks.farm), "farm animal is on the road")
		local entity = minetest.registered_entities["ww_race:" .. animal.name]
		assert(entity and entity.initial_properties.visual == "mesh", "farm animal is not a mesh")
	end
	assert(farm_species.horse and farm_species.cow and farm_species.chicken,
		"farm animal varieties missing")
	for _, lamp in ipairs(track.monster_lamps) do
		course("monster", lamp.x, 3, lamp.z, "ww_race:stone_brick")
		course("monster", lamp.x, 4, lamp.z, "ww_race:mese_lamp")
		for dx = -1, 1 do
			for dz = -1, 1 do
				assert(not sim.on_road(lamp.x + dx, lamp.z + dz, sim.tracks.monster),
					"monster lamp too close to the road")
			end
		end
	end
	for _, monster in ipairs(track.monster_spectators) do
		assert(not sim.on_road(monster.x, monster.z, sim.tracks.monster), "monster is on the road")
		course("monster", monster.x, 0, monster.z, "ww_race:obsidian")
		for y = 1, 3 do course("monster", monster.x, y, monster.z, "air") end
	end
	for x = -52, 52 do
		for z = -49, 49 do
			if sim.on_road(x, z, sim.tracks.castle) then
				for y = 1, 3 do course("castle", x, y, z, "air") end
				assert(not track.castle_blocked(x, z), "castle wall collision blocks the road")
			end
		end
	end
	for name, def in pairs(sim.tracks) do
		assert(#def.arrows == 2, name .. " needs two direction markings")
		for _, arrow in ipairs(def.arrows) do
			for dz = -1, 1 do
				for dx = -1, 1 do
					course(name, arrow.x + dx, 0, arrow.z + dz, "ww_race:" .. arrow.surface)
					course(name, arrow.x + dx, 1, arrow.z + dz, "air")
				end
			end
		end
	end
	local old_emerge, old_after = minetest.emerge_area, minetest.after
	local old_get, old_swap = minetest.get_node_or_nil, minetest.swap_node
	local nodes = {}
	local function key(pos) return pos.x .. "," .. pos.y .. "," .. pos.z end
	local def = sim.tracks.meadow
	for _, arrow in ipairs(def.arrows) do
		for dz = -1, 1 do
			for dx = -1, 1 do
				nodes[key({x = def.offset + arrow.x + dx, y = 0, z = arrow.z + dz})] =
					("ww_race:arrow_road_%s_%d_%d"):format(arrow.direction, dx + 1, 1 - dz)
			end
		end
		nodes[key({x = def.offset + arrow.x, y = 1, z = arrow.z})] = "air"
	end
	local changed = {x = def.offset + def.arrows[2].x, y = 0, z = def.arrows[2].z}
	nodes[key(changed)] = "ww_race:bridge"
	minetest.emerge_area = function(_, _, callback) callback(nil, nil, 0) end
	minetest.after = function(_, callback) callback() end
	minetest.get_node_or_nil = function(pos) return {name = nodes[key(pos)] or "air"} end
	minetest.swap_node = function(pos, node) nodes[key(pos)] = node.name end
	track.place_arrows("meadow")
	track.place_arrows("meadow")
	for dz = -1, 1 do
		for dx = -1, 1 do
			local first, second = def.arrows[1], def.arrows[2]
			assert(nodes[key({x = def.offset + first.x + dx, y = 0, z = first.z + dz})]
				== "ww_race:road", "legacy arrow tiles were not restored to road")
			local expected = dx == 0 and dz == 0 and "ww_race:bridge"
				or ("ww_race:arrow_road_west_%d_%d"):format(dx + 1, 1 - dz)
			assert(nodes[key({x = def.offset + second.x + dx, y = 0, z = second.z + dz})] == expected,
				"modified road or skipped legacy marking was overwritten")
		end
	end
	local first, second = def.arrows[1], def.arrows[2]
	assert(nodes[key({x = def.offset + first.x, y = 1, z = first.z})]
		== "ww_race:direction_arrow_east", "direction arrow decal was not placed")
	assert(nodes[key({x = def.offset + second.x, y = 1, z = second.z})] == "air",
		"direction arrow decal overwrote a changed road")
	local mark = {x = 4, y = 0, z = 12}
	nodes[key(mark)] = "ww_race:grass"
	assert(track.mark_grass_as_dirt(mark) and nodes[key(mark)] == "ww_race:dirt",
		"grass was not marked as dirt")
	nodes[key(mark)] = "ww_race:road"
	assert(not track.mark_grass_as_dirt(mark) and nodes[key(mark)] == "ww_race:road",
		"driving effect changed a non-grass node")
	nodes[key(mark)] = "ww_race:dirt"
	assert(track.restore_dirt_mark(mark) and nodes[key(mark)] == "ww_race:grass",
		"dirt mark was not restored to grass")
	minetest.emerge_area, minetest.after = old_emerge, old_after
	minetest.get_node_or_nil, minetest.swap_node = old_get, old_swap
	assert(not sim.on_road(44, -16, sim.tracks.meadow)
		and sim.on_road(44, -16, sim.tracks.dinosaur), "dinosaur curve missing")
	assert(track.hill_height(80, 72) > 20, "mountain scenery missing")
	course("meadow", 80, 10, 72, "ww_race:road")
	local trunk_y = track.hill_height(60, 40) + 1
	course("meadow", 60, trunk_y, 40, "ww_race:tree")
	local trunk, foliage = false, false
	for x = 72, 108, 18 do
		for z = 72, 108, 18 do
			for y = 1, 36 do
				local name = minetest.get_name_from_content_id(track.course_tile(x, y, z, "dinosaur"))
				if name == "ww_race:jungle_tree" then trunk = true end
				if name == "ww_race:jungle_leaves" then foliage = true end
			end
		end
	end
	assert(trunk and foliage, "desert palm trees missing")
	assert(not sim.on_water(0, 0, sim.tracks.dinosaur), "dinosaur grass treated as river")
	local dinosaurs = track.surrounding_dinosaurs
	assert(#dinosaurs >= 4, "surrounding dinosaurs missing")
	local dinosaur_species = {}
	for _, dinosaur in ipairs(dinosaurs) do
		dinosaur_species[dinosaur.name] = true
		-- All meshes fit within this horizontal radius regardless of yaw.
		local radius = dinosaur.size / 10
		assert(math.abs(dinosaur.x) - radius > sim.tracks.dinosaur.outer_x
			or math.abs(dinosaur.z) - radius > sim.tracks.dinosaur.outer_z,
			"surrounding dinosaur extends inside the track boundary")
		assert(dinosaur.size >= 95, "surrounding dinosaur is not large")
		local height = track.desert_height(dinosaur.x, dinosaur.z)
		course("dinosaur", dinosaur.x, height, dinosaur.z, "ww_race:sand")
		assert(math.abs(dinosaur.y - height - 0.5) < 0.001,
			"surrounding dinosaur is not on the ground")
	end
	assert(dinosaur_species.brontosaurus and dinosaur_species.triceratops and dinosaur_species.trex,
		"missing surrounding dinosaur species")
	local volcano, selva = track.volcano, track.selva
	assert(volcano and selva and #track.volcano_vents == 3,
		"volcano smoke vents are missing")
	assert(not sim.on_road(volcano.x, volcano.z, sim.tracks.dinosaur),
		"volcano overlaps the racing line")
	local crater_lava, volcano_rock = false, false
	for y = 1, 36 do
		local name = minetest.get_name_from_content_id(
			track.course_tile(volcano.x, y, volcano.z, "dinosaur"))
		crater_lava = crater_lava or name == "ww_race:lava"
		volcano_rock = volcano_rock or name == "ww_race:obsidian"
	end
	assert(crater_lava and volcano_rock, "volcano needs a lava crater and rocky slopes")
	for _, vent in ipairs(track.volcano_vents) do
		assert(vent.y > 0 and vent.y <= 36 and not sim.on_road(vent.x, vent.z, sim.tracks.dinosaur),
			"volcano vent is invalid or on the road")
	end
	local selva_trunk, selva_leaves, selva_grass = false, false, false
	for x = 60, 130, 10 do
		for z = -10, 60, 10 do
			local dx, dz = x - volcano.x, z - volcano.z
			local distance = dx * dx + dz * dz
			if distance >= (volcano.radius + 1) ^ 2 and distance <= selva.radius ^ 2
					and (math.abs(x) > 62 or math.abs(z) > 54) then
				for y = 1, 36 do
					local name = minetest.get_name_from_content_id(
						track.course_tile(x, y, z, "dinosaur"))
					selva_trunk = selva_trunk or name == "ww_race:jungle_tree"
					selva_leaves = selva_leaves or name == "ww_race:jungle_leaves"
					selva_grass = selva_grass or name == "ww_race:grass"
					if name ~= "air" then
						assert(not sim.on_road(x, z, sim.tracks.dinosaur),
							"selva overlaps the racing line")
					end
				end
			end
		end
	end
	assert(selva_trunk and selva_leaves and selva_grass,
		"selva needs dense jungle trees, foliage and ground cover")
	local mod_path = minetest.get_modpath("ww_race")
	local files = {}
	for _, directory in ipairs({"models", "textures"}) do
		for _, file in ipairs(minetest.get_dir_list(mod_path .. "/" .. directory, false)) do
			files[file] = true
		end
	end
	local meshes = {}
	for _, name in ipairs({"brontosaurus", "triceratops", "trex"}) do
		local entity = minetest.registered_entities["ww_race:" .. name]
		assert(entity and entity.initial_properties.visual == "mesh", name .. " spectator is not a mesh")
		local properties = entity.initial_properties
		assert(files[properties.mesh] and files[properties.textures[1]], name .. " spectator media is missing")
		assert(properties.visual_size.x >= 75 and properties.visual_size.y >= 75,
			name .. " spectator is not large")
		assert(not meshes[properties.mesh], "dinosaur species share the same mesh")
		meshes[properties.mesh] = true
	end
	for _, animal in ipairs(track.farm_animals) do
		local properties = minetest.registered_entities["ww_race:" .. animal.name].initial_properties
		assert(files[properties.mesh] and files[properties.textures[1]],
			"farm animal media is missing")
	end
	local species = {}
	for _, animal in ipairs(track.castle_animals) do
		species[animal.name] = true
		assert(animal.y == 0.5, "animal is not positioned at ground level")
		for dx = -2, 2 do
			for dz = -2, 2 do
				local x, z = animal.x + dx, animal.z + dz
				assert(not sim.on_road(x, z, sim.tracks.castle), "animal too close to road")
				course("castle", x, 0, z, "ww_race:grass")
				for y = 1, 3 do course("castle", x, y, z, "air") end
			end
		end
	end
	assert(species.pig and species.donkey, "castle animals missing")
end
