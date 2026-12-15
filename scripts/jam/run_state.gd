class_name JamRun
extends RefCounted
## Authoritative simulation for one jam. Presentation reads this; it never owns rules.

signal state_changed
signal phase_changed(phase_id: String, phase_name: String)
signal event_opened(event: Dictionary)
signal event_closed
signal toast(text: String, color: String)
signal mika_says(text: String, mood: String)
signal fx_requested(kind: String, strength: float)
signal warning(seconds_left: int)
signal finished(result: Dictionary)
signal rival_event(rival_name: String, text: String)

const PHASE_ORDER := ["production", "bugfix", "polish", "submission"]
const PHASE_NAMES := {
	"production": "PRODUCTION",
	"bugfix": "BUG-FIX",
	"polish": "POLISH",
	"submission": "SUBMIT",
}
const PHASE_FRACTIONS := {"production": 0.52, "bugfix": 0.78, "polish": 0.92, "submission": 1.0}
const MAX_BUGS := 6
const MAX_SEVERITY := 3
const COFFEE_MAX := 2

var jam_index := 0
var jam: Dictionary = {}
var duration := 150.0
var time_left := 150.0
var phase := "ideation"
var started := false
var ended := false
var event_open := false
var event_data: Dictionary = {}
var event_id := ""

var pitch: Dictionary = {}
var pitch_effects: Dictionary = {}
var energy := 100.0
var morale := 65.0
var hype := 10.0
var engagement := 0.0
var polish := 5.0
var qa := 0.0
var crashes := 0
var coffee := COFFEE_MAX
var crunch := false
var celebrate_ready := false
var milestone_done := false
var tutorial := false

var bugs: Array[Dictionary] = []
var features: Array[Dictionary] = []
var deck: Array[Dictionary] = []
var hand: Array[Dictionary] = []
var implemented: Array[String] = []
var feature_quality_sum := 0.0
var optional_built := 0
var bugs_fixed := 0
var bugs_made := 0
var devlogs := 0
var viral_posts := 0
var events_seen: Array[String] = []
var choices_made: Array[String] = []
var best_feature_name := ""
var worst_bug_type := ""
var energy_low := false
var morale_low := false
var devlog_cooldown := 0.0
var next_event_timer := 0.0
var used_events: Array[String] = []
var rivals: Array[Dictionary] = []
var log_entries: Array[Dictionary] = []
var warning_levels_hit: Array[int] = []
var pressure := false
var _bug_serial := 0
var _feature_serial := 0
var _last_mood := "focused"
var _rival_taunt_timer := 8.0
var _rival_burst_timer := 6.0
var _clock_pulse := 0.0
var result: Dictionary = {}


func setup(index: int, is_tutorial: bool = false) -> void:
	jam_index = clampi(index, 0, JamData.jam_count() - 1)
	jam = JamData.get_jam(jam_index)
	duration = float(jam.duration)
	time_left = duration
	tutorial = is_tutorial
	phase = "ideation"
	started = false
	ended = false
	event_open = false
	event_data = {}
	event_id = ""
	pitch = {}
	pitch_effects = {}
	energy = 100.0
	morale = 65.0
	hype = 10.0
	engagement = 0.0
	polish = 5.0
	qa = 0.0
	crashes = 0
	coffee = COFFEE_MAX
	crunch = false
	celebrate_ready = false
	milestone_done = false
	bugs.clear()
	features.clear()
	deck.clear()
	hand.clear()
	implemented.clear()
	feature_quality_sum = 0.0
	optional_built = 0
	bugs_fixed = 0
	bugs_made = 0
	devlogs = 0
	viral_posts = 0
	events_seen.clear()
	choices_made.clear()
	best_feature_name = ""
	worst_bug_type = ""
	energy_low = false
	morale_low = false
	devlog_cooldown = 0.0
	next_event_timer = randf_range(20.0, 28.0)
	used_events.clear()
	log_entries.clear()
	warning_levels_hit.clear()
	pressure = false
	_bug_serial = 0
	_feature_serial = 0
	_last_mood = "focused"
	_rival_taunt_timer = randf_range(7.0, 11.0)
	_rival_burst_timer = 6.0
	result = {}
	for feature: Dictionary in jam.get("features", []):
		var copy: Dictionary = feature.duplicate(true)
		copy["quality"] = 0.0
		features.append(copy)
	_rebuild_deck()
	_draw_hand()
	_setup_rivals()
	emit_signal("state_changed")


func _setup_rivals() -> void:
	rivals.clear()
	for rival_data: Dictionary in jam.get("rivals", []):
		var rival: Dictionary = rival_data.duplicate(true)
		rival["progress"] = randf_range(0.0, 4.0)
		rival["hype"] = randf_range(4.0, 12.0)
		rival["shipped"] = false
		rival["status"] = "cooking"
		rival["taunt"] = ""
		rival["taunt_timer"] = randf_range(4.0, 10.0)
		rival["rank"] = 0
		rivals.append(rival)


