package main

import b "base"
import clay "lib/clay-odin"

draw_layout :: proc() -> clay.ClayArray(clay.RenderCommand) {
	clay.BeginLayout()

	bg(b.COLOR_BASE, proc() {
		flex({horizinal = true}, proc() {
			b.button("up", "b1", &button_up)
			b.button("down", "b2", &button_down)
			b.button("left", "b3", &button_left)
			b.button("right", "b4", &button_right)
			b.button("jump", "b5", &button_jump)
		})
	})

	render_commands := clay.EndLayout()
	b.clay_raylib_render(&render_commands)
	return render_commands
}
