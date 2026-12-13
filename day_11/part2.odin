#+feature dynamic-literals
package main

import "../util"
import "core:fmt"
import "core:log"
import "core:slice"
import "core:strconv"
import "core:strings"

Range :: struct {
	start, end: i64,
}

RangeCounter :: map[Range]i64

in_range :: proc(r: Range, v: i64) -> bool {
	return v >= r.start && v <= r.end
}

SAFE_MIN := min(i64) / 1000
SAFE_MAX := max(i64) / 1000

evaluate_range :: proc(r: Range, line: string) -> Range {
	a := evaluate(r.start, line)
	b := evaluate(r.end, line)

	start, end: i64

	if a < b {
		start = max(SAFE_MIN, a)
		end = min(SAFE_MAX, b)
	} else {
		start = max(SAFE_MIN, b)
		end = min(SAFE_MAX, a)
	}

	return {start, end}
}

get_ranges :: proc(input: ^util.Input) -> RangeCounter {
	ranges := make(RangeCounter, context.temp_allocator)

	ranges[{SAFE_MIN, SAFE_MAX}] = 1


	for line in util.next_line(input) {
		next_ranges := make(RangeCounter, context.temp_allocator)

		// No if means we can directly evaluate the current list.
		if !strings.contains(line, "if") {
			for r, c in ranges {
				new_r := evaluate_range(r, line)
				next_ranges[new_r] += c
			}

			ranges = next_ranges
			continue
		}

		args := strings.split(line, " ")
		defer delete(args)

		dir := args[7]
		dir_value, ok := strconv.parse_i64(args[8])

		limit := len(ranges)
		for r, count in ranges {

			if (dir == "<" && (r.start >= dir_value || r.end < dir_value)) ||
			   (dir == ">" && (r.start > dir_value || r.end <= dir_value)) {
				new_r := evaluate_range(r, line)
				next_ranges[new_r] += count

			} else {
				// Need to split
				r1, r2: Range

				if dir == "<" {
					r1 = {r.start, dir_value - 1}
					r2 = {dir_value, r.end}
				} else {
					r1 = {r.start, dir_value}
					r2 = {dir_value + 1, r.end}
				}

				r1 = evaluate_range(r1, line)
				r2 = evaluate_range(r2, line)

				next_ranges[r1] += count
				next_ranges[r2] += count

			}
		}

		ranges = next_ranges
	}

	return ranges
}

part2 :: proc(input: ^util.Input) {
	ranges := get_ranges(input)
	defer free_all(context.temp_allocator)

	log.info("Total ranges: ", len(ranges))
	log.info(ranges)

	count: i64 = 0
	for r, c in ranges {
		if in_range(r, 2026) {
			count += c
			fmt.println("Found: ", r, "with copies: ", c)
		}
	}

	fmt.println(count)
}
