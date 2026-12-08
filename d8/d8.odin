package main

import "../shared"
import "core:flags"
import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"

Options :: struct {
	input_file: string `args:"pos=0,required" usage:"Input file."`,
	part_two:   bool `args:"name=p2" usage:"Part 2 of AoC"`,
}

main :: proc() {
	opts: Options
	err := flags.parse(&opts, os.args[1:])
	if err != nil {
		fmt.printfln("Error: %v", err)
		os.exit(1)
	}

	if (opts.part_two) {
		p2(opts.input_file)
	} else {
		p1(opts.input_file)
	}
}

p1 :: proc(filepath: string) {
	f := shared.read_file(filepath)
	lines := strings.split_lines(f)
	seed := strings.split(lines[0], ": ")[1]
	start, _ := strconv.parse_int(strings.split(lines[1], ": ")[1])
	length, _ := strconv.parse_int(strings.split(lines[2], ": ")[1])
	fmt.println(seed, start, length)

	full_string := seed
	debug_string := seed
	for i := 0; len(full_string) < start + length; i += 1 {
		s := strings.reverse(full_string[i:(i + 1) * 2 - 1])
		full_string = strings.concatenate({full_string, s})
		debug_string = strings.concatenate({debug_string, " ", s})
	}

	for c in debug_string {
		if c != ' ' do fmt.print(int(c - 'a'))
		else do fmt.print(" ")
	}
	fmt.println()
	fmt.println(debug_string)

	fmt.println(full_string[start - 1:start - 1 + length])
}

p2 :: proc(filepath: string) {
	f := shared.read_file(filepath)
	lines := strings.split_lines(f)
	seed := strings.split(lines[0], ": ")[1]
	start, _ := strconv.parse_int(strings.split(lines[1], ": ")[1])
	length, _ := strconv.parse_int(strings.split(lines[2], ": ")[1])

	// Alright we all knew this was coming
	// length += 100000000000000

	// Lets say I want the characters at index 82
	start = 82
	length = 1
	// answer :=
}
