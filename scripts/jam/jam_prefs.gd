class_name JamPrefs
extends RefCounted
## Small local save for accessibility settings, tutorial and campaign progress.

const PATH := "user://jammed_prefs.json"

var tutorial_done := false
var music_volume := 72.0
var sfx_volume := 80.0
var ui_volume := 78.0
var screen_shake := true
var reduced_motion := false
var high_contrast := false
var colorblind := true
var campaign_best: Array = [0, 0, 0]
var campaign_unlocked := 0
var total_runs := 0


func load_prefs() -> void:
	if not FileAccess.file_exists(PATH):
		return
	var file := FileAccess.open(PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		return
	var data: Dictionary = parsed
	tutorial_done = bool(data.get("tutorial_done", false))
	music_volume = clampf(float(data.get("music_volume", 72.0)), 0.0, 100.0)
	sfx_volume = clampf(float(data.get("sfx_volume", 80.0)), 0.0, 100.0)
	ui_volume = clampf(float(data.get("ui_volume", 78.0)), 0.0, 100.0)
	screen_shake = bool(data.get("screen_shake", true))
	reduced_motion = bool(data.get("reduced_motion", false))
	high_contrast = bool(data.get("high_contrast", false))
	colorblind = bool(data.get("colorblind", true))
	campaign_unlocked = clampi(int(data.get("campaign_unlocked", 0)), 0, JamData.jam_count() - 1)
	total_runs = maxi(0, int(data.get("total_runs", 0)))
	campaign_best = [0, 0, 0]
	var stored: Variant = data.get("campaign_best", [])
	if stored is Array:
		for i in mini(3, (stored as Array).size()):
			campaign_best[i] = maxi(0, int(stored[i]))


func save_prefs() -> void:
	var data := {
		"tutorial_done": tutorial_done,
		"music_volume": music_volume,
		"sfx_volume": sfx_volume,
		"ui_volume": ui_volume,
		"screen_shake": screen_shake,
		"reduced_motion": reduced_motion,
		"high_contrast": high_contrast,
		"colorblind": colorblind,
		"campaign_best": campaign_best,
		"campaign_unlocked": campaign_unlocked,
		"total_runs": total_runs,
	}
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(data, "  "))
	file.close()


func record_jam(index: int, score: int) -> void:
	var i := clampi(index, 0, 2)
	campaign_best[i] = maxi(int(campaign_best[i]), score)
	campaign_unlocked = clampi(maxi(campaign_unlocked, i + 1), 0, JamData.jam_count() - 1)
	total_runs += 1
	save_prefs()


func campaign_complete() -> bool:
	for i in JamData.jam_count():
		if int(campaign_best[i]) <= 0:
			return false
	return true


func campaign_total() -> int:
	var total := 0
	for i in JamData.jam_count():
		total += int(campaign_best[i])
	return total


func campaign_ending() -> Dictionary:
	var total := campaign_total()
	if total >= 2250:
		return JamData.CAMPAIGN_ENDINGS["legends"]
	if total >= 1800:
		return JamData.CAMPAIGN_ENDINGS["heroes"]
	if total >= 1250:
		return JamData.CAMPAIGN_ENDINGS["underdogs"]
	return JamData.CAMPAIGN_ENDINGS["cautionary"]
