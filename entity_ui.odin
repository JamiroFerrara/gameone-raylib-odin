package main

import b "base"
import clay "lib/clay-odin"
import rl "vendor:raylib"

DEFAULT_BUTTON_FONT_SIZE: u16 = 20
DEFAULT_BUTTON_PADDING: clay.Padding = {8, 8, 8, 8}
DEFAULT_BUTTON_RADIUS: clay.CornerRadius = {6, 6, 6, 6}
DEFAULT_BUTTON_BORDER: clay.BorderElementConfig = {
	width = {left = 2, right = 2, top = 2, bottom = 2},
	color = b.COLOR_BLACK,
}

button :: proc(id: string, label: string, w: f32 = 0) -> bool {
	return b.button(
		id,
		{
			label = label,
			fontSize = DEFAULT_BUTTON_FONT_SIZE,
			textColor = b.COLOR_TEXT,
			bg = b.COLOR_SURFACE,
			hoverBg = b.COLOR_OVERLAY,
			pressedBg = b.COLOR_PRIMARY,
			padding = DEFAULT_BUTTON_PADDING,
			cornerRadius = DEFAULT_BUTTON_RADIUS,
			border = DEFAULT_BUTTON_BORDER,
			w = w,
		},
	)
}

button_error :: proc(id: string, label: string) -> bool {
	return b.button(
		id,
		{
			label = label,
			fontSize = DEFAULT_BUTTON_FONT_SIZE,
			textColor = b.COLOR_TEXT,
			bg = b.COLOR_ERROR,
			hoverBg = b.COLOR_OVERLAY,
			pressedBg = b.COLOR_PRIMARY,
			padding = DEFAULT_BUTTON_PADDING,
			cornerRadius = DEFAULT_BUTTON_RADIUS,
			border = DEFAULT_BUTTON_BORDER,
		},
	)
}
