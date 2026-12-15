class_name JamData
extends RefCounted
## Original content catalog for JAMMED! — a game jam sprint.
## All names, characters, jokes and text are original to this project.

const TEAM_NAME := "Team Half-Baked"

const TOOLS := [
	{"id": "stack", "name": "Stack Trace", "short": "STACK", "key": "1", "color": "#39e6ff", "glyph": "{ }", "desc": "For logic bugs. Follow the crumbs."},
	{"id": "frame", "name": "Frame Debugger", "short": "FRAME", "key": "2", "color": "#ff4d9d", "glyph": "▣", "desc": "For visual bugs. See every ugly frame."},
	{"id": "mute", "name": "Mute Button", "short": "MUTE", "key": "3", "color": "#ffb03a", "glyph": "♪", "desc": "For audio bugs. Silence the goose."},
	{"id": "helmet", "name": "Crash Helmet", "short": "HELMET", "key": "4", "color": "#ff5a5a", "glyph": "!", "desc": "For crashes. Protect your skull."},
	{"id": "duck", "name": "Rubber Duck", "short": "DUCK", "key": "5", "color": "#b6ff5c", "glyph": "?", "desc": "For weird bugs. Ask it nicely."},
]

const BUG_TYPES := {
	"logic": {
		"name": "Logic", "tool": "stack", "color": "#39e6ff", "glyph": "{ }",
		"symptoms": [
			"Null pointer in the pizza physics",
			"The score counts backwards after 42 points",
			"Gravity is applied twice on Tuesdays",
			"The win condition checks the wrong variable",
			"Jump height is measured in vibes, not pixels",
		],
	},
	"visual": {
		"name": "Visual", "tool": "frame", "color": "#ff4d9d", "glyph": "▣",
		"symptoms": [
			"Sprite flickers like a broken TV",
			"The hero's hat is now three hats",
			"A texture stretched into a scream",
			"The UI overlaps the pause button (rude)",
			"Particles are rendering as tiny regret",
		],
	},
	"audio": {
		"name": "Audio", "tool": "mute", "color": "#ffb03a", "glyph": "♪",
		"symptoms": [
			"The jump sound is a dying goose",
			"Music plays at 3x speed after a crash",
			"Every click sounds like a wet sock",
			"Silence, but ominous",
			"The dog barks in comic sans",
		],
	},
	"crash": {
		"name": "Crash", "tool": "helmet", "color": "#ff5a5a", "glyph": "!",
		"symptoms": [
			"Crashes when you sneeze near the build",
			"Black screen after the third pizza",
			"The save file has become a poem",
			"Works on Mika's machine. Only Mika's.",
			"Closing the menu closes the game",
		],
	},
	"weird": {
		"name": "Weird", "tool": "duck", "color": "#b6ff5c", "glyph": "?",
		"symptoms": [
			"NPCs speak in riddles",
			"The dog is now the main character",
			"Pizza toppings include a small sun",
			"Physics has opinions",
			"The tutorial is teaching itself",
		],
	},
}

const FEATURE_ICONS := {
	"rocket": "rocket", "pizza": "pizza", "dog": "dog", "radio": "radio",
	"ghost": "ghost", "vacuum": "vacuum", "sock": "sock", "dryer": "dryer",
	"fish": "fish", "rod": "rod", "mech": "mech", "sun": "sun",
	"camera": "camera", "music": "music", "trophy": "trophy", "wrench": "wrench",
}

