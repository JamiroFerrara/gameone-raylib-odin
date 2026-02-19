package base

import "core:os"

Config :: struct {
	name:    string,
	surname: string,
}

parse_config :: proc(path: string) -> Config {
	data, file_exists := os.read_entire_file(path, context.temp_allocator)
	assert(file_exists) // No configuration so program is broken

	config, ok := json_deserialize(data, Config)
	assert(ok) // Deserialization has failed so still broken

	return config
}
