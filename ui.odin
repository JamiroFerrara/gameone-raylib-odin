package main

import b "base"
import clay "lib/clay-odin"

draw_layout :: proc() -> clay.ClayArray(clay.RenderCommand) {
	clay.BeginLayout()

	bg(b.COLOR_BASE, proc() {
		flex({horizinal = false, center = true, fill = true, gap = 5}, proc() {
			text("Hello traveler")      // custom
			text("Hello traveler")      // custom
			text("Hello traveler")      // custom
			text("Hello traveler")      // custom
		})
	})

	render_commands := clay.EndLayout()
	b.clay_raylib_render(&render_commands)
	return render_commands
}
