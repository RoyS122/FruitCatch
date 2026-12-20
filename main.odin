package main

import e "engine"
import m"menus"
import rl "vendor:raylib"

TS_FRUITCATCH_PNG :: #load("assets/ts_fruitcatch.png")

main :: proc() {

	gamestate := e.GlobalGameState{
		window_size = {1200, 600},
		target_fps = 120,
	}


	rl.InitWindow(gamestate.window_size.x, gamestate.window_size.y, "FruitCatch")
	defer rl.CloseWindow()

	rl.SetTargetFPS(gamestate.target_fps)

	gamestate.atlas = make(map[string]e.Atlas);

	gamestate.atlas["W0"] = e.InitAtlas(TS_FRUITCATCH_PNG)
	e.AddAnimation(&gamestate.atlas["W0"], e.Animation{{0, 32}, {16, 16}, 1, 1, false}, "fruit0_fall");
	e.AddAnimation(&gamestate.atlas["W0"], e.Animation{{16, 32}, {16, 16}, 7, 0.5/7, false}, "fruit0_splash");

	e.AddAnimation(&gamestate.atlas["W0"], e.Animation{{0, 0}, {32, 32}, 4, 0.4, true}, "player_run");
	e.AddAnimation(&gamestate.atlas["W0"], e.Animation{{0, 0}, {32, 32}, 1, 1, false}, "player_idle0");



	for !rl.WindowShouldClose() && !gamestate.exitwd {
		gamestate.dt = rl.GetFrameTime()


		#partial switch gamestate.state {
		case .MainMenu:
			m.MainMenuUpdate(&gamestate)
		case .Running:
			e.GameUpdate(&gamestate)
		}


		rl.BeginDrawing()
		rl.ClearBackground(rl.LIGHTGRAY)

		#partial switch gamestate.state {
		case .MainMenu:
			m.MainMenuDraw(&gamestate)
		case .Running:
			e.GameDraw(&gamestate)
		case .GameOver:
			m.GameOverMenuDraw(&gamestate)
		}


		rl.EndDrawing()
	}
	e.Save(&gamestate);

	for i in gamestate.atlas {
		e.DestroyAtlas(&gamestate.atlas[i]);
	}
}
