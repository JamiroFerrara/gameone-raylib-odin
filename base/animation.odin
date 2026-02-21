package base

import clay "../lib/clay-odin"

// TODO:
// - Add more easing functions
// - Attach enum to easing functions for simpler selection in API

ease_out_cubic :: proc(t: f32) -> f32 {
	return (t - 1) * (t - 1) * (t - 1) + 1
}

lerp :: proc(a, b, t: f32) -> f32 {
	return a + (b - a) * t
}

lerp_color :: proc(a, b: clay.Color, t: f32) -> clay.Color {
	return clay.Color {
		a[0] + (b[0] - a[0]) * t,
		a[1] + (b[1] - a[1]) * t,
		a[2] + (b[2] - a[2]) * t,
		a[3] + (b[3] - a[3]) * t,
	}
}

