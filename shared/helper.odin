package helper

import "core:fmt"
import "core:os"
import "core:strings"

read_file :: proc(filepath: string) -> string {
	data, err := os.read_entire_file(filepath, context.allocator)
	if err != nil {
		panic(fmt.tprintf("Couldn't read file %s: %v", filepath, err))
	}

	return strings.trim(string(data), "\r\n ")
}