const JAMS := [
	{
		"id": "cosmic_pizza",
		"number": 1,
		"title": "Cosmic Pizza Delivery",
		"theme": "ONE BUTTON, INFINITE HUNGER",
		"blurb": "A tiny delivery ship, a giant space pizza, and a gravity well that hates you. The brief says 'one button'. Mika has already added a dog.",
		"duration": 150.0,
		"difficulty": 1,
		"required": 3,
		"accent": "#39e6ff",
		"secondary": "#ff4d9d",
		"mika_intro": "Okay. Pizza. Space. One button. We can do this. Probably. Maybe.",
		"mika_outro": "We made a thing. A real thing! With a dog!",
		"features": [
			{"id": "thrust", "name": "One-Button Thrust", "category": "CORE", "required": true, "time": 11.0, "energy": 9.0, "bug": 0.22, "hype": 6.0, "desc": "Tap to fly. Hold to regret. The whole game, basically.", "icon": "rocket", "bug_type": "logic"},
			{"id": "pizza_physics", "name": "Pizza Physics", "category": "CORE", "required": true, "time": 12.0, "energy": 10.0, "bug": 0.34, "hype": 7.0, "desc": "Cheese has mass now. Gravity is personally offended.", "icon": "pizza", "bug_type": "logic"},
			{"id": "score_combo", "name": "Score & Combo", "category": "CORE", "required": true, "time": 10.0, "energy": 8.0, "bug": 0.20, "hype": 5.0, "desc": "Numbers go up. Monkey brain happy. Ship it.", "icon": "trophy", "bug_type": "logic"},
			{"id": "delivery_dog", "name": "Delivery Dog", "category": "JUICE", "required": false, "time": 9.0, "energy": 8.0, "bug": 0.24, "hype": 9.0, "desc": "A dog in a tiny hat. Instant wishlist. No further questions.", "icon": "dog", "bug_type": "weird"},
			{"id": "cosmic_radio", "name": "Cosmic Radio", "category": "JUICE", "required": false, "time": 7.0, "energy": 5.0, "bug": 0.20, "hype": 6.0, "desc": "Three original tracks and a DJ who sounds like a microwave.", "icon": "radio", "bug_type": "audio"},
			{"id": "local_scores", "name": "Local Leaderboard", "category": "WEIRD", "required": false, "time": 8.0, "energy": 7.0, "bug": 0.28, "hype": 4.0, "desc": "A scoreboard for you, your cat, and the one friend who plays it.", "icon": "trophy", "bug_type": "visual"},
		],
		"pitches": [
			{"id": "cozy", "name": "Comfy Courier", "tagline": "Cozy vibes. Low risk. Warm pizza.", "desc": "Fewer bugs, happier Mika, slightly safer score.", "color": "#b6ff5c", "effects": {"bug_mult": 0.8, "morale": 10.0, "score_mult": 0.95}},
			{"id": "grease", "name": "Grease & Grit", "tagline": "Make it weird or die trying.", "desc": "More hype, more chaos, more bugs. The feed loves chaos.", "color": "#ff4d9d", "effects": {"bug_mult": 1.12, "hype_mult": 1.25, "score_mult": 1.15}},
			{"id": "frame", "name": "Frame-Perfect", "tagline": "Technical flex. Show off the frame budget.", "desc": "Debug tools work harder. More stability. Slightly less energy.", "color": "#39e6ff", "effects": {"bug_mult": 0.92, "qa_bonus": 4.0, "energy": -8.0, "score_mult": 1.05}},
		],
		"bug_pool": ["logic", "visual", "audio", "crash", "weird"],
		"event_pool": ["fan_noise", "sponsor", "cat_keyboard", "rival_devlog", "scope_creep"],
		"rivals": [
			{"id": "pixel", "name": "Pixel Piranhas", "tag": "SPEEDRUNNERS", "color": "#b6ff5c", "accent": "#39e6ff", "rate": 0.56, "hype_rate": 0.55, "quirk": "fast_start"},
			{"id": "noodle", "name": "Neon Noodle", "tag": "ART SCHOOL", "color": "#ff4d9d", "accent": "#ffb03a", "rate": 0.50, "hype_rate": 1.0, "quirk": "steady"},
			{"id": "baron", "name": "Bug Baron & Sons", "tag": "CHAOS GREMLINS", "color": "#ffb03a", "accent": "#ff5a5a", "rate": 0.60, "hype_rate": 0.8, "quirk": "bursty"},
		],
	},
	{
		"id": "haunted_laundromat",
		"number": 2,
		"title": "Haunted Laundromat",
		"theme": "GHOSTS IN THE MACHINES",
		"blurb": "A 24-hour laundromat where the dryers remember the dead. Sort socks. Vacuum ghosts. Try not to think about the lint trap.",
		"duration": 165.0,
		"difficulty": 2,
		"required": 4,
		"accent": "#ff4d9d",
		"secondary": "#b6ff5c",
		"mika_intro": "The brief is 'haunted laundromat'. I have so many questions and zero time.",
		"mika_outro": "The ghost is in the dryer. We are leaving it there. Forever.",
		"features": [
			{"id": "sock_sort", "name": "Sock Sorting", "category": "CORE", "required": true, "time": 10.0, "energy": 9.0, "bug": 0.24, "hype": 6.0, "desc": "Match the socks before the ghost steals the left ones.", "icon": "sock", "bug_type": "visual"},
			{"id": "ghost_vacuum", "name": "Ghost Vacuum", "category": "CORE", "required": true, "time": 12.0, "energy": 10.0, "bug": 0.34, "hype": 7.0, "desc": "Suck up ghosts. The bag is already full of ghosts.", "icon": "vacuum", "bug_type": "logic"},
			{"id": "dread_meter", "name": "Dread Meter", "category": "CORE", "required": true, "time": 9.0, "energy": 8.0, "bug": 0.22, "hype": 5.0, "desc": "A little bar that fills when the lights flicker. Very scientific.", "icon": "ghost", "bug_type": "audio"},
			{"id": "laundromat_loop", "name": "Laundromat Loop", "category": "CORE", "required": true, "time": 11.0, "energy": 9.0, "bug": 0.30, "hype": 6.0, "desc": "Wash, dry, fold, question your life choices. Repeat.", "icon": "dryer", "bug_type": "logic"},
			{"id": "talking_dryer", "name": "Talking Dryer", "category": "WEIRD", "required": false, "time": 8.0, "energy": 6.0, "bug": 0.30, "hype": 8.0, "desc": "It knows your name. It wants to talk about your ex.", "icon": "dryer", "bug_type": "weird"},
			{"id": "sudsy_particles", "name": "Sudsy Particles", "category": "JUICE", "required": false, "time": 7.0, "energy": 6.0, "bug": 0.18, "hype": 6.0, "desc": "Bubbles, lint, and a suspicious amount of sparkle.", "icon": "wrench", "bug_type": "visual"},
			{"id": "ghost_cam", "name": "Ghost Cam", "category": "JUICE", "required": false, "time": 9.0, "energy": 7.0, "bug": 0.34, "hype": 7.0, "desc": "Photo mode for ghosts. They love a good angle.", "icon": "camera", "bug_type": "visual"},
		],
		"pitches": [
			{"id": "cozy", "name": "Cozy Haunt", "tagline": "Soft ghosts. Warm lint. Gentle dread.", "desc": "Fewer bugs, happier Mika, slightly safer score.", "color": "#b6ff5c", "effects": {"bug_mult": 0.8, "morale": 10.0, "score_mult": 0.95}},
			{"id": "campy", "name": "Campy Horror", "tagline": "The ghost is doing a bit.", "desc": "Hype through the roof. Bugs through the floorboards.", "color": "#ff4d9d", "effects": {"bug_mult": 1.15, "hype_mult": 1.3, "score_mult": 1.15}},
			{"id": "dread", "name": "Atmospheric Dread", "tagline": "Make them check behind the dryer.", "desc": "Extra polish and mood. Costs a little energy.", "color": "#39e6ff", "effects": {"bug_mult": 0.95, "polish": 10.0, "hype_mult": 1.1, "energy": -5.0, "score_mult": 1.08}},
		],
		"bug_pool": ["logic", "visual", "audio", "crash", "weird"],
		"event_pool": ["fan_noise", "sponsor", "cat_keyboard", "rival_devlog", "scope_creep", "pizza_nap", "power_cut"],
		"rivals": [
			{"id": "pixel", "name": "Pixel Piranhas", "tag": "SPEEDRUNNERS", "color": "#b6ff5c", "accent": "#39e6ff", "rate": 0.60, "hype_rate": 0.55, "quirk": "fast_start"},
			{"id": "noodle", "name": "Neon Noodle", "tag": "ART SCHOOL", "color": "#ff4d9d", "accent": "#ffb03a", "rate": 0.55, "hype_rate": 1.0, "quirk": "steady"},
			{"id": "baron", "name": "Bug Baron & Sons", "tag": "CHAOS GREMLINS", "color": "#ffb03a", "accent": "#ff5a5a", "rate": 0.65, "hype_rate": 0.8, "quirk": "bursty"},
		],
	},
	{
		"id": "mecha_fishing",
		"number": 3,
		"title": "Mecha Fishing Simulator",
		"theme": "CATCH THE SUN",
		"blurb": "Pilot a 40-ton fishing mech. Cast a line into the sun. The fish are legally robots. The ocean is a mood.",
		"duration": 180.0,
		"difficulty": 3,
		"required": 5,
		"accent": "#ffb03a",
		"secondary": "#39e6ff",
		"mika_intro": "Final jam. Mech. Fish. Sun. If we ship this, we are legends. If we don't, we are a cautionary tale.",
		"mika_outro": "WE CAUGHT THE SUN. It's a fish now. I'm putting it on the resume.",
		"features": [
			{"id": "grapple_cast", "name": "Grapple Cast", "category": "CORE", "required": true, "time": 11.0, "energy": 10.0, "bug": 0.30, "hype": 6.0, "desc": "Hold to charge. Release to regret. The line is a physics object.", "icon": "rod", "bug_type": "logic"},
			{"id": "mecha_custom", "name": "Mecha Rod Customization", "category": "CORE", "required": true, "time": 12.0, "energy": 10.0, "bug": 0.34, "hype": 7.0, "desc": "Paint your mech. Name your mech. Apologize to your mech.", "icon": "mech", "bug_type": "visual"},
			{"id": "ocean_physics", "name": "Ocean Physics", "category": "CORE", "required": true, "time": 12.0, "energy": 11.0, "bug": 0.40, "hype": 7.0, "desc": "Waves with feelings. Buoyancy with a grudge.", "icon": "fish", "bug_type": "logic"},
			{"id": "fish_ai", "name": "Fish AI (Allegedly)", "category": "CORE", "required": true, "time": 11.0, "energy": 10.0, "bug": 0.45, "hype": 8.0, "desc": "The fish have plans. We don't know what they are.", "icon": "fish", "bug_type": "weird"},
			{"id": "solar_storm", "name": "Solar Storm Events", "category": "CORE", "required": true, "time": 10.0, "energy": 9.0, "bug": 0.35, "hype": 7.0, "desc": "Every 30 seconds the sun sneezes. The ocean reacts.", "icon": "sun", "bug_type": "crash"},
			{"id": "fish_encyclopedia", "name": "Fish Encyclopedia", "category": "WEIRD", "required": false, "time": 8.0, "energy": 7.0, "bug": 0.28, "hype": 8.0, "desc": "128 fish, 127 of which are the same fish with hats.", "icon": "trophy", "bug_type": "visual"},
			{"id": "mecha_soundtrack", "name": "Mecha Soundtrack", "category": "JUICE", "required": false, "time": 7.0, "energy": 5.0, "bug": 0.24, "hype": 7.0, "desc": "Industrial synth, whale noises, one very confused tuba.", "icon": "music", "bug_type": "audio"},
			{"id": "photo_mode", "name": "Photo Mode", "category": "JUICE", "required": false, "time": 8.0, "energy": 6.0, "bug": 0.20, "hype": 9.0, "desc": "Pose the mech. Pose the fish. Break the internet.", "icon": "camera", "bug_type": "visual"},
		],
		"pitches": [
			{"id": "arcade", "name": "Arcade Chaos", "tagline": "More explosions. More fish. More everything.", "desc": "More hype, more bugs. The feed will eat it up.", "color": "#ff4d9d", "effects": {"bug_mult": 1.12, "hype_mult": 1.2, "score_mult": 1.1}},
			{"id": "zen", "name": "Fishing Zen", "tagline": "Breathe. Cast. Breathe. Catch the sun.", "desc": "Fewer bugs, happier Mika, a little extra energy.", "color": "#b6ff5c", "effects": {"bug_mult": 0.8, "morale": 10.0, "energy": 6.0, "score_mult": 0.95}},
			{"id": "sunpunk", "name": "Sun-Punk Spectacle", "tagline": "Make the sun a character.", "desc": "Big polish and hype. The bugs are part of the aesthetic.", "color": "#ffb03a", "effects": {"bug_mult": 1.1, "polish": 14.0, "hype_mult": 1.15, "score_mult": 1.18}},
		],
		"bug_pool": ["logic", "visual", "audio", "crash", "weird"],
		"event_pool": ["fan_noise", "sponsor", "rival_devlog", "scope_creep", "pizza_nap", "power_cut", "final_twist"],
		"rivals": [
			{"id": "pixel", "name": "Pixel Piranhas", "tag": "SPEEDRUNNERS", "color": "#b6ff5c", "accent": "#39e6ff", "rate": 0.64, "hype_rate": 0.55, "quirk": "fast_start"},
			{"id": "noodle", "name": "Neon Noodle", "tag": "ART SCHOOL", "color": "#ff4d9d", "accent": "#ffb03a", "rate": 0.60, "hype_rate": 1.0, "quirk": "steady"},
			{"id": "baron", "name": "Bug Baron & Sons", "tag": "CHAOS GREMLINS", "color": "#ffb03a", "accent": "#ff5a5a", "rate": 0.70, "hype_rate": 0.8, "quirk": "bursty"},
		],
	},
]

