package base

import clay "../lib/clay-odin"
import rl "vendor:raylib"

button :: proc(text: string, id: string, pressed: ^bool) -> bool {
	clay_id := clay.ID(id)
	hovered := clay.PointerOver(clay_id)
	is_mouse_down := rl.IsMouseButtonDown(.LEFT)
	
	pressed^ = hovered && is_mouse_down

	btn_bg := COLOR_SURFACE
	if hovered && is_mouse_down {
		btn_bg = COLOR_PRIMARY
	} else if hovered {
		btn_bg = COLOR_OVERLAY
	}

	if clay.UI(clay_id)(
	{
		layout = {
			sizing = {width = clay.SizingFit()},
			padding = {16, 16, 8, 8},
			childGap = 8,
			childAlignment = {y = .Center},
		},
		backgroundColor = btn_bg,
		border = {width = {left = 2, right = 2, top = 2, bottom = 2}, color = COLOR_BLACK},
		cornerRadius = {6, 6, 6, 6},
	},
	) {
		clay.TextDynamic(text, clay.TextConfig({textColor = COLOR_TEXT, fontSize = 20}))
	}

	return pressed^
}

