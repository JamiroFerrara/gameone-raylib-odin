package main

import fmt "core:fmt"
import la "core:math/linalg"
import "core:mem"
import rl "vendor:raylib"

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

spawn_player :: proc(
	entities: ^map[string]^Entity,
	allocator: mem.Allocator = context.allocator,
) -> ^Entity {
	entity := new(Entity, allocator)
	entity^ = {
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
	entities[entity.id] = entity
	return entity
}

spawn_enemy :: proc(
	entities: ^map[string]^Entity,
	allocator: mem.Allocator = context.allocator,
) -> ^Entity {
	entity := new(Entity, allocator)
	entity^ = {
		id         = "enemy",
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

	entities[entity.id] = entity
	return entity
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

		handle_enemy_collisions(entities)
		if (is_mouse_over(entity) && entity.selectable) do draw_rectangle(entity, rl.RED)
	}
}

handle_enemy_collisions :: proc(entities: map[string]^Entity) {
	enemies := get_enemies(entities)
	for k, enemy in enemies {
		player := entities["player"]
		if (is_colliding(player, enemy)) {
			lives -= 1
			if lives <= 0 {
				game_over = true
			} else {
				player.x = PLAYER_START.x
				player.y = PLAYER_START.y
				player.vy = 0
				player.on_ground = true
				enemy.x = ENEMY_START.x
				enemy.y = ENEMY_START.y
			}
		}
	}
}

draw_rectangle :: proc(entity: ^Entity, color: rl.Color) {
	w := f32(entity.sprite.width) * entity.scale
	h := f32(entity.sprite.height) * entity.scale
	rl.DrawRectangleLines(i32(entity.x), i32(entity.y), i32(w), i32(h), color)
}

// Mabye pull this in separate file
get_enemies :: proc(entities: map[string]^Entity) -> map[string]^Entity {return get_entity_kind(
		entities,
		EntityKind.enemy,
	)}
get_player :: proc(entities: map[string]^Entity) -> map[string]^Entity {return get_entity_kind(
		entities,
		EntityKind.player,
	)}
get_entity_kind :: proc(entities: map[string]^Entity, kind: EntityKind) -> map[string]^Entity {
	res: map[string]^Entity
	for k, entity in entities {
		if (entity.kind == kind) do res[k] = entity
	}
	return res
}

is_colliding :: proc(entityA: ^Entity, entityB: ^Entity) -> bool {
	if (entityA == nil) do return false
	if (entityB == nil) do return false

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

draw_game_over :: proc(text: cstring) {
	font_size: i32 = 80
	text_width := rl.MeasureText(text, font_size)
	rl.DrawText(text, 1280 / 2 - text_width / 2, 720 / 2 - font_size / 2, font_size, rl.RED)
	rl.EndDrawing()
}