const EVENTS := {
	"fan_noise": {
		"title": "The Laptop Fan Sounds Like a Jet",
		"body": "Mika holds the laptop up to her ear. 'That's not a fan. That's a cry for help.' The deadline clock keeps ticking.",
		"speaker": "Mika",
		"choices": [
			{"label": "Blow on it. Gently.", "detail": "Lose 6s. Gain 6 energy from the comedy.", "effects": {"time": -6.0, "energy": 6.0, "morale": 2.0}, "result": "It got louder. Mika is crying laughing."},
			{"label": "Borrow Mika's laptop", "detail": "Lose 8 morale. Gain 8 energy. Save 4s.", "effects": {"morale": -8.0, "energy": 8.0, "time": 4.0}, "result": "Mika hands it over. 'If you break it, you're buying me a new personality.'"},
			{"label": "Ignore it. Ship in silence.", "detail": "Gain 4 hype. 25% chance of a crash.", "effects": {"hype": 4.0, "crash_chance": 0.25}, "result": "The fan screams. The audience thinks it's part of the soundtrack."},
		],
	},
	"sponsor": {
		"title": "An Energy Drink Wants to Sponsor You",
		"body": "A brand called VOLT GOBLIN offers 'one (1) crate of neon sludge' in exchange for a logo on the title screen.",
		"speaker": "System",
		"choices": [
			{"label": "Take the deal", "detail": "+18 energy, +10 hype, -6 morale", "effects": {"energy": 18.0, "hype": 10.0, "morale": -6.0}, "result": "The sludge tastes like a battery. Mika says it's 'not the worst'."},
			{"label": "Decline politely", "detail": "+6 morale, +2 hype", "effects": {"morale": 6.0, "hype": 2.0}, "result": "Mika gives you a solemn nod. 'Integrity. I've heard of it.'"},
			{"label": "Negotiate for two crates", "detail": "+10 energy, +6 hype, -3 morale", "effects": {"energy": 10.0, "hype": 6.0, "morale": -3.0}, "result": "They send two crates and a handwritten threat. Worth it."},
		],
	},
	"cat_keyboard": {
		"title": "A Cat Walks Across the Keyboard",
		"body": "The cat is not yours. The cat is not Mika's. The cat is now the lead programmer.",
		"speaker": "Mika",
		"choices": [
			{"label": "Shoo the cat", "detail": "Lose 4s, +3 morale", "effects": {"time": -4.0, "morale": 3.0}, "result": "The cat leaves a single paw print on the space bar. It stays."},
			{"label": "Let it code", "detail": "+5 hype, +1 random bug, +4 morale", "effects": {"hype": 5.0, "morale": 4.0, "bugs": 1, "bug_type": "weird"}, "result": "It added a feature called 'meow'. The audience loves it."},
			{"label": "Film it for the devlog", "detail": "+12 hype, +6 engagement, -3s", "effects": {"hype": 12.0, "engagement": 6.0, "time": -3.0}, "result": "The cat video outperforms every devlog you've posted."},
		],
	},
	"rival_devlog": {
		"title": "Pixel Piranhas Just Posted a Trailer",
		"body": "Their game has a grappling hook, a dog, and a title screen that moves. The comments are already calling it 'GOTY material'.",
		"speaker": "Rival",
		"choices": [
			{"label": "Reply with confidence", "detail": "+9 hype, -4 morale, -2s", "effects": {"hype": 9.0, "morale": -4.0, "time": -2.0}, "result": "You post a screenshot of a pizza. It gets 400 likes. No context."},
			{"label": "Congratulate them", "detail": "+6 morale, +4 hype", "effects": {"morale": 6.0, "hype": 4.0}, "result": "They reply with a heart. The timeline is confused."},
			{"label": "Ignore and keep building", "detail": "+3 energy, +2 hype", "effects": {"energy": 3.0, "hype": 2.0}, "result": "Mika quietly closes the tab. 'We're better than them. Probably.'"},
		],
	},
	"scope_creep": {
		"title": "A New Idea at 2 AM",
		"body": "Mika has a whiteboard marker in her hand and a look in her eye. 'What if the dog could also fly?'",
		"speaker": "Mika",
		"choices": [
			{"label": "Add it right now", "detail": "+12 hype, +1 bug, -6s, -6 energy", "effects": {"hype": 12.0, "bugs": 1, "bug_type": "logic", "time": -6.0, "energy": -6.0}, "result": "The dog flies. It also phases through walls. The audience is obsessed."},
			{"label": "Write it on a sticky note", "detail": "+4 morale, +2 hype", "effects": {"morale": 4.0, "hype": 2.0}, "result": "The sticky note joins 47 others. Some of them are death threats."},
			{"label": "Say no. Be strong.", "detail": "+5 energy, +1 morale", "effects": {"energy": 5.0, "morale": 1.0}, "result": "Mika respects you. Mika also draws the flying dog anyway."},
		],
	},
	"pizza_nap": {
		"title": "Pizza or Nap?",
		"body": "A pizza delivery arrives at the door. It has been 20 minutes since the last pizza. The pizza is also at the door.",
		"speaker": "Mika",
		"choices": [
			{"label": "Pizza", "detail": "+16 morale, +10 energy, -7s", "effects": {"morale": 16.0, "energy": 10.0, "time": -7.0}, "result": "The pizza is cold. The pizza is perfect. The pizza is gone in 40 seconds."},
			{"label": "Power nap", "detail": "+28 energy, -11s", "effects": {"energy": 28.0, "time": -11.0}, "result": "You sleep for what feels like a week and wakes up with a new idea. It's a bug."},
			{"label": "Both. At the same time.", "detail": "+22 energy, +18 morale, -18s", "effects": {"energy": 22.0, "morale": 18.0, "time": -18.0}, "result": "You dream about pizza. Mika dream-commits a feature. The commit message is 'mmph'."},
		],
	},
	"power_cut": {
		"title": "The Power Goes Out",
		"body": "The monitors die. The neon signs die. Mika's tiny desk lamp survives, which is suspicious. The laptop has 14% battery.",
		"speaker": "System",
		"choices": [
			{"label": "Work by laptop light", "detail": "-6s, +10 hype from the atmosphere", "effects": {"time": -6.0, "hype": 10.0}, "result": "The darkness makes the game look 'intimate'. The feed eats it up."},
			{"label": "Find the fuse box", "detail": "-12s, +8 energy from the walk", "effects": {"time": -12.0, "energy": 8.0}, "result": "You find the fuse box. You also find a spider the size of the laptop. You leave the spider."},
			{"label": "Blame the ghost", "detail": "+6 morale, +4 hype, +1 bug (weird)", "effects": {"morale": 6.0, "hype": 4.0, "bugs": 1, "bug_type": "weird"}, "result": "You blame the ghost. The ghost does not respond. The ghost is busy coding."},
		],
	},
	"final_twist": {
		"title": "The Jam Organizer Announces a Twist",
		"body": "'Teams now have thirty seconds less. Also, the theme is now about the sun. And the sun is a fish. Good luck.' The feed explodes.",
		"speaker": "System",
		"choices": [
			{"label": "Double down on the sun", "detail": "+14 hype, +1 bug, -4s", "effects": {"hype": 14.0, "bugs": 1, "bug_type": "logic", "time": -4.0}, "result": "You add a fish-shaped sun. It has a tiny crown. The judges are confused and delighted."},
			{"label": "Stay the course", "detail": "+6 morale, +4 polish", "effects": {"morale": 6.0, "polish": 4.0}, "result": "Mika gives you a look. 'We're not changing the game for a joke.' The sun is now a fish anyway."},
			{"label": "Panic professionally", "detail": "-3s, +8 hype, +4 engagement", "effects": {"time": -3.0, "hype": 8.0, "engagement": 4.0}, "result": "You record a panic video. It becomes your most-viewed devlog."},
		],
	},
}

