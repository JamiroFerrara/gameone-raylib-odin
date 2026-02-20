package main

import b "base"
import clay "lib/clay-odin"

draw_layout :: proc(callback: proc()) -> clay.ClayArray(clay.RenderCommand) {
	clay.BeginLayout()

	flex({horizinal = true, center = true, fill = true, gap = 0}, proc() {
		flex({horizinal = false, w = 300, gap = 5, fill = true, bg = b.COLOR_BASE}, proc() {
			text("menu item 1")
			text("menu item 2")
		})

		flex({horizinal = false, fill = true, gap = 5, bg = b.COLOR_OVERLAY}, proc() {})
	})

	callback()

	render_commands := clay.EndLayout()
	b.clay_raylib_render(&render_commands)
	return render_commands
}
