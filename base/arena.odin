package base

import vmem "core:mem/virtual"
import mem "core:mem"

init_arena :: proc() -> (vmem.Arena, mem.Allocator) {
	arena: vmem.Arena
	arena_err := vmem.arena_init_growing(&arena)
	ensure(arena_err == nil)
	arena_alloc := vmem.arena_allocator(&arena)
	return arena, arena_alloc
}
