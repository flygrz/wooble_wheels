-- Load as a disposable world's worldmod, with clients Racer1 and Racer2.
local stage, elapsed, stage_time = "join", 0, 0
local first_kart, second_kart, first_start, second_start
local test_castle = minetest.settings:get_bool("ww_test_castle", false)
local test_monster = minetest.settings:get_bool("ww_test_monster", false)
local test_aquapark = minetest.settings:get_bool("ww_test_aquapark", false)

local function advance(next_stage)
	stage, stage_time = next_stage, 0
	minetest.log("action", "[ww_multiplayer_test] " .. next_stage)
end

local function scenery_count(center, names)
	local count, positions = 0, {}
	for _, object in ipairs(minetest.get_objects_inside_radius(center, 120)) do
		local entity = object:get_luaentity()
		if entity and names[entity.name] then
			local pos = object:get_pos()
			if entity.name == "ww_race:triceratops" or entity.name == "ww_race:trex"
				or entity.name == "ww_race:brontosaurus" then
				local size = object:get_properties().visual_size
				assert(size.x >= 75 and size.y >= 75, "dinosaur scenery is too small")
			end
			local key = math.floor(pos.x) .. "," .. math.floor(pos.z)
			assert(not positions[key], "duplicate scenery at " .. key)
			positions[key], count = true, count + 1
		end
	end
	return count
end

local function dinosaur_count()
	return scenery_count({x = 1536, y = 5, z = 0}, {
		["ww_race:triceratops"] = true, ["ww_race:trex"] = true,
		["ww_race:brontosaurus"] = true,
	})
end

local function animal_count()
	return scenery_count({x = 2560, y = 5, z = 0}, {
		["ww_race:pig"] = true, ["ww_race:donkey"] = true,
	})
end

local function monster_count()
	return scenery_count({x = 3584, y = 5, z = 0}, {["ww_race:monster_spectator"] = true})
end

local function check_bot_nametag(player_name, kart_pos)
	local ok, message = minetest.chatcommands.bot.func(player_name)
	assert(ok, message)
	local bot_kart
	for _, object in ipairs(minetest.get_objects_inside_radius(kart_pos, 16)) do
		local entity = object:get_luaentity()
		if entity and entity.name == "ww_race:bot_driver" then
			bot_kart = object:get_attach()
			break
		end
	end
	local nametag = bot_kart and bot_kart:get_properties().nametag
	assert(type(nametag) == "string" and nametag ~= "",
		"local bot did not display a name above its kart")
	ok, message = minetest.chatcommands.bot.func(player_name)
	assert(ok, message)
end

local function check_monster(first, second)
	if stage == "join" and first and second and first:get_attach() and second:get_attach() then
		first_kart, second_kart = first:get_attach(), second:get_attach()
		assert(first:get_properties().mesh == "mobs_mese_monster.b3d", "monster driver missing")
		assert(second:get_properties().mesh == "character.b3d", "second driver is not Riley")
		assert(first_kart:get_pos().x > 3500 and second_kart:get_pos().x > 3500)
		assert(math.abs(first:get_day_night_ratio() - 0.45) < 0.01
			and math.abs(second:get_day_night_ratio() - 0.45) < 0.01, "monster night missing")
		assert(first:get_sky(true).type == "plain" and second:get_sky(true).type == "plain")
		assert(not first:get_sun().visible and not second:get_sun().visible, "sun visible at night")
		advance("monster-scenery")
	elseif stage == "monster-scenery" and first and second and monster_count() > 0 then
		local light = minetest.get_node_light({x = 3584 - 13, y = 4, z = -31}, 0)
		assert(light and light > 0, "monster lamp did not light adjacent air")
		advance("monster-ready-to-switch-track")
	elseif stage == "monster-ready-to-switch-track" and first and second then
		local kart = first:get_attach()
		if kart and kart:get_pos().x < 1000 then
			assert(first:get_day_night_ratio() == 1 and first:get_sky(true).type ~= "plain",
				"daylight was not restored")
			assert(first:get_sun().visible, "sun was not restored")
			assert(math.abs(second:get_day_night_ratio() - 0.45) < 0.01
				and second:get_sky(true).type == "plain", "other player's night was changed")
			assert(second:get_attach() == second_kart and monster_count() > 0,
				"switching tracks affected the other player")
			advance("monster-ready-to-disconnect")
		end
	elseif stage == "monster-ready-to-disconnect" and not second and stage_time > 1 then
		assert(monster_count() == 0, "monster spectators remained after the last player left")
		minetest.log("action", "[ww_multiplayer_test] monster passed")
		minetest.request_shutdown("Monster multiplayer test passed", false, 0)
		stage = "passed"
	end
end

