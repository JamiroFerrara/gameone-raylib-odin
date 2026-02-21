package base

import clay "../lib/clay-odin"
import "core:math"
import "core:strings"
import rl "vendor:raylib"

Window :: struct {
	name:          cstring,
	width:         i32,
	height:        i32,
	fps:           i32,
	font:          cstring,
	control_flags: rl.ConfigFlags,
}

UI_ElementState :: struct {
	id:      string,
	hovered: bool,
	pressed: bool,
	clicked: bool,
	value:   f32,
	text:    string,
	checked: bool,
}

UI_Context :: struct {
	element_states: map[string]UI_ElementState,
	ids:            [dynamic]string,
	hovered_id:     string,
	focused_id:     string,
	mouse_pos:      [2]f32,
	flex_stack:     [dynamic]string,
}

window : Window
ui_ctx: ^UI_Context

// Window initialization
error_handler :: proc "c" (errorData: clay.ErrorData) { }
init_window :: proc(config: Window) {
	rl.InitWindow(config.width, config.height, config.name)
	init_clay(config.font, error_handler)
	ctx := ui_create_context()
	ui_set_context(&ctx)
}

ui_create_context :: proc(allocator := context.allocator) -> UI_Context {
	return UI_Context {
		element_states = make(map[string]UI_ElementState, 64, allocator),
		ids = make([dynamic]string, 0, 16, allocator),
		flex_stack = make([dynamic]string, 0, 8, allocator),
	}
}

ui_destroy_context :: proc(ctx: ^UI_Context) {
	delete(ctx.element_states)
	delete(ctx.ids)
	delete(ctx.flex_stack)
}

ui_set_context :: proc(ctx: ^UI_Context) {
	ui_ctx = ctx
}

ui_begin :: proc(callback: proc()) {
	// Initialize raylib
	rl.BeginDrawing()
	rl.ClearBackground(rl.PINK)

	// Handle resizing
	if rl.IsWindowResized() {
		window.width = rl.GetScreenWidth()
		window.height = rl.GetScreenHeight()
	}

	// Setup pointer state
	ui_ctx.mouse_pos = rl.GetMousePosition()
	clay.SetPointerState({ui_ctx.mouse_pos[0], ui_ctx.mouse_pos[1]}, rl.IsMouseButtonDown(.LEFT))

	ui_ctx.hovered_id = ""
	ui_ctx.focused_id = ""

	for id, &state in ui_ctx.element_states {
		state.hovered = false
		state.clicked = false
	}

	callback()

	rl.EndDrawing()
}

get_or_create_state :: proc(id: string) -> (^UI_ElementState, bool) {
	state, ok := &ui_ctx.element_states[id]
	if !ok {
		ui_ctx.element_states[id] = UI_ElementState {
			id = id,
		}
		state = &ui_ctx.element_states[id]
	}
	return state, ok
}

FlexConfig :: struct {
	horizontal:   bool,
	wrap:         bool,
	gap:          u16,
	width:        clay.SizingAxis,
	height:       clay.SizingAxis,
	w:            f32,
	h:            f32,
	padding:      clay.Padding,
	bg:           clay.Color,
	cornerRadius: clay.CornerRadius,
	center:       bool,
	center_h:     bool,
	center_w:     bool,
	fill:         bool,
	fill_w:       bool,
	fill_h:       bool,
}

FlexConfig_Default :: FlexConfig {
	horizontal = true,
	gap        = 5,
	padding    = {0, 0, 0, 0},
	bg         = {0, 0, 0, 0},
	center     = false,
	center_h   = false,
	center_w   = false,
	fill       = false,
	fill_w     = false,
	fill_h     = false,
}

