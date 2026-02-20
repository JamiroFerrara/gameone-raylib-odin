package base

import "core:mem"

init_arena :: proc(name: string, size: int = 1024 * 1024) -> (mem.Arena, mem.Allocator) {
	arena: mem.Arena
	mem.arena_init(&arena, make([]u8, size))
	context.allocator = mem.arena_allocator(&arena)
	return arena, context.allocator
}

