package main

import "core:encoding/json"

json_deserialize :: proc(data: []u8, $T: typeid) -> (value: T, ok: bool) {
	config: T
	if json.unmarshal(data, &config) == nil {
		return config, true
	}

	return config, false
}
