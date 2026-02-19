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
is_mouse_down: bool

mouse_pos: rl.Vector2 = {0, 0}

enemy_count := 0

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
	sprite:     rl.Texture2D,
	x:          f32,
	y:          f32,
}

main :: proc() {
	rl.InitWindow(1280, 720, "My Odin + Raylib game")
	b.init_clay(rl.LoadFont("assets/arial.ttf"), error_handler)

	player := spawn_player()
	enemy := spawn_enemy()

	for !rl.WindowShouldClose() {
		update_input_state()

		render_commands := create_layout()
		b.clay_raylib_render(&render_commands)

		draw_player(&player)
		draw_enemy(&enemy)
		draw_debug_window(&player)

		rl.EndDrawing()
	}

	rl.CloseWindow()
}

spawn_player :: proc() -> Entity {
	entity: Entity = {
		id         = "player",
		kind       = EntityKind.player,
		sprite     = rl.LoadTexture("assets/player.png"),
		is_hovered = false,
		is_pressed = false,
		x          = 500,
		y          = 100,
	}
	return entity
}

spawn_enemy :: proc() -> Entity {
	entity: Entity = {
		id     = fmt.tprintf("enemy_%i", enemy_count),
		kind   = EntityKind.enemy,
		sprite = rl.LoadTexture("assets/devil.png"),
		x      = 200,
		y      = 200,
	}

	enemy_count += 1
	return entity
}

// TODO: Use CLAY
draw_debug_window :: proc(player: ^Entity) {
	pos_text := fmt.ctprintf("Pos: %.0f, %.0f", player.x, player.y)
	text_width := rl.MeasureText(pos_text, 20)
	rl.DrawText(pos_text, 1280 - text_width - 16, 720 - 30, 20, rl.WHITE)
}

draw_enemy :: proc(entity: ^Entity) {
	entity_pos := rl.Vector2{entity.x, entity.y}
	rl.DrawTextureEx(entity.sprite, entity_pos, 0, 2.0, rl.WHITE)

	if (is_mouse_over(entity)) do draw_rectangle(entity, rl.RED)
}

draw_player :: proc(entity: ^Entity) {
	speed: f32 = 2000 // pixels per second
	input: [2]f32 = {0, 0}
	entity.is_hovered = false

	if rl.IsKeyDown(.UP) || button_up {input.y -= 1}
	if rl.IsKeyDown(.DOWN) || button_down {input.y += 1}
	if rl.IsKeyDown(.LEFT) || button_left {input.x -= 1}
	if rl.IsKeyDown(.RIGHT) || button_right {input.x += 1}

	entity_pos := rl.Vector2{entity.x, entity.y}
	entity_pos += la.normalize0(input) * speed * rl.GetFrameTime()
	entity.x = entity_pos.x
	entity.y = entity_pos.y

	rl.DrawTextureV(entity.sprite, entity_pos, rl.WHITE)

	if (is_mouse_over(entity)) do draw_rectangle(entity, rl.RED)
}

is_mouse_over :: proc(entity: ^Entity) -> bool {
	mouse := rl.GetMousePosition()
	w := f32(entity.sprite.width)
	h := f32(entity.sprite.height)

	if mouse.x >= entity.x &&
	   mouse.x <= entity.x + w &&
	   mouse.y >= entity.y &&
	   mouse.y <= entity.y + h {
		entity.is_hovered = true
	}

	return entity.is_hovered
}

draw_rectangle :: proc(entity: ^Entity, color: rl.Color) {
	w := f32(entity.sprite.width)
	h := f32(entity.sprite.height)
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
