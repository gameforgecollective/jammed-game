# JAMMED! — implementation notes

## Project
- Path: /home/ubuntu/jammed (Godot 4.7.2, Web export). Main scene: scenes/jam_main.tscn.
- Blueprint approved rev 4. Online choices saved: leaderboard + stripe. User brief says offline; plan local-only leaderboard/campaign and explicitly reconcile online features at delivery (do not silently ignore).
- Title: JAMMED! — A Game Jam Sprint. Team Half-Baked, buddy Mika.
- 3 jams: Cosmic Pizza Delivery (150s, 3 required), Haunted Laundromat (165s, 4), Mecha Fishing Simulator (180s, 5).
- Phases: production, bugfix, polish, submission. Score: completeness 250+, stability 190, polish 140, hype 140, team 110, engagement 100, early bonus, bug/crash penalty. Endings: legend/darling/cult/glitch/burnout/missed + 4 campaign endings.

## Files complete
- scripts/jam/jam_data.gd — original content catalog.
- scripts/jam/run_state.gd — simulation; bug spawn iteration + crash rate fixed.
- scripts/jam/jam_style.gd — neon theme, UI kit, MeterBar.
- scripts/jam/jam_art.gd — procedural icons, Mika, rivals. Ghost polygon replaced with circles (triangulation fix).
- scripts/jam/studio_background.gd — neon studio backdrop.
- scripts/jam/mika_avatar.gd — centered portrait, fixed transform.
- scripts/jam/rival_avatar.gd.
- scripts/jam/fx_layer.gd — particles.
- scripts/jam/game_cards.gd — JamCards.IconView, BugCard, ToolButton, FeatureCard; each takes JamStyle in setup. Descriptions now single-line (fixed invisible text).
- scripts/jam/jam_prefs.gd — local prefs/campaign JSON.
- scripts/jam/jam_main.gd — full controller: title, brief/pitch, HUD, actions, bug drag/tool picker, events, pause/settings/howto/credits/jam select, ship confirm, results/campaign, tutorial, keyboard/gamepad input, music retry, responsive compact/phone flags.
- scenes/jam_main.tscn; project.godot updated (name, description, main scene, clear color).
- autoload/audio_director.gd — added is_unlocked(), get_current_music().
- test/jam_smoke.gd + .tscn — headless smoke test.

## Current test status
- Godot import/parse clean. Headless smoke test works: title -> brief -> game -> build feature -> devlog/rest -> forced timeout -> results. Score 104/F with one feature.
- Native screenshots captured under Xvfb :0. Title, brief, game HUD readable. Bottom dock was 4px too tall; bottom panel padding reduced to 4, tool button 54 high. Need recheck screenshot.
- Temporary `_debug_cards.call_deferred()` in `_build_game_screen` and `_debug_cards()` print — REMOVE before delivery.
- xdotool mouse clicks do not reach the Godot window under bare Xvfb (no WM); keyboard navigation works. Browser mouse should work. Consider openbox for mouse testing.

## Remaining work (priority)
1. Remove debug card call/function.
2. Generate original music/SFX with Python numpy + ffmpeg; create assets/audio; extend AudioDirector CUES (music.title, music.gameplay, jam.build/bug/fix/wrong/crash/phase/tick/ship/coffee/crunch/action/morale/event/rival); base gains Music +9.5424 dB, SFX/UI +6.0206 dB via bus effects or player volume; ensure music loops (WAV/OGG loop flags).
3. Replace web/loading.html with JAMMED! neon solid-color loader preserving Engine.startGame, meta, safe-area handling, Retry, canvas id.
4. Create favicon/icon (PIL) and update project.godot icon + game-sharing.json metadata + OG cover (Standard effort requires AI-generated OG cover or report restriction).
5. Update game-verification.json for new game (remove maze checks).
6. Self-playtest all 3 jams headless: autoplay actions, bug tools, events, ship/miss, no soft-locks; balance score/rank.
7. Test landscape phone layout (e.g. 844x390) and gamepad focus; capture screenshots.
8. Read webdev/game-delivery + game-sharing skill pages again before build. Build preview (`npm run preview:build`), `npm run check`, save-release, push SHA, read back `game/sharing/releases/<sha>`.
9. Address online features: brief says offline; likely document local-only leaderboard/campaign and why online leaderboard/stripe are not enabled.

## Commands
- GODOT_BIN=/usr/local/bin/godot (4.7.2). DISPLAY=:0, Xvfb running. ffmpeg available. xdotool installed.
- GAME_RUNTIME=/home/ubuntu/.manus-addons/manus-webdev-sha-40be68e0907e9050/runtime/game-dev
- Preview build: npm run preview:build; dev: npm run dev; check: npm run check; save: node "$GAME_RUNTIME/save-release.mjs" --message "..."
- Native run: DISPLAY=:0 godot --path . --resolution 1280x720 --position 0,0
- Capture: DISPLAY=:0 ffmpeg -y -f x11grab -video_size 1280x720 -i :0+0,0 -frames:v 1 /tmp/out.png
- Smoke: timeout 60 godot --headless --path . res://test/jam_smoke.tscn
- Prefs save path: ~/.local/share/godot/app_userdata/JAMMED! — A Game Jam Sprint/jammed_prefs.json (currently tutorial_done=true, campaign_unlocked=1, best 109).
