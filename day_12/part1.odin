#+feature dynamic-literals

package main

import "../util"
import "core:fmt"
import "core:log"
import "core:strings"

PathRecord :: struct {
	exists: bool,
	cost:   int,
}

Room :: struct {
	id:                 u8,
	recursive, mundane: util.Grid(u8),
	// Indexing: depth, start, exit
	paths:              [dynamic][util.Direction][util.Direction]PathRecord,
}

Rooms :: map[u8]Room

MundaneState :: struct {
	pos:   [2]int,
	depth: int,
}

RecurseState :: struct {
	pos:       [2]int,
	cost:      int,
	came_from: util.Direction,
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
	delete(r.paths)
	util.grid_destroy(&r.recursive)
	util.grid_destroy(&r.mundane)
}

get_positions_for_dir :: proc(grid: ^util.Grid(u8), dir: util.Direction) -> (pos: [2]int) {
	switch dir {
	case .Top:
		pos = {0, grid.cols / 2}
	case .Right:
		pos = {grid.rows / 2, grid.cols - 1}
	case .Bottom:
		pos = {grid.rows - 1, grid.cols / 2}
	case .Left:
		pos = {grid.rows / 2, 0}

	}

	v, _ := util.grid_get(grid, pos)
	assert(v != '#', "Expected empty space")

	return
}

solve_mundane :: proc(grid: ^util.Grid(u8), start, target: [2]int) -> (cost: int, ok: bool) {
	seen := make(map[[2]int]bool)
	to_visit: [dynamic]MundaneState = {{start, 1}}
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

		records: [util.Direction][util.Direction]PathRecord

		for start in util.Direction {
			for end in util.Direction {
				if start == end {
					records[start][end] = {
						exists = false,
					}
					continue
				}

				start_pos := get_positions_for_dir(&room.mundane, start)
				target_pos := get_positions_for_dir(&room.mundane, end)

				cost, ok := solve_mundane(&room.mundane, start_pos, target_pos)
				records[start][end].exists = ok
				records[start][end].cost = cost

				log.infof("Path from %v to %v. Exists: %v. Cost: %v", start, end, ok, cost)
			}
		}

		append(&room.paths, records)
	}
}

solve_recursive :: proc(
	rooms: ^Rooms,
	grid: ^util.Grid(u8),
	d: int,
	start_from, go_to: util.Direction,
) -> (
	cost: int,
	res_ok: bool,
) {
	start := get_positions_for_dir(grid, start_from)
	target := get_positions_for_dir(grid, go_to)
	seen := make(map[[2]int]bool)
	to_visit: [dynamic]RecurseState = {{start, 0, start_from}}
	defer {
		delete(to_visit)
		delete(seen)
	}

	res_ok = false

	for len(to_visit) > 0 {
		current := pop(&to_visit)

		if current.pos in seen {
			continue
		}

		current_value, ok := util.grid_get(grid, current.pos)
		if !ok {
			continue
		}

		if current.pos == target {
			p := rooms[current_value].paths[d][current.came_from][go_to]
			assert(p.exists, "Cannot exit from target")
			res_ok = true
			cost = current.cost + p.cost
			break
		}

		seen[current.pos] = true

		for dir in util.Direction {
			p := rooms[current_value].paths[d][current.came_from][dir]
			if p.exists {
				next_pos := current.pos + util.DirectionVectors[dir]
				inverse := util.invert_dir(dir)
				append(&to_visit, {next_pos, current.cost + p.cost, inverse})
			}
		}
	}

	return
}

find_next_cost :: proc(rooms: ^Rooms) {
	for id, &room in rooms {
		prev := len(room.paths) - 1

		records: [util.Direction][util.Direction]PathRecord
		for start in util.Direction {
			for end in util.Direction {
				if start == end {
					records[start][end] = {
						exists = false,
					}
					continue
				}

				cost, ok := solve_recursive(rooms, &room.recursive, prev, start, end)
				if id == 'T' {
					log.infof("Cost %v, Ok: %v, Start: %v, End %v", cost, ok, start, end)
				}

				records[start][end].cost = cost
				records[start][end].exists = ok
			}
		}

		append(&room.paths, records)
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

	log.info("Finding initial costs...")
	find_mundane_costs(&rooms)
	log.info("Finding first recursive cost...")

	max_depth := 9
	for i in 1 ..= max_depth {
		find_next_cost(&rooms)
		log.info("Cost at: ", i, " is: ", rooms['T'].paths[i][.Left][.Right])
	}


	answer := rooms['T'].paths[max_depth][.Left][.Right]
	assert(answer.exists, "No answer found")
	fmt.println(answer.cost - 1)
}
