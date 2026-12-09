package main

import "../util"
import "core:fmt"
import "core:log"
import "core:strings"

Board :: util.Grid(rune)

identity :: proc(c: rune) -> rune {
	return c
}

parse_board :: proc(input: ^util.Input) -> (grid: Board) {
	for line in util.next_line(input) {
		util.grid_add_string_row(&grid, line, identity)
	}

	return
}

// Two options:
// allow_implied = false --> only consider definite connections
// allow_implied = true  --> consider possible connections ('.' character)
get_value :: proc(n: [util.Direction]rune, allow_implied: bool) -> rune {
	value := '.'

	top := strings.contains_rune("|7F", n[.Top])
	right := strings.contains_rune("-7J", n[.Right])
	bottom := strings.contains_rune("|JL", n[.Bottom])
	left := strings.contains_rune("-FL", n[.Left])

	if allow_implied {
		top ||= n[.Top] == '.'
		right ||= n[.Right] == '.'
		bottom ||= n[.Bottom] == '.'
		left ||= n[.Left] == '.'
	}

	switch {
	// Connected on top
	case top && right && !bottom && !left:
		value = 'L'
	case top && !right && bottom && !left:
		value = '|'
	case top && !right && !bottom && left:
		value = 'J'

	// Connected on right
	case !top && right && bottom && !left:
		value = 'F'
	case !top && right && !bottom && left:
		value = '-'

	// Connected on bottom
	case !top && !right && bottom && left:
		value = '7'
	}

	return value

}

guess_traces :: proc(board: ^Board) {
	changes := -1

	for changes != 0 {
		changes = 0

		for r in 0 ..< board.rows {
			for c in 0 ..< board.cols {

				value, _ := util.grid_get(board, r, c)
				if value != '.' {
					continue
				}

				n := util.grid_get_neighbors(board, r, c, '#')
				value = get_value(n, false)
				if value == '.' {
					value = get_value(n, true)
				}

				if value != '.' {
					util.grid_set(board, r, c, value)
					changes += 1
				}
			}
		}

		log.info("Guessed values: ", changes)
	}
}

score_board :: proc(board: ^Board) -> i64 {
	sum: i64 = 0

	for r in 0 ..< board.rows {
		for c in 0 ..< board.cols {
			value, _ := util.grid_get(board, r, c)

			base: i64 = 0

			switch value {
			case '|':
				base = 2
			case '-':
				base = 3
			case 'F':
				base = 5
			case '7':
				base = 7
			case 'L':
				base = 11
			case 'J':
				base = 13
			}

			factor: i64 = i64(r + 1) + i64(1000 * c)
			sum += factor * base
		}
	}

	return sum
}

part1 :: proc(input: ^util.Input) {
	board := parse_board(input)
	defer util.grid_destroy(&board)

	guess_traces(&board)
	cost := score_board(&board)
	fmt.println(cost)

}
