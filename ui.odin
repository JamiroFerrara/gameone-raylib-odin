package main

import b "base"
import clay "lib/clay-odin"

draw_layout :: proc(callback: proc()) {
	clay.BeginLayout()

	b.begin_flex("root", b.FlexConfig{horizontal = true, center = true, fill = true, gap = 0, bg = b.COLOR_BASE})

		b.begin_flex("sidebar", b.FlexConfig{horizontal = false, w = 300, gap = 5, fill = true, bg = b.COLOR_BASE})
			b.ui_text("menu_item_1", "menu item 1")
			b.ui_text("menu_item_2", "menu item 2")
		b.end_flex()

		b.begin_flex("main", b.FlexConfig{horizontal = false, fill = true, gap = 5, bg = b.COLOR_OVERLAY})
		b.end_flex()

	b.end_flex()

	callback()

	render_commands := clay.EndLayout()
	b.clay_raylib_render(&render_commands)
}
