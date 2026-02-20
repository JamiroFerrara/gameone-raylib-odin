package base

import clay "../lib/clay-odin"
import rl "vendor:raylib"
import "core:strings"

UI_ElementState :: struct {
	id:       string,
	hovered:  bool,
	pressed:  bool,
	clicked:  bool,
	value:    f32,
	text:     string,
	checked:  bool,
}

UI_Context :: struct {
	element_states: map[string]UI_ElementState,
	ids:            [dynamic]string,
	hovered_id:     string,
	focused_id:     string,
	mouse_pos:      [2]f32,
	flex_stack:     [dynamic]string,
}

ui_ctx: ^UI_Context

ui_create_context :: proc(allocator := context.allocator) -> UI_Context {
	return UI_Context{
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

ui_begin :: proc() {
	ui_ctx.mouse_pos = rl.GetMousePosition()
	ui_ctx.hovered_id = ""
	ui_ctx.focused_id = ""

	for id, &state in ui_ctx.element_states {
		state.hovered = false
		state.clicked = false
	}
}

ui_end :: proc() {
}

get_or_create_state :: proc(id: string) -> (^UI_ElementState, bool) {
	state, ok := &ui_ctx.element_states[id]
	if !ok {
		ui_ctx.element_states[id] = UI_ElementState{id = id}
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
	fill:         bool,
	fill_w:       bool,
	fill_h:       bool,
}

FlexConfig_Default :: FlexConfig {
	horizontal   = true,
	gap          = 5,
	padding      = {0, 0, 0, 0},
	bg           = {0, 0, 0, 0},
	center       = false,
	fill         = false,
	fill_w       = false,
	fill_h       = false,
}

begin_flex :: proc(id: string, config: FlexConfig = FlexConfig_Default) {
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

	direction := config.horizontal ? clay.LayoutDirection.LeftToRight : clay.LayoutDirection.TopToBottom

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

ui_text :: proc(id: string, text_content: string, config: TextConfig = TextConfig_Default) {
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
}

ButtonConfig_Default :: ButtonConfig {
	label        = "",
	fontSize     = 20,
	textColor    = COLOR_TEXT,
	bg           = COLOR_SURFACE,
	hoverBg      = COLOR_OVERLAY,
	pressedBg    = COLOR_PRIMARY,
	padding      = {8, 8, 8, 8},
	cornerRadius = {6, 6, 6, 6},
	border       = {width = {left = 2, right = 2, top = 2, bottom = 2}, color = COLOR_BLACK},
}

ui_button :: proc(id: string, config: ButtonConfig = ButtonConfig_Default) -> bool {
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

	clay._OpenElementWithId(clay_id)
	clay.ConfigureOpenElement(
		{
			layout = {
				sizing = {width = clay.SizingFit()},
				padding = config.padding,
				childGap = 8,
				childAlignment = {y = .Center},
			},
			backgroundColor = btn_bg,
			border = config.border,
			cornerRadius = config.cornerRadius,
		},
	)
	text_id := strings.concatenate([]string{id, "_text"})
	ui_text(text_id, config.label, TextConfig{fontSize = config.fontSize, color = config.textColor})
	clay._CloseElement()

	return state.clicked
}

CheckboxConfig :: struct {
	label:        string,
	fontSize:     u16,
	textColor:    clay.Color,
	checked:      bool,
	bg:           clay.Color,
	checkedBg:    clay.Color,
	padding:      clay.Padding,
	cornerRadius: clay.CornerRadius,
}

CheckboxConfig_Default :: CheckboxConfig {
	label        = "",
	fontSize     = 20,
	textColor    = COLOR_TEXT,
	bg           = COLOR_SURFACE,
	checkedBg    = COLOR_PRIMARY,
	padding      = {4, 4, 4, 4},
	cornerRadius = {4, 4, 4, 4},
}

ui_checkbox :: proc(id: string, checked: bool, config: CheckboxConfig = CheckboxConfig_Default) -> (bool, bool) {
	state, _ := get_or_create_state(id)
	state.checked = checked

	clay_id := clay.ID(id)
	state.hovered = clay.PointerOver(clay_id)

	clicked := state.hovered && rl.IsMouseButtonPressed(.LEFT)
	if clicked {
		state.checked = !state.checked
	}

	checkbox_bg := state.checked ? config.checkedBg : config.bg

	box_id := strings.concatenate([]string{id, "_box"})
	clay._OpenElementWithId(clay_id)
	clay.ConfigureOpenElement(
		{
			layout = {
				sizing = {width = clay.SizingFit()},
				padding = config.padding,
				childGap = 8,
				childAlignment = {x = .Center, y = .Center},
			},
			backgroundColor = checkbox_bg,
			cornerRadius = config.cornerRadius,
		},
	)
	box_text_id := strings.concatenate([]string{box_id, "_text"})
	ui_text(box_text_id, state.checked ? "X" : "", TextConfig{fontSize = config.fontSize})
	clay._CloseElement()

	if config.label != "" {
		label_id := strings.concatenate([]string{id, "_label"})
		ui_text(label_id, config.label, TextConfig{fontSize = config.fontSize, color = config.textColor})
	}

	return state.checked, clicked
}

SliderConfig :: struct {
	min:         f32,
	max:         f32,
	value:       f32,
	width:       f32,
	bg:          clay.Color,
	fillBg:      clay.Color,
	handleColor: clay.Color,
}

SliderConfig_Default :: SliderConfig {
	min         = 0,
	max         = 100,
	value       = 50,
	width       = 200,
	bg          = COLOR_SURFACE,
	fillBg      = COLOR_PRIMARY,
	handleColor = COLOR_TEXT,
}

ui_slider :: proc(id: string, value: f32, config: SliderConfig = SliderConfig_Default) -> (f32, bool) {
	state, _ := get_or_create_state(id)
	state.value = value

	clay_id := clay.ID(id)
	state.hovered = clay.PointerOver(clay_id)

	if state.hovered && rl.IsMouseButtonDown(.LEFT) {
		mouse_rel := ui_ctx.mouse_pos.x
		normalized := (mouse_rel - 0) / config.width
		state.value = config.min + normalized * (config.max - config.min)
		state.value = clamp(state.value, config.min, config.max)
	}

	changed := state.hovered && rl.IsMouseButtonPressed(.LEFT)

	slider_bg := config.fillBg
	if state.value < config.max {
		slider_bg = config.bg
	}

	clay._OpenElementWithId(clay_id)
	clay.ConfigureOpenElement(
		{
			layout = {
				sizing = {width = clay.SizingFixed(config.width), height = clay.SizingFixed(20)},
			},
			backgroundColor = slider_bg,
		},
	)
	clay._CloseElement()

	return state.value, changed
}

clamp :: proc(val, min, max: f32) -> f32 {
	if val < min do return min
	if val > max do return max
	return val
}
