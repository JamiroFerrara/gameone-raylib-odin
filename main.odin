package main

import b "base"
import fmt "core:fmt"
import la "core:math/linalg"
import mem "core:mem"
import clay "lib/clay-odin"
import rl "vendor:raylib"

button_up: bool
button_down: bool
button_left: bool
button_right: bool
button_jump: bool
is_mouse_down: bool

mouse_pos: rl.Vector2 = {0, 0}

lives: int = 3
game_over: bool = false
game_over_text: cstring = "GAME OVER"

enemy_count := 0

PLAYER_START :: rl.Vector2{500, 100}
ENEMY_START :: rl.Vector2{200, 200}
GRAVITY :: f32(2000)
JUMP_VELOCITY :: f32(-1300)
GROUND_Y :: f32(550)

main :: proc() {
	rl.InitWindow(1280, 720, "My Odin + Raylib game")
	b.init_clay("assets/arial.ttf", error_handler)

	b.init_arena("entities")
	entities := make(map[string]^Entity)
	spawn_player(&entities)
	spawn_enemy(&entities)

	ui_ctx := b.ui_create_context()
	defer b.ui_destroy_context(&ui_ctx)
	b.ui_set_context(&ui_ctx)

	frame_arena, _ := b.init_arena("frame")
	rl.SetTargetFPS(144)
	for !rl.WindowShouldClose() {
		mem.arena_free_all(&frame_arena)

		rl.BeginDrawing()
		rl.ClearBackground(rl.BLACK)

		handle_input()
		b.ui_begin()

		draw_layout(proc() { })

		b.ui_end()

		render_circles()
		rl.EndDrawing()
	}

	rl.CloseWindow()
}

draw_rectangle :: proc(entity: ^Entity, color: rl.Color) {
	w := f32(entity.sprite.width) * entity.scale
	h := f32(entity.sprite.height) * entity.scale
	rl.DrawRectangleLines(i32(entity.x), i32(entity.y), i32(w), i32(h), color)
}

error_handler :: proc "c" (errorData: clay.ErrorData) {
}

handle_input :: proc() {
	mouse_pos.x = f32(rl.GetMouseX())
	mouse_pos.y = f32(rl.GetMouseY())
	is_mouse_down = rl.IsMouseButtonDown(.LEFT)
	clay.SetPointerState({mouse_pos.x, mouse_pos.y}, is_mouse_down)
}
