package main

import clay "lib/clay-odin"
import b "base"

draw_layout :: proc() -> clay.ClayArray(clay.RenderCommand) {
	clay.BeginLayout()

	if clay.UI()(
	{
		layout = {
			layoutDirection = .TopToBottom,
			sizing = {width = clay.SizingGrow({}), height = clay.SizingGrow({})},
			padding = {16, 16, 16, 16},
			childGap = 16,
		},
		backgroundColor = b.COLOR_BASE,
	},
	) {
		b.button("up", "b1", &button_up)
		b.button("down", "b2", &button_down)
		b.button("left", "b3", &button_left)
		b.button("right", "b4", &button_right)
		b.button("jump", "b5", &button_jump)
	}

	render_commands := clay.EndLayout()
	b.clay_raylib_render(&render_commands)
	return render_commands
}