func _rebuild_deck() -> void:
	deck.clear()
	for feature: Dictionary in features:
		if bool(feature.required):
			deck.append(feature)
	for feature: Dictionary in features:
		if not bool(feature.required):
			deck.append(feature)


func _draw_hand() -> void:
	hand.clear()
	for feature: Dictionary in deck:
		if hand.size() >= 3:
			break
		if not implemented.has(str(feature.id)):
			hand.append(feature)


func get_required_total() -> int:
	return int(jam.get("required", 3))


func get_required_done() -> int:
	var count := 0
	for feature: Dictionary in features:
		if bool(feature.required) and implemented.has(str(feature.id)):
			count += 1
	return count


func get_completeness_ratio() -> float:
	return float(get_required_done()) / float(maxi(1, get_required_total()))


func get_stability() -> float:
	var pressure_sum := 0.0
	for bug: Dictionary in bugs:
		pressure_sum += float(bug.severity) * 6.0
	return clampf(100.0 - pressure_sum - float(crashes) * 8.0 + qa * 0.4, 0.0, 100.0)


func get_avg_quality() -> float:
	if implemented.is_empty():
		return 0.0
	return feature_quality_sum / float(implemented.size())


func get_phase_fraction() -> float:
	return clampf(1.0 - time_left / maxf(1.0, duration), 0.0, 1.0)


func get_mika_mood() -> String:
	if morale < 18.0 or energy < 15.0:
		return "exhausted"
	if morale < 40.0:
		return "worried"
	if hype > 65.0:
		return "hyped"
	if crunch:
		return "chaotic"
	return "focused"


func get_mika_expression() -> String:
	var mood := get_mika_mood()
	match mood:
		"exhausted":
			return "sleepy"
		"worried":
			return "worried"
		"hyped":
			return "excited"
		"chaotic":
			return "shock"
		_:
			return "happy"


func is_final_stretch() -> bool:
	return started and time_left <= duration * 0.22


func can_ship() -> bool:
	if ended:
		return false
	return get_required_done() >= get_required_total() or phase in ["polish", "submission"] or time_left <= 30.0


func begin_with_pitch(index: int) -> bool:
	if started or ended:
		return false
	var pitches: Array = jam.get("pitches", [])
	if index < 0 or index >= pitches.size():
		return false
	pitch = (pitches[index] as Dictionary).duplicate(true)
	pitch_effects = (pitch.get("effects", {}) as Dictionary).duplicate(true)
	energy = clampf(energy + float(pitch_effects.get("energy", 0.0)), 0.0, 100.0)
	morale = clampf(morale + float(pitch_effects.get("morale", 0.0)), 0.0, 100.0)
	polish = clampf(polish + float(pitch_effects.get("polish", 0.0)), 0.0, 100.0)
	phase = "production"
	started = true
	emit_signal("phase_changed", phase, str(PHASE_NAMES[phase]))
	emit_signal("mika_says", JamData.get_mika_line("start"), "happy")
	emit_signal("toast", "PITCH LOCKED: %s" % str(pitch.name), str(pitch.get("color", "#39e6ff")))
	emit_signal("fx_requested", "confetti", 0.6)
	emit_signal("state_changed")
	return true


func tick(delta: float) -> void:
	if not started or ended:
		return
	if event_open:
		return
	time_left = maxf(0.0, time_left - delta)
	devlog_cooldown = maxf(0.0, devlog_cooldown - delta)
	_clock_pulse += delta
	# Slow natural pressure: overwork and deadline anxiety.
	morale = clampf(morale - 0.035 * delta, 0.0, 100.0)
	if crunch:
		morale = clampf(morale - 0.62 * delta, 0.0, 100.0)
		energy = clampf(energy - 0.35 * delta, 0.0, 100.0)
		if energy < 8.0 or morale < 6.0:
			crunch = false
			emit_signal("toast", "Crunch mode off. Your body filed a complaint.", "#ff5a5a")
			emit_signal("state_changed")
	hype = clampf(hype - 0.018 * delta, 0.0, 100.0)
	engagement = clampf(engagement - 0.035 * delta, 0.0, 100.0)
	if energy < 20.0:
		energy_low = true
	if morale < 20.0:
		morale_low = true
	_update_bugs(delta)
	_update_rivals(delta)
	_update_events(delta)
	_update_phase()
	_update_warnings()
	pressure = is_final_stretch()
	if time_left <= 0.0:
		_finish(true)
	emit_signal("state_changed")


func _update_phase() -> void:
	var fraction := get_phase_fraction()
	var next_phase := "submission"
	if fraction < float(PHASE_FRACTIONS["production"]):
		next_phase = "production"
	elif fraction < float(PHASE_FRACTIONS["bugfix"]):
		next_phase = "bugfix"
	elif fraction < float(PHASE_FRACTIONS["polish"]):
		next_phase = "polish"
	if next_phase != phase and started and not ended:
		phase = next_phase
		emit_signal("phase_changed", phase, str(PHASE_NAMES[phase]))
		emit_signal("fx_requested", "phase", 0.8)
		var line := ""
		match phase:
			"bugfix":
				line = "Bug-fix phase. The bugs know. They can smell fear."
			"polish":
				line = "Polish phase. Make it shine before it collapses."
			"submission":
				line = "Submission window. Ship it. SHIP IT."
		if not line.is_empty():
			emit_signal("toast", "PHASE: %s" % str(PHASE_NAMES[phase]), "#ffb03a")
			emit_signal("mika_says", line, "shock" if phase == "submission" else "worried")