const ENDINGS := {
	"legend": {
		"title": "LEGENDARY HIT",
		"subtitle": "The jam feed is on fire.",
		"body": "Somehow, in the middle of the chaos, you made something people will remember. Mika is standing on a chair. The dog is on the leaderboard. The sun is a fish.",
		"color": "#b6ff5c", "grade": "S",
	},
	"darling": {
		"title": "INDIE DARLING",
		"subtitle": "Critics are calling it 'surprisingly coherent'.",
		"body": "It's not perfect. The pizza has feelings and one of them is anger. But people are playing it, sharing it, and asking for a sequel. Mika is already planning the DLC.",
		"color": "#39e6ff", "grade": "A",
	},
	"cult": {
		"title": "CULT CLASSIC",
		"subtitle": "A small group of people are extremely normal about it.",
		"body": "Your game is weird. Your game is broken in exactly the right places. A Discord server has been created. The server has 14 members and a dedicated bug-report channel. It is perfect.",
		"color": "#ff4d9d", "grade": "B",
	},
	"glitch": {
		"title": "GLITCHY BUT LOVABLE",
		"subtitle": "The bugs are part of the brand now.",
		"body": "You shipped it. The title screen crashes if you sneeze, and the dog is legally the main character. But it's yours. Mika is printing the postmortem with a smile.",
		"color": "#ffb03a", "grade": "C",
	},
	"burnout": {
		"title": "BURNOUT",
		"subtitle": "You shipped a thing. You also need a week of sleep.",
		"body": "The game exists. Mika has fallen asleep on the keyboard, and the keyboard is still typing. You should be proud. You are mostly tired. Tomorrow, you will be proud.",
		"color": "#ff5a5a", "grade": "D",
	},
	"missed": {
		"title": "THE CLOCK WINS",
		"subtitle": "Zero seconds left. No submission.",
		"body": "The deadline eats you. The build is half a game and a full dog. Mika is staring at the ceiling. The jam feed moves on. There is always another jam. There is always another clock.",
		"color": "#ff5a5a", "grade": "F",
	},
}

