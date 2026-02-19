package main

import b "base"
import la "core:math/linalg"
import clay "lib/clay-odin"
import rl "vendor:raylib"

CONFIG_PATH :: "config.json"

// Input state
button_up: bool
button_down: bool
button_left: bool
button_right: bool
is_mouse_down: bool

player_pos: rl.Vector2 = {500, 100}
mouse_pos: rl.Vector2 = {0, 0}

main :: proc() {
	rl.InitWindow(1280, 720, "My Odin + Raylib game")
	b.init_clay(rl.LoadFont("assets/arial.ttf"), error_handler)

	player := rl.LoadTexture("assets/player.png")

	for !rl.WindowShouldClose() {
		update_input_state()

		render_commands := create_layout()
		b.clay_raylib_render(&render_commands)

		draw_game(player)
		rl.EndDrawing()
	}

	rl.CloseWindow()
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

error_handler :: proc "c" (errorData: clay.ErrorData) {
}

update_input_state :: proc() {
	mouse_pos.x = f32(rl.GetMouseX())
	mouse_pos.y = f32(rl.GetMouseY())
	is_mouse_down = rl.IsMouseButtonDown(.LEFT)
	clay.SetPointerState({mouse_pos.x, mouse_pos.y}, is_mouse_down)
}
