package engine

import rl"vendor:raylib"
import "core:fmt"

JUMPBUFFER : f32 : 0.18;

Player :: struct {
	atlas: ^Atlas,
	anim_state: AnimState,

	position: [2]f32,
	velocity: [2]f32,

	grounded: bool,
	jumpbuff: f32,
	jumpstrength: f32,
	weight: f32,

	slow_duration: f32,
	slow_factor: f32,

	catchbox: rl.Rectangle,
	perfectcactchbox: rl.Rectangle,



	nominal_speed: f32, // Pixel/Second
};

PlayerInit :: proc(a: ^Atlas) -> (p: Player){
	p.nominal_speed = 120;
	p.atlas = a;
	p.anim_state.name = "player_run";
	p.jumpstrength = 300;
	p.weight = 200;
	p.catchbox = {3, 2, p.atlas.anims[p.anim_state.name].frame_size.x - 3, 5}
	p.perfectcactchbox = {p.atlas.anims[p.anim_state.name].frame_size.x / 5 * 2, 2, p.atlas.anims[p.anim_state.name].frame_size.x / 5, 5}
	return
};

PlayerUpdate:: proc(gs: ^GlobalGameState, p: ^Player) {
	if(p.slow_duration > 0) {
		p.slow_duration -= gs.dt;
	}else{
		p.slow_factor = 1;
	}
	if(gs.currentlevel.floor > p.position.y + p.atlas.anims[p.anim_state.name].frame_size.y) {
		p.velocity.y += gs.currentlevel.gravity * gs.currentlevel.gravity_mult * (1 + p.weight / 100) * gs.dt;
		p.grounded = false
	}else{
		p.position.y = gs.currentlevel.floor - p.atlas.anims[p.anim_state.name].frame_size.y;
		p.velocity.y = 0;
		p.grounded = true
	}

	dir: [2]f32 = {0, 0};
	if (rl.IsKeyDown(.A) || rl.IsKeyDown(.LEFT)) do dir.x -= 1;
	if (rl.IsKeyDown(.D) || rl.IsKeyDown(.RIGHT)) do dir.x += 1;



	if rl.IsKeyPressed(.SPACE) {

		if (p.grounded) {
			p.velocity.y -= p.jumpstrength;
		}else{
			p.jumpbuff = JUMPBUFFER;
		};
	}

	if ( p.jumpbuff > 0) {
		if(p.grounded) {
			p.velocity.y -= p.jumpstrength;
		}
		p.jumpbuff -= gs.dt;
	};

	p.velocity.x = p.nominal_speed * dir.x * (1 / p.slow_factor);
	p.position += p.velocity * gs.dt;

	if(p.velocity == {0, 0}) {
		p.anim_state.name = "player_idle0"
	}else{
		p.anim_state.name = "player_run"
	}

	p.position.x = clamp(p.position.x, gs.currentlevel.maprange.x- (p.perfectcactchbox.width + p.perfectcactchbox.x), gs.currentlevel.maprange.y - (p.perfectcactchbox.width + p.perfectcactchbox.x))

};

PlayerDraw :: proc(gs: ^GlobalGameState, p: ^Player) {
	anim: Animation = p.atlas.anims[p.anim_state.name]


	if p.velocity.x < 0 {
		rl.DrawTexturePro(	p.atlas.texture, {
			anim.start_pos.x + f32(p.anim_state.frame) * anim.frame_size.x,
			anim.start_pos.y,
			anim.frame_size.x  * -1,
			anim.frame_size.y
		}, {
			p.position.x ,
			p.position.y,
			anim.frame_size.x,
			anim.frame_size.y
		},
		{0, 0},
		0,
		rl.WHITE
		)
	}else{
		rl.DrawTexturePro(	p.atlas.texture, {
			anim.start_pos.x + f32(p.anim_state.frame) * anim.frame_size.x,
			anim.start_pos.y,
			anim.frame_size.x,
			anim.frame_size.y
		}, {
			p.position.x ,
			p.position.y,
			anim.frame_size.x,
			anim.frame_size.y
		},
		{0, 0},
		0,
		rl.WHITE
		)
	}



	p.anim_state.timer += gs.dt;
	if (p.anim_state.timer >= anim.frame_duration) {
		p.anim_state.frame = (p.anim_state.frame + 1) % anim.frame_count;
		p.anim_state.timer -= anim.frame_duration;
	}
};

GetPlayerSpriteSize :: proc (p: ^Player) -> [2]f32{
	return p.atlas.anims[p.anim_state.name].frame_size
}
