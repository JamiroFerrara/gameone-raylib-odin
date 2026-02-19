package main

import la "core:math/linalg"
import clay "lib/clay-odin"
import rl "vendor:raylib"

CONFIG_PATH :: "config.json"

player_pos: rl.Vector2 = {0, 0}
mouse_pos_x := f32(0)
mouse_pos_y := f32(0)

main :: proc() {
	rl.InitWindow(1280, 720, "My Odin + Raylib game")

	font := rl.LoadFont("assets/arial.ttf")
	player := rl.LoadTexture("assets/player.png")

	min_memory_size := clay.MinMemorySize()
	memory := make([^]u8, min_memory_size)
	arena: clay.Arena = clay.CreateArenaWithCapacityAndMemory(uint(min_memory_size), memory)
	clay.Initialize(arena, {1280, 720}, {handler = error_handler})

	append(&raylib_fonts, Raylib_Font{fontId = 0, font = font})
	clay.SetMeasureTextFunction(measure_text_unicode, nil)

	for !rl.WindowShouldClose() {
		mouse_pos_x = f32(rl.GetMouseX())
		mouse_pos_y = f32(rl.GetMouseY())
		is_mouse_down = rl.IsMouseButtonDown(.LEFT)

		clay.SetPointerState({mouse_pos_x, mouse_pos_y}, is_mouse_down)

		render_commands := create_layout()
		clay_raylib_render(&render_commands)

		draw_game(player)

		rl.EndDrawing()
	}

	rl.CloseWindow()
}

error_handler :: proc "c" (errorData: clay.ErrorData) {
}

draw_game :: proc(player: rl.Texture2D) {
	speed: f32 = 2000 // pixels per second
	input: [2]f32 = {0, 0}

	if rl.IsKeyDown(.UP) || button_up {input.y -= 1}
	if rl.IsKeyDown(.DOWN) || button_down {input.y += 1}
	if rl.IsKeyDown(.LEFT) || button_left {input.x -= 1}
	if rl.IsKeyDown(.RIGHT) || button_right {input.x += 1}

	player_pos += la.normalize0(input) * speed * rl.GetFrameTime()

	rl.DrawTextureV(player, player_pos, rl.WHITE)
}