func _update_warnings() -> void:
	var thresholds := [45, 30, 20, 10, 5]
	for threshold: int in thresholds:
		if time_left <= float(threshold) and not warning_levels_hit.has(threshold):
			warning_levels_hit.append(threshold)
			emit_signal("warning", threshold)
			if threshold <= 10:
				emit_signal("fx_requested", "warning", 0.7)
				emit_signal("toast", "%d SECONDS. SHIP SOMETHING." % threshold, "#ff5a5a")


func _update_bugs(delta: float) -> void:
	var phase_mult := 1.0
	match phase:
		"bugfix":
			phase_mult = 0.7
		"polish":
			phase_mult = 0.56
		"submission":
			phase_mult = 0.45
	var spawns: Array[String] = []
	for bug: Dictionary in bugs.duplicate():
		bug.age = float(bug.age) + delta
		bug.next_spawn = float(bug.next_spawn) - delta * phase_mult
		if float(bug.next_spawn) <= 0.0 and not ended:
			bug.next_spawn = randf_range(11.0, 17.0)
			if bugs.size() + spawns.size() < MAX_BUGS:
				spawns.append(str(bug.type))
			else:
				_crash("The bug board is full. The build gives up.")
				break
	for type_id: String in spawns:
		_spawn_bug(type_id, "multiply")
	if bugs.size() >= 4 and randf() < 0.00045 * delta * 60.0:
		_crash("Too many bugs. The build crashes in front of everyone.")


func _update_rivals(delta: float) -> void:
	if ended:
		return
	_rival_burst_timer -= delta
	for rival: Dictionary in rivals:
		if bool(rival.shipped):
			continue
		var rate := float(rival.rate) * (1.0 + 0.12 * float(jam.difficulty))
		var quirk := str(rival.quirk)
		var elapsed_fraction := get_phase_fraction()
		if quirk == "fast_start":
			rate *= 1.28 if elapsed_fraction < 0.42 else 0.82
		elif quirk == "bursty":
			rate *= 1.05
			if _rival_burst_timer <= 0.0:
				_rival_burst_timer = randf_range(7.0, 12.0)
				if randf() < 0.55:
					rival.progress = clampf(float(rival.progress) + randf_range(3.0, 7.0), 0.0, 100.0)
					rival.status = "surging"
				elif randf() < 0.35:
					rival.progress = clampf(float(rival.progress) - randf_range(2.0, 5.0), 0.0, 100.0)
					rival.status = "on fire"
		rival.progress = clampf(float(rival.progress) + rate * delta, 0.0, 100.0)
		rival.hype = clampf(float(rival.hype) + float(rival.hype_rate) * 0.24 * delta, 0.0, 100.0)
		if float(rival.progress) >= 100.0:
			rival.shipped = true
			rival.progress = 100.0
			rival.status = "shipped"
			emit_signal("rival_event", str(rival.name), "just shipped their jam entry. The feed is going wild.")
		elif str(rival.status) == "cooking" and float(rival.progress) > 55.0:
			rival.status = "sweating"
		rival.taunt_timer = float(rival.taunt_timer) - delta
		if float(rival.taunt_timer) <= 0.0 and not ended:
			rival.taunt_timer = randf_range(14.0, 24.0)
			if randf() < 0.45:
				var line := JamData.get_rival_taunt(str(rival.id))
				rival.taunt = line
				emit_signal("rival_event", str(rival.name), line)
				if get_projected_score() < get_best_rival_score():
					morale = clampf(morale - 1.5, 0.0, 100.0)
					emit_signal("mika_says", "They're ahead. I'm choosing to find that motivating.", "worried")


func _update_events(delta: float) -> void:
	if event_open or ended:
		return
	next_event_timer -= delta
	if next_event_timer <= 0.0:
		next_event_timer = randf_range(26.0, 36.0)
		_open_random_event()


func _open_random_event() -> void:
	var pool: Array = jam.get("event_pool", [])
	var candidates: Array[String] = []
	for id: Variant in pool:
		var key := str(id)
		if not used_events.has(key):
			candidates.append(key)
	if candidates.is_empty():
		for id: Variant in pool:
			candidates.append(str(id))
	if candidates.is_empty():
		return
	event_id = candidates[randi() % candidates.size()]
	used_events.append(event_id)
	events_seen.append(event_id)
	event_data = JamData.get_event(event_id)
	if event_data.is_empty():
		return
	event_open = true
	emit_signal("event_opened", event_data)
	emit_signal("state_changed")


