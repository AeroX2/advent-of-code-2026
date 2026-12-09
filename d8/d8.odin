package main

import "../shared"
import "core:flags"
import "core:fmt"
import "core:math"
import "core:os"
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

solve :: proc(seed: string, start: int, length: int) -> string {
	// fmt.println(seed, start, length)

	full_string := seed
	debug_string := seed
	for i := 0; len(full_string) < start + length; i += 1 {
		s := strings.reverse(full_string[i:(i + 1) * 2 - 1])
		full_string = strings.concatenate({full_string, s})
		debug_string = strings.concatenate({debug_string, " ", s})
	}

	/*fmt.println(debug_string)
	c := 0
	for s, i in strings.split(debug_string, " ") {
		c += len(s)
		fmt.println(i - 1, s, c)
	}*/

	return full_string[start:start + length]
}

p1 :: proc(filepath: string) {
	f := shared.read_file(filepath)
	lines := strings.split_lines(f)
	seed := strings.split(lines[0], ": ")[1]
	start, _ := strconv.parse_int(strings.split(lines[1], ": ")[1])
	length, _ := strconv.parse_int(strings.split(lines[2], ": ")[1])

	fmt.println(solve(seed, start - 1, length))
}

p2 :: proc(filepath: string) {
	f := shared.read_file(filepath)
	lines := strings.split_lines(f)
	seed := strings.split(lines[0], ": ")[1]
	start_, _ := strconv.parse_int(strings.split(lines[1], ": ")[1])
	length, _ := strconv.parse_int(strings.split(lines[2], ": ")[1])


	for i in 0 ..< length {
		// Alright we all knew this was coming
		start := i128(start_ + 100000000000000 + i - 1)

		for start > 10 {
			a := (start - i128(len(seed)))
			sum := a * 2
			n := (-1. + shared.isqrt(1 + 4 * sum)) / 2

			g := n
			g_ind := a - (g * (g + 1)) / 2
			g_ind = g - g_ind

			// fmt.println("Value", start, "is part of group", g, "at index", g_ind)
			start = g + g_ind
		}

		// fmt.println("Solving for smaller", start)
		answer := solve(seed, int(start), 1)
		fmt.print(answer)
	}
	fmt.println()
}
