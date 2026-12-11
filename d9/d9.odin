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

Directions :: enum {
	UP = 0,
	DOWN,
	LEFT,
	RIGHT,
}

Cell :: struct {
	c:                rune,
	x, y:             int,
	valid_directions: bit_set[Directions],
}

Grid :: [dynamic][dynamic]Cell

parse :: proc(filepath: string) -> Grid {
	f := shared.read_file(filepath)

	grid: Grid
	lines := strings.split_lines(f)
	for line, y in lines {
		append(&grid, make([dynamic]Cell, len(line)))
		for c, x in line {
			grid[y][x] = Cell{c, x, y, {}}
		}
	}
	return grid
}

print_grid :: proc(grid: Grid) {
	for r, y in grid {
		for c, x in r {
			fmt.print(c.c)
		}
		fmt.println()
	}
	fmt.println()
}

microseconds :: proc(grid: Grid) -> int {
	sum := 0
	for r, y in grid {
		for cell, x in r {
			z := 1 + y + 1000 * x
			switch cell.c {
			case '|':
				sum += 2 * z
			case '-':
				sum += 3 * z
			case 'F':
				sum += 5 * z
			case '7':
				sum += 7 * z
			case 'L':
				sum += 11 * z
			case 'J':
				sum += 13 * z
			}
		}
	}
	return sum
}

check :: proc(grid: Grid, x, y: int, d: Directions, count_dot: bool = false) -> bool {
	if x < 0 || x >= len(grid[0]) do return false
	if y < 0 || y >= len(grid) do return false

	if grid[y][x].c == '.' do return count_dot

	return d in grid[y][x].valid_directions
}

OPP := [Directions]Directions {
	.UP    = .DOWN,
	.DOWN  = .UP,
	.LEFT  = .RIGHT,
	.RIGHT = .LEFT,
}

follow_loop :: proc(grid: Grid, start: Cell, start_direction: Directions) -> (Cell, bool) {
	current_cell := start
	previous_direction := start_direction
	for true {
		current_direction := current_cell.valid_directions
		current_direction -= {OPP[previous_direction]}

		x, y := current_cell.x, current_cell.y
		if card(current_direction) == 1 {
			switch {
			case .UP in current_direction:
				current_cell = grid[y - 1][x]
				previous_direction = .UP
			case .DOWN in current_direction:
				current_cell = grid[y + 1][x]
				previous_direction = .DOWN
			case .LEFT in current_direction:
				current_cell = grid[y][x - 1]
				previous_direction = .LEFT
			case .RIGHT in current_direction:
				current_cell = grid[y][x + 1]
				previous_direction = .RIGHT
			}
		} else {
			return current_cell, false
		}

		if current_cell == start do return current_cell, true
	}
	return {}, false
}

check_same_loop :: proc(grid: Grid, px, py: int, x, y: int, d: Directions) -> bool {
	if x < 0 || x >= len(grid[0]) do return false
	if y < 0 || y >= len(grid) do return false

	c, _ := follow_loop(grid, grid[y][x], d)
	return c.x == px && c.y == py
}

check_blocked :: proc(grid: Grid, px, py: int, x, y: int, d: Directions) -> bool {
	if x < 0 || x >= len(grid[0]) do return true
	if y < 0 || y >= len(grid) do return true

	if grid[y][x].c == '#' do return true

	dl: bit_set[Directions]
	if .UP != d && check_same_loop(grid, px, py, x, y - 1, .UP) do dl += {.UP}
	if .DOWN != d && check_same_loop(grid, px, py, x, y + 1, .DOWN) do dl += {.DOWN}
	if .LEFT != d && check_same_loop(grid, px, py, x - 1, y, .LEFT) do dl += {.LEFT}
	if .RIGHT != d && check_same_loop(grid, px, py, x + 1, y, .RIGHT) do dl += {.RIGHT}
	if card(dl) > 0 do return true

	if grid[y][x].c == '.' do return false

	return d in ~grid[y][x].valid_directions
}

solve :: proc(grid: Grid) {
	for r, y in grid {
		for cell, x in r {
			b: bit_set[Directions]

			c := cell.c
			if (c == '|' || c == 'L' || c == 'J') do b += {.UP}
			if (c == '|' || c == 'F' || c == '7') do b += {.DOWN}
			if (c == '-' || c == '7' || c == 'J') do b += {.LEFT}
			if (c == '-' || c == 'F' || c == 'L') do b += {.RIGHT}
			grid[y][x].valid_directions = b
		}
	}

	print_grid(grid)

	changed := true
	for changed {
		changed = false
		print_grid(grid)

		for r, y in grid {
			for cell, x in r {
				if cell.c != '.' do continue

				// This checks for connections
				d: bit_set[Directions]
				if check(grid, x, y - 1, .DOWN) do d += {.UP}
				if check(grid, x, y + 1, .UP) do d += {.DOWN}
				if check(grid, x - 1, y, .RIGHT) do d += {.LEFT}
				if check(grid, x + 1, y, .LEFT) do d += {.RIGHT}

				if card(d) == 2 {
					changed = true

					up, down, left, right := .UP in d, .DOWN in d, .LEFT in d, .RIGHT in d
					grid[y][x].valid_directions = d

					if (up && down) do grid[y][x].c = '|'
					else if (left && right) do grid[y][x].c = '-'
					else if (up && left) do grid[y][x].c = 'J'
					else if (up && right) do grid[y][x].c = 'L'
					else if (down && left) do grid[y][x].c = '7'
					else if (down && right) do grid[y][x].c = 'F'
				}

				// This checks for lack of directions
				bd: bit_set[Directions]
				if check_blocked(grid, x, y, x, y - 1, .DOWN) do bd += {.UP}
				if check_blocked(grid, x, y, x, y + 1, .UP) do bd += {.DOWN}
				if check_blocked(grid, x, y, x - 1, y, .RIGHT) do bd += {.LEFT}
				if check_blocked(grid, x, y, x + 1, y, .LEFT) do bd += {.RIGHT}

				if card(bd) == 2 {
					changed = true

					up, down, left, right := .UP in bd, .DOWN in bd, .LEFT in bd, .RIGHT in bd
					grid[y][x].valid_directions = ~bd

					if (up && down) do grid[y][x].c = '-'
					else if (left && right) do grid[y][x].c = '|'
					else if (up && left) do grid[y][x].c = 'F'
					else if (up && right) do grid[y][x].c = '7'
					else if (down && left) do grid[y][x].c = 'L'
					else if (down && right) do grid[y][x].c = 'J'
				}
			}
		}
	}

	print_grid(grid)
}

p1 :: proc(filepath: string) {
	grid := parse(filepath)
	solve(grid)
	fmt.println(microseconds(grid))
}

p2 :: proc(filepath: string) {
	grid := parse(filepath)
	solve(grid)
	print_grid(grid)

	fmt.println(microseconds(grid))
}
