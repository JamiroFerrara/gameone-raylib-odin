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
	childAlignX:  clay.LayoutAlignmentX,
	childAlignY:  clay.LayoutAlignmentY,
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
	center:       bool,
	fill:         bool,
	fill_h:       bool,
	fill_v:       bool,
}

FlexConfig_Default :: FlexConfig {
	horizinal = true,
	gap       = 5,
	padding   = {0, 0, 0, 0},
	bg_color  = {0, 0, 0, 0},
	center    = false,
	fill      = false,
	fill_h    = false,
	fill_v    = false,
}

	flex :: proc(config: FlexConfig = FlexConfig_Default, body: proc()) {
	align_x := config.center ? clay.LayoutAlignmentX.Center : clay.LayoutAlignmentX.Left
	align_y := config.center ? clay.LayoutAlignmentY.Center : clay.LayoutAlignmentY.Top

	do_fill_h := config.fill || config.fill_h
	do_fill_v := config.fill || config.fill_v
	width := do_fill_h ? clay.SizingGrow({}) : config.width
	height := do_fill_v ? clay.SizingGrow({}) : config.height

	entity := EntityUI {
		direction      = config.horizinal ? .LeftToRight : .TopToBottom,
		gap            = config.gap,
		width          = width,
		height         = height,
		padding        = config.padding,
		bg_color       = config.bg_color,
		childAlignX    = align_x,
		childAlignY    = align_y,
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
			childAlignment = {x = config.childAlignX, y = config.childAlignY},
		},
		backgroundColor = config.bg_color,
		cornerRadius = config.cornerRadius,
	},
	) {
		body()
	}
}

TextConfig :: struct {
	text:       string,
	fontSize:   u16,
	color:      clay.Color,
}

TextConfig_Default :: TextConfig {
	text     = "",
	fontSize = 20,
	color    = {255, 255, 255, 255},
}

text :: proc(text_content: string, config: TextConfig = TextConfig_Default) {
	clay.TextDynamic(text_content, clay.TextConfig({
		textColor = config.color,
		fontSize = config.fontSize,
	}))
}
