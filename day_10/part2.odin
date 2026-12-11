package main

import "../util"
import "core:container/queue"
import "core:fmt"
import "core:log"
import "core:slice"
import "core:strings"

MergedState :: struct {
	pos:   [][2]int,
	depth: i64,
}


solve_shared :: proc(grid: ^util.Grid(u8), bots: [][2]int) -> i64 {
	// Can't easily hash a variable length array, use a string
	builder: strings.Builder
	strings.builder_init(&builder)

	seen := make(map[string]bool)
	to_visit: queue.Queue(MergedState)
	queue.append(&to_visit, {slice.clone(bots, context.temp_allocator), 0})

	cur_values := make([]u8, len(bots))

	defer {
		delete(cur_values)
		queue.destroy(&to_visit)
		delete(seen)
		strings.builder_destroy(&builder)
		free_all(context.temp_allocator)
	}

	for queue.len(to_visit) > 0 {
		cur := queue.pop_front(&to_visit)

		strings.builder_reset(&builder)
		fmt.sbprint(&builder, cur.pos)
		state_string := strings.to_string(builder)

		if state_string in seen {
			continue
		}

		// If it's not already there, we need to clone it to keep a live copy of the string.
		seen[strings.clone(state_string, context.temp_allocator)] = true

		for bot, i in cur.pos {
			cur_values[i], _ = util.grid_get(grid, bot)
		}

		if slice.all_of(cur_values, 'S') {
			log.info("Found shared path at depth: ", cur.depth)
			return cur.depth
		}

		for dir in util.Direction {
			next_pos := slice.clone(cur.pos, context.temp_allocator)
			vec := util.DirectionVectors[dir]

			for p, i in cur.pos {
				np := p + vec
				nv, _ := util.grid_get(grid, np)
				if nv != '#' {
					next_pos[i] = np
				}
			}

			queue.append(&to_visit, {next_pos, cur.depth + 1})
		}
	}

	assert(false, "Failed to solve")
	return 0
}

find_shared_path :: proc(grid: ^util.Grid(u8)) -> i64 {
	bots := util.grid_find_all(grid, '@')
	defer delete(bots)

	return solve_shared(grid, bots)
}

part2 :: proc(input: ^util.Input) {
	product: i64 = 1
	for {
		g := parse_grid(input)
		defer util.grid_destroy(&g)

		if g.rows == 0 {
			break
		}

		total := find_shared_path(&g)
		product *= total
	}

	fmt.println(product)
}
