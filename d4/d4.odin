package main

import "../shared"
import "core:flags"
import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:unicode/utf8"
import "core:container/queue"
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

permutations :: proc(chars: map[rune]bool, l: int) -> [dynamic]string {
	if (l <= 0) {return [dynamic]string{}}

	p := make([dynamic]string)
	if (l <= 1) {
		for c in chars {
			s := utf8.runes_to_string({c})
			append(&p, s)
		}
		return p
	}

	for c1 in permutations(chars, l - 1) {
		for c2 in chars {
			sb := strings.builder_make()
			strings.write_string(&sb, c1)
			strings.write_rune(&sb, c2)
			append(&p, strings.to_string(sb))
		}
	}

	return p
}

check_match :: proc(line, p: string) -> bool {
	pr := utf8.string_to_runes(p)
	for c, i in line {
		if c != '?' && pr[i % len(p)] != c {
			return false
		}
	}
	return true
}

minimum_cost :: proc(line: string) -> int {
	illegible_count := strings.count(line, "?")
	unique_chars := make(map[rune]bool)
	for c in line {unique_chars[c] = true}
	delete_key(&unique_chars, '?')
	min_char_count := len(unique_chars) - illegible_count

	if len(unique_chars) == 0 {return 1}

	for i := min_char_count; i <= len(line); i += 1 {
		for p in permutations(unique_chars, i) {
			a := strings.repeat(p, len(line) * 2)
			if check_match(line, a) {
				return i
			}
		}
	}

	fmt.println(line)
	for i in 0 ..= 5 {
		fmt.println(permutations(unique_chars, i))
	}
	panic("AHHHH")
}

p1 :: proc(filepath: string) {
	f := shared.read_file(filepath)

	total_cost := 0
	for line in strings.split_lines_iterator(&f) {
		line_trimmed := strings.trim(line, "\n")
		cost := minimum_cost(line_trimmed)
		total_cost += cost

		fmt.println(line, cost)
	}
	fmt.println(total_cost)
}

backtrack :: proc(line: string, ind: int, res: []rune) -> ([]rune, bool) {
	q: queue.Queue([]rune)
	queue.init(&q)

	for true {
		ind := 0
		res := []rune{}
		if (queue.len(q) > 0) {
			res = queue.dequeue(&q)
			ind = len(res)
			fmt.println(ind)
			if check_match(line, utf8.runes_to_string(res)) {
				return res, true
			}
		}

		c := utf8.rune_at(line, ind)
		c_res := slice.clone_to_dynamic(res)
		if c != '?' {
			append(&c_res, c)
			queue.enqueue(&q, c_res[:])
		} else {
			for c in "rgbyvo" {
				c_res := slice.clone_to_dynamic(res)
				append(&c_res, c)
				queue.enqueue(&q, c_res[:])
			}
		}
	}

	return []rune{}, false
}

minimum_cost_p2 :: proc(_line: string) -> int {
	line := strings.trim_left(_line, "?")
	for i := 0; i < len(line); i += 1 {
		pat := line[:i+1]
		pat = strings.repeat(pat, (len(line) / len(pat))+1)
		pat = pat[:len(line)]

		valid := true
		for c, ii in pat {
			c2 := utf8.rune_at(line, ii)
			if c == '?' || c2 == '?' { continue }

			if c != c2 { 
				valid = false
				break
			} 
		}
		if (valid) {
			return i+1
		}
	}

	return -1
}

p2 :: proc(filepath: string) {
	f := shared.read_file(filepath)
	line_trimmed, _ := strings.replace_all(f, "\n", "")
	fmt.println(line_trimmed)
	cost := minimum_cost_p2(line_trimmed)
	fmt.println(cost)
}
