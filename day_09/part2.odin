#+feature dynamic-literals
package main

import "../util"
import "core:fmt"
import "core:log"
import "core:slice"
import "core:strings"

Trace :: enum {
	Obstruction = '#',
	Damage      = '.',
	Vertical    = '|',
	Horizontal  = '-',
	DiagTL      = 'J',
	DiagTR      = 'L',
	DiagBL      = '7',
	DiagBR      = 'F',
}

// Grid connections for each trace type
// Note: Damage is treated as unconnected
TraceConnections := #sparse[Trace][util.Direction]bool {
	.Obstruction = {.Top = false, .Right = false, .Bottom = false, .Left = false},
	.Damage = {.Top = false, .Right = false, .Bottom = false, .Left = false},
	.Vertical = {.Top = true, .Right = false, .Bottom = true, .Left = false},
	.Horizontal = {.Top = false, .Right = true, .Bottom = false, .Left = true},
	.DiagTL = {.Top = true, .Right = false, .Bottom = false, .Left = true},
	.DiagTR = {.Top = true, .Right = true, .Bottom = false, .Left = false},
	.DiagBL = {.Top = false, .Right = false, .Bottom = true, .Left = true},
	.DiagBR = {.Top = false, .Right = true, .Bottom = true, .Left = false},
}

// Print multiplier for each trace type
TraceCost := #sparse[Trace]i64 {
	.Obstruction = 0,
	.Damage      = 0,
	.Vertical    = 2,
	.Horizontal  = 3,
	.DiagTL      = 13,
	.DiagTR      = 11,
	.DiagBL      = 7,
	.DiagBR      = 5,
}

Cell :: struct {
	value: Trace,
	group: int,
}

CellBoard :: struct {
	grid:       util.Grid(Cell),
	next_group: int,
}

rune_to_cell :: proc(r: rune) -> Cell {
	return {Trace(r), 0}
}

parse_cell_board :: proc(input: ^util.Input) -> (board: CellBoard) {
	for line in util.next_line(input) {
		util.grid_add_string_row(&board.grid, line, rune_to_cell)
	}

	board.next_group = 1
	init_groups(&board)

	return
}

visit_connected :: proc(
	board: ^CellBoard,
	start: [2]int,
	visit_proc: proc(_: ^Cell, _: ^$T),
	data: ^T,
) {
	seen := make(map[[2]int]int)
	to_visit: [dynamic][2]int = {start}
	defer {
		delete(to_visit)
		delete(seen)
	}

	for len(to_visit) > 0 {
		current := pop(&to_visit)
		if current in seen {
			continue
		}

		seen[current] = 1

		cell := util.grid_get_ref(&board.grid, current)
		visit_proc(cell, data)

		for dir in util.Direction {
			if TraceConnections[cell.value][dir] {
				append(&to_visit, current + util.DirectionVectors[dir])
			}
		}
	}
}

find_min_group :: proc(cell: ^Cell, group: ^int) {
	if cell.group < group^ && cell.group != 0 {
		group^ = cell.group
	}
}

set_group :: proc(cell: ^Cell, group: ^int) {
	cell.group = group^
}

init_groups :: proc(board: ^CellBoard) {
	for r in 0 ..< board.grid.rows {
		for c in 0 ..< board.grid.cols {
			cur, _ := util.grid_get(&board.grid, r, c)

			if cur.group == 0 && cur.value != .Obstruction && cur.value != .Damage {
				log.info("Assigning: ", r, c)
				visit_connected(board, {r, c}, set_group, &board.next_group)
				board.next_group += 1
			}
		}
	}
}

destroy_cell_board :: proc(board: ^CellBoard) {
	util.grid_destroy(&board.grid)
}

get_trace :: proc(con: [util.Direction]bool) -> (trace: Trace, ok: bool) {
	count := 0
	for c in con {
		if c {
			count += 1
		}
	}

	if count != 2 {
		ok = false
		return
	}

	switch {
	case con[.Top] && con[.Right]:
		trace = .DiagTR
	case con[.Top] && con[.Bottom]:
		trace = .Vertical
	case con[.Top] && con[.Left]:
		trace = .DiagTL

	case con[.Right] && con[.Bottom]:
		trace = .DiagBR
	case con[.Right] && con[.Left]:
		trace = .Horizontal

	case con[.Bottom] && con[.Left]:
		trace = .DiagBL
	case:
		assert(false, "Unexpected direction combination")
	}

	ok = true
	return
}

try_fill :: proc(board: ^CellBoard, r, c: int, check_groups: bool) -> bool {
	current := util.grid_get_ref(&board.grid, {r, c})
	if current.value != .Damage {
		return false
	}

	n := util.grid_get_neighbors(&board.grid, r, c, {.Obstruction, 0})

	// A connection is required if the other node connects back to this one.
	required: [util.Direction]bool
	for dir in util.Direction {
		inverse := util.invert_dir(dir)
		required[dir] = TraceConnections[n[dir].value][inverse]
	}

	t, found := get_trace(required)

	if !found {
		// A connection might be possible if the other node is damaged and
		// the nodes are not in the same group
		maybe: [util.Direction]bool
		for dir in util.Direction {
			maybe[dir] = n[dir].value == .Damage
			if check_groups {
				maybe[dir] &&= current.group == 0 || current.group != n[dir].group
			}
			maybe[dir] ||= required[dir]
		}

		t, found = get_trace(maybe)
	}

	if !found {
		return false
	}

	log.info("Found a candidate: ", t)
	current.value = t


	if current.group == 0 {
		// Not yet in a group, assign new group
		visit_connected(board, {r, c}, set_group, &board.next_group)
		board.next_group += 1
	} else {
		// Expanding groups. First find the lower value
		low: int = current.group
		visit_connected(board, {r, c}, find_min_group, &low)
		visit_connected(board, {r, c}, set_group, &low)
	}


	return true

}

fill :: proc(board: ^CellBoard, check_groups: bool = true) {
	changes := -1
	for changes != 0 {
		changes = 0

		for r in 0 ..< board.grid.rows {
			for c in 0 ..< board.grid.cols {
				if try_fill(board, r, c, check_groups) {
					changes += 1
				}
			}
		}
	}

	if check_groups {
		fill(board, false)
	}

}

score_cell_board :: proc(board: ^CellBoard) -> i64 {
	sum: i64 = 0

	for r in 0 ..< board.grid.rows {
		for c in 0 ..< board.grid.cols {
			cell, _ := util.grid_get(&board.grid, r, c)
			factor: i64 = i64(r + 1) + i64(1000 * c)
			sum += factor * TraceCost[cell.value]
		}
	}

	return sum
}

part2 :: proc(input: ^util.Input) {
	board := parse_cell_board(input)
	defer destroy_cell_board(&board)

	fill(&board)
	score := score_cell_board(&board)
	fmt.println(score)
}
