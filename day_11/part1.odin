package main

import "../util"
import "core:fmt"
import "core:log"
import "core:strconv"
import "core:strings"

part1 :: proc(input: ^util.Input) {
	acc: i64 = 2026


	next_instruction: for line in util.next_line(input) {
		args := strings.split(line, " ")
		defer delete(args)

		log.info("acc is: ", acc, " line is: ", line)

		if len(args) > 5 {
			dir := args[7]
			val, _ := strconv.parse_i64(args[8])

			if (dir == "<" && !(acc < val)) || (dir == ">" && !(acc > val)) {
				continue next_instruction
			}
		}

		if args[3] == "+" {
			val, _ := strconv.parse_i64(args[4])
			acc += val
		} else if args[3] == "-" {
			val, _ := strconv.parse_i64(args[2])
			acc = val - acc
		}
	}

	fmt.println(acc)
}