local function check_aquapark(first, second)
	if stage == "join" and first and second and first:get_attach() and second:get_attach() then
		first_kart, second_kart = first:get_attach(), second:get_attach()
		assert(first:get_properties().mesh == "animalia_frog.b3d", "frog driver missing")
		assert(second:get_properties().mesh == "character.b3d", "second driver is not Riley")
		assert(first_kart:get_pos().x > 4500 and second_kart:get_pos().x > 4500,
			"players are not on Aquapark Reef")
		local _, _, offset = first:get_attach()
		assert(offset.y == -1, "frog driver is not seated at the correct height")
		advance("aquapark-scenery")
	elseif stage == "aquapark-scenery" and first and second then
		local count = 0
		for _, object in ipairs(minetest.get_objects_inside_radius(first_kart:get_pos(), 48)) do
			local entity = object:get_luaentity()
			if entity and (entity.name == "ww_race:clownfish" or entity.name == "ww_race:blue_tang"
					or entity.name == "ww_race:angelfish") then
				local node = minetest.get_node_or_nil(vector.round(object:get_pos()))
				if node and node.name == "ww_race:aquarium_water" then count = count + 1 end
			end
		end
		if count >= 4 then advance("aquapark-ready-to-change-driver") end
	elseif stage == "aquapark-ready-to-change-driver" and first and second then
		if first:get_properties().mesh == "character.b3d" then
			local kart, _, offset = first:get_attach()
			assert(kart == first_kart and offset.y == -4.5,
				"changing driver did not preserve the kart and restore the seat")
			assert(second:get_attach() == second_kart, "changing driver affected the other player")
			advance("aquapark-ready-to-switch-track")
		end
	elseif stage == "aquapark-ready-to-switch-track" and first and second then
		local kart = first:get_attach()
		if kart and kart:get_pos().x < 1000 then
			assert(second:get_attach() == second_kart, "switching track affected the other player")
			advance("aquapark-ready-to-disconnect")
		end
	elseif stage == "aquapark-ready-to-disconnect" and not second and stage_time > 1 then
		minetest.log("action", "[ww_multiplayer_test] aquapark passed")
		minetest.request_shutdown("Aquapark multiplayer test passed", false, 0)
		stage = "passed"
	end
end

minetest.register_globalstep(function(dt)
	elapsed, stage_time = elapsed + dt, stage_time + dt
	assert(elapsed < 360, "multiplayer integration test timed out at " .. stage)
	local first = minetest.get_player_by_name("Racer1")
	local second = minetest.get_player_by_name("Racer2")
	if test_monster then
		check_monster(first, second)
		return
	end
	if test_aquapark then
		check_aquapark(first, second)
		return
	end
	if stage == "join" and first and second and first:get_attach() and second:get_attach() then
		first_kart, second_kart = first:get_attach(), second:get_attach()
		first_start, second_start = first_kart:get_pos(), second_kart:get_pos()
		check_bot_nametag("Racer1", first_start)
		assert(first:get_properties().mesh == "character.b3d", "first driver does not use the human model")
		assert(second:get_properties().mesh == "animalia_cat.b3d", "second driver is not Mittens")
		if test_castle then
			assert(first:get_properties().textures[1]:find("3d_armor_helmet_steel.png", 1, true),
				"first driver is not the knight")
			assert(first_start.x > 2500 and second_start.x > 2500, "players are not on Castle Circuit")
		else
			assert(first_start.x > 1400 and second_start.x > 1400, "players are not on Dinosaur Valley")
		end
		assert(math.abs(first_start.z - second_start.z) >= 3, "players share a starting position")
		advance("ready-to-drive")
	elseif stage == "ready-to-drive" and first and second then
		local first_pos, second_pos = first_kart:get_pos(), second_kart:get_pos()
		if first_pos.x - first_start.x > 2 then
			assert(vector.distance(second_pos, second_start) < 0.1, "other player's kart moved")
			if test_castle then
				advance("ready-to-restart")
			else
				assert(dinosaur_count() > 0, "dinosaur scenery did not appear")
				advance("ready-to-change-driver")
			end
		end
	elseif stage == "ready-to-restart" and first and second then
		if vector.distance(first_kart:get_pos(), first_start) < 0.1 then
			assert(vector.distance(second_kart:get_pos(), second_start) < 0.1, "restart moved the other player")
			assert(animal_count() > 0, "castle animals did not appear")
			advance("castle-ready-to-switch-track")
		end
	elseif stage == "castle-ready-to-switch-track" and first and second then
		local kart = first:get_attach()
		if kart and kart:get_pos().x < 1000 then
			assert(second:get_attach() == second_kart, "switching track affected the other player")
			assert(animal_count() > 0, "animals disappeared while another player is on the track")
			advance("castle-ready-to-disconnect")
		end
	elseif stage == "castle-ready-to-disconnect" and not second and stage_time > 1 then
		assert(animal_count() == 0, "castle animals remained after the last player left")
		minetest.log("action", "[ww_multiplayer_test] castle passed")
		minetest.request_shutdown("Castle multiplayer test passed", false, 0)
		stage = "passed"
	elseif stage == "ready-to-change-driver" and second then
		if second:get_properties().mesh == "character.b3d" then
			assert(second:get_attach() == second_kart, "changing driver restarted the race")
			assert(vector.distance(second_kart:get_pos(), second_start) < 0.1,
				"changing driver moved the kart")
			advance("ready-to-switch-track")
		end
	elseif stage == "ready-to-switch-track" and first and second then
		local kart = first:get_attach()
		if kart and kart:get_pos().x < 1000 then
			assert(second:get_attach() == second_kart, "switching track affected the other player")
			assert(dinosaur_count() > 0, "scenery disappeared while another player is on the track")
			advance("ready-to-disconnect")
		end
	elseif stage == "ready-to-disconnect" and not second and stage_time > 1 then
		assert(dinosaur_count() == 0, "dinosaur scenery remained after the last player left")
		minetest.log("action", "[ww_multiplayer_test] passed")
		minetest.request_shutdown("Multiplayer test passed", false, 0)
		stage = "passed"
	end
end)
