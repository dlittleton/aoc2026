package main

import "../util"
import "core:fmt"
import "core:log"
import "core:slice"

find_size :: proc(m: ConnectionMap) -> int {
	map_len := len(m)
	for i in 1 ..< map_len {
		if i * i == map_len {
			return i
		}
	}

	assert(false, "Failed to find grid size")
	return 0
}

find_corner :: proc(con: ConnectionMap) -> int {
	corner := 0
	for k, v in con {
		if len(v.values) == 2 {
			corner = k
			break
		}
	}

	return corner
}

find_next :: proc(con: ConnectionMap, a, b: int) -> int {
	for k in con {
		v := con[k]
		has_a := slice.contains(v.values[:], a)
		has_b := slice.contains(v.values[:], b)

		if a != 0 && b != 0 && has_a && has_b {
			return k
		} else if b == 0 && len(v.values) <= 3 && has_a {
			return k
		} else if a == 0 && len(v.values) <= 3 && has_b {
			return k
		}
	}

	assert(false, "Failed to find next neighbor")
	return 0

}

make_grid :: proc(con: ^ConnectionMap) -> (grid: util.Grid(int)) {
	size := find_size(con^)
	util.grid_init(&grid, size, size)

	corner_idx := find_corner(con^)
	corner := con[corner_idx]
	delete_key(con, corner_idx)

	util.grid_set(&grid, 0, 0, corner_idx)
	util.grid_set(&grid, 0, 1, corner.values[0])
	delete_key(con, corner.values[0])

	util.grid_set(&grid, 1, 0, corner.values[1])
	delete_key(con, corner.values[1])

	log.info("Started with: ", corner_idx)

	for r in 0 ..< grid.rows {
		for c in 0 ..< grid.cols {
			if (util.grid_get(&grid, r, c) or_else 0) != 0 {
				log.infof("Skipping position (%v, %v)", r, c)
				continue
			}

			left := util.grid_get(&grid, r, c - 1) or_else 0
			top := util.grid_get(&grid, r - 1, c) or_else 0

			n := find_next(con^, left, top)

			log.infof("Assigning position (%v, %v) to %v", r, c, n)
			util.grid_set(&grid, r, c, n)
			delete_key(con, n)
		}
	}

	log.info(con)
	assert(len(con) == 0, "Did not use all elements")
	return
}

part2 :: proc(input: ^util.Input) {
	connections := make(ConnectionMap)
	defer delete(connections)

	for line in util.next_line(input) {
		add_connections(&connections, line)
	}
	fill_connections(&connections)
	grid := make_grid(&connections)
	defer util.grid_destroy(&grid)

	// Note: Prints relative coordinates. Oriented to the provided coords manually.
	fmt.println("1 is: ", util.grid_find(&grid, 1))
	fmt.println("2 is: ", util.grid_find(&grid, 2))
	fmt.println("3 is: ", util.grid_find(&grid, 3))
	fmt.println("2026 is: ", util.grid_find(&grid, 2026))
}
