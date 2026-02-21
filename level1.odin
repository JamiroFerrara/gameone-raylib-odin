package main

import b "base"
import "core:math"
import "core:math/rand"
import clay "lib/clay-odin"
import rl "vendor:raylib"
import "core:fmt"

Circle :: struct {
	x, y:           f32,
	prev_x, prev_y: f32,
	radius:         f32,
	lifetime:       f32,
}

CIRCLE_GRAVITY :: f32(5)
MAX_CIRCLES :: 150000
GRID_SIZE :: f32(64)
CIRCLE_LIFETIME :: f32(3.5)

RADIUS :: 0.1
SPAWN_COUNT :: 100
SPAWN_JITTER :: f32(6)
VISCOSITY :: f32(0.992)
SOLVER_ITERS :: 1
VERTICAL_SOFTNESS :: f32(0.6)
MERGE_THRESHOLD :: f32(1.0)

// Theese globals are not ok
grid_cols, grid_rows: int
spawn_cooldown: f32
grid: [][dynamic]int
circles: [dynamic]Circle

main_area_bounds: struct {
	x, y, w, h: f32,
}

init_grid :: proc() {
	if main_area_bounds.w <= 0 || main_area_bounds.h <= 0 do return

	grid_cols = int(main_area_bounds.w / GRID_SIZE) + 1
	grid_rows = int(main_area_bounds.h / GRID_SIZE) + 1

	grid = make([][dynamic]int, grid_cols * grid_rows, frame_alloc)

	for i := 0; i < len(grid); i += 1 {
		grid[i] = make([dynamic]int, 0, 12, frame_alloc)
	}
}

clear_grid :: proc() {
	for i := 0; i < len(grid); i += 1 {
		clear(&grid[i])
	}
}

add_to_grid :: proc(circle_idx: int) {
	c := &circles[circle_idx]

	min_col := int((c.x - c.radius) / GRID_SIZE)
	max_col := int((c.x + c.radius) / GRID_SIZE)
	min_row := int((c.y - c.radius) / GRID_SIZE)
	max_row := int((c.y + c.radius) / GRID_SIZE)

	for row := min_row; row <= max_row; row += 1 {
		if row < 0 || row >= grid_rows do continue
		for col := min_col; col <= max_col; col += 1 {
			if col < 0 || col >= grid_cols do continue
			append(&grid[row * grid_cols + col], circle_idx)
		}
	}
}

draw_level_one :: proc() {
	prev := context.allocator // save previous alloc
	context.allocator = level_alloc // replace with level arena allocator
	defer context.allocator = prev

	defer b.text("hint", "Hold mouse to pour fluid")

	clay_id := clay.ID("main")
	elem := clay.GetElementData(clay_id)
	main_area_bounds = {
		elem.boundingBox.x,
		elem.boundingBox.y,
		elem.boundingBox.width,
		elem.boundingBox.height,
	}

	init_grid()

	if spawn_cooldown > 0 {
		spawn_cooldown -= 1.0 / 60.0
	}

	mp := rl.GetMousePosition()
	in_bounds :=
		mp.x >= main_area_bounds.x &&
		mp.x <= main_area_bounds.x + main_area_bounds.w &&
		mp.y >= main_area_bounds.y &&
		mp.y <= main_area_bounds.y + main_area_bounds.h

	if in_bounds &&
	   rl.IsMouseButtonDown(.LEFT) &&
	   spawn_cooldown <= 0 &&
	   len(circles) + SPAWN_COUNT <= MAX_CIRCLES {

		mx := mp.x - main_area_bounds.x
		my := mp.y - main_area_bounds.y

		for i := 0; i < SPAWN_COUNT; i += 1 {
			jx := (rand.float32() - 0.5) * SPAWN_JITTER
			jy := (rand.float32() - 0.5) * SPAWN_JITTER

			px := mx + jx
			py := my + jy

			append(&circles, Circle{x = px, y = py, prev_x = px, prev_y = py, radius = RADIUS, lifetime = CIRCLE_LIFETIME})
		}

		spawn_cooldown = 0.025
	}

	update_circles(1.0 / 60.0)
}

update_circles :: proc(dt: f32) {
	// Verlet integration with gravity
	for i := len(circles) - 1; i >= 0; i -= 1 {
		c := &circles[i]

		c.lifetime -= dt
		if c.lifetime <= 0 {
			ordered_remove(&circles, i)
			continue
		}

		vx := (c.x - c.prev_x) * VISCOSITY
		vy := (c.y - c.prev_y) * VISCOSITY

		vy += CIRCLE_GRAVITY * dt

		c.prev_x = c.x
		c.prev_y = c.y

		c.x += vx
		c.y += vy

		if c.y + c.radius > main_area_bounds.h {
			c.y = main_area_bounds.h - c.radius
		}
		if c.x < c.radius {
			c.x = c.radius
		} else if c.x > main_area_bounds.w - c.radius {
			c.x = main_area_bounds.w - c.radius
		}
	}

	// Grid rebuild
	clear_grid()
	for i := 0; i < len(circles); i += 1 {
		add_to_grid(i)
	}

	// Collision solver with vertical softness
	for iter := 0; iter < SOLVER_ITERS; iter += 1 {
		for ci := 0; ci < len(grid); ci += 1 {
			cell := &grid[ci]

			for a := 0; a < len(cell); a += 1 {
				i1 := cell[a]
				c1 := &circles[i1]

				for b := a + 1; b < len(cell); b += 1 {
					i2 := cell[b]
					if i1 >= i2 do continue

					c2 := &circles[i2]

					dx := c2.x - c1.x
					dy := c2.y - c1.y
					dist_sq := dx * dx + dy * dy
					min_dist := c1.radius + c2.radius

					if dist_sq >= min_dist * min_dist || dist_sq < 0.0001 do continue

					dist := math.sqrt(dist_sq)
					inv := 1.0 / dist

					nx := dx * inv
					ny := dy * inv

					overlap := (min_dist - dist) * 1.25
					half := overlap * 0.5

					c1.x -= nx * half
					c1.y -= ny * half * VERTICAL_SOFTNESS
					c2.x += nx * half
					c2.y += ny * half * VERTICAL_SOFTNESS

					// --- Merge small touching particles ---
					if c1.radius <= 4 && c2.radius <= 4 && dist < MERGE_THRESHOLD {
						c1.radius += 0.5
						// remove c2 safely
						// remove(&circles, i2)
						// adjust grid indices
						b -= 1
						cell = &grid[ci] // refresh reference after remove
					}
				}
			}
		}
	}
}

render_level1 :: proc() {
	for c in circles {
		rl.DrawCircleV({c.x + main_area_bounds.x, c.y + main_area_bounds.y}, c.radius, rl.RED)
	}
}
