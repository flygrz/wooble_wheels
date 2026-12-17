return function(sim)
	local s = sim.new()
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
	for _ = 1, 40 do sim.step(s, {up = true}, 0.05) end
	assert(s.speed > 0 and s.speed <= 9 and s.x > -5, "road acceleration failed")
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
	s.x, s.z, s.yaw, s.speed = 35, -22, -math.pi / 2, 9
	sim.step(s, {up = true}, 0.25)
	assert(s.x <= 35, "kart escaped the track")
	local time = s.elapsed
	sim.step(s, {}, 1)
	assert(s.elapsed == time + 1, "elapsed time lost during a server stall")

	-- Drive a complete race using the same acceleration and steering inputs.
	s = sim.new()
	local route = {
		{x = 25, z = -22}, {x = 30, z = -17}, {x = 30, z = 17},
		{x = 25, z = 22}, {x = -25, z = 22}, {x = -30, z = 17},
		{x = -30, z = -17}, {x = -25, z = -22}, {x = 0, z = -22},
	}
	local target = 1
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
		sim.step(s, {up = true, left = difference > 0.04, right = difference < -0.04}, 0.05)
		if s.finished then break end
	end
	assert(s.finished and s.lap == 3, "three-lap race could not be completed")
end