const CAMPAIGN_ENDINGS := {
	"legends": {"title": "JAM LEGENDS", "body": "Three jams. Three impossible deadlines. One extremely tired dog. Team Half-Baked is now a name people recognize, and Mika is already talking about a fourth jam. You say yes before your brain can object."},
	"heroes": {"title": "CULT HEROES", "body": "You didn't win every jam, but you made things that made people feel something. The community has a favorite bug. It has a name. It has fan art. Mika is framing the postmortem."},
	"underdogs": {"title": "SCRAPPY UNDERDOGS", "body": "You survived. You shipped. You learned that scope is a lie and sleep is a suggestion. Next year, you'll do it all again. You're already looking at the dates."},
	"cautionary": {"title": "A CAUTIONARY TALE", "body": "The jams were brutal. The clock won more than once. But you and Mika are still here, still making things, still laughing at the bug board. That counts for something. It counts for a lot."},
}

const RIVAL_TAUNTS := {
	"pixel": [
		"We shipped at hour 12. Skill issue.",
		"Our game has 60 FPS and zero bugs. Allegedly.",
		"Tick tock, Team Half-Baked.",
		"We're already writing the acceptance speech.",
		"Mika, blink twice if they're making you work.",
	],
	"noodle": [
		"Our UI has FEELING. Does yours?",
		"We got wishlisted by a guy named Chad.",
		"Your color palette is... brave.",
		"The judges love a cohesive vision. Just saying.",
		"We put a ghost in a dryer. It's art.",
	],
	"baron": [
		"We have 14 features and 9 crashes. Art.",
		"Our bugs have bugs. It's called depth.",
		"We're either winning or on fire. No in-between.",
		"The Baron sends his regards. And his bugs.",
		"Your stability meter called. It's crying.",
	],
}

