package main

import b "base"
import fmt "core:fmt"
import la "core:math/linalg"
import mem "core:mem"
import vmem "core:mem/virtual"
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

PLAYER_START :: rl.Vector2{500, 100}
ENEMY_START :: rl.Vector2{200, 200}
GRAVITY :: f32(2000)
JUMP_VELOCITY :: f32(-1300)
GROUND_Y :: f32(550)

level_arena: ^vmem.Arena
level_alloc: mem.Allocator
frame_arena: ^vmem.Arena
frame_alloc: mem.Allocator
entity_arena: ^vmem.Arena
entity_alloc: mem.Allocator

main :: proc() {
	when ODIN_DEBUG {
		track: mem.Tracking_Allocator
		mem.tracking_allocator_init(&track, context.allocator)
		context.allocator = mem.tracking_allocator(&track)

		defer {
			if len(track.allocation_map) > 0 {
				fmt.eprintf("=== %v allocations not freed: ===\n", len(track.allocation_map))
				for _, entry in track.allocation_map {
					fmt.eprintf("- %v bytes @ %v\n", entry.size, entry.location)
				}
			}
			mem.tracking_allocator_destroy(&track)
		}
	}

	rl.InitWindow(1280, 720, "My Odin + Raylib game")
	b.init_clay("assets/arial.ttf", error_handler)

	entity_arena, entity_alloc = b.arena_init()
	entities := make(map[string]^Entity, entity_alloc)
	spawn_player(&entities, entity_alloc)
	spawn_enemy(&entities, entity_alloc)

	ui_ctx := b.ui_create_context()
	defer b.ui_destroy_context(&ui_ctx)
	b.ui_set_context(&ui_ctx)

	level_arena, level_alloc = b.arena_init()
	frame_arena, frame_alloc = b.arena_init()
	context.allocator = frame_alloc

	for !rl.WindowShouldClose() {
		b.arena_clear(frame_arena)

		rl.BeginDrawing()
		rl.ClearBackground(rl.PINK)

		handle_input()
		b.ui_begin()

		draw_layout()

		b.ui_end()

		// Render pass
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