func resolve_event(index: int) -> bool:
	if not event_open:
		return false
	var choices: Array = event_data.get("choices", [])
	if index < 0 or index >= choices.size():
		return false
	var choice: Dictionary = choices[index]
	var effects: Dictionary = choice.get("effects", {})
	choices_made.append("%s: %s" % [str(event_data.get("title", "Event")), str(choice.get("label", "Choice"))])
	event_open = false
	event_id = ""
	event_data = {}
	_apply_effects(effects)
	emit_signal("event_closed")
	emit_signal("toast", str(choice.get("result", "Noted.")), "#b6ff5c")
	emit_signal("mika_says", _event_mika_line(effects), "happy" if float(effects.get("morale", 0.0)) >= 0.0 else "worried")
	emit_signal("state_changed")
	if time_left <= 0.0:
		_finish(true)
	return true


func _event_mika_line(effects: Dictionary) -> String:
	if float(effects.get("morale", 0.0)) < -4.0:
		return "That was a choice. I respect it. I'm also updating my resume."
	if float(effects.get("hype", 0.0)) > 8.0:
		return "The feed is eating this up. We're so back."
	if int(effects.get("bugs", 0)) > 0:
		return "You let it in. You let the bug in."
	return "Okay. New information. We adapt."


func _apply_effects(effects: Dictionary) -> void:
	energy = clampf(energy + float(effects.get("energy", 0.0)), 0.0, 100.0)
	morale = clampf(morale + float(effects.get("morale", 0.0)), 0.0, 100.0)
	hype = clampf(hype + float(effects.get("hype", 0.0)), 0.0, 100.0)
	engagement = clampf(engagement + float(effects.get("engagement", 0.0)), 0.0, 100.0)
	polish = clampf(polish + float(effects.get("polish", 0.0)), 0.0, 100.0)
	qa = maxf(0.0, qa + float(effects.get("qa", 0.0)))
	time_left = maxf(0.0, time_left + float(effects.get("time", 0.0)))
	if effects.has("bugs"):
		var count := int(effects.get("bugs", 0))
		var type_id := str(effects.get("bug_type", ""))
		for i in count:
			_spawn_bug(type_id, "event")
	if effects.has("crash_chance") and randf() < float(effects.get("crash_chance", 0.0)):
		_crash("The risky choice backfires. The build crashes.")
	emit_signal("state_changed")


func _spawn_bug(type_id: String = "", cause: String = "feature") -> void:
	if ended:
		return
	if bugs.size() >= MAX_BUGS:
		_crash("The bug board overflows. The build crashes.")
		return
	var pool: Array = jam.get("bug_pool", ["logic", "visual", "audio", "crash", "weird"])
	if type_id.is_empty() or not pool.has(type_id):
		type_id = str(pool[randi() % pool.size()])
	var type_data := JamData.get_bug_type(type_id)
	var symptoms: Array = type_data.get("symptoms", ["Something is wrong."])
	var bug := {
		"id": "bug_%d" % _bug_serial,
		"type": type_id,
		"name": str(type_data.get("name", "Bug")),
		"tool": str(type_data.get("tool", "stack")),
		"color": str(type_data.get("color", "#ff5a5a")),
		"glyph": str(type_data.get("glyph", "?")),
		"symptom": str(symptoms[randi() % symptoms.size()]),
		"severity": 1,
		"age": 0.0,
		"next_spawn": randf_range(11.0, 17.0),
		"cause": cause,
	}
	_bug_serial += 1
	bugs.append(bug)
	bugs_made += 1
	worst_bug_type = type_id
	emit_signal("fx_requested", "bug", 0.5)
	emit_signal("mika_says", JamData.get_mika_line("bug"), "worried")
	emit_signal("state_changed")


func _crash(reason: String) -> void:
	crashes += 1
	time_left = maxf(0.0, time_left - 5.0)
	hype = clampf(hype - 8.0, 0.0, 100.0)
	morale = clampf(morale - 4.0, 0.0, 100.0)
	qa = maxf(0.0, qa - 4.0)
	emit_signal("toast", "BUILD CRASH! %s (-5s)" % reason, "#ff5a5a")
	emit_signal("fx_requested", "crash", 1.0)
	emit_signal("mika_says", "We lost five seconds and a little bit of our souls.", "worried")
	emit_signal("state_changed")


func _spend(cost: float) -> void:
	time_left = maxf(0.0, time_left - cost)


func can_afford(energy_cost: float) -> bool:
	return energy + 0.001 >= energy_cost


