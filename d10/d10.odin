package main

import "../shared"
import pq "core:container/priority_queue"
import "core:flags"
import "core:fmt"
import "core:hash"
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

Open_Node_Custom :: struct {
	cells:   []Cell,
	f_score: int,
}

hash_cells :: proc(c: []Cell) -> u64 {
	return hash.fnv64a(slice.to_bytes(c))
}

dist_cells :: proc(a: []Cell, d_map: map[[2]int]int) -> int {
	s := 0
	for c, i in a {
		s = max(s, d_map[{c.x, c.y}])
	}
	return s
}

compare_cells :: proc(a, b: []Cell) -> bool {
	for c, i in a {
		if c.x != b[i].x || c.y != b[i].y do return false
	}
	return true
}

path_find_grid_custom :: proc(
	grid: Grid,
	starts: []Cell,
	ends: []Cell,
	d_map: map[[2]int]int,
) -> [][]Cell {
	STEPS :: [4][2]int{{0, -1}, {0, 1}, {-1, 0}, {1, 0}}

	q: pq.Priority_Queue(Open_Node_Custom)
	pq.init(
		&q,
		proc(a, b: Open_Node_Custom) -> bool {return a.f_score < b.f_score},
		pq.default_swap_proc(Open_Node_Custom),
	)
	defer pq.destroy(&q)

	came_from: map[u64][]Cell
	defer delete(came_from)

	g_score: map[u64]int
	defer delete(g_score)

	g_score[hash_cells(starts)] = 0
	pq.push(&q, Open_Node_Custom{starts, dist_cells(starts, d_map)})

	reconstruct_path := proc(came_from: map[u64][]Cell, starts: []Cell, ends: []Cell) -> [][]Cell {
		path: [dynamic][]Cell

		for n := ends; !compare_cells(n, starts); n = came_from[hash_cells(n)] {
			append(&path, n)
		}
		append(&path, starts)

		slice.reverse(path[:])
		return path[:]
	}

	for pq.len(q) > 0 {
		node := pq.pop(&q)
		cells := node.cells

		if compare_cells(cells, ends) do return reconstruct_path(came_from, starts, cells)

		cells_key := hash_cells(cells)

		// A cheaper route to this cell was queued after this entry.
		if node.f_score > g_score[cells_key] + dist_cells(cells, d_map) do continue

		for step in STEPS {
			new_cells := slice.clone(cells)
			nothing_moved := true
			for c, i in cells {
				x, y := c.x + step.x, c.y + step.y

				if y < 0 || y >= len(grid) || x < 0 || x >= len(grid[y]) do continue
				if grid[y][x].c != '#' {
					new_cells[i].x = x
					new_cells[i].y = y
					nothing_moved = false
				}
			}
			if nothing_moved do continue

			new_cells_key := hash_cells(new_cells)

			new_score := g_score[cells_key] + 1
			old_score, seen := g_score[new_cells_key]
			if seen && new_score >= old_score do continue

			came_from[new_cells_key] = cells
			g_score[new_cells_key] = new_score

			pq.push(&q, Open_Node_Custom{new_cells, new_score + dist_cells(new_cells, d_map)})
		}
	}

	return nil
}

p2 :: proc(filepath: string) {
	grids := parse(filepath)

	d_maps: [dynamic]map[[2]int]int
	for grid, i in grids {
		shelters := shared.find_all_grid(grid, 'S')

		append(&d_maps, make(map[[2]int]int))
		for r, y in grid {
			for c, x in r {
				if c.c == '#' do continue

				for shelter in shelters {
					p := shared.path_find_grid(grid, c, shelter)
					if len(p) > 0 do d_maps[i][{x, y}] = len(p) - 1
				}
			}
		}
	}

	t_i := 1
	for grid, i in grids {
		robots := shared.find_all_grid(grid, '@')
		shelters := shared.find_all_grid(grid, 'S')

		//fmt.println("Z", path_find_grid_custom(grid, robots, shelters))
		p := path_find_grid_custom(grid, robots, shelters, d_maps[i])
		pc := p[0]
		for pos in p[1:] {
			for robot, i in pos {
				dx := robot.x - pc[i].x
				dy := robot.y - pc[i].y
				if abs(dx) != 0 || dy != 0 {
					if dx != 0 && dy != 0 {
						// fmt.println(robot, pc[i])
						continue
					}
					if (dx > 0) do fmt.print('R')
					if (dx < 0) do fmt.print('L')
					if (dy > 0) do fmt.print('D')
					if (dy < 0) do fmt.print('U')
					break
				}
			}
			pc = pos
		}
		fmt.println(" ", len(p))

		t_i *= len(p) - 1
	}
	fmt.println(t_i)
}
