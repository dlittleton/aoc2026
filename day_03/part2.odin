package main

import "../util"
import "core:fmt"
import "core:log"

// Count squares with this position as the top left corner
count_squares_r :: proc(grid: ^util.Grid(bool), r, c: int) -> int {
	t1, ok := util.grid_get(grid, r, c)
	if !ok || !t1 {
		return 0
	}

	total := 0

	log.infof("Checking for squares starting at (%v, %v)", r, c)

	for size in 1 ..= grid.rows {
		log.infof("\tChecking size %v", size)
		for split in 0 ..< size {
			a := size - split
			b := split

			log.infof("\t\tSplit is %v", split)

			r1 := r + b
			c1 := c + a
			log.infof("\t\t(%v, %v)", r1, c1)
			assert(abs(r1 - r) + abs(c1 - c) == size, "Bad coords")

			r2 := r + a + b
			c2 := c + a - b
			log.infof("\t\t(%v, %v)", r2, c2)
			assert(abs(r2 - r1) + abs(c2 - c1) == size, "Bad coords")

			r3 := r + a
			c3 := c - b
			log.infof("\t\t(%v, %v)", r3, c3)
			assert(abs(r3 - r2) + abs(c3 - c2) == size, "Bad coords")


			is_square := (util.grid_get(grid, r1, c1) or_continue) && // "top right"
				(util.grid_get(grid, r2, c2) or_continue) && // "bottom right"
				(util.grid_get(grid, r3, c3) or_continue) // "bottom left"

			if is_square {
				total += 1
			}
		}
	}

	return total
}

count_all_squares_r :: proc(grid: ^util.Grid(bool)) -> int {
	total := 0

	for r in 0 ..< grid.rows {
		for c in 0 ..< grid.cols {
			count := count_squares_r(grid, r, c)
			log.infof("Found %v squares at position (%v, %v)", count, r, c)
			total += count
		}
	}

	return total
}

part2 :: proc(input: ^util.Input) {
	grid := load_grid(input)
	defer util.grid_destroy(&grid)

	squares := count_all_squares_r(&grid)
	fmt.println(squares)
}
