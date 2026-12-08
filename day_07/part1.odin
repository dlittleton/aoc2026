package main

import "../util"
import "core:fmt"
import "core:log"
import "core:strconv"
import "core:strings"

At :: struct {
	x, y: int,
}

From :: struct {
	x, y: int,
	id:   string,
}

Between :: struct {
	a, b: string,
}

Location :: union {
	At,
	From,
	Between,
}

Directions :: map[string]Location

read_ints :: proc(s: string) -> (x, y: int) {
	parts := strings.split(s, ",")
	defer delete(parts)
	assert(len(parts) == 2, "Did not find 2 parts")

	ok: bool
	x, ok = strconv.parse_int(parts[0])
	assert(ok, "Failed to parse number")

	y, ok = strconv.parse_int(parts[1])
	assert(ok, "Failed to parse number")

	return
}

parse_location :: proc(line: string) -> (id: string, loc: Location) {
	parts := strings.split(line, " ")
	defer delete(parts)

	id = strings.clone(parts[0], context.temp_allocator)

	if parts[2] == "at" {
		x, y := read_ints(parts[3])
		loc = At {
			x = x,
			y = y,
		}
	} else if parts[2] == "between" {
		a := strings.clone(parts[3], context.temp_allocator)
		b := strings.clone(parts[5], context.temp_allocator)
		loc = Between {
			a = a,
			b = b,
		}
	} else {
		other_id := strings.clone(parts[4], context.temp_allocator)
		x, y := read_ints(parts[2])
		loc = From {
			x  = x,
			y  = y,
			id = other_id,
		}
	}

	return
}

parse_directions :: proc(input: ^util.Input) -> Directions {
	directions := make(Directions)

	for line in util.next_line(input) {
		id, loc := parse_location(line)
		directions[id] = loc
	}

	return directions
}

locate :: proc(directions: Directions, id: string) -> (x, y: int) {
	log.info("Finding location of: ", id)

	switch d in directions[id] {
	case From:
		x1, y1 := locate(directions, d.id)

		x = x1 + d.x
		y = y1 + d.y
	case At:
		x = d.x
		y = d.y
	case Between:
		x1, y1 := locate(directions, d.a)
		x2, y2 := locate(directions, d.b)

		x = (x1 + x2) / 2
		y = (y1 + y2) / 2
	}

	return
}

part1 :: proc(input: ^util.Input) {
	directions := parse_directions(input)
	defer {
		delete(directions)
		free_all(context.temp_allocator)
	}

	x, y := locate(directions, "SHOVEL")
	fmt.printfln("%v,%v", x, y)
}
