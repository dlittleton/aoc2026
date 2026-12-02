package util

import "core:debug/trace"

Solver :: struct {
	part1, part2: proc(_: ^Input),
}

run :: proc(solver: Solver) {

	when ODIN_DEBUG {
		track: trace.Tracking_Allocator
		trace.tracking_allocator_init(&track, context.allocator)
		context.allocator = trace.tracking_allocator(&track)

		defer {
			trace.tracking_allocator_print_results(&track)
			trace.tracking_allocator_destroy(&track)
		}
	}

	input: Input
	input_init(&input)
	defer input_destroy(&input)

	solver.part1(&input)
}
