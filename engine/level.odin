package engine

import "core:math/rand"

import rl"vendor:raylib"

MAX_RELATIVE_WAIT : f32 :  5

Spawn :: struct {
	timing: f32,

}

Level :: struct {

	tilemaps: []Tilemap,
	floor: f32,
	gravity: f32,

	gravity_mult: f32,

	camera: rl.Camera2D,
	running: bool,

	max_added_per_round: u16,
	round: u16,
	round_duration: f32,
	round_clock: f32,
	endround_countdown: f32,

	maprange: [2]f32,

	targeted_level_duration: f32,

	score: i32,
	streak: i32,

	player: Player,
	fruits: [dynamic]Fruit,
	nextfruit: f32,

	base_camera_offset: [2]f32,
	screen_shake_duration: f32,
	screen_shake_strength: f32,
	screen_shake_speed: f32,
	next_shake: f32,

	zoom_in_duration: f32,
}


StartRound :: proc (l: ^Level) {
	l.running = true;
	l.nextfruit = rand.float32_range(1, 3);
}
