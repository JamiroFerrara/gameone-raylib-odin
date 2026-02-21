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

render :: proc() {
	defer	render_level1()

	clay.BeginLayout()

	b.flex("root", b.FlexConfig { horizontal = true, center = true, fill = true, padding = {0, 0, 10, 10}, gap = 0, bg = b.COLOR_BASE, },)

	b.flex("sidebar", b.FlexConfig { horizontal = false, center_h = true, w = 300, padding = {10, 10, 0, 0}, gap = 10, fill = true, bg = b.COLOR_BASE, },)
	for level in Level {
		level_name := fmt.tprintf("Level %i", int(level) + 1)
		if button(level_name, level_name, 99) {
			current_level = level
		}
	}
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
