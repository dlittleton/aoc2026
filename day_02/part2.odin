package main

import "../util"
import "core:fmt"
import "core:strings"

order := []string{"r", "v", "b", "g", "y", "o"}

part2 :: proc(input: ^util.Input) {
	path, _ := util.next_line(input)

	prev := 'r'
	total := 0

	for c in order {
		count := strings.count(path, c)
		for i in 0 ..< count {
			current, _ := first_rune(c)
			total += get_distance(prev, current)
			prev = current
		}
	}

	fmt.println(total)
}

// There must be a better way to do this....
first_rune :: proc(s: string) -> (res: rune, ok: bool) {
	for c in s {
		res = c
		ok = true
		break
	}
	return
}