func action_cost(action_id: String) -> Dictionary:
	var time_cost := 0.0
	var energy_cost := 0.0
	var label := ""
	match action_id:
		"refactor":
			time_cost = 10.0
			energy_cost = 8.0
			label = "Refactor"
		"test":
			time_cost = 8.0
			energy_cost = 6.0
			label = "Test"
		"polish":
			time_cost = 10.0
			energy_cost = 8.0
			label = "Polish"
		"devlog":
			time_cost = 8.0
			energy_cost = 5.0
			label = "Devlog"
		"rest":
			time_cost = 14.0
			energy_cost = 0.0
			label = "Rest"
		"encourage":
			time_cost = 6.0
			energy_cost = 2.0
			label = "Encourage"
		"celebrate":
			time_cost = 4.0
			energy_cost = 0.0
			label = "Celebrate"
	if crunch and action_id not in ["rest", "encourage", "celebrate"]:
		time_cost *= 0.72
		energy_cost *= 1.45
	if phase == "submission" and action_id in ["refactor", "test"]:
		time_cost *= 0.8
	return {"time": time_cost, "energy": energy_cost, "label": label}


func perform_action(action_id: String) -> bool:
	if not started or ended or event_open:
		return false
	if time_left <= 0.5:
		return false
	var cost := action_cost(action_id)
	if not can_afford(float(cost.energy)):
		emit_signal("toast", "Not enough energy. Rest, or push through with caffeine.", "#ff5a5a")
		return false
	if action_id == "celebrate" and not celebrate_ready:
		return false
	if action_id == "devlog" and devlog_cooldown > 0.0:
		emit_signal("toast", "Devlog cooldown. The audience needs a minute to breathe.", "#ffb03a")
		return false
	_spend(float(cost.time))
	energy = clampf(energy - float(cost.energy), 0.0, 100.0)
	match action_id:
		"refactor":
			_do_refactor()
		"test":
			_do_test()
		"polish":
			_do_polish()
		"devlog":
			_do_devlog()
		"rest":
			_do_rest()
		"encourage":
			_do_encourage()
		"celebrate":
			_do_celebrate()
	emit_signal("state_changed")
	if time_left <= 0.0:
		_finish(true)
	return true


func _do_refactor() -> void:
	if bugs.is_empty():
		polish = clampf(polish + 4.0, 0.0, 100.0)
		qa = maxf(0.0, qa + 5.0)
		emit_signal("toast", "Refactored clean code. No bugs to fix. Suspicious.", "#39e6ff")
		return
	var target: Dictionary = bugs[randi() % bugs.size()]
	if randf() < 0.72:
		bugs.erase(target)
		bugs_fixed += 1
		qa = maxf(0.0, qa + 4.0)
		emit_signal("toast", "Refactored out: %s. The code breathes." % str(target.symptom), "#39e6ff")
		emit_signal("fx_requested", "fix", 0.6)
	else:
		target.severity = maxi(1, int(target.severity) - 1)
		qa = maxf(0.0, qa + 2.0)
		emit_signal("toast", "Refactor reduced severity: %s" % str(target.symptom), "#39e6ff")


func _do_test() -> void:
	qa = maxf(0.0, qa + 6.0)
	hype = clampf(hype + 1.0, 0.0, 100.0)
	if not bugs.is_empty() and randf() < 0.5:
		var target: Dictionary = bugs[randi() % bugs.size()]
		bugs.erase(target)
		bugs_fixed += 1
		emit_signal("toast", "Test caught a bug: %s. Fixed." % str(target.symptom), "#39e6ff")
		emit_signal("fx_requested", "fix", 0.5)
	else:
		emit_signal("toast", "Test suite passed. Nothing exploded. This time.", "#39e6ff")


func _do_polish() -> void:
	var amount := randf_range(7.0, 12.0)
	if phase == "polish":
		amount *= 1.3
	polish = clampf(polish + amount, 0.0, 100.0)
	hype = clampf(hype + 2.0 * float(pitch_effects.get("hype_mult", 1.0)), 0.0, 100.0)
	emit_signal("toast", "Polished the pixels. +%d polish." % int(amount), "#ff4d9d")
	emit_signal("fx_requested", "sparkle", 0.4)
	if randf() < 0.08:
		_spawn_bug("visual", "polish")


func _do_devlog() -> void:
	devlogs += 1
	devlog_cooldown = 8.0
	var kind := "generic"
	if bugs.size() >= 3:
		kind = "bug"
	elif morale < 35.0:
		kind = "low"
	elif not implemented.is_empty() and randf() < 0.55:
		kind = "feature"
	var headline := JamData.get_devlog(kind)
	var feature_name := best_feature_name
	if feature_name.is_empty() and not implemented.is_empty():
		feature_name = str(implemented[implemented.size() - 1])
	headline = headline.replace("{feature}", feature_name)
	headline = headline.replace("{bugs}", str(bugs.size()))
	headline = headline.replace("{hour}", str(12 + int(get_phase_fraction() * 36.0)))
	var viral := randf() < 0.15
	var gain := randf_range(8.0, 14.0)
	if viral:
		viral_posts += 1
		gain *= 2.0
		headline = JamData.get_devlog("viral").replace("{likes}", str(int(gain * 37.0)))
		emit_signal("fx_requested", "confetti", 0.7)
		emit_signal("toast", "DEVLOG WENT VIRAL. +%d engagement." % int(gain), "#b6ff5c")
	else:
		emit_signal("toast", "Devlog posted. +%d engagement." % int(gain), "#ffb03a")
	engagement = clampf(engagement + gain, 0.0, 100.0)
	hype = clampf(hype + randf_range(4.0, 9.0) * float(pitch_effects.get("hype_mult", 1.0)), 0.0, 100.0)
	log_entries.push_front({"headline": headline, "likes": int(gain * (31.0 if viral else 9.0)), "viral": viral})
	if log_entries.size() > 4:
		log_entries.resize(4)
	emit_signal("state_changed")


