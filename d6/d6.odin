package main

import "../shared"
import "core:container/queue"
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

parse_file :: proc(filepath: string) -> Lights {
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

	return lights
}

p1 :: proc(filepath: string) {
	lights := parse_file(filepath)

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

	// fmt.println(middle_paths)

	m: map[int]Path
	for path in middle_paths {
		a := path[len(path) / 2]
		if a in m do fmt.println(a, m[a], path)
		m[a] = path
	}

	fmt.println(m)
}

Coord :: struct {
	x, y: int,
}

p2 :: proc(filepath: string) {
	lights := parse_file(filepath)

	// c1, c2, c3 := Coord{11, 20}, Coord{10, 22}, Coord{12, 20}
	c1, c2, c3 := Coord{47, 30}, Coord{29, 59}, Coord{56, 35}

	dist := proc(c0, c1: Coord) -> int {
		return abs(c0.x - c1.x) + abs(c0.y - c1.y)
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

	top := corners_paths[0] // Make assumption
	grid := make([][dynamic]int, len(top))

	bottom: []int
	is_bottom := proc(top, maybe_bottom: []int) -> bool {
		for x in maybe_bottom {
			if slice.contains(top, x) do return false
		}
		return true
	}

	for path in corners_paths[1:] {
		if is_bottom(top, path) {
			bottom = path
			break
		}
	}

	if len(bfs(lights, top[0], bottom[0])) != len(grid) {
		slice.reverse(bottom)
	}

	rc1, rc2, rc3, rc2026: Coord
	for x in 0 ..< len(grid) {
		p := bfs(lights, top[x], bottom[x])
		for c, y in p {
			append(&grid[y], c)
			switch c {
			case 1:
				rc1 = Coord{x, y}
			case 2:
				rc2 = Coord{x, y}
			case 3:
				rc3 = Coord{x, y}
			case 2026:
				rc2026 = Coord{x, y}
			}
		}
	}

	fmt.println(rc1, rc2, rc3, rc2026)

	a := c1.x - c2.x
	b := c1.y - c2.y

	c := rc1.x - rc2.x
	d := rc1.y - rc2.y

	fmt.println(a, b, c, d)

	fmt.println(rc1)
	if abs(a) == abs(c) && abs(b) == abs(d) {
		// x is correct, sign might not be
	} else {
		// y is correct value, sign might not be
		t := rc1.x
		rc1.x = rc1.y
		rc1.y = t

		t = rc2.x
		rc2.x = rc2.y
		rc2.y = t

		t = rc2026.x
		rc2026.x = rc2026.y
		rc2026.y = t
	}
	fmt.println(rc1)

	c = rc1.x - rc2.x
	d = rc1.y - rc2.y

	if math.sign_int(a) != math.sign(c) {
		rc1.x *= -1
		rc2026.x *= -1
	}
	if math.sign_int(b) != math.sign(d) {
		rc1.y *= -1
		rc2026.y *= -1
	}

	fmt.println((rc2026.x - rc1.x) + c1.x, (rc2026.y - rc1.y) + c1.y)

	/*for y in 0 ..< len(grid) {
		for x in 0 ..< len(grid[0]) {
			fmt.printf("%-5d", grid[y][x])
		}
		fmt.println()
		fmt.println()
	}*/
}
