package main

import la "core:math/linalg"
import clay "lib/clay-odin"
import rl "vendor:raylib"

CONFIG_PATH :: "config.json"

main :: proc() {
	rl.InitWindow(1280, 720, "My Odin + Raylib game")
	player := rl.LoadTexture("assets/player.png")
	player_pos: rl.Vector2 = {0, 0} // initialise

	mouse_pos_x :: 0
	mouse_pos_y :: 0
	is_mouse_down :: false

	// clay
	min_memory_size := clay.MinMemorySize()
	memory := make([^]u8, min_memory_size)
	arena: clay.Arena = clay.CreateArenaWithCapacityAndMemory(uint(min_memory_size), memory)
	clay.Initialize(arena, {1080, 720}, {handler = error_handler})
	clay.SetMeasureTextFunction(measure_text, nil)
	clay.SetPointerState({mouse_pos_x, mouse_pos_y}, is_mouse_down)

	create_layout()

	rl.CloseWindow()
}

error_handler :: proc "c" (errorData: clay.ErrorData) {
	// Do something with the error data.
}

measure_text :: proc "c" (
	text: clay.StringSlice,
	config: ^clay.TextElementConfig,
	userData: rawptr,
) -> clay.Dimensions {
	// clay.TextElementConfig contains members such as fontId, fontSize, letterSpacing, etc..
	// Note: clay.String->chars is not guaranteed to be null terminated
	return {width = f32(text.length * i32(config.fontSize)), height = f32(config.fontSize)}
}

// speed: f32 = 2000 // pixels per second
// for !rl.WindowShouldClose() {
// 	// ----- input -----
// 	input: [2]f32 = {0, 0}
//
// 	if rl.IsKeyDown(.UP) {input.y -= 1}
// 	if rl.IsKeyDown(.DOWN) {input.y += 1}
// 	if rl.IsKeyDown(.LEFT) {input.x -= 1}
// 	if rl.IsKeyDown(.RIGHT) {input.x += 1}
//
// 	// move
// 	player_pos += la.normalize0(input) * speed * rl.GetFrameTime()
//
// 	// ----- draw -----
// 	rl.BeginDrawing()
// 	rl.ClearBackground({160, 200, 255, 255})
// 	rl.DrawTextureV(player, player_pos, rl.WHITE)
// 	rl.EndDrawing()
// }
