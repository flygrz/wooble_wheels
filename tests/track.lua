return function(track, sim)
	local function expect(x, y, z, name)
		assert(minetest.get_name_from_content_id(track.tile(x, y, z)) == name,
			("unexpected track node at %d,%d,%d"):format(x, y, z))
	end
	for _, z in ipairs({-22, 22}) do
		expect(3, 0, z, "ww_race:bridge")
		expect(3, -1, z, "ww_race:river")
		assert(sim.on_road(3, z) and not sim.on_water(3, z), "bridge is not full-speed road")
	end
	expect(0, 0, -22, "ww_race:finish")
	expect(0, 0, 0, "air")
	expect(0, -1, 0, "ww_race:river")
	assert(sim.on_water(0, 0), "river is not a slow surface")
	expect(0, 1, -16, "ww_race:rail")
	assert(minetest.get_name_from_content_id(track.tile(-10, 1, -5)):find("ww_race:flower_", 1, true),
		"flower meadow missing")
end