const MIKA_LINES := {
	"start": [
		"Okay. Jam mode. Let's make something stupid and beautiful.",
		"I have a laptop, a bad idea, and 48 hours. Let's go.",
		"Coffee first. Ambition second. Actually, coffee first.",
	],
	"feature": [
		"That's going in the game!",
		"Wait, it actually works?",
		"I'm putting a dog in it. Don't fight me.",
		"This is either genius or a lawsuit. I love it.",
		"We're cooking. Something is cooking.",
	],
	"bug": [
		"Oh no. OH NO.",
		"That's not a feature, that's a scream.",
		"The bug board is winning. Send snacks.",
		"Please tell me that's not the main menu.",
		"We can fix it. We can fix it. We can fix it.",
	],
	"fix": [
		"Clean! Ship it before it comes back.",
		"Beautiful. Do it again.",
		"The bug is dead. Long live the bug.",
		"I saw that. That was competent. Suspicious.",
	],
	"wrong": [
		"You just made it worse. Impressive.",
		"That was the wrong tool. The bug is laughing.",
		"Please stop poking it. It has feelings now.",
	],
	"rest": [
		"Finally, sleep. Sweet, sweet sleep.",
		"My brain is rebooting. Please hold.",
		"Twenty minutes. Just twenty. Okay, ten.",
	],
	"encourage": [
		"Okay. Okay! We can do this.",
		"I'm not crying. My eyes are just compiling.",
		"We're a good team. A weird, tired team.",
	],
	"low": [
		"I'm fine. I'm just... gonna stare at the ceiling for a second.",
		"If one more thing breaks, I'm becoming a barista.",
		"I love this game. I hate this game. I love it.",
	],
	"crunch": [
		"We're in crunch mode. I can smell colors.",
		"Crunch time! My favorite time! (I'm lying.)",
		"Push! Push! The deadline is a social construct!",
	],
	"ship": [
		"We made a thing. A real thing!",
		"That's our game. That's our game with a dog in it.",
		"Ship it. Ship it. SHIP IT.",
	],
	"missed": [
		"The clock won. The clock always wins.",
		"We were so close. I could taste the pizza.",
		"Next jam. Next jam, we're legends.",
	],
}

