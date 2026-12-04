#+feature dynamic-literals
package main

import "../util"
import "core:fmt"
import "core:strings"

colors :: "roygbv"

line_to_indexes :: proc(line: string) -> [dynamic]int {
	indexes: [dynamic]int

	for c in line {
		idx := strings.index_rune(colors, c)
		append(&indexes, idx)
	}

	return indexes
}

next_prefix :: proc(prefix: ^[dynamic]int) {
	idx := len(prefix) - 1
	max_val := len(colors) - 1

	for idx >= 0 {
		if prefix[idx] < max_val {
			prefix[idx] += 1
			return
		} else {
			prefix[idx] = 0
			idx -= 1
		}
	}

	// If we make it here, all the previous indexes have been reset, time to add another character
	append(prefix, 0)

	return
}

is_match :: proc(target, prefix: []int) -> bool {
	prefix_len := len(prefix)
	for i, idx in target {
		p_idx := idx % prefix_len

		if i != -1 && i != prefix[p_idx] {
			return false
		}
	}

	return true
}

find_minimum :: proc(line: string) -> int {
	target := line_to_indexes(line)
	prefix: [dynamic]int = {0}

	defer {
		delete(target)
		delete(prefix)
	}

	for {
		if is_match(target[:], prefix[:]) {
			return len(prefix)
		}

		next_prefix(&prefix)
	}
}


part1 :: proc(input: ^util.Input) {
	total := 0
	for line in util.next_line(input) {
		total += find_minimum(line)
	}

	fmt.println(total)
}
