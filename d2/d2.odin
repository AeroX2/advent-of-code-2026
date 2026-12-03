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

	if (opts.part_two) {
		p2(opts.input_file)
	} else {
		p1(opts.input_file)
	}
}

R_MAP := "roygbv"

D_MAP :: map[rune]map[rune]int

get_distance_map :: proc() -> D_MAP {
	distance_map := make(map[rune]map[rune]int)
	for c1, i in R_MAP {
		distance_map[c1] = make(map[rune]int)
		x := &distance_map[c1]
		x[c1] = len(R_MAP)
		for c2, ii in R_MAP {
			if (c1 == c2) {continue}
			x[c2] = (ii - i) %% len(R_MAP)
		}
	}
	return distance_map
}

get_distance :: proc(commands: string) -> int {
	distance_map := get_distance_map()

	total_distance := 0
	current_pos := 'r'

	for c in commands {
		total_distance += distance_map[current_pos][c]
		current_pos = c
	}

	return total_distance
}

p1 :: proc(filepath: string) {
	l := shared.read_file(filepath)
	for line in strings.split_lines_iterator(&l) {
		fmt.println(get_distance(line))
	}
}

p2 :: proc(filepath: string) {
	f_lines := shared.read_file(filepath)
	for line in strings.split_lines_iterator(&f_lines) {
		s := utf8.string_to_runes(line)
		slice.sort_by(
			s,
			proc(l, r: rune) -> bool {return(
					strings.index_rune(R_MAP, l) >
					strings.index_rune(R_MAP, r) \
				)},
		)

		ns := utf8.runes_to_string(s)
		i := strings.index_rune(ns, 'r')
		nns := strings.concatenate({ns[i:], ns[:i]})

		fmt.println(get_distance(nns))
	}
}
