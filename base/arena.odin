package base

import vmem "core:mem/virtual"
import mem "core:mem"

arena :: proc() -> (^vmem.Arena, mem.Allocator) {
	arena := new(vmem.Arena)
	arena_err := vmem.arena_init_growing(arena)
	ensure(arena_err == nil)
	arena_alloc := vmem.arena_allocator(arena)
	return arena, arena_alloc
}

arena_clear :: proc(arena: ^vmem.Arena) {
	vmem.arena_free_all(arena)
}

arena_destroy :: proc(arena: ^vmem.Arena) {
	vmem.arena_destroy(arena)
	free(arena)
}
