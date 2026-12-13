package main

import "../util"
import "core:fmt"
import "core:log"
import "core:strconv"
import "core:strings"

evaluate :: proc(init: i64, line: string) -> i64 {
	args := strings.split(line, " ")
	defer delete(args)

	if len(args) > 5 {
		dir := args[7]
		val, _ := strconv.parse_i64(args[8])

		if (dir == "<" && !(init < val)) || (dir == ">" && !(init > val)) {
			return init
		}
	}

	if args[3] == "+" {
		val, _ := strconv.parse_i64(args[4])
		return init + val
	} else if args[3] == "-" {
		val, _ := strconv.parse_i64(args[2])
		return val - init
	}

	assert(false, "Failed to evaluate")
	return 0
}

part1 :: proc(input: ^util.Input) {
	acc: i64 = 2026

	for line in util.next_line(input) {
		acc = evaluate(acc, line)
	}

	fmt.println(acc)
}
