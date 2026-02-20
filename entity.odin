package main

import rl "vendor:raylib"

EntityKind :: enum {
	button,
	layout,
	player,
	enemy,
}

Entity :: struct {
	id:         string,
	kind:       EntityKind,
	is_hovered: bool,
	is_pressed: bool,
	selectable: bool,
	gravity:    bool,
	sprite:     rl.Texture2D,
	scale:      f32,
	x:          f32,
	y:          f32,
	vy:         f32,
	on_ground:  bool,
}
