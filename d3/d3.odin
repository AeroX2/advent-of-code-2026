package main

import "../shared"
import "core:flags"
import "core:fmt"
import "core:math"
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

Row :: [dynamic]rune
Grid :: [dynamic]Row

print_grid :: proc(grid: Grid, p: ..[2]int) {
	for y := 0; y < len(grid); y += 1 {
		for x := 0; x < len(grid); x += 1 {
			if slice.contains(p, {x, y}) {
				fmt.print('#')
			} else {
				fmt.print('.')
			}
		}
		fmt.println()
	}
	fmt.println()
}

count_squares :: proc(grid: Grid) -> int {
	normal := proc(grid: Grid, x, y: int, squares: ^int) {
		for i := 1; i < len(grid); i += 1 {
			if x + i >= len(grid) || y + i >= len(grid) {continue}
			if (grid[y][x] == '#' &&
				   grid[y + i][x + i] == '#' &&
				   grid[y + i][x] == '#' &&
				   grid[y][x + i] == '#') {squares^ += 1}
		}
	}

	squares := 0
	for l, y in grid {
		for c, x in l {
			normal(grid, x, y, &squares)
		}
	}
	return squares
}

count_rotated_squares :: proc(grid: Grid) -> int {
	all_hashes := make([dynamic][2]int)
	all_hashes_map := make(map[[2]int]bool)

	for l, y in grid {
		for c, x in l {
			if grid[y][x] == '#' {
				append(&all_hashes, {x, y})
				all_hashes_map[{x, y}] = true
			}
		}
	}

	squares := 0
	for hash, i in all_hashes {
		for other_hash in all_hashes[i + 1:] {
			x0, y0 := hash[0], hash[1]
			x1, y1 := other_hash[0], other_hash[1]

			dx, dy := x1 - x0, y1 - y0
			if (dx <= 0 || dy < 0) {continue}

			x2, y2 := x1 - dy, y1 + dx
			dx, dy = x2 - x1, y2 - y1

			x3, y3 := x2 - dy, y2 + dx

			// print_grid(grid, {x0, y0}, {x1, y1}, {x2, y2}, {x3, y3})

			if ({x2, y2} in all_hashes_map && {x3, y3} in all_hashes_map) {
				squares += 1
			}
		}
	}

	// fmt.println(all_hashes)
	// fmt.println(all_hashes_map)

	return squares
}

p1 :: proc(filepath: string) {
	f := shared.read_file(filepath)

	grid := make(Grid)
	for line, y in strings.split_lines(f) {
		append(&grid, make(Row))
		for c, x in line {
			append(&grid[y], c)
		}
	}

	fmt.println(count_squares(grid))
}

p2 :: proc(filepath: string) {
	f := shared.read_file(filepath)

	grid := make(Grid)
	for line, y in strings.split_lines(f) {
		append(&grid, make(Row))
		for c, x in line {
			append(&grid[y], c)
		}
	}

	fmt.println(count_rotated_squares(grid))
}
