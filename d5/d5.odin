package main

import "../shared"
import "core:flags"
import "core:fmt"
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

Command_Inp :: struct {
	a: int,
}

Command_Multiply :: struct {
	a: int,
}

Command_Divide :: struct {
	a: int,
}

Command_Replace :: struct {
	a, b: int,
}

Command_Oct :: struct {}

Command_Bksp :: struct {}

Command :: union {
	Command_Inp,
	Command_Multiply,
	Command_Divide,
	Command_Replace,
	Command_Oct,
	Command_Bksp,
}

parse_commands :: proc(f: string) -> []Command {
	commands_string := strings.split(f, " ")

	r0, _ := regex.create("\\[(\\d)\\]")
	r1, _ := regex.create("\\[\\*(\\d)\\]")
	r2, _ := regex.create("\\[/(\\d)\\]")
	r3, _ := regex.create("\\[(\\d)->(\\d)\\]")
	r4, _ := regex.create("\\[oct\\]")
	r5, _ := regex.create("\\[bksp\\]")

	match_command := proc(r: regex.Regular_Expression, command: string) -> ([dynamic]int, bool) {
		nums := make([dynamic]int)

		c, ok := regex.match(r, command)
		if ok {
			for g in c.groups[1:] {
				n, _ := strconv.parse_int(g)
				append(&nums, n)
			}
			return nums, true
		}
		return nums, false
	}

	commands := make([dynamic]Command)
	for command in commands_string {
		nums, ok := match_command(r0, command)
		if (ok) {
			append(&commands, Command_Inp{nums[0]})
			continue
		}

		nums, ok = match_command(r1, command)
		if (ok) {
			append(&commands, Command_Multiply{nums[0]})
			continue
		}

		nums, ok = match_command(r2, command)
		if (ok) {
			append(&commands, Command_Divide{nums[0]})
			continue
		}

		nums, ok = match_command(r3, command)
		if (ok) {
			append(&commands, Command_Replace{nums[0], nums[1]})
			continue
		}

		nums, ok = match_command(r4, command)
		if (ok) {
			append(&commands, Command_Oct{})
			continue
		}

		nums, ok = match_command(r5, command)
		if (ok) {
			append(&commands, Command_Bksp{})
			continue
		}
	}

	return commands[:]
}

CACHE :: map[[2]int]map[int]bool
recurse_commands :: proc(commands: []Command, l: int, cache: ^CACHE, n: int = 0) -> map[int]bool {
	key := [2]int{n, l}
	if cached, ok := cache[key]; ok {
		return cached
	}

	nums := make(map[int]bool)
	if (n > 9999) {
		return nums
	}

	if (l == 0) {
		nums[n] = true
		return nums
	}

	for command in commands {
		r := make(map[int]bool)
		switch v in command {
		case Command_Inp:
			r = recurse_commands(commands, l - 1, cache, n == 0 ? v.a : n * 10 + v.a)
		case Command_Multiply:
			r = recurse_commands(commands, l - 1, cache, n * v.a)
		case Command_Divide:
			r = recurse_commands(commands, l - 1, cache, n / v.a)
		case Command_Replace:
			s := shared.to_str(n)
			s, _ = strings.replace_all(s, shared.to_str(v.a), shared.to_str(v.b))
			r = recurse_commands(commands, l - 1, cache, shared.to_int(s))
		case Command_Oct:
			cn := n
			nn := 0
			i := 1

			for cn > 0 {
				nn += (cn % 8) * i
				i *= 10
				cn /= 8
			}

			r = recurse_commands(commands, l - 1, cache, nn)
		case Command_Bksp:
			r = recurse_commands(commands, l - 1, cache, n / 10)
		}

		for v in r {nums[v] = true}
	}

	cache[key] = nums
	return nums
}

p1 :: proc(filepath: string) {
	f := shared.read_file(filepath)
	commands := parse_commands(f)
	fmt.println(commands)
	cache := make(CACHE)
	uniq_nums := recurse_commands(commands, 3, &cache)
	fmt.println(uniq_nums)

	sum := 0
	for n in uniq_nums {sum += n}
	fmt.println(sum)
}

p2 :: proc(filepath: string) {
	f := shared.read_file(filepath)
	commands := parse_commands(f)
	cache := make(CACHE)
	all_nums := recurse_commands(commands, 12, &cache)
	uniq_nums := make(map[int]bool)
	for n in all_nums {uniq_nums[n] = true}

	sum := 0
	for n in uniq_nums {sum += n}
	fmt.println(sum)
}
