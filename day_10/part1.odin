#+feature dynamic-literals
package main

import "../util"
import "core:fmt"
import "core:log"

State :: struct {
	pos:   [2]int,
	depth: i64,
}

rune_to_u8 :: proc(c: rune) -> u8 {
	return u8(c)
}

parse_grid :: proc(input: ^util.Input) -> (res: util.Grid(u8)) {

	for line in util.next_line(input) {
		if line == "" {
			break
		}

		util.grid_add_string_row(&res, line, rune_to_u8)
	}

	return
}

solve :: proc(grid: ^util.Grid(u8), start: [2]int) -> i64 {
	seen := make(map[[2]int]bool)
	to_visit: [dynamic]State = {{start, 0}}
	defer {
		delete(to_visit)
		delete(seen)
	}

	for len(to_visit) > 0 {
		cur := pop(&to_visit)
		if cur.pos in seen {
			continue
		}

		seen[cur.pos] = true
		value, ok := util.grid_get(grid, cur.pos)
		if !ok {
			continue
		}

		if value == 'S' {
			return cur.depth
		} else if value != '#' {
			for dir in util.Direction {
				append(&to_visit, {cur.pos + util.DirectionVectors[dir], cur.depth + 1})
			}
		}
	}

	assert(false, "Failed to solve")
	return 0
}

find_paths :: proc(grid: ^util.Grid(u8)) -> i64 {
	bots := util.grid_find_all(grid, '@')
	defer delete(bots)

	total: i64 = 0

	for bot in bots {
		log.info("Solving bot: ", bot)
		s := solve(grid, bot)
		log.info("Shortest path was: ", s)
		total += s
	}

	log.info("Total was: ", total)
	return total
}

part1 :: proc(input: ^util.Input) {
	product: i64 = 1
	for {
		g := parse_grid(input)
		defer util.grid_destroy(&g)

		if g.rows == 0 {
			break
		}

		total := find_paths(&g)
		product *= total
	}

	fmt.println(product)
}
