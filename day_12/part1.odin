#+feature dynamic-literals

package main

import "../util"
import "core:fmt"
import "core:log"
import "core:strings"

PathDirections :: enum {
	LeftToRight,
	LeftToTop,
	LeftToBottom,
	TopToRight,
	BottomToRight,
	TopToBottom,
}

Room :: struct {
	id:                 u8,
	recursive, mundane: util.Grid(u8),
	path_exists:        [PathDirections]bool,
	path_cost:          [PathDirections]int,
}

Rooms :: map[u8]Room

MundaneState :: struct {
	pos:   [2]int,
	depth: int,
}

rune_to_u8 :: proc(r: rune) -> u8 {
	return u8(r)
}

parse_room :: proc(input: ^util.Input) -> Room {
	room: Room

	// Read room id
	id_line, ok := util.next_line(input)
	assert(ok && strings.starts_with(id_line, "Room"), "Expected room id")
	room.id = id_line[6]

	// Skip blank line
	util.next_line(input)
	for line in util.next_line(input) {
		if line == "" {
			break
		}
		util.grid_add_string_row(&room.recursive, line, rune_to_u8)
	}

	for line in util.next_line(input) {
		if line == "" {
			break
		}
		util.grid_add_string_row(&room.mundane, line, rune_to_u8)
	}

	return room
}

destroy_room :: proc(r: ^Room) {
	util.grid_destroy(&r.recursive)
	util.grid_destroy(&r.mundane)
}

get_mundane_positions :: proc(
	grid: ^util.Grid(u8),
	pd: PathDirections,
) -> (
	start, target: [2]int,
) {
	switch pd {
	case .LeftToRight:
		start = {grid.rows / 2, 0}
		target = {grid.rows / 2, grid.cols - 1}
	case .LeftToTop:
		start = {grid.rows / 2, 0}
		target = {0, grid.cols / 2}
	case .LeftToBottom:
		start = {grid.rows / 2, 0}
		target = {grid.rows - 1, grid.cols / 2}
	case .TopToRight:
		start = {0, grid.cols / 2}
		target = {grid.rows / 2, grid.cols - 1}
	case .BottomToRight:
		start = {grid.rows - 1, grid.cols / 2}
		target = {grid.rows / 2, grid.cols - 1}
	case .TopToBottom:
		start = {0, grid.cols / 2}
		target = {grid.rows - 1, grid.cols / 2}
	}

	sv, _ := util.grid_get(grid, start)
	assert(sv == '.', "Expected empty space")

	tv, _ := util.grid_get(grid, target)
	assert(tv == '.', "Expected empty space")

	return
}

solve_mundane :: proc(grid: ^util.Grid(u8), start, target: [2]int) -> (cost: int, ok: bool) {
	seen := make(map[[2]int]bool)
	to_visit: [dynamic]MundaneState = {{start, 0}}
	defer {
		delete(to_visit)
		delete(seen)
	}

	ok = false

	for len(to_visit) > 0 {
		current := pop(&to_visit)

		if current.pos in seen {
			continue
		}

		if current.pos == target {
			ok = true
			cost = current.depth
			break
		}

		seen[current.pos] = true

		for dir in util.Direction {
			next_pos := current.pos + util.DirectionVectors[dir]
			value, _ := util.grid_get(grid, next_pos)
			if value == '.' {
				append(&to_visit, {next_pos, current.depth + 1})
			}

		}
	}

	return
}

find_mundane_costs :: proc(rooms: ^Rooms) {
	for id, &room in rooms {
		log.infof("Finding costs for room: %c", id)

		for pd in PathDirections {
			log.info("\tConsidering direction: ", pd)
			start, target := get_mundane_positions(&room.mundane, pd)
			cost, ok := solve_mundane(&room.mundane, start, target)

			if ok {
				log.info("\tPath exists. Cost is: ", cost)
			} else {
				log.info("\tPath does not exist.")
			}
			room.path_exists[pd] = ok
			room.path_cost[pd] = cost
		}
	}
}

part1 :: proc(input: ^util.Input) {
	rooms := make(Rooms)
	defer {
		for _, &room in rooms {
			destroy_room(&room)
		}
		delete(rooms)
	}

	for {
		r := parse_room(input)
		rooms[r.id] = r

		_, ok := util.next_line(input)
		if !ok {
			break
		}
	}

	find_mundane_costs(&rooms)

	fmt.println(rooms['T'].recursive)
}