func _do_rest() -> void:
	energy = clampf(energy + 30.0, 0.0, 100.0)
	morale = clampf(morale + 4.0, 0.0, 100.0)
	hype = clampf(hype - 2.0, 0.0, 100.0)
	crunch = false
	emit_signal("mika_says", JamData.get_mika_line("rest"), "sleepy")
	emit_signal("toast", "Power nap. +30 energy. The audience waits.", "#39e6ff")


func _do_encourage() -> void:
	morale = clampf(morale + 16.0, 0.0, 100.0)
	energy = clampf(energy + 1.0, 0.0, 100.0)
	emit_signal("mika_says", JamData.get_mika_line("encourage"), "happy")
	emit_signal("toast", "Mika morale +16. The team is still in this.", "#ff4d9d")
	emit_signal("fx_requested", "hearts", 0.5)


func _do_celebrate() -> void:
	celebrate_ready = false
	morale = clampf(morale + 12.0, 0.0, 100.0)
	hype = clampf(hype + 10.0, 0.0, 100.0)
	energy = clampf(energy + 5.0, 0.0, 100.0)
	emit_signal("mika_says", "MILESTONE! We're not just surviving, we're thriving! (Please don't check the bug board.)", "excited")
	emit_signal("toast", "Milestone celebrated! +12 morale, +10 hype.", "#b6ff5c")
	emit_signal("fx_requested", "confetti", 1.0)


func toggle_crunch() -> bool:
	if not started or ended or event_open:
		return false
	if not crunch and (energy < 18.0 or morale < 10.0):
		emit_signal("toast", "Too exhausted for crunch mode. Rest or encourage first.", "#ff5a5a")
		return false
	crunch = not crunch
	emit_signal("mika_says", JamData.get_mika_line("crunch"), "chaotic")
	emit_signal("toast", "CRUNCH MODE: actions 28%% faster, 45%% more energy, morale drains." if crunch else "Crunch mode off. Breathe.", "#ff5a5a" if crunch else "#39e6ff")
	emit_signal("state_changed")
	return true


func drink_coffee() -> bool:
	if coffee <= 0 or ended:
		return false
	coffee -= 1
	energy = clampf(energy + 22.0, 0.0, 100.0)
	morale = clampf(morale - 6.0, 0.0, 100.0)
	hype = clampf(hype + 2.0, 0.0, 100.0)
	emit_signal("toast", "Coffee! +22 energy. Mika judges you silently.", "#ffb03a")
	emit_signal("fx_requested", "coffee", 0.4)
	emit_signal("state_changed")
	return true


func can_implement(feature_id: String) -> bool:
	if not started or ended or event_open or phase == "submission":
		return false
	if time_left <= 0.5 or implemented.has(feature_id):
		return false
	var feature := _find_feature(feature_id)
	if feature.is_empty():
		return false
	var cost := _feature_cost(feature)
	return can_afford(float(cost.energy))


func _find_feature(feature_id: String) -> Dictionary:
	for feature: Dictionary in features:
		if str(feature.id) == feature_id:
			return feature
	return {}


func _feature_cost(feature: Dictionary) -> Dictionary:
	var time_cost := float(feature.get("time", 10.0))
	var energy_cost := float(feature.get("energy", 8.0))
	if crunch:
		time_cost *= 0.72
		energy_cost *= 1.45
	return {"time": time_cost, "energy": energy_cost}


func feature_cost(feature_id: String) -> Dictionary:
	var feature := _find_feature(feature_id)
	if feature.is_empty():
		return {}
	return _feature_cost(feature)


