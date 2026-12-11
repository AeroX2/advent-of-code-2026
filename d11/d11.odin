package main

import "../shared"
import "core:flags"
import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"
import re "core:text/regex"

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

Condition :: struct {
	type:  enum {
		GREATER_THAN,
		LESS_THAN,
	},
	value: int,
}

Instruction :: struct {
	type:      enum {
		ADD,
		SUB,
	},
	value:     int,
	condition: Maybe(Condition),
}

parse :: proc(filepath: string) -> []Instruction {
	f := shared.read_file(filepath)

	r, _ := re.create("acc = (acc|-?[0-9]+) (\\+|-) (acc|-?[0-9]+)( if acc (<|>) (-?[0-9]+))?")

	instructions: [dynamic]Instruction
	for line in strings.split_lines_iterator(&f) {
		m, _ := re.match(r, line)

		g := m.groups[1:]

		c: Maybe(Condition) =
			len(g) > 3 ? Condition{g[4] == ">" ? .GREATER_THAN : .LESS_THAN, shared.to_int(g[5])} : nil

		if g[0] == "acc" {
			append(&instructions, Instruction{.ADD, shared.to_int(g[2]), c})
		} else {
			append(&instructions, Instruction{.SUB, shared.to_int(g[0]), c})
		}
	}

	return instructions[:]
}

check_condition :: proc(mc: Maybe(Condition), acc: int) -> bool {
	c, ok := mc.?
	if ok {
		switch c.type {
		case .GREATER_THAN:
			return acc > c.value
		case .LESS_THAN:
			return acc < c.value
		}
	}
	return true
}

run :: proc(instructions: []Instruction, start: int = 2026) -> int {
	acc := start
	for instruction in instructions {
		switch instruction.type {
		case .ADD:
			if check_condition(instruction.condition, acc) do acc += instruction.value
		case .SUB:
			if check_condition(instruction.condition, acc) do acc = instruction.value - acc
		}
	}
	return acc
}

p1 :: proc(filepath: string) {
	instructions := parse(filepath)
	fmt.println(instructions)
	fmt.println(run(instructions))
}

solve :: proc(instructions: []Instruction) -> []int {
	slice.reverse(instructions)

	all_values: [dynamic]int
	append(&all_values, 2026)
	for instruction, i in instructions {
		fmt.println(len(all_values), len(instructions) - i)

		new_values: [dynamic]int
		for v in all_values {
			switch instruction.type {
			case .ADD:
				append(&new_values, v - instruction.value)
			case .SUB:
				append(&new_values, -v + instruction.value)
			}
			c, ok := instruction.condition.?
			if ok {
				append(&new_values, v)
			}
		}
		all_values = new_values
	}
	return all_values[:]
}

p2 :: proc(filepath: string) {
	instructions := parse(filepath)
	fmt.println(instructions)

	v := solve(instructions)
	slice.reverse(instructions)

	fmt.println(instructions)
	for x in v {
		fmt.println("Value:", x, "Result:", run(instructions, x))
	}
}
