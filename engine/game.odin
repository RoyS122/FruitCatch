package engine
import rl"vendor:raylib"
import "core:math/rand"
import "core:fmt"

GameUpdate :: proc (gs: ^GlobalGameState) {

	if(gs.currentlevel.running == false) {
		if (rl.IsKeyPressed(.SPACE)) {
			StartRound(&gs.currentlevel);
		}
		return;
	};

	gs.currentlevel.round_clock += gs.dt;

	if(gs.currentlevel.nextfruit > 0) {
		gs.currentlevel.nextfruit -= gs.dt;
	}else{
		gs.currentlevel.nextfruit = rand.float32_range(max(2 - gs.currentlevel.round_clock * 0.02, 0.5), max(5 - gs.currentlevel.round_clock * 0.02, 2));
		nfruit: Fruit = FruitInit(&gs.atlas["W0"]);
		nfruit.position = {rand.float32_range(gs.currentlevel.maprange.x, gs.currentlevel.maprange.y), -100}
		fmt.println("Apple spawn at", nfruit.position);
		append(&gs.currentlevel.fruits, nfruit);
	}

	if(gs.currentlevel.gravity_mult > 3) {
		gs.state = .GameOver
	}

	for _, ind in gs.currentlevel.tilemaps {
		UpdateTM(gs, &gs.currentlevel.tilemaps[ind]);
	}

	PlayerUpdate(gs, &gs.currentlevel.player);

	for _, ind in gs.currentlevel.fruits {
		FruitUpdate(gs, &gs.currentlevel.fruits[ind])
	}

	#reverse for _, ind in gs.currentlevel.fruits {
		if(gs.currentlevel.fruits[ind].to_kill) {

			unordered_remove(&gs.currentlevel.fruits, ind);
		}
	}

// 	if (gs.currentlevel.zoom_effect_duration > 0) {
// 		gs.currentlevel.zoom_effect_duration -= gs.dt;
// 		stepzoom: f32 = gs.dt / gs.currentlevel.zoom_effect_duration * gs.currentlevel.zoom_strength
// 		gs.currentlevel.camera.zoom += stepzoom;
// 		gs.currentlevel.zoom_strength -= stepzoom;
// 	}else{
// 		gs.currentlevel.zoom_effect_duration = 0
// 		if( gs.currentlevel.zoom_back_duration > 0) {
// 			gs.currentlevel.zoom_back_duration -= gs.dt;
// 			stepzoom: f32 = gs.dt / gs.currentlevel.zoom_effect_duration * (gs.currentlevel.base_camera_zoom - gs.currentlevel.camera.zoom)
//
// 			gs.currentlevel.camera.zoom += stepzoom;
// 		}else{
// 			gs.currentlevel.camera.zoom = gs.currentlevel.base_camera_zoom;
// 			gs.currentlevel.zoom_back_duration = 0;
// 		}
// 	}

	if gs.currentlevel.popup_perfect_catch > 0 {
		gs.currentlevel.popup_perfect_catch -= gs.dt
	}

	if(gs.currentlevel.screen_shake_duration > 0) {
		gs.currentlevel.screen_shake_duration -= gs.dt;
		if (gs.currentlevel.next_shake > 0) {
				gs.currentlevel.next_shake -= gs.dt
		} else {

			gs.currentlevel.camera.offset = gs.currentlevel.base_camera_offset + {
				rand.float32_range(-1 * gs.currentlevel.screen_shake_strength / 2, gs.currentlevel.screen_shake_strength / 2),
				rand.float32_range(-1 * gs.currentlevel.screen_shake_strength / 2, gs.currentlevel.screen_shake_strength / 2)
			};
			gs.currentlevel.next_shake = 1/gs.currentlevel.screen_shake_speed;
		}

	}else{
		gs.currentlevel.screen_shake_duration = 0;
		gs.currentlevel.camera.offset = gs.currentlevel.base_camera_offset;
	}

};


GameDraw :: proc (gs: ^GlobalGameState) {


	rl.BeginMode2D(gs.currentlevel.camera);
	for _, ind in gs.currentlevel.tilemaps {
		DrawTM(gs, &gs.currentlevel.tilemaps[ind]);
	}

	PlayerDraw(gs, &gs.currentlevel.player);
	for _, ind in gs.currentlevel.fruits {
		FruitDraw(gs, &gs.currentlevel.fruits[ind])
	}

	if(gs.currentlevel.popup_perfect_catch > 0) {
		rl.DrawTextPro(rl.GetFontDefault(),"Perfect Catch !", {rand.float32_range(gs.currentlevel.popup_place.x - 10, gs.currentlevel.popup_place.x + 10) , rand.float32_range(gs.currentlevel.popup_place.y - 10, gs.currentlevel.popup_place.y + 10)}, { f32(rl.MeasureText("Perfect Catch !", 40)) / 2, 0}, 0, 40, 5, {255, 203, 0, u8(gs.dt / gs.currentlevel.popup_perfect_catch * 255)})
	}
	rl.EndMode2D();

	if(gs.currentlevel.running) {
		clock := fmt.ctprintf("Time : %f", gs.currentlevel.round_clock);
		score := fmt.ctprintf("Score : %d", gs.currentlevel.score);

		rl.DrawText(clock, 1000, 15, 20, rl.GREEN);
		rl.DrawText(score, 1000, 40, 20, rl.GREEN);
		border_w := f32(gs.window_size.x) / 4
		dark := rl.Color{15, 20, 12, 210}
		clear := rl.Color{15, 20, 12, 0}

		// Bord gauche : opaque -> transparent
		rl.DrawRectangleGradientEx(
    {0, 0, border_w, f32(gs.window_size.y)},
    dark, dark, clear, clear,
		)

		// Bord droit : transparent -> opaque
		rl.DrawRectangleGradientEx(
    {f32(gs.window_size.x) - border_w, 0, border_w, f32(gs.window_size.y)},
    clear, clear, dark, dark,
		)
	};



};
