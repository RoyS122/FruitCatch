package levels

import "core:math/rand"
import rl"vendor:raylib"
import e"../engine"
import "core:fmt"

InitLevel0 :: proc (gs: ^e.GlobalGameState) -> (l: e.Level) {
	l.gravity = 300
	l.gravity_mult = 1;
	l.player = e.PlayerInit(&gs.atlas["W0"])

	l.floor = f32(gs.window_size.y)* 0.3
	l.player.position = {0,  l.floor - e.GetPlayerSpriteSize(&l.player).y}
	l.camera = {
		offset = { f32(gs.window_size.x) / 2.0 , f32(gs.window_size.y) * 0.7},
		zoom = 2.0,
		rotation = 0,
		target = {0, l.floor - e.GetPlayerSpriteSize(&l.player).y}
	}
	l.base_camera_offset = { f32(gs.window_size.x) / 2.0 , f32(gs.window_size.y) * 0.7};
	l.base_camera_zoom = 2;
	l.targeted_level_duration = 20
	l.round = 0;
	l.max_added_per_round = 2;
	l.maprange = {rl.GetScreenToWorld2D({0, 0}, l.camera).x + 150, rl.GetScreenToWorld2D({f32(rl.GetScreenWidth()), f32(rl.GetScreenHeight())}, l.camera).x - 150}


	tilesize: [2]i32 = {32, 32}

	l.tilemaps = InitMap(&gs.atlas["W0"], {gs.window_size.x / tilesize.x + 4, gs.window_size.y / tilesize.y + 4}, &l);
//
 	l.tilemaps[0].offset = {  - f32(l.tilemaps[0].mapsize.x * tilesize.x / 2) , - f32(gs.window_size.y) * 0.7}
	l.tilemaps[1].offset = {  - f32(l.tilemaps[0].mapsize.x * tilesize.x / 2) , - f32(gs.window_size.y) * 0.7}
	return
}


@(private)
InitMap :: proc (atlas: ^e.Atlas, mapsize: [2]i32, l: ^e.Level) -> (tms: []e.Tilemap) {
	tms = make([]e.Tilemap, 2)
	tms[0].atlas = atlas;
	tms[1].atlas = atlas;

	tms[0].mapsize = mapsize;
	tms[1].mapsize = mapsize;

	tms[0].tilesize = {32, 32}
	tms[1].tilesize = {32, 32}

	off: [2]i32 = {2, 2} // Warn

	floorlvl: int = 19;

	tms[0].tiles = make([][]i32, tms[0].mapsize.y)

	for _, y in tms[0].tiles {
		tms[0].tiles[y] = make([]i32, tms[0].mapsize.x)
		for _, x in tms[0].tiles[y]{
			if( i32(x) > mapsize.x / 3 && i32(x) <= mapsize.x /3 * 2) {
				if(y < floorlvl) {
					tms[0].tiles[y][x] = 5;
				}else{
					if y == floorlvl {
						tms[0].tiles[y][x] = rand.int32_range(6, 8);
					}else{
						tms[0].tiles[y][x] = 8;
					}
				}

			}else{
				tms[0].tiles[y][x] = -1;
			}
		}
	}

	tms[1].tiles = make([][]i32, tms[1].mapsize.y)
	for _, y in tms[1].tiles {
		tms[1].tiles[y] = make([]i32, tms[1].mapsize.x)
		for _, x in tms[1].tiles[y]{
			if( i32(x) - 1 <= mapsize.x / 3 || i32(x) + 1> mapsize.x /3 * 2) {
				tms[1].tiles[y][x] = 4;
			}else{
				tms[1].tiles[y][x] = -1;
			}
		}
	}
	return;
}
