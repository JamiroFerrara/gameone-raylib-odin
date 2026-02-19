package main

import la "core:math/linalg"
import clay "lib/clay-odin"
import rl "vendor:raylib"

CONFIG_PATH :: "config.json"

main :: proc() {
	rl.InitWindow(1280, 720, "My Odin + Raylib game")
	player := rl.LoadTexture("assets/player.png")
	player_pos: rl.Vector2 = {0, 0}

	mouse_pos_x := f32(0)
	mouse_pos_y := f32(0)
	is_mouse_down := false

	min_memory_size := clay.MinMemorySize()
	memory := make([^]u8, min_memory_size)
	arena: clay.Arena = clay.CreateArenaWithCapacityAndMemory(uint(min_memory_size), memory)
	clay.Initialize(arena, {1280, 720}, {handler = error_handler})

	default_font := rl.GetFontDefault()
	append(&raylib_fonts, Raylib_Font{fontId = 0, font = default_font})
	clay.SetMeasureTextFunction(measure_text, nil)

	for !rl.WindowShouldClose() {
		mouse_pos_x = f32(rl.GetMouseX())
		mouse_pos_y = f32(rl.GetMouseY())
		is_mouse_down = rl.IsMouseButtonDown(.LEFT)

		clay.SetPointerState({mouse_pos_x, mouse_pos_y}, is_mouse_down)

		create_layout()

		rl.BeginDrawing()
		rl.ClearBackground({160, 200, 255, 255})
		rl.DrawTextureV(player, player_pos, rl.WHITE)

		render_commands := clay.EndLayout()
		clay_raylib_render(&render_commands)

		rl.EndDrawing()
	}

	rl.CloseWindow()
}

error_handler :: proc "c" (errorData: clay.ErrorData) {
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
