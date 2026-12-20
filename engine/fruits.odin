package engine
import "core:fmt"
import rl"vendor:raylib"
Fruit :: struct {
	atlas: ^Atlas,
	anim_state: AnimState,

	position: [2]f32,
	velocity: [2]f32,

	hitbox: rl.Rectangle,

	kill_timer: f32,
	to_kill: bool,
	weight: f32,
};

FruitInit :: proc(a: ^Atlas) -> (f: Fruit){
	f.atlas = a;
	f.anim_state.name = "fruit0_fall";
	f.weight = 20;
	f.kill_timer = -1;
	f.hitbox = {0, 0, f.atlas.anims[f.anim_state.name].frame_size.x, f.atlas.anims[f.anim_state.name].frame_size.y}
	return
};

FruitUpdate :: proc(gs: ^GlobalGameState, f: ^Fruit) {
	if f.to_kill do return;
	if (f.kill_timer != -1  ) {
		f.kill_timer -= gs.dt;
		if f.kill_timer < 0 {
			gs.currentlevel.gravity_mult += f.weight / 100
			f.to_kill = true;
		}
		return;
	}

	p: ^Player = &gs.currentlevel.player;
	checkboxes: [3]rl.Rectangle =  {{p.position.x + p.perfectcactchbox.x, p.position.y + p.perfectcactchbox.y, p.perfectcactchbox.width, p.perfectcactchbox.height},{p.position.x + p.catchbox.x, p.position.y + p.catchbox.y, p.catchbox.width, p.catchbox.y}, {f.position.x, f.position.y, f.hitbox.width, f.hitbox.height}}
	if (rl.CheckCollisionRecs(checkboxes[0], checkboxes[2])){
		gs.currentlevel.score += i32(f.weight) * ( 1 + gs.currentlevel.streak )  * 5;
		gs.currentlevel.streak += 1;
		if (gs.currentlevel.streak > 1) {
			gs.currentlevel.popup_streak = 0.4

		}

		gs.currentlevel.popup_perfect_catch = 0.4;
		gs.currentlevel.popup_place = f.position;
		p.slow_duration = 0.1;
		p.slow_factor = 3;

		f.to_kill = true;
		return;
	}

	if (rl.CheckCollisionRecs(checkboxes[1], checkboxes[2])) {
		gs.currentlevel.score += i32(f.weight) * ( 1 + gs.currentlevel.streak );
		gs.currentlevel.streak += 1;
		if (gs.currentlevel.streak > 1) {
			gs.currentlevel.popup_streak = 0.4
		}
		p.slow_duration = 0.1;
		p.slow_factor = 3;
		f.to_kill = true;
		return;
	}



	if(gs.currentlevel.floor > f.position.y + f.atlas.anims[f.anim_state.name].frame_size.y){
		f.velocity.y =  gs.currentlevel.gravity * gs.currentlevel.gravity_mult * (f.weight / 100)
	}else{
		gs.currentlevel.screen_shake_duration = 0.3;
		gs.currentlevel.screen_shake_strength = f.weight;
		gs.currentlevel.screen_shake_speed = 20;
		f.anim_state.name = "fruit0_splash";
		f.kill_timer = 0.5;
	}

	fmt.println(f.velocity)
	f.position += f.velocity * gs.dt
};


FruitDraw :: proc(gs: ^GlobalGameState, f: ^Fruit) {
	anim: Animation = f.atlas.anims[f.anim_state.name]

	rl.DrawTextureRec(
	f.atlas.texture,
	{
		anim.start_pos.x + f32(f.anim_state.frame) * anim.frame_size.x,
		anim.start_pos.y,
		anim.frame_size.x,
		anim.frame_size.y
	},
	f.position,
	rl.WHITE
	)

	f.anim_state.timer += gs.dt;
	if (f.anim_state.timer >= anim.frame_duration) {
		f.anim_state.frame = (f.anim_state.frame + 1) % anim.frame_count;
		f.anim_state.timer -= anim.frame_duration;
	}
};
