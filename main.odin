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
game_over_text := "GAME OVER"

enemy_count := 0

PLAYER_START :: rl.Vector2{500, 100}
ENEMY_START :: rl.Vector2{200, 200}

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

GRAVITY :: f32(2000)
JUMP_VELOCITY :: f32(-1300)
GROUND_Y :: f32(550)

main :: proc() {
	rl.InitWindow(1280, 720, "My Odin + Raylib game")
	b.init_clay(rl.LoadFont("assets/arial.ttf"), error_handler)

	player := spawn_player()
	enemy := spawn_enemy()
	entities := make(map[string]^Entity)
	entities["player"] = &player
	entities["enemy"] = &enemy

	for !rl.WindowShouldClose() {
		update_input_state()
		draw_layout()

		if game_over do draw_game_over()

		if (!game_over) {
			draw_entities(entities)
			draw_debug_window(&player)
		}

		rl.EndDrawing()
	}

	rl.CloseWindow()
}

draw_layout :: proc() {
	render_commands := create_layout()
	b.clay_raylib_render(&render_commands)
}

draw_game_over :: proc() {
	text: cstring = "GAME OVER"
	font_size: i32 = 80
	text_width := rl.MeasureText(text, font_size)
	rl.DrawText(text, 1280 / 2 - text_width / 2, 720 / 2 - font_size / 2, font_size, rl.RED)
}

spawn_player :: proc() -> Entity {
	entity: Entity = {
		id         = "player",
		kind       = EntityKind.player,
		sprite     = rl.LoadTexture("assets/player.png"),
		is_hovered = false,
		is_pressed = false,
		scale      = 1,
		x          = PLAYER_START.x,
		y          = PLAYER_START.y,
		selectable = true,
		gravity    = true,
		vy         = 0,
		on_ground  = true,
	}
	return entity
}

spawn_enemy :: proc() -> Entity {
	entity: Entity = {
		id         = fmt.tprintf("enemy_%i", enemy_count),
		kind       = EntityKind.enemy,
		sprite     = rl.LoadTexture("assets/devil.png"),
		scale      = 3,
		selectable = true,
		gravity    = true,
		x          = ENEMY_START.x,
		y          = ENEMY_START.y,
		vy         = 0,
		on_ground  = true,
	}

	enemy_count += 1
	return entity
}

// TODO: Use CLAY
draw_debug_window :: proc(player: ^Entity) {
	pos_text := fmt.ctprintf("Pos: %.0f, %.0f", player.x, player.y)
	text_width := rl.MeasureText(pos_text, 20)
	rl.DrawText(pos_text, 1280 - text_width - 16, 720 - 60, 20, rl.WHITE)

	lives_text := fmt.ctprintf("Lives: %d", lives)
	lives_width := rl.MeasureText(lives_text, 20)
	rl.DrawText(lives_text, 1280 - lives_width - 16, 720 - 30, 20, rl.WHITE)
}

draw_entities :: proc(entities: map[string]^Entity) {
	for id, entity in entities {
		dt := rl.GetFrameTime()

		ground_y := GROUND_Y - f32(entity.sprite.height) * entity.scale

		// Gravity
		if entity.gravity do entity.vy += GRAVITY * dt
		defer if entity.gravity && entity.y >= ground_y {
			entity.y = ground_y
			entity.vy = 0
			entity.on_ground = true
		}


		if (entity.kind == EntityKind.player) {
			speed: f32 = 500
			input: [2]f32 = {0, 0}
			entity.is_hovered = false

			if rl.IsKeyDown(.H) || button_left {input.x -= 1}
			if rl.IsKeyDown(.L) || button_right {input.x += 1}

			can_jump := entity.on_ground || entity.y >= ground_y

			if (rl.IsKeyPressed(.K) || button_jump) && can_jump {
				entity.vy = JUMP_VELOCITY
				entity.on_ground = false
			}

			entity.x += input.x * speed * dt
			entity.y += entity.vy * dt
		}

		if (entity.kind == EntityKind.enemy) {
			speed: f32 = 100

			entity_pos := rl.Vector2{entity.x, entity.y}
			player_pos := rl.Vector2{entities["player"].x, entities["player"].y}

			dir := player_pos - entity_pos
			normalized := la.normalize0(dir)

			entity.x += normalized.x * speed * dt
			entity.y += entity.vy * dt
		}

		entity_pos := rl.Vector2{entity.x, entity.y}
		rl.DrawTextureEx(entity.sprite, entity_pos, 0, entity.scale, rl.WHITE)

		if (is_colliding(entities["player"], entities["enemy"])) {
			lives -= 1
			if lives <= 0 {
				game_over = true
			} else {
				entities["player"].x = PLAYER_START.x
				entities["player"].y = PLAYER_START.y
				entities["player"].vy = 0
				entities["player"].on_ground = true
				entities["enemy"].x = ENEMY_START.x
				entities["enemy"].y = ENEMY_START.y
			}
		}
		if (is_mouse_over(entity) && entity.selectable) do draw_rectangle(entity, rl.RED)
	}
}

is_colliding :: proc(entityA: ^Entity, entityB: ^Entity) -> bool {
	a_left := entityA.x
	a_right := entityA.x + f32(entityA.sprite.width) * entityA.scale
	a_top := entityA.y
	a_bottom := entityA.y + f32(entityA.sprite.height) * entityA.scale

	b_left := entityB.x
	b_right := entityB.x + f32(entityB.sprite.width) * entityB.scale
	b_top := entityB.y
	b_bottom := entityB.y + f32(entityB.sprite.height) * entityB.scale

	return a_left < b_right && a_right > b_left && a_top < b_bottom && a_bottom > b_top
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
