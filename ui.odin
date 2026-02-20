package main

import b "base"
import clay "lib/clay-odin"
import fmt "core:fmt"

count: f32 = 0

draw_layout :: proc(callback: proc()) {
	clay.BeginLayout()

	b.flex("root", b.FlexConfig{horizontal = true, center = true, fill = true, gap = 0, bg = b.COLOR_BASE})

		b.flex("sidebar", b.FlexConfig{horizontal = false, center_h = true, w = 300, gap = 5, fill = true, bg = b.COLOR_BASE})
		b.text("menu_item_1", "menu item 1")
		b.text("menu_item_2", fmt.tprintf("count: %i", int(count)))
		if button_default("b1", "+", 80) do count += 1
		if button_default("b2", "-", 80) do count -= 1

		b.end_flex()

		b.flex("main", b.FlexConfig{horizontal = false, fill = true, gap = 5, bg = b.COLOR_OVERLAY})
		b.end_flex()

	b.end_flex()

	callback()

	render_commands := clay.EndLayout()
	b.clay_raylib_render(&render_commands)
}
