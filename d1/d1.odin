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
	m := make(map[int]int)
	s := shared.read_file(filepath)
	for line in strings.split_lines_iterator(&s) {
		n, ok := strconv.parse_int(line)
		if (!ok) {continue}

		m[n] += 1
	}

	Entry :: slice.Map_Entry(int, int)
	entries, _ := slice.map_entries(m)
	slice.sort_by(entries, proc(i, j: Entry) -> bool {return i.value > j.value})

	fmt.println(entries[0].key * entries[1].key * entries[2].key)
}

p2 :: proc(filepath: string) {
	m := make(map[int]int)
	s := shared.read_file(filepath)
	for line in strings.split_lines_iterator(&s) {
		n, ok := strconv.parse_int(line)
		if (!ok) {continue}

		m[n] += 1
	}

	Entry :: slice.Map_Entry(int, int)
	entries, _ := slice.map_entries(m)
	slice.sort_by(entries, proc(i, j: Entry) -> bool {return i.value < j.value})

	fmt.println(entries[0].key * entries[1].key * entries[2].key)
}
