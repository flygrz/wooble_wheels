local sim = {}

-- Each gate must be crossed in the indicated direction, within its width.
sim.gates = {
	{axis = "x", value = 20, other = "z", center = -22, direction = 1, label = "right corner"},
	{axis = "z", value = 10, other = "x", center = 30, direction = 1, label = "far corner"},
	{axis = "x", value = -20, other = "z", center = 22, direction = -1, label = "left corner"},
	{axis = "z", value = -10, other = "x", center = -30, direction = -1, label = "home corner"},
	{axis = "x", value = 0, other = "z", center = -22, direction = 1, label = "finish line"},
}

function sim.new()
	return {x = -5, z = -22, yaw = -math.pi / 2, speed = 0,
		lap = 1, gate = 1, elapsed = 0, finished = false}
end

function sim.on_road(x, z)
	return math.abs(x) <= 35 and math.abs(z) <= 27
		and (math.abs(x) >= 25 or math.abs(z) >= 17)
end

function sim.on_water(x, z)
	return math.abs(x) < 4.5 and not sim.on_road(x, z)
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
	if state.finished or not sim.crossed(sim.gates[state.gate], old, new) then
		return
	end
	state.gate = state.gate + 1
	if state.gate > #sim.gates then
		state.gate = 1
		if state.lap == 3 then
			state.finished = true
			state.speed = 0
		else
			state.lap = state.lap + 1
		end
	end
end

function sim.step(state, controls, dt)
	if state.finished then return end
	state.elapsed = state.elapsed + dt
	-- Large server stalls must not move a kart through a checkpoint or barrier.
	local remaining = math.min(dt, 0.25)
	while remaining > 0 and not state.finished do
		local step = math.min(remaining, 0.05)
		remaining = remaining - step
		local limit = sim.on_road(state.x, state.z) and 9
			or (sim.on_water(state.x, state.z) and 3 or 4)
		local target = controls.up and limit or 0
		local rate = target > state.speed and 5 or 7
		if state.speed < target then
			state.speed = math.min(target, state.speed + rate * step)
		else
			state.speed = math.max(target, state.speed - rate * step)
		end
		local steer = (controls.left and 1 or 0) - (controls.right and 1 or 0)
		state.yaw = state.yaw + steer * 1.65 * math.min(state.speed / 3, 1) * step
		local old = {x = state.x, z = state.z}
		state.x = math.max(-35, math.min(35, state.x - math.sin(state.yaw) * state.speed * step))
		state.z = math.max(-27, math.min(27, state.z + math.cos(state.yaw) * state.speed * step))
		sim.advance(state, old, state)
	end
end

return sim
