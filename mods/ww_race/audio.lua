return function(api, storage)
	local audio = {}
	local active = {}
	local defaults = {music = 30, effects = 60}
	local choices = "0,10,20,30,40,50,60,70,80,90,100"

	local function volume(name, bus)
		local saved = storage:get_string("audio_" .. bus .. "_" .. name)
		if saved == "" then return defaults[bus] end
		local value = tonumber(saved)
		if not value or value < 0 or value > 100 or value % 10 ~= 0 then
			api.log("error", "[ww_race] Invalid " .. bus .. " volume for " .. name)
			return defaults[bus]
		end
		return value
	end

	local function stop_handle(session, key)
		if session[key] then api.sound_stop(session[key]) end
		session[key] = nil
	end

	local function play(name, sound, gain, loop)
		return api.sound_play(sound, {to_player = name, gain = gain, loop = loop}, not loop)
	end

	local function effect(name, sound, gain)
		local level = volume(name, "effects")
		if level > 0 then play(name, sound, gain * level / 100, false) end
	end

	local function start_music(name, session)
		local level = volume(name, "music")
		if level > 0 then
			local track = (session.track == "aquapark" or session.track == "farm") and "meadow" or session.track
			session.music = play(name, "ww_music_" .. track, 0.4 * level / 100, true)
		end
	end

	function audio.stop(name)
		local session = active[name]
		if not session then return end
		stop_handle(session, "music")
		stop_handle(session, "engine")
		active[name] = nil
	end

	function audio.start(name, track)
		audio.stop(name)
		local session = {track = track, ambience_time = 8, ambience_count = 0, collision_cooldown = 0}
		active[name] = session
		start_music(name, session)
		effect(name, "ww_note_c", 0.45)
	end

	function audio.reset(name)
		local session = active[name]
		if not session then return end
		stop_handle(session, "engine")
		effect(name, "ww_note_c", 0.45)
	end

	function audio.collision(name)
		local session = active[name]
		if not session or session.collision_cooldown > 0 then return end
		effect(name, "ww_note_c", 0.35)
		session.collision_cooldown = 0.5
	end

	function audio.step(name, state, previous, dt)
		local session = active[name]
		if not session then return end
		if state.phase == "paused" then
			stop_handle(session, "engine")
			return
		end
		session.collision_cooldown = math.max(0, session.collision_cooldown - dt)
		local level = volume(name, "effects")
		if state.finished or state.speed < 0.3 or level == 0 then
			stop_handle(session, "engine")
		elseif state.speed >= 0.6 and not session.engine then
			session.engine = play(name, "ww_engine", 0.3 * level / 100, true)
		end
		if not previous.finished and state.finished then
			effect(name, "ww_note_g", 0.7)
		elseif state.lap > previous.lap then
			effect(name, "ww_note_e", 0.6)
		elseif state.wrong_way and not previous.wrong_way then
			effect(name, "ww_note_c", 0.55)
		end
		if state.surface == "lava" and previous.surface ~= "lava" then
			effect(name, "ww_lava_bubble", 0.65)
		end
		session.ambience_time = session.ambience_time - dt
		if session.ambience_time <= 0 then
			if not state.finished then
				local sound = "ww_ambience_" .. session.track
				if session.track == "monster" and session.ambience_count % 2 == 1 then
					sound = "ww_lava_bubble"
				end
				effect(name, sound, 0.45)
				session.ambience_count = session.ambience_count + 1
			end
			session.ambience_time = 25
		end
	end

	function audio.show(name)
		api.show_formspec(name, "ww_race:audio",
			"formspec_version[4]size[8,5]"
			.. "label[0.6,0.5;Audio volume (percent)]"
			.. "label[0.7,1.3;Music]"
			.. ("dropdown[4,1;3,0.8;music;%s;%d]"):format(choices, volume(name, "music") / 10 + 1)
			.. "label[0.7,2.4;Effects and ambience]"
			.. ("dropdown[4,2.1;3,0.8;effects;%s;%d]"):format(choices, volume(name, "effects") / 10 + 1)
			.. "button_exit[2.5,3.5;3,0.8;save;Apply]")
	end

	function audio.receive(name, fields)
		if not fields.save then return end
		local music, effects = tonumber(fields.music), tonumber(fields.effects)
		local function valid(value)
			return value and value >= 0 and value <= 100 and value % 10 == 0
		end
		if not valid(music) or not valid(effects) then
			api.chat_send_player(name, "Invalid audio settings. Please try /audio again.")
			api.log("warning", "[ww_race] Invalid audio settings submitted by " .. name)
			return
		end
		local old_music, old_effects = volume(name, "music"), volume(name, "effects")
		storage:set_string("audio_music_" .. name, tostring(music))
		storage:set_string("audio_effects_" .. name, tostring(effects))
		local session = active[name]
		if session and music ~= old_music then
			stop_handle(session, "music")
			start_music(name, session)
		end
		if session and effects ~= old_effects then stop_handle(session, "engine") end
		api.chat_send_player(name, ("Audio: music %d%%, effects %d%%."):format(music, effects))
	end

	return audio
end
