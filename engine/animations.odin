package engine

import rl"vendor:raylib"

Atlas :: struct {
	texture: rl.Texture2D,
	anims: map[string]Animation,
}

Animation :: struct {
	start_pos:      [2]f32,
	frame_size:     [2]f32,
	frame_count:    int,
	frame_duration: f32,
	loop:           bool,
}

AnimState :: struct {
	name: string,
	timer: f32,
	frame: int,
}

InitAtlas :: proc(data: []u8) -> (a: Atlas) {
	img := rl.LoadImageFromMemory(".png", raw_data(data), i32(len(data)))
	a.texture = rl.LoadTextureFromImage(img)
	rl.UnloadImage(img)

	a.anims = make(map[string]Animation)
	// rl.SetTextureFilter(a.texture, .POINT)
	return
}
DestroyAtlas :: proc(atlas: ^Atlas) {
	rl.UnloadTexture(atlas.texture)
	delete(atlas.anims)
}

AddAnimation :: proc (atlas: ^Atlas, anim: Animation, name: string) {
	atlas.anims[name] = anim;
}
