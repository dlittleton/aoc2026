package main

import "../util"
import "core:fmt"
import "core:log"

is_tree :: proc(c: rune) -> bool {
	return c == '#'
}

load_grid :: proc(input: ^util.Input) -> util.Grid(bool) {
	grid: util.Grid(bool)
	for line in util.next_line(input) {
		util.grid_add_string_row(&grid, line, is_tree)
	}

	return grid
}

// Count squares with this position as the top left corner
count_squares :: proc(grid: ^util.Grid(bool), r, c: int) -> int {
	t1, ok := util.grid_get(grid, r, c)
	if !ok || !t1 {
		return 0
	}

	total := 0

	for size in 1 ..= grid.rows {
		is_square :=
			(util.grid_get(grid, r + size, c) or_break) &&
			(util.grid_get(grid, r, c + size) or_break) &&
			(util.grid_get(grid, r + size, c + size) or_break)

		if is_square {
			total += 1
		}
	}

	return total
}

count_all_squares :: proc(grid: ^util.Grid(bool)) -> int {
	total := 0

	for r in 0 ..< grid.rows {
		for c in 0 ..< grid.cols {
			count := count_squares(grid, r, c)
			log.infof("Found %v squares at position (%v, %v)", count, r, c)
			total += count
		}
	}

	return total
}

part1 :: proc(input: ^util.Input) {
	grid := load_grid(input)
	defer util.grid_destroy(&grid)

	squares := count_all_squares(&grid)
	fmt.println(squares)
}
