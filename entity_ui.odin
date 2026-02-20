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
	bg:           clay.Color,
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
		id     = "bg",
		width  = clay.SizingGrow({}),
		height = clay.SizingGrow({}),
		bg     = color,
	}
	render_ui_element(entity, body)
}

FlexConfig :: struct {
	horizinal:    bool,
	gap:          u16,
	width:        clay.SizingAxis,
	height:       clay.SizingAxis,
	w:            f32,
	h:            f32,
	padding:      clay.Padding,
	bg:           clay.Color,
	cornerRadius: clay.CornerRadius,
	center:       bool,
	fill:         bool,
	fill_w:       bool,
	fill_h:       bool,
}

FlexConfig_Default :: FlexConfig {
	horizinal = true,
	gap       = 5,
	padding   = {0, 0, 0, 0},
	bg        = {0, 0, 0, 0},
	center    = false,
	fill      = false,
	fill_w    = false,
	fill_h    = false,
}

flex :: proc(config: FlexConfig = FlexConfig_Default, body: proc()) {
	align_x := config.center ? clay.LayoutAlignmentX.Center : clay.LayoutAlignmentX.Left
	align_y := config.center ? clay.LayoutAlignmentY.Center : clay.LayoutAlignmentY.Top

	do_fill_h := config.fill || config.fill_w
	do_fill_v := config.fill || config.fill_h

	width: clay.SizingAxis
	height: clay.SizingAxis
	if config.w > 0 {
		width = clay.SizingFixed(f32(config.w))
	} else {
		width = do_fill_h ? clay.SizingGrow({}) : config.width
	}
	if config.h > 0 {
		height = clay.SizingFixed(f32(config.h))
	} else {
		height = do_fill_v ? clay.SizingGrow({}) : config.height
	}

	entity := EntityUI {
		direction   = config.horizinal ? .LeftToRight : .TopToBottom,
		gap         = config.gap,
		width       = width,
		height      = height,
		padding     = config.padding,
		bg          = config.bg,
		childAlignX = align_x,
		childAlignY = align_y,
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
		backgroundColor = config.bg,
		cornerRadius = config.cornerRadius,
	},
	) {
		body()
	}
}

TextConfig :: struct {
	text:     string,
	fontSize: u16,
	color:    clay.Color,
	fill:     bool,
}

TextConfig_Default :: TextConfig {
	text     = "",
	fontSize = 20,
	color    = b.COLOR_TEXT,
	fill     = false,
}

text :: proc(text_content: string, config: TextConfig = TextConfig_Default) {
	text_cfg := clay.TextConfig({textColor = config.color, fontSize = config.fontSize})
	if config.fill {
		text_cfg.wrapMode = .Words
	}
	clay.TextDynamic(text_content, text_cfg)
}
