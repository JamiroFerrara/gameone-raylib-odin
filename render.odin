package main

import b "base"
import fmt "core:fmt"
import "core:math"
import clay "lib/clay-odin"
import rl "vendor:raylib"

Level :: enum u8 {
	Level_1,
	Level_2,
	Level_3,
	Level_4,
	Level_5,
	Level_6,
	Level_7,
}

current_level := Level.Level_1

in_bounds: bool
main_area_bounds: struct { x, y, w, h: f32, }
set_main_area_bounds :: proc() {
	elem := clay.GetElementData(clay.ID("main"))
	main_area_bounds = {
		elem.boundingBox.x,
		elem.boundingBox.y,
		elem.boundingBox.width,
		elem.boundingBox.height,
	}

	mp := rl.GetMousePosition()
	in_bounds =
		mp.x >= main_area_bounds.x &&
		mp.x <= main_area_bounds.x + main_area_bounds.w &&
		mp.y >= main_area_bounds.y &&
		mp.y <= main_area_bounds.y + main_area_bounds.h
}

render :: proc() {
	defer	render_level1()

	set_main_area_bounds()

	clay.BeginLayout()

	b.flex("root", b.FlexConfig { horizontal = true, center = true, fill = true, padding = {0, 0, 10, 10}, gap = 0, bg = b.COLOR_BASE, },)

	b.flex("sidebar", b.FlexConfig { horizontal = false, center_h = true, w = 300, padding = {10, 10, 0, 0}, gap = 10, fill = true, bg = b.COLOR_BASE, },)
	if button("l1", "Spawn particles!", 99) do current_level = Level.Level_1
	if button("l2", "?", 99) do current_level = Level.Level_2
	if button("l3", "?", 99) do current_level = Level.Level_3
	if button("l4", "?", 99) do current_level = Level.Level_4
	if button("l5", "?", 99) do current_level = Level.Level_5
	if button("l6", "?", 99) do current_level = Level.Level_6
	if button("l7", "?", 99) do current_level = Level.Level_7
	b.end_flex()

	b.flex("main", b.FlexConfig{horizontal = false, center = true, fill = true, gap = 5, bg = b.COLOR_OVERLAY},)

	switch current_level {
		case .Level_1: draw_level_one()
		case .Level_2:
			b.text("level_content", "Level 2 Content")
		case .Level_3:
			b.text("level_content", "Level 3 Content")
		case .Level_4:
			b.text("level_content", "Level 4 Content")
		case .Level_5:
			b.text("level_content", "Level 5 Content")
		case .Level_6:
			b.text("level_content", "Level 6 Content")
		case .Level_7:
			b.text("level_content", "Level 7 Content")
		}
	b.end_flex()

	b.end_flex()

	// Free arena on level change
	if (current_level != Level.Level_1) {
		b.arena_clear(level_arena)
		circles = make([dynamic]Circle, 0, 1024, level_alloc)
	}

	render_commands := clay.EndLayout()
	b.clay_raylib_render(&render_commands)
}
