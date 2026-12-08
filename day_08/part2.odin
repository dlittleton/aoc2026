package main

import "../util"
import "core:fmt"
import "core:log"
import "core:math"
import "core:slice"
import "core:strings"

// I'm sure with some more thought this can be done with an equation, but
// it wasn't obvious to me so use a lookup table to figure out which "generation"
// of string extension a particular index is part of
generation_lookup: [dynamic]i64

fill_lookup :: proc(end: i64) {
	fend := f64(end)
	estimate := int(math.sqrt(fend * 2) + 1)

	log.info("Size estimate: ", estimate)
	reserve(&generation_lookup, estimate)

	gen: i64 = 1
	for {
		val := (gen * (gen + 1)) / 2
		append(&generation_lookup, val)

		if val > end {
			log.info("Actual size is: ", len(generation_lookup))
			break
		}

		gen += 1
	}

}

get_generation :: proc(idx: i64) -> int {
	gen, _ := slice.binary_search(generation_lookup[:], idx)
	return gen
}

char_at :: proc(seed: string, idx: i64) -> u8 {
	log.info("Evalutating index: ", idx)
	if idx < i64(len(seed)) {
		return seed[idx]
	}

	diff := idx - i64(len(seed))
	gen := get_generation(diff + 1)

	log.infof("Index: %v, Diff %v, Gen %v", idx, diff, gen)

	gen_max := generation_lookup[gen]

	next := i64(gen - 1) + (gen_max - diff)
	return char_at(seed, next)
}

get_string :: proc(seed: string, start, end: i64) {
	builder: strings.Builder
	strings.builder_init(&builder)
	defer strings.builder_destroy(&builder)

	for i in start ..< end {
		strings.write_byte(&builder, char_at(seed, i - 1))
	}

	fmt.println(strings.to_string(builder))
}

part2 :: proc(input: ^util.Input) {
	spec, ok := parse_spec(input)
	assert(ok, "Failed to parse spec")
	defer delete(spec.seed)

	start := i64(spec.start)
	start += 100000000000000
	end := start + i64(spec.length)

	fill_lookup(end)
	defer delete(generation_lookup)

	get_string(spec.seed, start, end)
}