const DEVLOG_TEMPLATES := {
	"bug": [
		"Hour {hour}: we have {bugs} bugs and one dream. The dream has bugs.",
		"The bug board is now a mood board. Send help and/or snacks.",
		"Just fixed a bug by deleting the feature. The feature is now 'coming soon'.",
	],
	"feature": [
		"Just added {feature}. It only crashes sometimes. That's basically a feature.",
		"New feature: {feature}. The dog approves. The dog is the creative director now.",
		"Shipped {feature} at 2 AM. The code is held together by love and a single semicolon.",
	],
	"low": [
		"Mika is running on fumes and spite. The fumes are winning.",
		"Team status: horizontal. Game status: vertical. We're fine.",
		"Hour {hour}. The ceiling has become very interesting.",
	],
	"generic": [
		"Hour {hour}: the code is haunted. We are leaving the ghost in.",
		"Our game has a dog now. That's the whole pitch. Wishlist it.",
		"Two devs, one laptop, zero sleep. The math is mathing.",
		"Someone asked what the game is about. We said 'yes'.",
	],
	"viral": [
		"WE WENT VIRAL. The pizza video has {likes} likes. The pizza video is 4 seconds long.",
		"A big streamer played our game. They screamed. It was the good kind of scream.",
		"The dog has a fan account. The fan account has more followers than us.",
	],
}

