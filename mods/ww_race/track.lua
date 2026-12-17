local ids = {}
for _, name in ipairs({"road", "grass", "rail", "marker", "finish", "bridge", "river",
		"flower_rose", "flower_dandelion_yellow", "flower_geranium", "flower_viola", "flower_tulip"}) do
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

local storage = minetest.get_mod_storage()
local track = {tile = tile}

function track.upgrade()
	if storage:get_int("track_version") >= 2 then return end
	-- Existing generated blocks need repainting; ungenerated blocks use mapgen.
	for bz = -3, 2 do
		for by = -1, 0 do
			for bx = -3, 2 do
				local p1 = {x = bx * 16, y = by * 16, z = bz * 16}
				local p2 = {x = p1.x + 15, y = p1.y + 15, z = p1.z + 15}
				minetest.load_area(p1, p2)
				local existing = minetest.get_node_or_nil(p1)
				if existing and existing.name ~= "ignore" then
					local vm = minetest.get_voxel_manip()
					local emin, emax = vm:read_from_map(p1, p2)
					paint(vm, emin, emax, p1, p2)
					vm:write_to_map()
				end
			end
		end
	end
	storage:set_int("track_version", 2)
end

return track
