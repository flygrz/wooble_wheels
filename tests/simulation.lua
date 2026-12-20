return function(sim, track)
	local s = sim.new()
	local function farm_blocker(x, z)
		return track.farm_blocked(x, z) or track.farm_bale_blocked(x, z)
	end
	local function cross(gate)
		local before = {[gate.axis] = gate.value - gate.direction,
			[gate.other] = gate.center}
		local after = {[gate.axis] = gate.value + gate.direction,
			[gate.other] = gate.center}
		sim.advance(s, before, after)
	end

	cross(sim.gates[2])
	assert(s.gate == 1 and s.lap == 1, "out-of-order gate advanced")
	local first = sim.gates[1]
	assert(not sim.crossed(first, {x = 21, z = -22}, {x = 19, z = -22}),
		"backwards crossing accepted")
	assert(not sim.crossed(first, {x = 19, z = 0}, {x = 21, z = 0}),
		"crossing outside the gate accepted")
	for lap = 1, 3 do
		for _, gate in ipairs(sim.gates) do cross(gate) end
		assert(s.lap == math.min(lap + 1, 3), "lap count incorrect")
		assert(s.finished == (lap == 3), "finish state incorrect")
	end
	cross(sim.gates[1])
	assert(s.finished and s.gate == 1, "finished race advanced")
	s = sim.new()
	assert(s.lap == 1 and s.gate == 1 and not s.finished and s.elapsed == 0,
		"restart did not reset the race")
	assert(s.phase == "racing", "new racer was not ready to drive immediately")
	sim.step(s, {up = true}, 0.05)
	assert(s.elapsed > 0 and s.speed > 0, "race did not begin immediately")
	local paused = sim.new()
	paused.speed = 3
	assert(sim.toggle_pause(paused) and paused.phase == "paused", "race did not pause")
	local paused_x, paused_elapsed = paused.x, paused.elapsed
	sim.step(paused, {up = true}, 1)
	assert(paused.x == paused_x and paused.elapsed == paused_elapsed and paused.speed == 3,
		"paused race continued moving or timing")
	paused.collision_pending = true
	sim.slow_collisions({paused}, 0.1)
	assert(paused.speed == 3 and not paused.collision_pending,
		"paused racer was affected by a collision")
	assert(sim.toggle_pause(paused) == false and paused.phase == "racing",
		"race did not resume")
	sim.step(paused, {up = true}, 0.05)
	assert(paused.elapsed > paused_elapsed and paused.speed > 3, "race did not advance after resuming")
	local recovering = sim.new()
	recovering.last_safe = {x = 10, z = -22, yaw = 0.25}
	recovering.x, recovering.z, recovering.yaw, recovering.speed = 30, 0, 1, 8
	recovering.lap, recovering.gate, recovering.elapsed = 2, 3, 42
	recovering.wrong_way, recovering.wrong_way_time = true, 2
	assert(sim.recover(recovering), "kart recovery failed")
	assert(recovering.x == 10 and recovering.z == -22 and recovering.yaw == 0.25
		and recovering.speed == 0 and not recovering.wrong_way and recovering.wrong_way_time == 0,
		"recovery did not restore the last safe position and clear temporary effects")
	assert(recovering.lap == 2 and recovering.gate == 3 and recovering.elapsed == 42,
		"recovery changed race progress")
	for _ = 1, 40 do sim.step(s, {up = true}, 0.05) end
	assert(s.speed > 0 and s.speed <= 9 and s.x > -5, "road acceleration failed")
	local reverse = sim.new()
	local reverse_start_x = reverse.x
	for _ = 1, 15 do sim.step(reverse, {down = true}, 0.05) end
	assert(reverse.speed < 0 and reverse.speed >= -3.001 and reverse.x < reverse_start_x,
		"backward input did not reverse the kart")
	local reverse_coast = sim.new()
	reverse_coast.speed = -3
	sim.step(reverse_coast, {}, 0.05)
	assert(reverse_coast.speed > -3 and reverse_coast.speed < 0,
		"releasing backward input did not slow the reversing kart")
	local opposing_inputs = sim.new()
	sim.step(opposing_inputs, {up = true, down = true}, 0.1)
	assert(opposing_inputs.speed == 0, "forward and backward inputs did not cancel")
	local shifting = sim.new()
	for _ = 1, 20 do sim.step(shifting, {up = true}, 0.05) end
	local forward_speed = shifting.speed
	sim.step(shifting, {down = true}, 0.05)
	assert(shifting.speed > 0 and shifting.speed < forward_speed,
		"backward input did not slow forward motion before reversing")
	for _ = 1, 20 do sim.step(shifting, {down = true}, 0.05) end
	assert(shifting.speed < 0, "backward input did not shift from forward into reverse")
	local reverse_collision = sim.new()
	reverse_collision.speed, reverse_collision.collision_pending = -3, true
	sim.slow_collisions({reverse_collision}, 0.1)
	assert(reverse_collision.speed < 0 and reverse_collision.speed > -3,
		"collision did not slow a reversing kart")
	assert(reverse_collision.wobble_time > 0, "collision did not trigger wobble feedback")
	local yaw = s.yaw
	sim.step(s, {up = true, left = true}, 0.1)
	assert(s.yaw > yaw, "left steering failed")
	s.x, s.z, s.speed = 0, 0, 9
	for _ = 1, 30 do sim.step(s, {up = true}, 0.05) end
	assert(s.speed <= 4.001, "grass did not slow the kart")
	s.x, s.z, s.speed = 0, 0, 9
	for _ = 1, 30 do
		s.x, s.z = 0, 0
		sim.step(s, {up = true}, 0.05)
	end
	assert(s.speed <= 3.001, "river did not slow the kart")
	assert(sim.on_road(0, -22) and not sim.on_water(0, -22),
		"bridge did not count as road")
	assert(sim.surface_at(0, -22) == "road" and sim.surface_at(0, 0) == "water",
		"meadow surface classification failed")
	assert(sim.on_oil(14, -22) and sim.surface_at(14, -22) == "oil",
		"oil slick was not classified on the road")
	local oily = sim.new()
	oily.x, oily.z, oily.yaw, oily.speed = 14, -22, 0, 3
	sim.step(oily, {left = true}, 0.05)
	assert(oily.oil_time > 0 and oily.yaw > 0 and oily.yaw < 0.05,
		"oil slick did not reduce steering grip")
	oily.x, oily.z, oily.speed = 20, -22, 0
	for _ = 1, 25 do sim.step(oily, {}, 0.05) end
	assert(oily.oil_time == 0, "oil feedback did not expire after leaving the slick")
	for _, patch in ipairs(sim.tracks.farm.puddles) do
		assert(sim.on_road(patch.x, patch.z, sim.tracks.farm), "farm puddle is off the road")
		assert(sim.on_water(patch.x, patch.z, sim.tracks.farm)
			and sim.surface_at(patch.x, patch.z, sim.tracks.farm) == "water",
			"farm puddle is not classified as water")
		local puddle = sim.new("farm")
		puddle.x, puddle.z, puddle.speed = patch.x, patch.z, 9
		for _ = 1, 30 do
			puddle.x, puddle.z = patch.x, patch.z
			sim.step(puddle, {up = true}, 0.05)
		end
		assert(puddle.speed <= 3.001, "farm puddle did not slow the kart")
	end
	assert(sim.surface_at(0, 0, sim.tracks.castle) == "grass"
		and sim.surface_at(0, 0, sim.tracks.dinosaur) == "sand"
		and sim.surface_at(0, 0, sim.tracks.monster) == "lava",
		"off-road surface classification failed")
	local ranking_states = {
		{name = "behind", state = sim.new()},
		{name = "ahead", state = sim.new()},
		{name = "checkpoint", state = sim.new()},
		{name = "finished-later", state = sim.new()},
		{name = "finished-first", state = sim.new()},
	}
	ranking_states[1].state.x = 0
	ranking_states[2].state.x = 10
	ranking_states[3].state.gate = 2
	ranking_states[3].state.z = -5
	ranking_states[4].state.finished, ranking_states[4].state.elapsed = true, 80
	ranking_states[5].state.finished, ranking_states[5].state.elapsed = true, 70
	local ranking = sim.rank(ranking_states)
	assert(ranking[1].name == "finished-first" and ranking[2].name == "finished-later"
		and ranking[3].name == "checkpoint" and ranking[4].name == "ahead"
		and ranking[5].name == "behind", "race ranking order failed")
	local random = math.random
	math.random = function(upper) return upper end
	local randomly_routed_bot = sim.new_bot("meadow")
	math.random = random
	assert(randomly_routed_bot.route_index == 6, "bot did not randomly select a route at spawn")
	for _, name in ipairs({"meadow", "dinosaur", "castle", "monster", "aquapark", "farm"}) do
		local routes = {}
		for route_index = 1, 6 do
			local bot = sim.new_bot(name, nil, route_index)
			routes[table.concat(bot.route, ",")] = true
			local styles, minimum_speed, maximum_speed = {}, math.huge, 0
			for _ = 1, 16000 do
				local blocker = name == "castle" and track.castle_blocked
					or name == "aquapark" and track.aquapark_blocked
					or name == "farm" and farm_blocker or nil
				sim.step_bot(bot, 0.05, blocker)
				styles[bot.style_index] = true
				if bot.state.speed > 0 then
					minimum_speed = math.min(minimum_speed, bot.state.speed)
					maximum_speed = math.max(maximum_speed, bot.state.speed)
				end
				if bot.state.finished then break end
			end
			assert(bot.route_index == route_index and #bot.route == 6,
				name .. " bot did not retain its selected route")
			assert(bot.state.finished and bot.state.lap == 3,
				name .. " local bot could not complete three laps on route " .. route_index)
			local style_count = 0
			for _ in pairs(styles) do style_count = style_count + 1 end
			assert(style_count >= 2 and maximum_speed - minimum_speed > 1.5,
				name .. " bot did not vary its cornering and speed")
		end
		local route_count = 0
		for _ in pairs(routes) do route_count = route_count + 1 end
		assert(route_count == 6, name .. " bot routes do not provide six distinct racing lines")
	end
	s.x, s.z, s.yaw, s.speed = 35, -22, -math.pi / 2, 9
	sim.step(s, {up = true}, 0.25)
	assert(s.x <= 35, "kart escaped the track")
	local time = s.elapsed
	sim.step(s, {}, 1)
	assert(s.elapsed == time + 1, "elapsed time lost during a server stall")
	local obstacle = sim.new()
	obstacle.x, obstacle.z = 0, -22
	local driver = sim.new()
	driver.x, driver.z, driver.yaw, driver.speed = -3, -22, -math.pi / 2, 9
	local function kart_blocked(x, z)
		local other = sim.kart_collision(x, z, {{state = obstacle}}, 2.5)
		return other ~= nil, other and "kart"
	end
	sim.step(driver, {up = true}, 0.25, kart_blocked)
	assert(driver.x < -2.4 and not sim.kart_collision(driver.x, driver.z,
		{{state = obstacle}}, 2.5), "kart passed through another racer")
	driver.speed, obstacle.speed = 9, 8
	driver.collision_pending, obstacle.collision_pending = true, true
	sim.slow_collisions({driver, obstacle}, 0.05)
	assert(driver.speed < 9 and obstacle.speed < 8
		and not driver.collision_pending and not obstacle.collision_pending,
		"contact did not slow both racers")

	-- Drive a complete race using the same acceleration and steering inputs.
	local function drive(name, route, lane)
		s = sim.new(name)
		s.z = s.z + (lane or 0)
		local target = 1
		local steps, offroad = 0, 0
		for _ = 1, 12000 do
			local point = route[target]
			local dx, dz = point.x - s.x, point.z - s.z
			if dx * dx + dz * dz < 16 then
				target = target % #route + 1
				point = route[target]
				dx, dz = point.x - s.x, point.z - s.z
			end
			local desired = math.atan2(-dx, dz)
			local difference = (desired - s.yaw + math.pi) % (2 * math.pi) - math.pi
			local blocker = name == "castle" and track.castle_blocked
				or name == "aquapark" and track.aquapark_blocked
				or name == "farm" and farm_blocker or nil
			sim.step(s, {up = true, left = difference > 0.04, right = difference < -0.04}, 0.05, blocker)
			assert(not s.wrong_way, name .. " warned during a forward lap")
			steps = steps + 1
			if not sim.on_road(s.x, s.z, s.track) then offroad = offroad + 1 end
			if s.finished then break end
		end
		assert(s.finished and s.lap == 3, name .. " three-lap race could not be completed")
		assert(offroad / steps < 0.2, name .. " course is difficult to follow")
	end
	drive("meadow", {
		{x = 25, z = -22}, {x = 30, z = -17}, {x = 30, z = 17},
		{x = 25, z = 22}, {x = -25, z = 22}, {x = -30, z = 17},
		{x = -30, z = -17}, {x = -25, z = -22}, {x = 0, z = -22},
	})
	drive("dinosaur", {
		{x = 18, z = -34}, {x = 34, z = -27}, {x = 44, z = -16}, {x = 44, z = -4},
		{x = 32, z = 6}, {x = 38, z = 20}, {x = 23, z = 35}, {x = 3, z = 32},
		{x = -18, z = 38}, {x = -42, z = 28}, {x = -45, z = 10}, {x = -34, z = 0},
		{x = -44, z = -16}, {x = -34, z = -30}, {x = -18, z = -35}, {x = 0, z = -35},
	})
	local castle_route = {
		{x = 18, z = -39}, {x = 30, z = -32}, {x = 42, z = -27}, {x = 46, z = -15},
		{x = 39, z = -4}, {x = 44, z = 9}, {x = 43, z = 22}, {x = 29, z = 37},
		{x = 12, z = 42}, {x = -5, z = 35}, {x = -20, z = 40}, {x = -37, z = 33},
		{x = -44, z = 20}, {x = -39, z = 7}, {x = -45, z = -7}, {x = -42, z = -23},
		{x = -31, z = -34}, {x = -20, z = -40}, {x = 0, z = -40},
	}
	drive("castle", castle_route)
	drive("castle", castle_route, 3)
	drive("castle", castle_route, -3)
	local monster_route = {
		{x = 18, z = -41}, {x = 32, z = -35}, {x = 46, z = -31}, {x = 50, z = -20},
		{x = 41, z = -11}, {x = 35, z = 0}, {x = 45, z = 11}, {x = 46, z = 24},
		{x = 35, z = 34}, {x = 20, z = 42}, {x = 4, z = 37}, {x = -12, z = 43},
		{x = -30, z = 37}, {x = -45, z = 28}, {x = -50, z = 15}, {x = -39, z = 4},
		{x = -46, z = -8}, {x = -50, z = -22}, {x = -35, z = -37},
		{x = -20, z = -42}, {x = 0, z = -42},
	}
	drive("monster", monster_route)
	drive("monster", monster_route, 3)
	drive("monster", monster_route, -3)
	local aquapark_route = {}
	for i = 3, #sim.tracks.aquapark.path do
		aquapark_route[#aquapark_route + 1] = sim.tracks.aquapark.path[i]
	end
	aquapark_route[#aquapark_route + 1] = sim.tracks.aquapark.path[1]
	aquapark_route[#aquapark_route + 1] = sim.tracks.aquapark.path[2]
	drive("aquapark", aquapark_route)
	drive("aquapark", aquapark_route, 3)
	drive("aquapark", aquapark_route, -3)
	local farm_route = {}
	for i = 3, #sim.tracks.farm.path do
		farm_route[#farm_route + 1] = sim.tracks.farm.path[i]
	end
	farm_route[#farm_route + 1] = sim.tracks.farm.path[1]
	farm_route[#farm_route + 1] = sim.tracks.farm.path[2]
	drive("farm", farm_route)
	drive("farm", farm_route, 3)
	drive("farm", farm_route, -3)
	local aquarium_wall = sim.new("aquapark")
	aquarium_wall.x, aquarium_wall.z, aquarium_wall.yaw = 7, 42, 0
	for _ = 1, 80 do sim.step(aquarium_wall, {up = true}, 0.1, track.aquapark_blocked) end
	assert(aquarium_wall.z < 50 and not track.aquapark_blocked(aquarium_wall.x, aquarium_wall.z),
		"kart passed through the aquarium wall")
	assert(sim.on_lava(0, 0, sim.tracks.monster), "monster lava missing")
	assert(not sim.on_lava(0, -42, sim.tracks.monster), "lava bridge should be full-speed road")
	s = sim.new("monster")
	s.x, s.z, s.speed = 0, 0, 9
	for _ = 1, 30 do
		s.x, s.z = 0, 0
		sim.step(s, {up = true}, 0.05)
	end
	assert(s.speed <= 3.001, "lava did not slow the kart")
	local function approach(x, z, yaw, check)
		local kart = sim.new("castle")
		kart.x, kart.z, kart.yaw, kart.speed = x, z, yaw, 9
		assert(not track.castle_blocked(x, z), "collision test starts inside a wall")
		for _ = 1, 80 do
			sim.step(kart, {up = true}, 0.25, track.castle_blocked)
			assert(not track.castle_blocked(kart.x, kart.z), "kart entered a castle wall")
		end
		assert(check(kart), "kart passed through a castle wall")
	end
	approach(10, -30, 0, function(kart) return kart.z < -19 end)
	approach(10, 30, math.pi, function(kart) return kart.z > 19 end)
	approach(-30, 0, -math.pi / 2, function(kart) return kart.x < -19 end)
	approach(30, 0, math.pi / 2, function(kart) return kart.x > 19 end)
	approach(-30, -22, -math.pi / 2, function(kart) return kart.x < -22 end)
	approach(12, 0, math.pi / 2, function(kart) return kart.x > 9 end)
	approach(14, 0, -math.pi / 2, function(kart) return kart.x < 19 end)
	local gateway = sim.new("castle")
	gateway.x, gateway.z, gateway.yaw = 0, -26, 0
	for _ = 1, 80 do sim.step(gateway, {up = true}, 0.05, track.castle_blocked) end
	assert(gateway.z > -19, "castle gateway was blocked")
	local sliding = sim.new("castle")
	sliding.x, sliding.z, sliding.yaw = 5, -21, -math.pi / 4
	for _ = 1, 30 do sim.step(sliding, {up = true}, 0.05, track.castle_blocked) end
	assert(sliding.x > 6 and sliding.z < -19 and not track.castle_blocked(sliding.x, sliding.z),
		"kart could not slide along a castle wall")
	for _, name in ipairs({"meadow", "dinosaur", "castle", "monster", "aquapark", "farm"}) do
		s = sim.new(name)
		s.x, s.yaw, s.speed = 10, math.pi / 2, 9
		for _ = 1, 20 do sim.step(s, {up = true}, 0.05) end
		assert(not s.wrong_way, name .. " warned before sustained wrong-way travel")
		for _ = 1, 8 do sim.step(s, {up = true}, 0.05) end
		assert(s.wrong_way, name .. " did not warn for sustained wrong-way travel")
		s.yaw = -math.pi / 2
		sim.step(s, {up = true}, 0.05)
		assert(not s.wrong_way, name .. " warning did not clear on turning around")
		s.yaw = math.pi / 2
		for _ = 1, 28 do sim.step(s, {up = true}, 0.05) end
		assert(s.wrong_way, name .. " did not warn again")
		s.speed = 0
		sim.step(s, {}, 0.05)
		assert(not s.wrong_way, name .. " warning did not clear on stopping")
		s.x, s.z, s.yaw, s.speed = 0, 0, math.pi / 2, 9
		for _ = 1, 30 do sim.step(s, {up = true}, 0.05) end
		assert(not s.wrong_way, name .. " warned during off-road recovery")
		s = sim.new(name)
		assert(not s.wrong_way and s.wrong_way_time == 0, name .. " restart retained warning")
		local far_arrow = s.track.arrows[2]
		s.x, s.z, s.yaw, s.speed = far_arrow.x, far_arrow.z, -math.pi / 2, 9
		for _ = 1, 28 do sim.step(s, {up = true}, 0.05) end
		assert(s.wrong_way, name .. " did not detect reverse travel on the far straight")
	end
	s = sim.new()
	s.x, s.z, s.yaw, s.speed = -35, -22, math.pi / 2, 9
	for _ = 1, 30 do sim.step(s, {up = true}, 0.05) end
	assert(not s.wrong_way, "warned while stationary against the boundary")
	s = sim.new("dinosaur")
	s.wrong_way, s.wrong_way_time = true, 2
	for lap = 1, 3 do
		for _, gate in ipairs(s.track.gates) do cross(gate) end
		assert(s.lap == math.min(lap + 1, 3), "dinosaur lap count incorrect")
	end
	assert(s.finished, "dinosaur course did not finish")
	assert(not s.wrong_way and s.wrong_way_time == 0, "finish retained warning")
end
