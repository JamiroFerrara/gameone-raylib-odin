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

main :: proc() {
	// Window initalization
	b.init_window(b.Window{"Hello Odin!", 1280, 720, 144, "assets/arial.ttf", rl.ConfigFlags{.WINDOW_RESIZABLE}})

	// Build UI context
	ui_ctx := b.ui_create_context()
	b.ui_set_context(&ui_ctx)

	// Initialize lifetime scopes
	app_arena, app_alloc = b.arena()
	level_arena, level_alloc = b.arena()
	frame_arena, frame_alloc = b.arena()

	// Switch to frame allocator
	context.allocator = frame_alloc

	// Start application loopk
	for !rl.WindowShouldClose() {
		b.arena_clear(frame_arena)
		b.ui_begin(render)
	}

	rl.CloseWindow()
}
