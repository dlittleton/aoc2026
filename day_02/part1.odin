package main

import "../util"
import "core:fmt"
import "core:strings"

waypoints := "roygbvroygbv"

get_distance :: proc(a, b: rune) -> int {
	start := -1

	for w, i in waypoints {
		if start < 0 && w == a {
			start = i
		} else if start >= 0 && w == b {
			return i - start
		}
	}

	assert(false, "Failed to find distance")
	return 0
}

part1 :: proc(input: ^util.Input) {
	path, _ := util.next_line(input)

	prev := 'r'
	total := 0

	for c in path {
		total += get_distance(prev, c)
		prev = c
	}

	fmt.println(total)
}
