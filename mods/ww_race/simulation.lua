local sim = {}

-- Each gate must be crossed in the indicated direction, within its width.
sim.gates = {
	{axis = "x", value = 20, other = "z", center = -22, direction = 1, label = "right corner"},
	{axis = "z", value = 10, other = "x", center = 30, direction = 1, label = "far corner"},
	{axis = "x", value = -20, other = "z", center = 22, direction = -1, label = "left corner"},
	{axis = "z", value = -10, other = "x", center = -30, direction = -1, label = "home corner"},
	{axis = "x", value = 0, other = "z", center = -22, direction = 1, label = "finish line"},
}
sim.tracks = {
	meadow = {offset = 512, start_z = -22, outer_x = 35, outer_z = 27, surface = "road",
		inner_x = 25, inner_z = 17, gates = sim.gates, water = true,
		oil_patches = {{x = 14, z = -22, radius = 2.4}},
		direction_path = {
			{x = -30, z = -22}, {x = 30, z = -22},
			{x = 30, z = 22}, {x = -30, z = 22},
		},
		arrows = {
			{x = 10, z = -22, direction = "east", surface = "road"},
			{x = -10, z = 22, direction = "west", surface = "road"},
		}},
	dinosaur = {offset = 1536, start_z = -35, outer_x = 52, outer_z = 46, surface = "trail",
		bounds_x = 132,
		path = {
			{x = -18, z = -35}, {x = 0, z = -35}, {x = 18, z = -34},
			{x = 34, z = -27}, {x = 44, z = -16}, {x = 44, z = -4},
			{x = 32, z = 6}, {x = 38, z = 20}, {x = 23, z = 35},
			{x = 3, z = 32}, {x = -18, z = 38}, {x = -42, z = 28},
			{x = -45, z = 10}, {x = -34, z = 0}, {x = -44, z = -16},
			{x = -34, z = -30},
		}, arrows = {
			{x = 8, z = -35, direction = "east", surface = "trail"},
			{x = -10, z = 36, direction = "west", surface = "trail"},
		}, gates = {
			{axis = "x", value = 18, other = "z", center = -34, direction = 1, label = "desert bend"},
			{axis = "z", value = 0, other = "x", center = 39, direction = 1, label = "dinosaur bend"},
			{axis = "x", value = 0, other = "z", center = 33, direction = -1, label = "mesa curve"},
			{axis = "z", value = 0, other = "x", center = -34, direction = -1, label = "canyon bend"},
			{axis = "x", value = 0, other = "z", center = -35, direction = 1, label = "finish line"},
		}},
	castle = {offset = 2560, start_z = -40, outer_x = 52, outer_z = 49, surface = "cobble",
		path = {
			{x = -20, z = -40}, {x = 0, z = -40}, {x = 18, z = -39},
			{x = 30, z = -32}, {x = 42, z = -27}, {x = 46, z = -15},
			{x = 39, z = -4}, {x = 44, z = 9}, {x = 43, z = 22},
			{x = 29, z = 37}, {x = 12, z = 42}, {x = -5, z = 35},
			{x = -20, z = 40}, {x = -37, z = 33}, {x = -44, z = 20},
			{x = -39, z = 7}, {x = -45, z = -7}, {x = -42, z = -23},
			{x = -31, z = -34},
		},
		arrows = {
			{x = 8, z = -40, direction = "east", surface = "cobble"},
			{x = -10, z = 36, direction = "west", surface = "cobble"},
		},
		gates = {
			{axis = "x", value = 18, other = "z", center = -39, direction = 1, label = "east wall"},
			{axis = "z", value = 0, other = "x", center = 40, direction = 1, label = "tower bend"},
			{axis = "x", value = 0, other = "z", center = 37, direction = -1, label = "north wall"},
			{axis = "z", value = 0, other = "x", center = -42, direction = -1, label = "village bend"},
			{axis = "x", value = 0, other = "z", center = -40, direction = 1, label = "finish line"},
		}},
	monster = {offset = 3584, start_z = -42, outer_x = 56, outer_z = 52,
		surface = "dark_road", lava = true,
		path = {
			{x = -20, z = -42}, {x = 0, z = -42}, {x = 18, z = -41},
			{x = 32, z = -35}, {x = 46, z = -31}, {x = 50, z = -20},
			{x = 41, z = -11}, {x = 35, z = 0}, {x = 45, z = 11},
			{x = 46, z = 24}, {x = 35, z = 34}, {x = 20, z = 42},
			{x = 4, z = 37}, {x = -12, z = 43}, {x = -30, z = 37},
			{x = -45, z = 28}, {x = -50, z = 15}, {x = -39, z = 4},
			{x = -46, z = -8}, {x = -50, z = -22}, {x = -35, z = -37},
		},
		arrows = {
			{x = 8, z = -42, direction = "east", surface = "dark_road"},
			{x = -12, z = 43, direction = "west", surface = "dark_road"},
		},
		gates = {
			{axis = "x", value = 18, other = "z", center = -41, direction = 1, label = "lava bend"},
			{axis = "z", value = -11, other = "x", center = 41, direction = 1, label = "monster pass"},
			{axis = "z", value = 11, other = "x", center = 45, direction = 1, label = "twisting turn"},
			{axis = "x", value = 0, other = "z", center = 39, direction = -1, label = "north bridge"},
			{axis = "z", value = 4, other = "x", center = -39, direction = -1, label = "rocky bend"},
			{axis = "x", value = 0, other = "z", center = -42, direction = 1, label = "finish line"},
		}},
	aquapark = {offset = 4608, start_z = -42, outer_x = 56, outer_z = 52, surface = "road",
		path = {
			{x = -20, z = -42}, {x = 0, z = -42}, {x = 18, z = -41},
			{x = 32, z = -35}, {x = 45, z = -27}, {x = 48, z = -15},
			{x = 42, z = -5}, {x = 48, z = 7}, {x = 44, z = 19},
			{x = 35, z = 29}, {x = 22, z = 37}, {x = 7, z = 42},
			{x = -7, z = 38}, {x = -23, z = 42}, {x = -38, z = 32},
			{x = -47, z = 20}, {x = -42, z = 8}, {x = -49, z = -5},
			{x = -46, z = -19}, {x = -36, z = -32},
		},
		arrows = {
			{x = 8, z = -42, direction = "east", surface = "road"},
			{x = -12, z = 39, direction = "west", surface = "road"},
		},
		gates = {
			{axis = "x", value = 18, other = "z", center = -41, direction = 1, label = "waterpark bend"},
			{axis = "z", value = -5, other = "x", center = 42, direction = 1, label = "palm turn"},
			{axis = "z", value = 19, other = "x", center = 44, direction = 1, label = "aquarium entrance"},
			{axis = "x", value = 0, other = "z", center = 40, direction = -1, label = "coral reef"},
			{axis = "z", value = 8, other = "x", center = -42, direction = -1, label = "aquarium exit"},
			{axis = "x", value = 0, other = "z", center = -42, direction = 1, label = "finish line"},
		}},
	farm = {offset = 5632, start_z = -90, outer_x = 116, outer_z = 96,
		bounds_x = 150, bounds_z = 130, surface = "trail",
		puddles = {
			{x = 18, z = -89, radius = 2.2}, {x = 108, z = 15, radius = 2.4},
			{x = -108, z = -15, radius = 2.4}, {x = 20, z = 89, radius = 2.2},
		},
		path = {
			{x = -20, z = -90}, {x = 0, z = -90}, {x = 35, z = -88},
			{x = 66, z = -77}, {x = 90, z = -58}, {x = 105, z = -32},
			{x = 110, z = 0}, {x = 105, z = 32}, {x = 90, z = 58},
			{x = 66, z = 77}, {x = 35, z = 88}, {x = 0, z = 90},
			{x = -35, z = 88}, {x = -66, z = 77}, {x = -90, z = 58},
			{x = -105, z = 32}, {x = -110, z = 0}, {x = -105, z = -32},
			{x = -90, z = -58}, {x = -66, z = -77}, {x = -35, z = -88},
		},
		arrows = {
			{x = 8, z = -90, direction = "east", surface = "trail"},
			{x = -10, z = 90, direction = "west", surface = "trail"},
		},
		gates = {
			{axis = "x", value = 35, other = "z", center = -88, direction = 1, label = "south farm lane"},
			{axis = "z", value = -32, other = "x", center = 105, direction = 1, label = "horse stable"},
			{axis = "z", value = 32, other = "x", center = 105, direction = 1, label = "east field"},
			{axis = "x", value = 0, other = "z", center = 90, direction = -1, label = "crop fields"},
			{axis = "z", value = 32, other = "x", center = -105, direction = -1, label = "cow stable"},
			{axis = "z", value = -32, other = "x", center = -105, direction = -1, label = "west farm lane"},
			{axis = "x", value = 0, other = "z", center = -90, direction = 1, label = "finish line"},
		}},
}

