package main

import "../util"
import "core:fmt"
import "core:log"
import "core:strconv"
import "core:strings"

Spec :: struct {
	seed:          string,
	start, length: int,
}

get_value :: proc(line: string) -> (res: string, ok: bool) {
	idx := strings.index(line, ": ")
	if idx > 0 {
		res = line[idx + 2:]
		ok = true
	}
	return
}

parse_spec :: proc(input: ^util.Input) -> (res: Spec, ok: bool) {
	seed_line := util.next_line(input) or_return
	res.seed = strings.clone(get_value(seed_line) or_return)

	start_line := util.next_line(input) or_return
	res.start = strconv.parse_int(get_value(start_line) or_return) or_return

	length_line := util.next_line(input) or_return
	res.length = strconv.parse_int(get_value(length_line) or_return) or_return

	ok = true
	return
}

find_pass :: proc(spec: Spec) -> string {
	builder: strings.Builder
	goal := spec.start + spec.length + 1
	strings.builder_init_len_cap(&builder, 0, goal)
	defer strings.builder_destroy(&builder)

	// Offset by one to line up with indices
	strings.write_byte(&builder, ' ')
	strings.write_string(&builder, spec.seed)

	i := 1
	for {
		s := builder.buf[i:i + i]

		#reverse for c in s {
			strings.write_byte(&builder, c)
		}

		if strings.builder_len(builder) >= goal {
			break
		}

		i += 1
	}

	log.infof("%c", builder.buf)
	pass := strings.clone_from_bytes(builder.buf[spec.start:spec.start + spec.length])
	return pass
}

part1 :: proc(input: ^util.Input) {
	spec, ok := parse_spec(input)
	assert(ok, "Failed to parse spec")
	defer delete(spec.seed)

	s := find_pass(spec)
	defer delete(s)

	fmt.println(s)
}
