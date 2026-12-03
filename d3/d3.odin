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

count_squares :: proc(grid: Grid, p2: bool = false) -> int {
	normal := proc(grid: Grid, x, y: int, squares: ^int) {
		for i := 1; i < len(grid); i += 1 {
			if x + i >= len(grid) || y + i >= len(grid) {continue}
			if (grid[y][x] == '#' &&
				   grid[y + i][x + i] == '#' &&
				   grid[y + i][x] == '#' &&
				   grid[y][x + i] == '#') {squares^ += 1}
		}
	}

	stupid := proc(grid: Grid, x, y: int, squares: ^int) {
		for i := 1; i < len(grid); i += 1 {
			outer: for s := 0; s < len(grid); s += 1 {
				xes := [4]int{x, x + i - s, x + i - s, x - s}
				yes := [4]int{y, y + s, y + i + s, y + i + s}

				for v in xes {
					if v < 0 || v >= len(grid) {
						continue outer
					}
				}

				for v in yes {
					if v < 0 || v >= len(grid) {
						continue outer
					}
				}

				ax, bx, cx, dx := xes[0], xes[1], xes[2], xes[3]
				ay, by, cy, dy := yes[0], yes[1], yes[2], yes[3]
				if grid[ay][ax] == '#' &&
				   grid[by][bx] == '#' &&
				   grid[cy][cx] == '#' &&
				   grid[dy][dx] == '#' {

					for i := 0; i < len(grid); i += 1 {
						for ii := 0; ii < len(grid); ii += 1 {
							if ax == i && ay == ii ||
							   bx == i && by == ii ||
							   cx == i && cy == ii ||
							   dx == i && dy == ii {
								fmt.print("#")
							} else {
								fmt.print(".")
							}
						}
						fmt.println()
					}
					fmt.println()

					squares^ += 1
				}
			}
		}
	}

	squares := 0
	for l, y in grid {
		for c, x in l {
			if p2 {
				stupid(grid, x, y, &squares)
			} else {
				normal(grid, x, y, &squares)
			}
		}
	}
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

	fmt.println(count_squares(grid, true))
}
