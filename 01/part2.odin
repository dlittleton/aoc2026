package main

import "core:fmt"
import "core:slice"

import "../util"

part2 :: proc(input: ^util.Input) {
	counter := make(map[int]int)
	defer delete(counter)

	for i in util.next_int(input) {
		counter[i] += 1
	}

	counts, _ := slice.map_entries(counter)
	defer delete(counts)

	slice.sort_by_cmp(counts, sort_by_count)
	top := counts[0:3]

	product := 1
	for t in top {
		product *= t.key
	}

	fmt.println(product)
}
