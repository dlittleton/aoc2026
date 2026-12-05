package main

import "../util"
import "core:fmt"
import "core:log"

try_all_buttons :: proc(value: i64, ops: []Operation, cache: ^map[i64]i64) {
	to_visit: [dynamic]i64
	defer delete(to_visit)

	append(&to_visit, value)
	for len(to_visit) > 0 {
		v := pop(&to_visit)
		cache[v] += 1

		for o in ops {
			nv := do_operation(v, o)
			if !(nv in cache) {
				append(&to_visit, nv)
			}
		}
	}
}

part2 :: proc(input: ^util.Input) {
	line, _ := util.next_line(input)
	ops := parse_ops(line)
	defer delete(ops)

	counts := make(map[i64]i64)
	defer delete(counts)

	try_all_buttons(0, ops[:], &counts)

	total: i64 = 0
	for k, _ in counts {
		total += k
	}
	fmt.println(total)
}
