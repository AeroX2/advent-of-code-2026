package main

import "../shared"
import "core:flags"
import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:unicode/utf8"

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

	solve := opts.part_two ? p2 : p1
	solve(opts.input_file)
}

COLORS :: "roygbv"

get_distance :: proc(c1, c2: rune) -> int {
	if c1 == c2 {
		return len(COLORS)
	}
	return (strings.index_rune(COLORS, c2) - strings.index_rune(COLORS, c1)) %% len(COLORS)
}

get_total_distance :: proc(commands: string) -> int {
	total_distance := 0
	current_pos := 'r'

	for c in commands {
		total_distance += get_distance(current_pos, c)
		current_pos = c
	}

	return total_distance
}

p1 :: proc(filepath: string) {
	l := shared.read_file(filepath)
	for line in strings.split_lines_iterator(&l) {
		fmt.println(get_total_distance(line))
	}
}

p2 :: proc(filepath: string) {
	f_lines := shared.read_file(filepath)
	for line in strings.split_lines_iterator(&f_lines) {
		s := utf8.string_to_runes(line)
		slice.sort_by(
			s,
			proc(l, r: rune) -> bool {return(
					strings.index_rune(COLORS, l) >
					strings.index_rune(COLORS, r) \
				)},
		)

		i, _ := slice.linear_search(s, 'r')
		slice.rotate_left(s, i)

		nns := utf8.runes_to_string(s)
		fmt.println(get_total_distance(nns))
	}
}
