package engine
import "core:fmt"
import rl"vendor:raylib"
import "core:math"

Tilemap :: struct {
	atlas: ^Atlas,
	autoscroll_speed: [2]f32,
	loop: bool,
	position: [2]f32,
	offset: [2]f32,
	tilesize: [2]i32,
	mapsize: [2]i32,
	tiles:	[][]i32,
}

DrawTM :: proc (gs: ^GlobalGameState, t: ^Tilemap) {
	if len(t.tiles) == 0 || t.mapsize.x <= 0 || t.mapsize.y <= 0 do return

	render_offset: [2]f32 = { math.round(t.offset.x * 10 ) / 10, math.floor(t.offset.y * 10) / 10  };
	ts_size: [2]i32 = {t.atlas.texture.width, t.atlas.texture.height} / t.tilesize
	origin := t.position + t.offset

	cam := gs.currentlevel.camera
	screen_w := f32(rl.GetScreenWidth())
	screen_h := f32(rl.GetScreenHeight())

	world_min := rl.GetScreenToWorld2D({0, 0}, cam)
	world_max := rl.GetScreenToWorld2D({screen_w, screen_h}, cam)

	min_tx := int(math.floor((world_min.x - origin.x) / f32(t.tilesize.x))) - 1
	max_tx := int(math.floor((world_max.x - origin.x) / f32(t.tilesize.x))) + 1

	min_ty := int(math.floor((world_min.y - origin.y) / f32(t.tilesize.y))) - 1
	max_ty := int(math.floor((world_max.y - origin.y) / f32(t.tilesize.y))) + 1

	min_tx = clamp(min_tx, 0, int(t.mapsize.x) - 1)
	max_tx = clamp(max_tx, 0, int(t.mapsize.x) - 1)
	min_ty = clamp(min_ty, 0, len(t.tiles) - 1)
	max_ty = clamp(max_ty, 0, len(t.tiles) - 1)

	for ty in min_ty ..= max_ty {
		row_len := min(max_tx + 1, len(t.tiles[ty]))
		for tx in min_tx ..< row_len {
			ind := t.tiles[ty][tx]
			if ind == -1{
				continue;
			}
			tilepos := ([2]i32)([2]int{tx, ty})
			pos: [2]f32 = 	t.position + ([2]f32)(tilepos * t.tilesize) + render_offset;

			src := rl.Rectangle{
						x      = f32(ind % ts_size.x * t.tilesize.x),
						y      = f32(ind / ts_size.x * t.tilesize.y),
						width  = f32(t.tilesize.x),
						height = f32(t.tilesize.y),
			}

			dest := rl.Rectangle{
				x      = pos.x,
				y      = pos.y,
				width  = f32(t.tilesize.x),
				height = f32(t.tilesize.y),
			}

			rl.DrawTexturePro(t.atlas.texture, src, dest, {0, 0}, 0, rl.WHITE)

		}
	}
}

UpdateTM :: proc (gs: ^GlobalGameState, t: ^Tilemap) {

	if(gs.currentlevel.running) {
		t.offset += t.autoscroll_speed * gs.dt;
	}

}

ResetTM :: proc (t: ^Tilemap) {
	t.offset = {0, 0};
}



Props :: struct {
	atlas: ^Atlas,
	anim_state: AnimState,
	pos: [2]f32,
	autoscroll_speed: [2]f32,

}


DrawProps :: proc (gs: ^GlobalGameState, p: ^Props) {

};
