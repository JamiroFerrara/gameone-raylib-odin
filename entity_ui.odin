package main

import b "base"
import clay "lib/clay-odin"
import rl "vendor:raylib"

EntityUI :: struct {
	id:           string,
	text:         string,
	kind:         EntityKind,
	is_hovered:   bool,
	is_pressed:   bool,
	selectable:   bool,
	width:        clay.SizingAxis,
	height:       clay.SizingAxis,
	direction:    clay.LayoutDirection,
	padding:      clay.Padding,
	gap:          u16,
	bg_color:     clay.Color,
	cornerRadius: clay.CornerRadius,
	aspectRatio:  clay.AspectRatioElementConfig,
	image:        clay.ImageElementConfig,
	floating:     clay.FloatingElementConfig,
	custom:       clay.CustomElementConfig,
	clip:         clay.ClipElementConfig,
	border:       clay.BorderElementConfig,
}

bg :: proc(color: clay.Color, body: proc()) {
	entity := EntityUI {
		id       = "bg", // id mechanism?
		width    = clay.SizingGrow({}),
		height   = clay.SizingGrow({}),
		bg_color = color,
	}
	render_ui_element(entity, body)
}

FlexConfig :: struct {
	horizinal:    bool,
	gap:          u16,
	width:        clay.SizingAxis,
	height:       clay.SizingAxis,
	padding:      clay.Padding,
	bg_color:     clay.Color,
	cornerRadius: clay.CornerRadius,
}

FlexConfig_Default :: FlexConfig {
	horizinal = true,
	gap       = 5,
	padding   = {0, 0, 0, 0},
	bg_color  = {0, 0, 0, 0},
}

flex :: proc(config: FlexConfig = FlexConfig_Default, body: proc()) {
	entity := EntityUI {
		direction = config.horizinal ? .LeftToRight : .TopToBottom,
		gap       = config.gap,
		width     = config.width,
		height    = config.height,
		padding   = config.padding,
		bg_color  = config.bg_color,
	}
	render_ui_element(entity, body)
}

render_ui_element :: proc(config: EntityUI, body: proc()) {
	clay_id := clay.ID(config.id)
	if clay.UI(clay_id)(
	{
		layout = {
			sizing = {width = config.width, height = config.height},
			padding = config.padding,
			childGap = config.gap,
			layoutDirection = config.direction,
		},
		backgroundColor = config.bg_color,
		cornerRadius = config.cornerRadius,
	},
	) {
		body()
	}
}
