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

Cell :: shared.Cell
Grid :: shared.Grid

parse :: proc(filepath: string) -> []Grid {
	grids: [dynamic]Grid

	regions := strings.split(shared.read_file(filepath), "\n\n")
	for region, r in regions {
		lines := strings.split_lines(region)
		append(&grids, make(Grid))
		for line, y in lines {
			append(&grids[r], make([dynamic]Cell))
			for c, x in line {
				append(&grids[r][y], Cell{c, x, y})
			}
		}
	}
	return grids[:]
}

p1 :: proc(filepath: string) {
	grids := parse(filepath)

	t_i := 1
	for grid in grids {
		robots := shared.find_all_grid(grid, '@')
		shelters := shared.find_all_grid(grid, 'S')

		// shared.print_grid(grid)
		fmt.println(robots)

		s_i := 0
		for robot in robots {
			m_i := max(int)
			for shelter in shelters {
				path := shared.path_find_grid(grid, robot, shelter)
				if len(path) > 0 && len(path) < m_i do m_i = len(path)
			}
			s_i += m_i - 1
		}

		t_i *= s_i
	}
	fmt.println(t_i)
}

p2 :: proc(filepath: string) {
}
