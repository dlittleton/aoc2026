package util

import "core:slice"

Direction :: enum {
	Top,
	Right,
	Bottom,
	Left,
}

DirectionVectors := [Direction][2]int {
	.Top    = {-1, 0},
	.Right  = {0, 1},
	.Bottom = {1, 0},
	.Left   = {0, -1},
}

Grid :: struct($T: typeid) {
	values: [dynamic]T,
	rows:   int,
	cols:   int,
}

invert_dir :: proc(dir: Direction) -> (out: Direction) {
	switch dir {
	case .Top:
		out = .Bottom
	case .Right:
		out = .Left
	case .Bottom:
		out = .Top
	case .Left:
		out = .Right
	}

	return
}

grid_init :: proc(grid: ^Grid($T), rows, cols: int) {
	resize(&grid.values, rows * cols)
	grid.rows = rows
	grid.cols = cols
}

grid_add_string_row :: proc(grid: ^Grid($T), row: string, conv_proc: proc(c: rune) -> T) {
	row_len := len(row)

	// Once a row is added, all rows must have the same length
	assert(grid.cols == 0 || grid.cols == row_len, "Unexpected row length")
	grid.cols = row_len
	grid.rows += 1

	current_len := len(grid.values)
	reserve(&grid.values, current_len + row_len)

	for c in row {
		val := conv_proc(c)
		append(&grid.values, val)
	}

	assert(len(&grid.values) == grid.cols * grid.rows, "Unexpected grid size")
}

grid_get_direct :: proc(grid: ^Grid($T), r, c: int) -> (res: T, ok: bool) {
	if r < 0 || r >= grid.rows || c < 0 || c >= grid.cols {
		ok = false
		return
	}

	idx := (r * grid.cols) + c
	res = grid.values[idx]
	ok = true
	return
}

grid_get_coords :: proc(grid: ^Grid($T), coords: [2]int) -> (T, bool) {
	return grid_get_direct(grid, coords.x, coords.y)

}

grid_get :: proc {
	grid_get_direct,
	grid_get_coords,
}

grid_get_ref :: proc(grid: ^Grid($T), coords: [2]int) -> ^T {
	idx := (coords.x * grid.cols) + coords.y
	return &grid.values[idx]
}

grid_get_neighbors :: proc(grid: ^Grid($T), r, c: int, default: T) -> (res: [Direction]T) {
	for d in Direction {
		v := DirectionVectors[d]
		res[d] = grid_get(grid, r + v.x, c + v.y) or_else default
	}
	return
}

grid_set_direct :: proc(grid: ^Grid($T), r, c: int, value: T) {
	idx := (r * grid.cols) + c
	grid.values[idx] = value
}

grid_set_coords :: proc(grid: ^Grid($T), coords: [2]int, value: T) {
	grid_set_direct(grid, coords.x, coords.y, value)
}

grid_set :: proc {
	grid_set_direct,
	grid_set_coords,
}

grid_find :: proc(grid: ^Grid($T), value: T) -> (r, c: int) {
	r = -1
	c = -1

	idx, ok := slice.linear_search(grid.values[:], value)

	if ok {
		c = idx % grid.cols
		r = idx / grid.cols
	}


	return
}

grid_find_all :: proc(grid: ^Grid($T), target: T) -> [][2]int {
	results: [dynamic][2]int

	for value, idx in grid.values {
		if value == target {
			append(&results, {idx / grid.cols, idx % grid.cols})
		}
	}

	return results[:]
}

grid_count :: proc(grid: ^Grid($T), value: T) -> int {
	return slice.count(grid.values[:], value)
}

grid_destroy :: proc(grid: ^Grid($T)) {
	delete(grid.values)
}
