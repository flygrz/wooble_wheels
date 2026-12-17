local road = minetest.get_content_id("ww_race:road")
local grass = minetest.get_content_id("ww_race:grass")
local rail = minetest.get_content_id("ww_race:rail")
local marker = minetest.get_content_id("ww_race:marker")
local finish = minetest.get_content_id("ww_race:finish")

minetest.register_on_generated(function(minp, maxp)
	if minp.y > 1 or maxp.y < 0 then return end
	local vm, emin, emax = minetest.get_mapgen_object("voxelmanip")
	local area = VoxelArea:new({MinEdge = emin, MaxEdge = emax})
	local data = vm:get_data()
	for z = math.max(minp.z, -42), math.min(maxp.z, 42) do
		for x = math.max(minp.x, -42), math.min(maxp.x, 42) do
			local ax, az = math.abs(x), math.abs(z)
			if minp.y <= 0 and maxp.y >= 0 then
				local node = grass
				if ax <= 35 and az <= 27 and (ax >= 25 or az >= 17) then
					node = road
					if (x == 20 and z >= -27 and z <= -17)
						or (z == 10 and x >= 25 and x <= 35)
						or (x == -20 and z >= 17 and z <= 27)
						or (z == -10 and x >= -35 and x <= -25) then
						node = marker
					elseif x == 0 and z >= -27 and z <= -17 then
						node = finish
					end
				end
				data[area:index(x, 0, z)] = node
			end
			if minp.y <= 1 and maxp.y >= 1
				and ((ax == 37 and az <= 29) or (az == 29 and ax <= 37)) then
				data[area:index(x, 1, z)] = rail
			end
		end
	end
	vm:set_data(data)
	vm:calc_lighting()
	vm:write_to_map()
end)
