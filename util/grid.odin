package util

Grid :: struct($T: typeid) {
	values: [dynamic]T,
	rows:   int,
	cols:   int,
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

grid_get :: proc(grid: ^Grid($T), r, c: int) -> (res: T, ok: bool) {
	if r < 0 || r >= grid.rows || c < 0 || c >= grid.cols {
		ok = false
		return
	}

	idx := (r * grid.cols) + c
	res = grid.values[idx]
	ok = true
	return
}

grid_destroy :: proc(grid: ^Grid($T)) {
	delete(grid.values)
}