const FEATURE_GRADE_LINES := [
	"surprisingly solid", "held together by hope", "shippable-ish", "actually good",
]


static func get_jam(index: int) -> Dictionary:
	var jams := JAMS
	return (jams[clampi(index, 0, jams.size() - 1)] as Dictionary).duplicate(true)


static func jam_count() -> int:
	return JAMS.size()


static func get_tool(id: String) -> Dictionary:
	for tool: Dictionary in TOOLS:
		if str(tool.id) == id:
			return tool.duplicate(true)
	return {}


static func get_bug_type(id: String) -> Dictionary:
	var value: Dictionary = BUG_TYPES.get(id, {})
	return value.duplicate(true)


static func get_event(id: String) -> Dictionary:
	var value: Dictionary = EVENTS.get(id, {})
	return value.duplicate(true)


static func get_ending(id: String) -> Dictionary:
	var value: Dictionary = ENDINGS.get(id, ENDINGS["glitch"])
	return (value as Dictionary).duplicate(true)


static func get_rival_taunt(id: String) -> String:
	var lines: Array = RIVAL_TAUNTS.get(id, [])
	return str(lines[randi() % maxi(1, lines.size())])


static func get_mika_line(kind: String) -> String:
	var lines: Array = MIKA_LINES.get(kind, MIKA_LINES["start"])
	return str(lines[randi() % maxi(1, lines.size())])


static func get_devlog(kind: String) -> String:
	var lines: Array = DEVLOG_TEMPLATES.get(kind, DEVLOG_TEMPLATES["generic"])
	return str(lines[randi() % maxi(1, lines.size())])
