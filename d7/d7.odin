package main

import "../shared"
import "core:flags"
import "core:fmt"
import "core:math/linalg"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:text/regex"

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

Instruction_Type :: enum {
	ABS,
	OFFSET,
	BETWEEN,
	BETWEEN_INV,
}

Instruction :: struct {
	type:               Instruction_Type,
	symbol_b, symbol_c: string,
	coord:              [2]int,
}

Instruction_Tree :: map[string][dynamic]Instruction

parse_file :: proc(filepath: string, p2: bool = false) -> Instruction_Tree {
	f := shared.read_file(filepath)

	r0, _ := regex.create("([A-Z]+) is at ((?:-|\\+)?[0-9]+),((?:-|\\+)?[0-9]+)")
	r1, _ := regex.create("([A-Z]+) is ((?:-|\\+)?[0-9]+),((?:-|\\+)?[0-9]+) from ([A-Z]+)")
	r2, _ := regex.create("([A-Z]+) is between ([A-Z]+) and ([A-Z]+)")

	instructions_tree: Instruction_Tree
	for line in strings.split_lines_iterator(&f) {
		c, ok := regex.match(r0, line)
		if ok {
			s := c.groups[1]
			x, _ := strconv.parse_int(c.groups[2])
			y, _ := strconv.parse_int(c.groups[3])
			ins := Instruction{Instruction_Type.ABS, "", "", {x, y}}
			if s not_in instructions_tree do instructions_tree[s] = make([dynamic]Instruction)
			append(&instructions_tree[s], ins)

			continue
		}

		c, ok = regex.match(r1, line)
		if ok {
			s := c.groups[1]
			x, _ := strconv.parse_int(c.groups[2])
			y, _ := strconv.parse_int(c.groups[3])
			s_b := c.groups[4]
			ins := Instruction{Instruction_Type.OFFSET, s_b, "", {x, y}}
			if s not_in instructions_tree do instructions_tree[s] = make([dynamic]Instruction)
			append(&instructions_tree[s], ins)

			if p2 {
				ins = Instruction{Instruction_Type.OFFSET, s, "", {-x, -y}}
				if s_b not_in instructions_tree do instructions_tree[s_b] = make([dynamic]Instruction)
				append(&instructions_tree[s_b], ins)
			}
			continue
		}

		c, ok = regex.match(r2, line)
		if ok {
			s := c.groups[1]
			s_b := c.groups[2]
			s_c := c.groups[3]
			ins := Instruction{Instruction_Type.BETWEEN, s_b, s_c, {}}
			if s not_in instructions_tree do instructions_tree[s] = make([dynamic]Instruction)
			append(&instructions_tree[s], ins)

			if p2 {
				ins = Instruction{Instruction_Type.BETWEEN_INV, s, s_c, {}}
				if s_b not_in instructions_tree do instructions_tree[s_b] = make([dynamic]Instruction)
				append(&instructions_tree[s_b], ins)

				ins = Instruction{Instruction_Type.BETWEEN_INV, s, s_b, {}}
				if s_c not_in instructions_tree do instructions_tree[s_c] = make([dynamic]Instruction)
				append(&instructions_tree[s_c], ins)
			}

			continue
		}
	}

	return instructions_tree
}

calc :: proc(inst_tree: Instruction_Tree, inst: Instruction) -> ([2]int, bool) {
	switch inst.type {
	case Instruction_Type.ABS:
		return inst.coord, true
	case Instruction_Type.OFFSET:
		for s in inst_tree[inst.symbol_b] {
			coord, ok := calc(inst_tree, s)
			if ok {
				return coord + inst.coord, true
			}
		}
	case Instruction_Type.BETWEEN:
		for sb in inst_tree[inst.symbol_b] {
			for sc in inst_tree[inst.symbol_c] {
				coord_b, ok := calc(inst_tree, sb)
				coord_c, ok2 := calc(inst_tree, sc)
				if ok && ok2 {
					return (coord_b + coord_c) / 2, true
				}
			}
		}
	case Instruction_Type.BETWEEN_INV:
		return {}, false
	}


	return {}, false
}

p1 :: proc(filepath: string) {
	instructions_tree := parse_file(filepath)
	fmt.println(calc(instructions_tree, instructions_tree["SHOVEL"][0]))
}

calc_p2 :: proc(inst_tree: Instruction_Tree) {
	variable_pos: map[string]int
	for symbol in inst_tree do variable_pos[symbol] = len(variable_pos)

	A: [dynamic][dynamic]int
	for symbol in inst_tree {
		insts := inst_tree[symbol]

		for inst in insts {
			eq: [dynamic]int
			switch inst.type {
			case Instruction_Type.ABS:
				for i in 0 ..< len(variable_pos) {
					if variable_pos[symbol] == i {
						append(&eq, 1)
					} else {
						append(&eq, 0)
					}
				}
				append(&eq, inst.coord.x)
				append(&eq, inst.coord.y)

			case Instruction_Type.OFFSET:
				for i in 0 ..< len(variable_pos) {
					if variable_pos[symbol] == i {
						append(&eq, 1)
					} else if variable_pos[inst.symbol_b] == i {
						append(&eq, -1)
					} else {
						append(&eq, 0)
					}
				}
				append(&eq, inst.coord.x)
				append(&eq, inst.coord.y)

			case Instruction_Type.BETWEEN:
				for i in 0 ..< len(variable_pos) {
					if variable_pos[symbol] == i {
						append(&eq, -2)
					} else if variable_pos[inst.symbol_b] == i {
						append(&eq, 1)
					} else if variable_pos[inst.symbol_c] == i {
						append(&eq, 1)
					} else {
						append(&eq, 0)
					}
				}
				append(&eq, 0)
				append(&eq, 0)
			case Instruction_Type.BETWEEN_INV:
				for i in 0 ..< len(variable_pos) {
					if variable_pos[symbol] == i {
						append(&eq, -1)
					} else if variable_pos[inst.symbol_b] == i {
						append(&eq, 2)
					} else if variable_pos[inst.symbol_c] == i {
						append(&eq, -1)
					} else {
						append(&eq, 0)
					}
				}
				append(&eq, 0)
				append(&eq, 0)
			}

			// fmt.println("For", symbol, eq)
			append(&A, eq)
		}
	}

	A_x := make([][]int, len(A))
	for x, i in A do A_x[i] = x[:]

	solved, _, _ := shared.linear_solve_partial(A_x, len(variable_pos))
	fmt.println(solved[variable_pos["X"]])
}

p2 :: proc(filepath: string) {
	instructions_tree := parse_file(filepath, true)
	calc_p2(instructions_tree)
}
