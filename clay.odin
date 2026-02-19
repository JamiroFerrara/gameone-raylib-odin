package main

import clay "lib/clay-odin"

create_layout :: proc() -> clay.ClayArray(clay.RenderCommand) {
	clay.BeginLayout()

	if clay.UI()(
	{
		layout = {
			layoutDirection = .TopToBottom,
			sizing = {width = clay.SizingGrow({}), height = clay.SizingGrow({})},
			padding = {16, 16, 16, 16},
			childGap = 16,
		},
		backgroundColor = COLOR_BASE,
	},
	) {
		button("up", "b1", &button_up)
		button("down", "b2", &button_down)
		button("left", "b3", &button_left)
		button("right", "b4", &button_right)
	}

	return clay.EndLayout()
}
