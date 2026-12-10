package helper

import pq "core:container/priority_queue"
import "core:fmt"
import "core:math"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"

read_file :: proc(filepath: string) -> string {
	data, err := os.read_entire_file(filepath, context.allocator)
	if err != nil {
		panic(fmt.tprintf("Couldn't read file %s: %v", filepath, err))
	}

	return strings.trim(string(data), "\r\n ")
}

to_int :: proc(s: string) -> int {
	n, _ := strconv.parse_int(s)
	return n
}

to_str :: proc(n: int) -> string {
	b := strings.builder_make()
	strings.write_int(&b, n)
	ns := strings.to_string(b)
	return ns
}

// Copied and pasted
isqrt :: proc(n: i128) -> i128 {
	if n < 2 do return n

	// f64 gives a close first guess, Newton steps make it exact.
	r := i128(math.sqrt(f64(n)))
	for _ in 0 ..< 3 do r = (r + n / r) / 2

	for r > n / r do r -= 1
	for (r + 1) <= n / (r + 1) do r += 1
	return r
}

// Copied and pasted
linear_solve :: proc(aug: [][]int, allocator := context.allocator) -> ([]f64, bool) {
	n := len(aug)
	if n == 0 || len(aug[0]) != n + 1 {
		return nil, false
	}

	// Work on a copy to avoid mutating the caller's matrix
	m := make([][]int, n, context.temp_allocator)
	for i in 0 ..< n {
		m[i] = make([]int, n + 1, context.temp_allocator)
		copy(m[i], aug[i])
	}

	prev_pivot := 1

	// Forward elimination (Bareiss algorithm)
	for k in 0 ..< n {
		// 1. Find a non-zero pivot in column k
		pivot_row := -1
		for i in k ..< n {
			if m[i][k] != 0 {
				pivot_row = i
				break
			}
		}
		if pivot_row == -1 {
			return nil, false // Matrix is singular (no unique solution)
		}

		// Swap rows if necessary
		if pivot_row != k {
			m[k], m[pivot_row] = m[pivot_row], m[k]
		}

		pivot := m[k][k]

		// 2. Eliminate entries below the pivot without fractions
		for i in (k + 1) ..< n {
			for j in (k + 1) ..= n {
				// Exact division is mathematically guaranteed here
				m[i][j] = (m[i][j] * pivot - m[i][k] * m[k][j]) / prev_pivot
			}
			m[i][k] = 0
		}

		prev_pivot = pivot
	}

	// 3. Back-substitution
	x := make([]f64, n, allocator)
	for i := n - 1; i >= 0; i -= 1 {
		sum := f64(m[i][n])
		for j in (i + 1) ..< n {
			sum -= f64(m[i][j]) * x[j]
		}
		x[i] = sum / f64(m[i][i])
	}

	return x, true
}

