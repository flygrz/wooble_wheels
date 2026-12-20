return function(create_audio)
	local saved, playing, calls, messages = {}, {}, {}, {}
	local api = {}
	function api.sound_play(sound, params, ephemeral)
		local handle = #calls + 1
		local call = {sound = sound, params = params, ephemeral = ephemeral}
		calls[handle] = call
		if not ephemeral then playing[handle] = call end
		return handle
	end
	function api.sound_stop(handle) playing[handle] = nil end
	function api.show_formspec(name, form, spec)
		messages[#messages + 1] = {name = name, form = form, spec = spec}
	end
	function api.chat_send_player(name, text) messages[#messages + 1] = {name = name, text = text} end
	function api.log() end
	local storage = {
		get_string = function(_, key) return saved[key] or "" end,
		set_string = function(_, key, value) saved[key] = value end,
	}
	local audio = create_audio(api, storage)
	local function count(name, sound)
		local n = 0
		for _, call in pairs(playing) do
			if call.params.to_player == name and (not sound or call.sound == sound) then n = n + 1 end
		end
		return n
	end
	local function last_sound() return calls[#calls].sound end
	local idle = {speed = 0, lap = 1, finished = false, wrong_way = false}
	local moving = {speed = 2, lap = 1, finished = false, wrong_way = false}
	audio.start("one", "meadow")
	audio.start("two", "castle")
	assert(count("one", "ww_music_meadow") == 1 and count("two", "ww_music_castle") == 1)
	audio.collision("one")
	assert(last_sound() == "ww_note_c", "kart contact cue missing")
	local collision_count = #calls
	audio.collision("one")
	assert(#calls == collision_count, "kart contact cue ignored its cooldown")
	audio.step("one", moving, idle, 0.1)
	audio.step("one", moving, moving, 0.1)
	assert(count("one", "ww_engine") == 1 and count("two", "ww_engine") == 0)
	local paused = {speed = 2, lap = 1, finished = false, wrong_way = false, phase = "paused"}
	audio.step("one", paused, moving, 0.1)
	assert(count("one", "ww_engine") == 0 and count("one", "ww_music_meadow") == 1,
		"pausing did not stop the engine while keeping race music")
	local lava = {speed = 2, lap = 1, finished = false, wrong_way = false, surface = "lava"}
	local road = {speed = 2, lap = 1, finished = false, wrong_way = false, surface = "road"}
	audio.step("one", lava, road, 0.1)
	assert(last_sound() == "ww_lava_bubble", "lava entry effect missing")
	audio.step("one", lava, lava, 0.1)
	assert(last_sound() == "ww_lava_bubble", "lava effect repeated while still in lava")
	audio.receive("one", {save = true, music = "0", effects = "0"})
	assert(count("one") == 0 and count("two", "ww_music_castle") == 1)
	local before = #calls
	audio.step("one", moving, idle, 30)
	assert(#calls == before, "muted effects played")
	audio.receive("one", {save = true, music = "50", effects = "80"})
	assert(count("one", "ww_music_meadow") == 1 and saved.audio_music_one == "50")
	assert(count("two", "ww_music_castle") == 1, "other player's audio changed")
	audio.step("one", moving, idle, 0.1)
	assert(count("one", "ww_engine") == 1)
	local lap = {speed = 2, lap = 2, finished = false, wrong_way = false}
	audio.step("one", lap, moving, 0.1)
	assert(last_sound() == "ww_note_e", "lap sound missing")
	local wrong = {speed = 2, lap = 2, finished = false, wrong_way = true}
	audio.step("one", wrong, lap, 0.1)
	assert(last_sound() == "ww_note_c", "wrong-way sound missing")
	local finished = {speed = 0, lap = 3, finished = true, wrong_way = false}
	audio.step("one", finished, wrong, 0.1)
	assert(last_sound() == "ww_note_g" and count("one", "ww_engine") == 0)
	audio.step("one", finished, finished, 30)
	assert(last_sound() == "ww_note_g", "finished race played ambience")
	audio.reset("one")
	assert(last_sound() == "ww_note_c")
	audio.start("one", "dinosaur")
	assert(count("one", "ww_music_meadow") == 0 and count("one", "ww_music_dinosaur") == 1)
	audio.step("one", idle, idle, 8)
	assert(last_sound() == "ww_ambience_dinosaur")
	audio.receive("one", {save = true, music = "-1", effects = "20"})
	assert(saved.audio_music_one == "50", "invalid setting changed preferences")
	audio.show("one")
	assert(messages[#messages].form == "ww_race:audio" and messages[#messages].spec:find("music", 1, true))
	audio.stop("one")
	assert(count("one") == 0 and count("two", "ww_music_castle") == 1)
	audio.stop("two")
	assert(count("two") == 0)
	local restarted = create_audio(api, storage)
	restarted.start("one", "castle")
	assert(count("one", "ww_music_castle") == 1 and calls[#calls - 1].params.gain == 0.2,
		"saved music volume was not restored")
	restarted.start("one", "monster")
	assert(count("one", "ww_music_monster") == 1)
	restarted.step("one", idle, idle, 8)
	assert(last_sound() == "ww_ambience_monster", "monster ambience missing")
	restarted.step("one", idle, idle, 25)
	assert(last_sound() == "ww_lava_bubble", "lava ambience missing")
	restarted.start("one", "aquapark")
	assert(count("one", "ww_music_meadow") == 1, "aquapark music missing")
	restarted.step("one", idle, idle, 8)
	assert(last_sound() == "ww_ambience_aquapark", "aquapark ambience missing")
	restarted.receive("one", {save = true, music = "50", effects = "0"})
	local muted_count = #calls
	restarted.step("one", idle, idle, 25)
	restarted.step("one", idle, idle, 25)
	assert(#calls == muted_count, "muted aquapark ambience played")
	restarted.receive("one", {save = true, music = "50", effects = "80"})
	restarted.start("one", "farm")
	assert(count("one", "ww_music_meadow") == 1, "farm music missing")
	restarted.step("one", idle, idle, 8)
	assert(last_sound() == "ww_ambience_farm", "farm ambience missing")
	restarted.stop("one")
end