func implement_feature(feature_id: String) -> bool:
	if not can_implement(feature_id):
		return false
	var feature := _find_feature(feature_id)
	var cost := _feature_cost(feature)
	_spend(float(cost.time))
	energy = clampf(energy - float(cost.energy), 0.0, 100.0)
	var quality := clampf(55.0 + energy * 0.22 + morale * 0.18 + randf_range(-8.0, 8.0), 30.0, 100.0)
	feature.quality = quality
	implemented.append(feature_id)
	feature_quality_sum += quality
	best_feature_name = str(feature.name)
	if not bool(feature.required):
		optional_built += 1
	hype = clampf(hype + float(feature.hype) * float(pitch_effects.get("hype_mult", 1.0)), 0.0, 100.0)
	var bug_chance := float(feature.bug) * float(pitch_effects.get("bug_mult", 1.0))
	bug_chance += (1.0 - morale / 100.0) * 0.10
	if phase == "bugfix":
		bug_chance += 0.05
	if tutorial:
		bug_chance *= 0.6
	if randf() < bug_chance:
		_spawn_bug(str(feature.get("bug_type", "")), "feature")
	emit_signal("toast", "Built %s! Quality %d%%. +%d hype." % [str(feature.name), int(quality), int(feature.hype)], "#39e6ff")
	emit_signal("mika_says", JamData.get_mika_line("feature"), "excited")
	emit_signal("fx_requested", "build", 0.7)
	_draw_hand()
	if get_required_done() >= get_required_total() and not milestone_done:
		milestone_done = true
		celebrate_ready = true
		morale = clampf(morale + 8.0, 0.0, 100.0)
		hype = clampf(hype + 10.0, 0.0, 100.0)
		emit_signal("toast", "VERTICAL SLICE! All required features are in. Celebrate!", "#b6ff5c")
		emit_signal("fx_requested", "confetti", 1.0)
	emit_signal("state_changed")
	if time_left <= 0.0:
		_finish(true)
	return true


func apply_tool(bug_id: String, tool_id: String) -> bool:
	if not started or ended or event_open:
		return false
	var target: Dictionary = {}
	for bug: Dictionary in bugs:
		if str(bug.id) == bug_id:
			target = bug
			break
	if target.is_empty():
		return false
	if energy < 4.0:
		emit_signal("toast", "Not enough energy to debug. Rest first.", "#ff5a5a")
		return false
	_spend(4.0)
	energy = clampf(energy - 4.0, 0.0, 100.0)
	if tool_id == str(target.tool):
		bugs.erase(target)
		bugs_fixed += 1
		qa = maxf(0.0, qa + 3.0 + float(pitch_effects.get("qa_bonus", 0.0)))
		hype = clampf(hype + 2.0, 0.0, 100.0)
		emit_signal("toast", "Fixed: %s. The %s worked." % [str(target.symptom), str(tool_id)], "#b6ff5c")
		emit_signal("mika_says", JamData.get_mika_line("fix"), "happy")
		emit_signal("fx_requested", "fix", 0.7)
	else:
		target.severity = mini(MAX_SEVERITY, int(target.severity) + 1)
		target.age = 0.0
		_spend(4.0)
		morale = clampf(morale - 2.0, 0.0, 100.0)
		emit_signal("toast", "WRONG TOOL. %s is now worse. (+4s)" % str(target.symptom), "#ff5a5a")
		emit_signal("mika_says", JamData.get_mika_line("wrong"), "worried")
		emit_signal("fx_requested", "wrong", 0.8)
		if randf() < 0.3 and bugs.size() < MAX_BUGS:
			_spawn_bug(str(target.type), "wrong_tool")
	emit_signal("state_changed")
	if time_left <= 0.0:
		_finish(true)
	return true


func _finish(missed: bool) -> void:
	if ended:
		return
	ended = true
	started = false
	event_open = false
	crunch = false
	result = _build_result(missed)
	emit_signal("finished", result)
	emit_signal("state_changed")


func ship() -> bool:
	if ended or not started:
		return false
	_finish(false)
	return true


