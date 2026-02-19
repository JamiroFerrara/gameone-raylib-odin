package main

import clay "lib/clay-odin"

button_up: bool
button_down: bool
button_left: bool
button_right: bool
is_mouse_down: bool

// Catppuccin Mocha Palette
COLOR_BASE     :: clay.Color{30, 30, 46, 255}    // Background
COLOR_SURFACE  :: clay.Color{49, 50, 68, 255}    // Surface
COLOR_OVERLAY  :: clay.Color{69, 71, 90, 255}    // Overlay
COLOR_TEXT     :: clay.Color{205, 214, 244, 255} // Text
COLOR_SUBTEXT  :: clay.Color{166, 173, 200, 255} // Subtext
COLOR_SECONDARY:: clay.Color{203, 166, 247, 255} // Lavender (secondary)
COLOR_PRIMARY  :: clay.Color{249, 226, 175, 255} // Peach (primary)
COLOR_ACCENT   :: clay.Color{137, 180, 250, 255} // Blue (accent)
COLOR_SUCCESS  :: clay.Color{166, 227, 161, 255} // Green
COLOR_WARNING  :: clay.Color{249, 200, 137, 255} // Yellow
COLOR_ERROR    :: clay.Color{243, 139, 168, 255} // Red
COLOR_MAUVE    :: clay.Color{203, 166, 247, 255}
COLOR_PINK     :: clay.Color{245, 194, 231, 255}
COLOR_PEACH    :: clay.Color{249, 226, 175, 255}
COLOR_SKY      :: clay.Color{137, 220, 235, 255}
COLOR_BLACK      :: clay.Color{0, 0, 0, 255}

// Layout config is just a struct that can be declared statically, or inline

button :: proc(text: string, id: string, pressed: ^bool) {
	clay_id := clay.ID(id)
	hovered := clay.PointerOver(clay_id)
	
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
}

// An example function to create your layout tree
create_layout :: proc() -> clay.ClayArray(clay.RenderCommand) {
	// Begin constructing the layout.
	clay.BeginLayout()

	// An example of laying out a UI with a fixed-width sidebar and flexible-width main content
	// NOTE: To create a scope for child components, the Odin API uses `if` with components that have children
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


	// Returns a list of render commands
	return clay.EndLayout()
}