flex :: proc(id: string, config: FlexConfig = FlexConfig_Default) {
	align_x :=
		(config.center || config.center_h) ? clay.LayoutAlignmentX.Center : clay.LayoutAlignmentX.Left
	align_y :=
		(config.center || config.center_w) ? clay.LayoutAlignmentY.Center : clay.LayoutAlignmentY.Top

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

	direction :=
		config.horizontal ? clay.LayoutDirection.LeftToRight : clay.LayoutDirection.TopToBottom

	clay_id := clay.ID(id)
	clay._OpenElementWithId(clay_id)
	clay.ConfigureOpenElement(
		{
			layout = {
				sizing = {width = width, height = height},
				padding = config.padding,
				childGap = config.gap,
				layoutDirection = direction,
				childAlignment = {x = align_x, y = align_y},
			},
			backgroundColor = config.bg,
			cornerRadius = config.cornerRadius,
		},
	)
	append(&ui_ctx.flex_stack, id)
}

end_flex :: proc() {
	if len(ui_ctx.flex_stack) > 0 {
		pop_front(&ui_ctx.flex_stack)
		clay._CloseElement()
	}
}

TextConfig :: struct {
	text:      string,
	fontSize:  u16,
	color:     clay.Color,
	fill:      bool,
	wrapWidth: f32,
}

TextConfig_Default :: TextConfig {
	text      = "",
	fontSize  = 20,
	color     = COLOR_TEXT,
	fill      = false,
	wrapWidth = 0,
}

text :: proc(id: string, text_content: string, config: TextConfig = TextConfig_Default) {
	clay_id := clay.ID(id)
	text_cfg := clay.TextConfig({textColor = config.color, fontSize = config.fontSize})
	if config.fill {
		text_cfg.wrapMode = .Words
	}
	clay._OpenElementWithId(clay_id)
	clay.ConfigureOpenElement({})
	clay.TextDynamic(text_content, text_cfg)
	clay._CloseElement()
}

ButtonConfig :: struct {
	label:        string,
	fontSize:     u16,
	textColor:    clay.Color,
	bg:           clay.Color,
	hoverBg:      clay.Color,
	pressedBg:    clay.Color,
	padding:      clay.Padding,
	cornerRadius: clay.CornerRadius,
	border:       clay.BorderElementConfig,
	w:            f32,
}

ButtonConfig_Default :: ButtonConfig {
	label = "",
	fontSize = 20,
	textColor = COLOR_TEXT,
	bg = COLOR_SURFACE,
	hoverBg = COLOR_OVERLAY,
	pressedBg = COLOR_PRIMARY,
	padding = {8, 8, 8, 8},
	cornerRadius = {6, 6, 6, 6},
	border = {width = {left = 2, right = 2, top = 2, bottom = 2}, color = COLOR_BLACK},
	w = 0,
}

button :: proc(id: string, config: ButtonConfig = ButtonConfig_Default) -> bool {
	state, _ := get_or_create_state(id)

	clay_id := clay.ID(id)
	state.hovered = clay.PointerOver(clay_id)

	btn_bg := config.bg
	if state.hovered {
		if rl.IsMouseButtonDown(.LEFT) {
			btn_bg = config.pressedBg
			state.pressed = true
		} else {
			btn_bg = config.hoverBg
		}
	}

	state.clicked = state.hovered && rl.IsMouseButtonPressed(.LEFT)

	btn_width := config.w > 0 ? clay.SizingFixed(config.w) : clay.SizingFit({})
	if (config.w == 99) {
		btn_width = clay.SizingGrow()
	}

	clay._OpenElementWithId(clay_id)
	clay.ConfigureOpenElement(
		{
			layout = {
				sizing = {width = btn_width},
				padding = config.padding,
				childGap = 8,
				childAlignment = {x = .Center, y = .Center},
			},
			backgroundColor = btn_bg,
			border = config.border,
			cornerRadius = config.cornerRadius,
		},
	)
	text_id := strings.concatenate([]string{id, "_text"})
	text(text_id, config.label, TextConfig{fontSize = config.fontSize, color = config.textColor})
	clay._CloseElement()

	return state.clicked
}
