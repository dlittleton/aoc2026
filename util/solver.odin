package util

import "core:debug/trace"
import "core:flags"
import "core:log"
import "core:os"

@(private)
SolverOpts :: struct {
	part_two: bool `usage:"Run part two"`,
	verbose:  bool `args:"name=v" usage:"Enable logging"`,
}

Solver :: struct {
	part1, part2: proc(_: ^Input),
}

run :: proc(solver: Solver) {

	opts: SolverOpts
	flags.parse_or_exit(&opts, os.args, .Unix)

	context.logger = opts.verbose ? log.create_console_logger() : log.nil_logger()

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

	if opts.part_two {
		solver.part2(&input)
	} else {
		solver.part1(&input)
	}
}
