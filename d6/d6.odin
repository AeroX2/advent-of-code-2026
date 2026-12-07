package main

import "../shared"
import "core:container/queue"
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

Lights :: map[int][dynamic]int
Path :: []int

bfs :: proc(lights: Lights, start: int, end: int) -> Path {
	q: queue.Queue(int)
	queue.init(&q)

	came_from: map[int]int
	queue.push_back(&q, start)
	came_from[start] = start

	for queue.len(q) > 0 {
		c := queue.pop_front(&q)
		if c == end do break

		for nc in lights[c] {
			if nc in came_from do continue
			came_from[nc] = c

			queue.push_back(&q, nc)
		}
	}

	path: [dynamic]int
	for n := end; n != start; n = came_from[n] {
		append(&path, n)
	}
	append(&path, start)

	slice.reverse(path[:])

	return path[:]
}

p1 :: proc(filepath: string) {
	f := shared.read_file(filepath)

	lights: Lights
	for line in strings.split_lines_iterator(&f) {
		a := strings.split(line, "-")
		id0, _ := strconv.parse_int(a[0])

		if id0 not_in lights do lights[id0] = {}
		for id_s in strings.split(a[1], ",") {
			id, _ := strconv.parse_int(id_s)
			if id not_in lights do lights[id] = {}

			append(&lights[id0], id)
			append(&lights[id], id0)
		}
	}

	light_entries, _ := slice.map_entries(lights)
	light_corners := slice.filter(
		light_entries,
		proc(x: slice.Map_Entry(int, [dynamic]int)) -> bool {return len(x.value) == 2},
	)
	fmt.println(light_corners)

	all_corners_paths: [dynamic]Path
	for corner, i in light_corners {
		for other_corner in light_corners[i + 1:] {
			append(&all_corners_paths, bfs(lights, corner.key, other_corner.key))
		}
	}

	slice.sort_by(
		all_corners_paths[:],
		proc(p1: Path, p2: Path) -> bool {return len(p1) < len(p2)},
	)
	corners_paths := all_corners_paths[:4]
	fmt.println(corners_paths)

	middle_paths: [dynamic]Path
	for corner_path, i in corners_paths {
		for other_corner_path in corners_paths[i + 1:] {
			start := corner_path[len(corner_path) / 2]
			end := other_corner_path[len(other_corner_path) / 2]
			append(&middle_paths, bfs(lights, start, end))
		}
	}
	slice.sort_by(middle_paths[:], proc(p1: Path, p2: Path) -> bool {return len(p1) < len(p2)})

	fmt.println(middle_paths)

	m: map[int]bool
	for path in middle_paths {
		a := path[len(path) / 2]
		if a in m do fmt.println(a)
		m[a] = true
	}
}

p2 :: proc(filepath: string) {
}
