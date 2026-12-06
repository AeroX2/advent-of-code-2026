package helper

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

read_file :: proc(filepath: string) -> string {
	data, err := os.read_entire_file(filepath, context.allocator)
	if err != nil {
		panic(fmt.tprintf("Couldn't read file %s: %v", filepath, err))
	}

	return strings.trim(string(data), "\r\n ")
}

to_int :: proc(s: string) -> int {
	n, _ := strconv.parse_int(s)
	return n
}

to_str :: proc(n: int) -> string {
	b := strings.builder_make()
	strings.write_int(&b, n)
	ns := strings.to_string(b)
	return ns
}
