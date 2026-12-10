#+feature dynamic-literals
package main

import "../util"
import "core:fmt"
import "core:log"
import "core:strings"

Move :: struct {
	r, c:      int,
	value:     rune,
	came_from: util.Direction,
}

get_dir :: proc(came_from: util.Direction, value: rune) -> (res: util.Direction) {
	if came_from == .Top && value == '|' do res = .Bottom
	else if came_from == .Top && value == 'J' do res = .Left
	else if came_from == .Top && value == 'L' do res = .Right
	else if came_from == .Right && value == '-' do res = .Left
	else if came_from == .Right && value == 'F' do res = .Bottom
	else if came_from == .Right && value == 'L' do res = .Top
	else if came_from == .Bottom && value == '|' do res = .Top
	else if came_from == .Bottom && value == 'F' do res = .Right
	else if came_from == .Bottom && value == '7' do res = .Left
	else if came_from == .Left && value == '-' do res = .Right
	else if came_from == .Left && value == 'J' do res = .Top
	else if came_from == .Left && value == '7' do res = .Bottom
	else {
		log.errorf("Unexpected combination. Came from %v, Value %v", came_from, value)
		assert(false, "Failed to get next direction")
	}

	return
}

invert_dir :: proc(dir: util.Direction) -> util.Direction {
	switch dir {
	case .Top:
		return .Bottom
	case .Right:
		return .Left
	case .Bottom:
		return .Top
	case .Left:
		return .Right
	}

	assert(false, "Bad dir")
	return .Top
}

get_possible_moves :: proc(
	board: ^Board,
	came_from: util.Direction,
	r, c: int,
) -> (
	res: [dynamic; 3]rune,
) {
	n := util.grid_get_neighbors(board, r, c, '#')

	top := strings.contains_rune("|7F", n[.Top])
	right := strings.contains_rune("-7J", n[.Right])
	bottom := strings.contains_rune("|JL", n[.Bottom])
	left := strings.contains_rune("-FL", n[.Left])

	// '.' hasn't been included yet, so these are required connections
	// there must be at least one since we got here by a move
	connections := 0
	if top do connections += 1
	if right do connections += 1
	if bottom do connections += 1
	if left do connections += 1
	assert(connections >= 1, "Found 0 connections")

	if connections >= 3 {
		// not possible to connect to 3 directions, this solution doesn't work
		return
	}

	if connections == 1 {
		// Only the 1 required connection, now allow '.'
		top ||= n[.Top] == '.'
		right ||= n[.Right] == '.'
		bottom ||= n[.Bottom] == '.'
		left ||= n[.Left] == '.'
	}

	switch came_from {
	case .Top:
		assert(top, "Came from top but top isn't connected")
		if right do append(&res, 'L')
		if bottom do append(&res, '|')
		if left do append(&res, 'J')
	case .Right:
		assert(right, "Came from right but right isn't connected")
		if top do append(&res, 'L')
		if bottom do append(&res, 'F')
		if left do append(&res, '-')
	case .Bottom:
		assert(bottom, "Came from bottom but bottom isn't connected")
		if top do append(&res, '|')
		if right do append(&res, 'F')
		if left do append(&res, '7')
	case .Left:
		assert(left, "Came from left but left isn't connected")
		if top do append(&res, 'J')
		if right do append(&res, '-')
		if bottom do append(&res, '7')
	}

	return
}

fill :: proc(board: ^Board) {

	// Initial state assumes we're at position 0, 0 and enterred from the bottom
	stack: [dynamic]Move = {{0, 0, 'F', .Bottom}}

	rounds: i64 = 0

	search: for {
		rounds += 1
		if rounds % 10000000 == 0 {
			log.infof("Round %v. Current stack length: %v", rounds, len(stack))
		}

		// Apply move
		state := pop(&stack)
		//log.info("Applying: ", state)
		util.grid_set(board, state.r, state.c, state.value)

		if state.value == '.' {
			// Setting back to '.' means we've run out of options at this position,
			// pop back to previous state
			continue
		}

		// Follow until reaching a '.'
		r := state.r
		c := state.c
		came_from := state.came_from
		value, _ := util.grid_get(board, r, c)
		for value != '.' {
			d := get_dir(came_from, value)
			vec := util.DirectionVectors[d]
			r += vec.x
			c += vec.y

			if r == 0 && c == 0 {
				check, _ := util.grid_find(board, '.')
				if check == -1 {
					return
				} else {
					log.info("Reached start, but board is not filled")
					continue search
				}
			}

			value, _ = util.grid_get(board, r, c)
			came_from = invert_dir(d)
		}

		moves := get_possible_moves(board, came_from, r, c)

		if len(moves) > 0 {
			// First push the undo
			append(&stack, {r, c, '.', came_from})

			for m in moves {
				append(&stack, {r, c, m, came_from})
			}
		}

	}
}

part2 :: proc(input: ^util.Input) {
	board := parse_board(input)
	defer util.grid_destroy(&board)

	guess_traces(&board)
	fill(&board)

	for r in 0 ..< board.rows {
		for c in 0 ..< board.cols {
			value, _ := util.grid_get(&board, r, c)
			fmt.print(value)
		}
		fmt.println()
	}

	cost := score_board(&board)
	fmt.println(cost)
}