func _build_result(missed: bool) -> Dictionary:
	var required_total := get_required_total()
	var required_done := get_required_done()
	var stability := get_stability()
	var avg_quality := get_avg_quality()
	var team_avg := (energy + morale) * 0.5
	var completeness_points := (float(required_done) / float(maxi(1, required_total))) * 250.0
	completeness_points += float(mini(optional_built, 3)) * 18.0
	completeness_points += avg_quality * 0.30
	completeness_points = minf(completeness_points, 330.0)
	var stability_points := stability * 1.9
	var polish_points := polish * 1.4
	var hype_points := hype * 1.4
	var team_points := team_avg * 1.1
	var engagement_points := engagement * 1.0
	var positive := completeness_points + stability_points + polish_points + hype_points + team_points + engagement_points
	positive *= float(pitch_effects.get("score_mult", 1.0))
	var early_bonus := 0.0
	if not missed and time_left > 10.0:
		early_bonus = minf(30.0, time_left * 1.5)
	var bug_penalty := 0.0
	for bug: Dictionary in bugs:
		if int(bug.severity) >= 3:
			bug_penalty += 12.0
	bug_penalty += float(crashes) * 15.0
	var raw_score := positive + early_bonus - bug_penalty
	if missed:
		raw_score *= 0.25
	var score := int(clampf(raw_score, 0.0, 1000.0))
	var grade := "D"
	if missed:
		grade = "F"
	elif score >= 850:
		grade = "S"
	elif score >= 720:
		grade = "A"
	elif score >= 580:
		grade = "B"
	elif score >= 420:
		grade = "C"
	var ending_id := "glitch"
	if missed:
		ending_id = "missed"
	elif score >= 850 and required_done >= required_total:
		ending_id = "legend"
	elif score >= 700:
		ending_id = "darling"
	elif score >= 540:
		ending_id = "cult"
	elif energy < 18.0 or morale < 18.0:
		ending_id = "burnout"
	var ending := JamData.get_ending(ending_id)
	var rival_scores: Array[Dictionary] = []
	for rival: Dictionary in rivals:
		var rival_score := int(clampf(270.0 + float(rival.progress) * 5.0 + float(rival.hype) * 1.15 + float(jam.difficulty) * 18.0 + randf_range(-55.0, 75.0), 0.0, 1000.0))
		if bool(rival.shipped):
			rival_score += 25
		rival_scores.append({"id": rival.id, "name": rival.name, "score": rival_score, "progress": rival.progress, "shipped": rival.shipped, "color": rival.color, "tag": rival.tag})
	rival_scores.append({"id": "player", "name": JamData.TEAM_NAME, "score": score, "progress": get_completeness_ratio() * 100.0, "shipped": not missed, "color": "#39e6ff", "tag": "YOU"})
	rival_scores.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.score) > int(b.score))
	var rank := 1
	for i in rival_scores.size():
		if str(rival_scores[i].id) == "player":
			rank = i + 1
			break
	var postmortem := _postmortem(missed, score, rank, ending_id)
	return {
		"jam_index": jam_index,
		"jam_title": str(jam.title),
		"missed": missed,
		"score": score,
		"grade": grade,
		"ending_id": ending_id,
		"ending": ending,
		"rank": rank,
		"rankings": rival_scores,
		"required_done": required_done,
		"required_total": required_total,
		"optional_built": optional_built,
		"avg_quality": avg_quality,
		"stability": stability,
		"polish": polish,
		"hype": hype,
		"energy": energy,
		"morale": morale,
		"engagement": engagement,
		"bugs_fixed": bugs_fixed,
		"bugs_made": bugs_made,
		"crashes": crashes,
		"devlogs": devlogs,
		"viral_posts": viral_posts,
		"time_left": time_left,
		"pitch": str(pitch.get("name", "No pitch")),
		"postmortem": postmortem,
		"mika_quote": JamData.get_mika_line("missed" if missed else "ship"),
		"stats": {
			"energy_low": energy_low,
			"morale_low": morale_low,
			"best_feature": best_feature_name,
			"worst_bug_type": worst_bug_type,
			"events_seen": events_seen.duplicate(),
			"choices_made": choices_made.duplicate(),
		},
	}


func _postmortem(missed: bool, score: int, rank: int, ending_id: String) -> String:
	if missed:
		return "The clock hit zero with %d of %d required features in the build. %d bugs were still on the board, and the build had crashed %d times. The good news: the dog was fully implemented. The bad news: the dog was the only thing that worked." % [get_required_done(), get_required_total(), bugs.size(), crashes]
	var bits: Array[String] = []
	bits.append("You shipped %d of %d required features with %d optional extras." % [get_required_done(), get_required_total(), optional_built])
	bits.append("The build ended at %d%% stability after %d crashes and %d fixed bugs." % [int(get_stability()), crashes, bugs_fixed])
	bits.append("Mika ended at %d morale and %d energy. %s" % [int(morale), int(energy), "She is already talking about the sequel." if morale > 55.0 else "She is talking about a long nap."])
	if rank == 1:
		bits.append("You beat all three rival teams. The feed is calling it a dark horse story.")
	else:
		bits.append("You placed #%d of 4. The rivals are being normal about it on social media." % rank)
	if viral_posts > 0:
		bits.append("One devlog went viral, which is either great marketing or a sign of a broken society.")
	if best_feature_name != "":
		bits.append("MVP feature: %s. It only crashes sometimes." % best_feature_name)
	return " ".join(bits)


func get_projected_score() -> int:
	if not started and not ended:
		return 0
	if ended:
		return int(result.get("score", 0))
	var required_total := get_required_total()
	var required_done := get_required_done()
	var completeness_points := (float(required_done) / float(maxi(1, required_total))) * 250.0
	completeness_points += float(mini(optional_built, 3)) * 18.0
	completeness_points += get_avg_quality() * 0.30
	completeness_points = minf(completeness_points, 330.0)
	var positive := completeness_points + get_stability() * 1.9 + polish * 1.4 + hype * 1.4 + ((energy + morale) * 0.5) * 1.1 + engagement
	positive *= float(pitch_effects.get("score_mult", 1.0))
	return int(clampf(positive, 0.0, 1000.0))


func get_best_rival_score() -> int:
	var best := 0
	for rival: Dictionary in rivals:
		var score := int(270.0 + float(rival.progress) * 5.0 + float(rival.hype) * 1.15 + float(jam.difficulty) * 18.0)
		best = maxi(best, score)
	return best


func get_projected_rank() -> int:
	var score := get_projected_score()
	var rank := 1
	for rival: Dictionary in rivals:
		var rival_score := int(270.0 + float(rival.progress) * 5.0 + float(rival.hype) * 1.15 + float(jam.difficulty) * 18.0)
		if rival_score > score:
			rank += 1
	return rank
