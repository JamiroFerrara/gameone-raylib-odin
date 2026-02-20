package main

import b "base"
import fmt "core:fmt"
import la "core:math/linalg"
import clay "lib/clay-odin"
import rl "vendor:raylib"

CONFIG_PATH :: "config.json"

// Input state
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


EntityKind :: enum {
	button,
	player,
	enemy,
}

Entity :: struct {
	id:         string,
	kind:       EntityKind,
	is_hovered: bool,
	is_pressed: bool,
	selectable: bool,
	gravity:    bool,
	sprite:     rl.Texture2D,
	scale:      f32,
	x:          f32,
	y:          f32,
	vy:         f32,
	on_ground:  bool,
}

main :: proc() {
	rl.InitWindow(1280, 720, "My Odin + Raylib game")
	b.init_clay("assets/arial.ttf", error_handler)

	entity_arena, entity_allocator := b.init_arena()

	entities := make(map[string]^Entity) 
	spawn_player(&entities)
	spawn_enemy(&entities)

	for !rl.WindowShouldClose() {
		update_input_state()
		draw_layout()
		draw_entities(entities)
		// draw_debug_window(&entities)

		rl.EndDrawing()
	}

	rl.CloseWindow()
}

// TODO: Use CLAY
draw_debug_window :: proc(entities: ^map[string]^Entity) {
	player := entities["player"]

	pos_text := fmt.ctprintf("Pos: %.0f, %.0f", player.x, player.y)
	text_width := rl.MeasureText(pos_text, 20)
	rl.DrawText(pos_text, 1280 - text_width - 16, 720 - 60, 20, rl.WHITE)

	lives_text := fmt.ctprintf("Lives: %d", lives)
	lives_width := rl.MeasureText(lives_text, 20)
	rl.DrawText(lives_text, 1280 - lives_width - 16, 720 - 30, 20, rl.WHITE)
}

draw_rectangle :: proc(entity: ^Entity, color: rl.Color) {
	w := f32(entity.sprite.width) * entity.scale
	h := f32(entity.sprite.height) * entity.scale
	rl.DrawRectangleLines(i32(entity.x), i32(entity.y), i32(w), i32(h), color)
}

error_handler :: proc "c" (errorData: clay.ErrorData) {
}

update_input_state :: proc() {
	mouse_pos.x = f32(rl.GetMouseX())
	mouse_pos.y = f32(rl.GetMouseY())
	is_mouse_down = rl.IsMouseButtonDown(.LEFT)
	clay.SetPointerState({mouse_pos.x, mouse_pos.y}, is_mouse_down)
}
