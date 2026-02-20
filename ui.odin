package main

import b "base"
import clay "lib/clay-odin"

draw_layout :: proc() -> clay.ClayArray(clay.RenderCommand) {
	clay.BeginLayout()

	bg(b.COLOR_BASE, proc() {
		flex({horizinal = true, center = true, fill = true}, proc() {
			text("Hello traveler", {fontSize = 24, color = b.COLOR_PRIMARY})      // custom
		})
	})

	render_commands := clay.EndLayout()
	b.clay_raylib_render(&render_commands)
	return render_commands
}
