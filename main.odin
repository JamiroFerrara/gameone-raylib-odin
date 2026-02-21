package main

import b "base"
import fmt "core:fmt"
import la "core:math/linalg"
import mem "core:mem"
import vmem "core:mem/virtual"
import clay "lib/clay-odin"
import rl "vendor:raylib"

// Lifetimes
level_arena: ^vmem.Arena
level_alloc: mem.Allocator
frame_arena: ^vmem.Arena
frame_alloc: mem.Allocator
app_arena: ^vmem.Arena
app_alloc: mem.Allocator

// User input
button_up: bool
button_down: bool
button_left: bool
button_right: bool
button_jump: bool
is_mouse_down: bool

mouse_pos: rl.Vector2 = {0, 0}

// Game state
lives: int = 3
game_over: bool = false
game_over_text: cstring = "GAME OVER"

// Game constants
PLAYER_START :: rl.Vector2{500, 100}
ENEMY_START :: rl.Vector2{200, 200}
GRAVITY :: f32(2000)
JUMP_VELOCITY :: f32(-1300)
GROUND_Y :: f32(550)

main :: proc() {
	// Window initalization
	rl.InitWindow(1280, 720, "My Odin + Raylib game")
	b.init_clay("assets/arial.ttf", error_handler)

	// Initialize lifetime scopes
	app_arena, app_alloc = b.arena_init()
	level_arena, level_alloc = b.arena_init()
	frame_arena, frame_alloc = b.arena_init()

	// Build UI context
	ui_ctx := b.ui_create_context()
	defer b.ui_destroy_context(&ui_ctx)
	b.ui_set_context(&ui_ctx)

	// Switch to frame allocator
	context.allocator = frame_alloc

	// Start application loopk
	for !rl.WindowShouldClose() {
		b.arena_clear(frame_arena)
		b.ui_begin()

		// Begin drawing
		draw_app()

		// Render pass
		render_level1()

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