local function make_curve(points)
	local result = {}
	for i, p1 in ipairs(points) do
		local p0 = points[(i - 2) % #points + 1]
		local p2 = points[i % #points + 1]
		local p3 = points[(i + 1) % #points + 1]
		for step = 0, 7 do
			local t = step / 8
			local function coordinate(key)
				return 0.5 * (2 * p1[key] + (-p0[key] + p2[key]) * t
					+ (2 * p0[key] - 5 * p1[key] + 4 * p2[key] - p3[key]) * t * t
					+ (-p0[key] + 3 * p1[key] - 3 * p2[key] + p3[key]) * t * t * t)
			end
			result[#result + 1] = {x = coordinate("x"), z = coordinate("z")}
		end
	end
	return result
end
for _, track in pairs(sim.tracks) do
	if track.path then track.curve = make_curve(track.path) end
end

function sim.new(track_name)
	local track = sim.tracks[track_name or "meadow"]
	assert(track, "unknown track")
	local state = {x = -5, z = track.start_z, yaw = -math.pi / 2, speed = 0, track = track,
		lap = 1, gate = 1, elapsed = 0, phase = "racing",
		finished = false, wrong_way = false, wrong_way_time = 0}
	state.last_safe = {x = state.x, z = state.z, yaw = state.yaw}
	return state
end

function sim.toggle_pause(state)
	if state.finished then return nil end
	if state.phase == "paused" then
		state.phase, state.paused_phase = state.paused_phase, nil
		return false
	end
	if state.phase ~= "racing" then return nil end
	state.phase, state.paused_phase = "paused", state.phase
	return true
end

function sim.recover(state)
	if state.finished or not state.last_safe then return false end
	local safe = state.last_safe
	state.x, state.z, state.yaw = safe.x, safe.z, safe.yaw
	state.speed, state.wrong_way, state.wrong_way_time = 0, false, 0
	state.oil_time, state.wobble_time, state.collision_pending = 0, 0, nil
	return true
end

local function segment_distance(x, z, a, b)
	local dx, dz = b.x - a.x, b.z - a.z
	local length_squared = dx * dx + dz * dz
	local t = length_squared == 0 and 0
		or math.max(0, math.min(1, ((x - a.x) * dx + (z - a.z) * dz) / length_squared))
	local ex, ez = x - a.x - t * dx, z - a.z - t * dz
	return ex * ex + ez * ez, dx, dz, length_squared
end

function sim.curve_distance_squared(x, z, track)
	local nearest = math.huge
	for i, a in ipairs(track.curve) do
		local distance = segment_distance(x, z, a, track.curve[i % #track.curve + 1])
		nearest = math.min(nearest, distance)
	end
	return nearest
end

function sim.on_road(x, z, track)
	track = track or sim.tracks.meadow
	if track.curve then
		for i, a in ipairs(track.curve) do
			local b = track.curve[i % #track.curve + 1]
			if segment_distance(x, z, a, b) <= 36 then return true end
		end
		return false
	end
	return math.abs(x) <= track.outer_x and math.abs(z) <= track.outer_z
		and (math.abs(x) >= track.inner_x or math.abs(z) >= track.inner_z)
end

local function forward_direction(track, x, z)
	local path = track.curve or track.direction_path
	local nearest, forward_x, forward_z = math.huge, 0, 0
	for i, a in ipairs(path) do
		local distance, dx, dz, length_squared = segment_distance(x, z, a, path[i % #path + 1])
		if length_squared > 0 and distance < nearest then
			nearest = distance
			local length = math.sqrt(length_squared)
			forward_x, forward_z = dx / length, dz / length
		end
	end
	return forward_x, forward_z
end

function sim.on_water(x, z, track)
	track = track or sim.tracks.meadow
	if track.water and math.abs(x) < 4.5 and not sim.on_road(x, z, track) then return true end
	if track.puddles and sim.on_road(x, z, track) then
		for _, patch in ipairs(track.puddles) do
			local dx, dz = x - patch.x, z - patch.z
			if dx * dx + dz * dz <= patch.radius * patch.radius then return true end
		end
	end
	return false
end

function sim.on_lava(x, z, track)
	return track.lava and (math.abs(x) < 4.5 or x * x + z * z <= 15 * 15)
		and not sim.on_road(x, z, track)
end

local function in_oil_patch(x, z, track)
	for _, patch in ipairs(track.oil_patches or {}) do
		local dx, dz = x - patch.x, z - patch.z
		if dx * dx + dz * dz <= patch.radius * patch.radius then return true end
	end
	return false
end

function sim.on_oil(x, z, track)
	track = track or sim.tracks.meadow
	return sim.on_road(x, z, track) and in_oil_patch(x, z, track)
end

function sim.surface_at(x, z, track)
	track = track or sim.tracks.meadow
	if sim.on_water(x, z, track) then return "water" end
	if sim.on_road(x, z, track) then
		return in_oil_patch(x, z, track) and "oil" or "road"
	end
	if sim.on_lava(x, z, track) then return "lava" end
	if track == sim.tracks.dinosaur or track == sim.tracks.aquapark then return "sand" end
	if track == sim.tracks.monster then return "ash" end
	return "grass"
end

function sim.crossed(gate, old, new)
	local a = (old[gate.axis] - gate.value) * gate.direction
	local b = (new[gate.axis] - gate.value) * gate.direction
	if a >= 0 or b < 0 then
		return false
	end
	local fraction = -a / (b - a)
	local other = old[gate.other] + (new[gate.other] - old[gate.other]) * fraction
	return math.abs(other - gate.center) <= 5
end

function sim.advance(state, old, new)
	local gates = state.track.gates
	if state.finished or not sim.crossed(gates[state.gate], old, new) then
		return
	end
	state.gate = state.gate + 1
	if state.gate > #gates then
		state.gate = 1
		if state.lap == 3 then
			state.finished = true
			state.speed = 0
			state.wrong_way = false
			state.wrong_way_time = 0
		else
			state.lap = state.lap + 1
		end
	end
end

local function gate_point(gate)
	return {
		x = gate.axis == "x" and gate.value or gate.center,
		z = gate.axis == "z" and gate.value or gate.center,
	}
end

function sim.race_progress(state)
	local gates = state.track.gates
	local gate = gates[state.gate]
	local previous = state.gate == 1 and {x = -5, z = state.track.start_z}
		or gate_point(gates[state.gate - 1])
	local target = gate_point(gate)
	local dx, dz = target.x - previous.x, target.z - previous.z
	local length = math.sqrt(dx * dx + dz * dz)
	local remaining = (gate.value - state[gate.axis]) * gate.direction
	local fraction = length > 0 and 1 - remaining / length or 0
	fraction = math.max(0, math.min(1, fraction))
	return (state.lap - 1) * #gates + state.gate - 1 + fraction
end

function sim.rank(entries)
	local ranked = {}
	for _, entry in ipairs(entries) do
		ranked[#ranked + 1] = entry
	end
	table.sort(ranked, function(a, b)
		if a.state.finished ~= b.state.finished then return a.state.finished end
		if a.state.finished then
			if a.state.elapsed ~= b.state.elapsed then return a.state.elapsed < b.state.elapsed end
		else
			local a_progress, b_progress = sim.race_progress(a.state), sim.race_progress(b.state)
			if math.abs(a_progress - b_progress) > 0.000001 then
				return a_progress > b_progress
			end
		end
		return a.name < b.name
	end)
	return ranked
end

local bot_routes = {
	{-0.75, -0.35, 0.35, 0.75, 0.35, -0.35},
	{0.75, 0.35, -0.35, -0.75, -0.35, 0.35},
	{-0.65, 0.25, 0.75, -0.15, -0.75, 0.2},
	{0.65, -0.25, -0.75, 0.15, 0.75, -0.2},
	{-0.35, 0.75, -0.55, 0.35, -0.75, 0.55},
	{0.35, -0.75, 0.55, -0.35, 0.75, -0.55},
}

function sim.new_bot(track_name, lane, route_index)
	local state = sim.new(track_name)
	state.z = state.z + (lane or 0)
	state.last_safe = {x = state.x, z = state.z, yaw = state.yaw}
	route_index = route_index or math.random(#bot_routes)
	assert(bot_routes[route_index], "unknown bot route")
	local route = state.track.curve or state.track.direction_path
	local forward_x, forward_z = -math.sin(state.yaw), math.cos(state.yaw)
	local target, nearest = 1, math.huge
	for index, point in ipairs(route) do
		local dx, dz = point.x - state.x, point.z - state.z
		local distance = dx * dx + dz * dz
		if dx * forward_x + dz * forward_z >= 0 and distance < nearest then
			target, nearest = index, distance
		end
	end
	return {
		state = state, target = target, route_index = route_index,
		route = bot_routes[route_index],
		pace_offset = (state.track.offset % 7) * 0.7,
	}
end

local bot_corner_styles = {
	{line = -1.6, radius = 3.5, speed = 6.2, steering = 0.9},
	{line = 1.4, radius = 7, speed = 8.8, steering = 1.15},
	{line = 0, radius = 5, speed = 7.3, steering = 1},
}

local function route_target(route, index, offset)
	local point = route[index]
	local previous = route[(index - 2) % #route + 1]
	local next_point = route[index % #route + 1]
	local dx, dz = next_point.x - previous.x, next_point.z - previous.z
	local length = math.sqrt(dx * dx + dz * dz)
	if length == 0 then return point end
	return {x = point.x - dz / length * offset, z = point.z + dx / length * offset}
end

local function route_offset(bot, route)
	local position = (bot.target - 1) * #bot.route / #route
	local sector = math.floor(position)
	local fraction = position - sector
	local first = bot.route[sector % #bot.route + 1]
	local second = bot.route[(sector + 1) % #bot.route + 1]
	return first + (second - first) * fraction
end

function sim.step_bot(bot, dt, is_blocked)
	local state = bot.state
	if state.finished then return end
	local route = state.track.curve or state.track.direction_path
	local style_index = (state.gate - 1) % #bot_corner_styles + 1
	local style = bot_corner_styles[style_index]
	for _ = 1, #route do
		local point = route_target(route, bot.target, style.line + route_offset(bot, route))
		local dx, dz = point.x - state.x, point.z - state.z
		if dx * dx + dz * dz >= style.radius * style.radius then break end
		bot.target = bot.target % #route + 1
	end
	local point = route_target(route, bot.target, style.line + route_offset(bot, route))
	local dx, dz = point.x - state.x, point.z - state.z
	local desired = math.atan2(-dx, dz)
	local difference = (desired - state.yaw + math.pi) % (2 * math.pi) - math.pi
	local pace = 7 + 1.8 * (0.5 + 0.5 * math.sin(state.elapsed * 0.23 + bot.pace_offset))
	bot.style_index = style_index
	bot.speed_limit = math.min(style.speed, pace)
	sim.step(state, {
		up = true,
		left = difference > 0.04,
		right = difference < -0.04,
		speed_limit = bot.speed_limit,
		steering_scale = style.steering,
	}, dt, is_blocked)
end

function sim.kart_collision(x, z, others, radius)
	for _, other in ipairs(others) do
		local state = other.state
		local dx, dz = x - state.x, z - state.z
		if dx * dx + dz * dz < radius * radius then return other end
	end
end

function sim.slow_collisions(states, dt)
	for _, state in ipairs(states) do
		if state.phase ~= "racing" then
			state.collision_pending = nil
		elseif state.collision_pending then
			local direction = state.speed < 0 and -1 or 1
			state.speed = direction * math.max(0, math.abs(state.speed) - 12 * dt)
			state.wobble_time = math.max(state.wobble_time or 0, 0.7)
			state.collision_pending = nil
		end
	end
end

function sim.step(state, controls, dt, is_blocked)
	if state.finished or state.phase ~= "racing" then return end
	state.elapsed = state.elapsed + dt
	state.wobble_time = math.max(0, (state.wobble_time or 0) - dt)
	state.oil_time = math.max(0, (state.oil_time or 0) - dt)
	-- Large server stalls must not move a kart through a checkpoint or barrier.
	local remaining = math.min(dt, 0.25)
	while remaining > 0 and not state.finished do
		local step = math.min(remaining, 0.05)
		local on_oil = sim.on_oil(state.x, state.z, state.track)
		if on_oil then state.oil_time = 1 end
		remaining = remaining - step
		local on_water = sim.on_water(state.x, state.z, state.track)
		local limit = on_water and 3 or (sim.on_road(state.x, state.z, state.track) and 9
			or (sim.on_lava(state.x, state.z, state.track) and 3 or 4))
		if controls.speed_limit then limit = math.min(limit, controls.speed_limit) end
		local target = 0
		if controls.up and not controls.down then
			target = limit
		elseif controls.down and not controls.up then
			target = -math.min(limit, 3)
		end
		local accelerating = target * state.speed >= 0
			and math.abs(target) > math.abs(state.speed)
		local rate = accelerating and 5 or 7
		if state.speed < target then
			state.speed = math.min(target, state.speed + rate * step)
		else
			state.speed = math.max(target, state.speed - rate * step)
		end
		local steer = (controls.left and 1 or 0) - (controls.right and 1 or 0)
		state.yaw = state.yaw + steer * 1.65 * math.min(state.speed / 3, 1) * step
			* (controls.steering_scale or 1) * (on_oil and 0.45 or state.oil_time > 0 and 0.75 or 1)
		local old = {x = state.x, z = state.z}
		local next_x = math.max(-state.track.outer_x, math.min(state.track.outer_x,
			state.x - math.sin(state.yaw) * state.speed * step))
		local next_z = math.max(-state.track.outer_z, math.min(state.track.outer_z,
			state.z + math.cos(state.yaw) * state.speed * step))
		local kart_collision = false
		if is_blocked then
			local blocked_x, reason_x = is_blocked(next_x, state.z)
			if not blocked_x then
				state.x = next_x
			else
				kart_collision = reason_x == "kart"
			end
			local blocked_z, reason_z = is_blocked(state.x, next_z)
			if not blocked_z then
				state.z = next_z
			elseif reason_z == "kart" then
				kart_collision = true
			end
			if state.x == old.x and state.z == old.z and not kart_collision then state.speed = 0 end
		else
			state.x, state.z = next_x, next_z
		end
		sim.advance(state, old, state)
		if sim.on_road(state.x, state.z, state.track) then
			state.last_safe = {x = state.x, z = state.z, yaw = state.yaw}
		end
		local dx, dz = state.x - old.x, state.z - old.z
		local distance = math.sqrt(dx * dx + dz * dz)
		if not state.finished and distance > step and sim.on_road(state.x, state.z, state.track) then
			local forward_x, forward_z = forward_direction(state.track, state.x, state.z)
			if dx * forward_x + dz * forward_z < -0.5 * distance then
				state.wrong_way_time = state.wrong_way_time + step
			else
				state.wrong_way_time = 0
			end
		else
			state.wrong_way_time = 0
		end
		state.wrong_way = state.wrong_way_time >= 1.2
	end
end

return sim
