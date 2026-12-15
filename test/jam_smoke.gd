extends Node
## Headless smoke test scene: boots JAMMED!, starts a jam, exercises actions
## and prints layout diagnostics. Run with:
##   godot --headless --path . res://test/jam_smoke.tscn

var main: JamMain


func _ready() -> void:
	await get_tree().process_frame
	var packed: PackedScene = load("res://scenes/jam_main.tscn")
	main = packed.instantiate() as JamMain
	add_child(main)
	await get_tree().process_frame
	print("TITLE OK: ", main.current_screen)
	main._show_brief(0)
	await get_tree().process_frame
	print("BRIEF OK: ", main.current_screen)
	main._select_pitch(0)
	main._start_from_brief()
	await get_tree().create_timer(1.0).timeout
	print("GAME OK: ", main.current_screen, " started=", main.run.started if main.run != null else false)
	if main.tutorial_active:
		main._finish_tutorial()
	await get_tree().process_frame
	for id: String in main.feature_cards:
		var card: JamCards.FeatureCard = main.feature_cards[id]
		print("CARD ", id, " size=", card.size, " desc=", card._desc_label.text, " dsize=", card._desc_label.size, " dpos=", card._desc_label.global_position, " name=", card._name_label.text, " nsize=", card._name_label.size)
	print("HAND ", main.run.hand.size(), " FEATURES ", main.run.features.size(), " BUGS ", main.run.bugs.size())
	main._on_feature_chosen(str(main.run.hand[0].id))
	await get_tree().process_frame
	print("AFTER BUILD: implemented=", main.run.implemented, " energy=", main.run.energy, " time=", main.run.time_left, " bugs=", main.run.bugs.size())
	for i in 4:
		main.run.tick(1.0)
	main._on_action_button("devlog")
	main._on_action_button("rest")
	await get_tree().process_frame
	print("AFTER ACTIONS: devlogs=", main.run.devlogs, " engagement=", main.run.engagement, " energy=", main.run.energy, " logs=", main.run.log_entries.size())
	main.run.time_left = 0.2
	main.run.tick(0.3)
	await get_tree().create_timer(1.4).timeout
	print("RESULTS OK: screen=", main.current_screen, " score=", main.run.result.get("score", -1), " grade=", main.run.result.get("grade", "?"))
	get_tree().quit(0)
