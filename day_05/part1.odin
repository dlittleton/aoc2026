package main

import "../util"
import "core:fmt"
import "core:strconv"
import "core:strings"

OpType :: enum {
	Append,
	Multiply,
	Divide,
	Replace,
	Octal,
	Backspace,
}

Operation :: struct {
	op:         OpType,
	arg1, arg2: i64,
}

parse_ops :: proc(line: string) -> (res: [dynamic]Operation) {
	line := line
	for current in strings.split_iterator(&line, " ") {
		s := current[1:len(current) - 1]

		if s == "oct" {
			append(&res, {op = .Octal})
		} else if s == "bksp" {
			append(&res, {op = .Backspace})
		} else if strings.contains(s, "->") {
			a, aok := strconv.parse_i64(s[0:1])
			assert(aok, "Failed to parse replace")

			b, bok := strconv.parse_i64(s[len(s) - 1:])
			assert(bok, "Failed to parse replace")

			append(&res, {op = .Replace, arg1 = a, arg2 = b})
		} else if strings.starts_with(s, "*") {
			a, ok := strconv.parse_i64(s[1:])
			assert(ok, "Failed to parse mult")

			append(&res, {op = .Multiply, arg1 = a})
		} else if strings.starts_with(s, "/") {
			a, ok := strconv.parse_i64(s[1:])
			assert(ok, "Failed to parse div")

			append(&res, {op = .Divide, arg1 = a})
		} else {
			// At this point it must be a number
			a, ok := strconv.parse_i64(s)
			assert(ok, "Failed to parse append")

			append(&res, {op = .Append, arg1 = a})
		}
	}

	return
}

get_string :: proc(value: i64) -> (res: string) {
	switch value {
	case 0:
		res = "0"
	case 1:
		res = "1"
	case 2:
		res = "2"
	case 3:
		res = "3"
	case 4:
		res = "4"
	case 5:
		res = "5"
	case 6:
		res = "6"
	case 7:
		res = "7"
	case 8:
		res = "8"
	case 9:
		res = "9"
	case:
		assert(false, "Unexpected digit")
	}

	return
}

do_operation :: proc(value: i64, op: Operation) -> (res: i64) {
	buf: [32]u8
	res = value

	switch op.op {
	case .Append:
		if res < 1000 {
			res = (res * 10) + op.arg1
		}
	case .Multiply:
		temp := res * op.arg1
		if temp < 10000 {
			res = temp
		}
	case .Divide:
		res /= op.arg1
	case .Replace:
		s := strconv.write_int(buf[:], res, 10)

		old := get_string(op.arg1)
		new := get_string(op.arg2)
		s2, alloc := strings.replace_all(s, old, new)
		defer if alloc {delete(s2)}

		ok: bool
		res, ok = strconv.parse_i64(s2)
		assert(ok, "Failed to parse replaced value")
	case .Octal:
		s := strconv.write_int(buf[:], res, 8)

		temp, ok := strconv.parse_i64(s)
		assert(ok, "Failed to parse octal converted value")

		if temp < 10000 {
			res = temp
		}
	case .Backspace:
		res /= 10
	}
	return
}

try_3_buttons :: proc(ops: []Operation) -> map[i64]i64 {
	counts := make(map[i64]i64)

	start: i64 = 0
	for a in 0 ..< len(ops) {
		a_val := do_operation(start, ops[a])
		for b in -1 ..< len(ops) {
			b_val := b >= 0 ? do_operation(a_val, ops[b]) : a_val
			for c in -1 ..< len(ops) {
				c_val := c >= 0 ? do_operation(b_val, ops[c]) : b_val
				counts[c_val] += 1
			}
		}
	}

	return counts
}

part1 :: proc(input: ^util.Input) {
	line, _ := util.next_line(input)
	ops := parse_ops(line)
	defer delete(ops)

	counts := try_3_buttons(ops[:])
	defer delete(counts)

	total: i64 = 0
	for k, _ in counts {
		total += k
	}

	fmt.println(total)
}