// Copied and pasted
linear_solve_partial :: proc(
	aug: [][]int,
	n_vars: int,
	allocator := context.allocator,
) -> (
	values: [][]f64,
	determined: []bool,
	ok: bool,
) {
	EPS :: 1e-9

	n_rows := len(aug)
	if n_rows == 0 || n_vars <= 0 || len(aug[0]) <= n_vars {
		return nil, nil, false
	}
	n_cols := len(aug[0])
	n_rhs := n_cols - n_vars

	// Work on a float copy so the matrix passed in is left alone.
	m := make([][]f64, n_rows, context.temp_allocator)
	for row, i in aug {
		if len(row) != n_cols do return nil, nil, false
		m[i] = make([]f64, n_cols, context.temp_allocator)
		for v, j in row do m[i][j] = f64(v)
	}

	// pivot_row_of[col] is the row holding that column's pivot, or -1 if free.
	pivot_row_of := make([]int, n_vars, context.temp_allocator)
	for &p in pivot_row_of do p = -1

	// Gauss-Jordan elimination with partial pivoting.
	rank := 0
	for col in 0 ..< n_vars {
		if rank == n_rows do break

		best := rank
		for i in rank + 1 ..< n_rows {
			if abs(m[i][col]) > abs(m[best][col]) do best = i
		}
		if abs(m[best][col]) < EPS do continue

		m[rank], m[best] = m[best], m[rank]

		pivot := m[rank][col]
		for j in col ..< n_cols do m[rank][j] /= pivot

		for i in 0 ..< n_rows {
			if i == rank do continue
			factor := m[i][col]
			if abs(factor) < EPS {
				m[i][col] = 0
				continue
			}
			for j in col ..< n_cols do m[i][j] -= factor * m[rank][j]
			m[i][col] = 0
		}

		pivot_row_of[col] = rank
		rank += 1
	}

	// Rows below the rank are all-zero on the left; a non-zero right-hand side
	// there means the equations contradict each other.
	for i in rank ..< n_rows {
		for j in n_vars ..< n_cols {
			if abs(m[i][j]) > 1e-6 do return nil, nil, false
		}
	}

	values = make([][]f64, n_vars, allocator)
	determined = make([]bool, n_vars, allocator)
	for col in 0 ..< n_vars {
		values[col] = make([]f64, n_rhs, allocator)

		r := pivot_row_of[col]
		if r == -1 do continue

		// Determined only if the pivot row does not depend on any free variable.
		is_determined := true
		for j in col + 1 ..< n_vars {
			if abs(m[r][j]) > EPS {
				is_determined = false
				break
			}
		}
		if !is_determined do continue

		determined[col] = true
		for k in 0 ..< n_rhs do values[col][k] = m[r][n_vars + k]
	}

	return values, determined, true
}

Cell :: struct {
	c:    rune,
	x, y: int,
}
Grid :: [dynamic][dynamic]Cell

find_all_grid :: proc(grid: Grid, e: rune) -> []Cell {
	cells: [dynamic]Cell
	for r, y in grid {
		for c, x in r {
			if c.c == e do append(&cells, c)
		}
	}
	return cells[:]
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

dist_cell :: proc(a, b: Cell) -> int {
	return abs(a.x - b.x) + abs(a.y - b.y)
}

@(private)
Open_Node :: struct {
	cell:    Cell,
	f_score: int,
}

// Copied and pasted with modifications
path_find_grid :: proc(grid: Grid, start: Cell, end: Cell, wall_c: []rune = {'#'}) -> []Cell {
	STEPS :: [4][2]int{{0, -1}, {0, 1}, {-1, 0}, {1, 0}}

	q: pq.Priority_Queue(Open_Node)
	pq.init(
		&q,
		proc(a, b: Open_Node) -> bool {return a.f_score < b.f_score},
		pq.default_swap_proc(Open_Node),
	)
	defer pq.destroy(&q)

	came_from: map[Cell]Cell
	defer delete(came_from)

	g_score: map[Cell]int
	defer delete(g_score)

	g_score[start] = 0
	pq.push(&q, Open_Node{start, dist_cell(start, end)})

	reconstruct_path := proc(came_from: map[Cell]Cell, start: Cell, end: Cell) -> []Cell {
		path: [dynamic]Cell
		for n := end; n != start; n = came_from[n] {
			append(&path, n)
		}
		append(&path, start)

		slice.reverse(path[:])

		return path[:]
	}

	for pq.len(q) > 0 {
		node := pq.pop(&q)
		c := node.cell
		if c.x == end.x && c.y == end.y do return reconstruct_path(came_from, start, c)

		// A cheaper route to this cell was queued after this entry.
		if node.f_score > g_score[c] + dist_cell(c, end) do continue

		for step in STEPS {
			x, y := c.x + step.x, c.y + step.y
			if y < 0 || y >= len(grid) || x < 0 || x >= len(grid[y]) do continue

			nc := grid[y][x]
			if slice.contains(wall_c, nc.c) do continue

			new_score := g_score[c] + 1
			old_score, seen := g_score[nc]
			if seen && new_score >= old_score do continue

			came_from[nc] = c
			g_score[nc] = new_score
			pq.push(&q, Open_Node{nc, new_score + dist_cell(nc, end)})
		}
	}

	return nil
}
