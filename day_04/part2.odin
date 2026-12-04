package main

import "../util"
import "core:fmt"
import "core:log"
import "core:slice"
import "core:strings"

test_prefix :: proc(prefix, barcode: string) -> bool {
	p := slice.clone(transmute([]u8)(prefix))
	defer delete(p)

	start := len(p)
	end := len(barcode)

	for i in start ..< end {

		p_idx := i % len(p)

		bv := barcode[i]
		pv := p[p_idx]

		if pv != bv {
			if bv == '?' {
				// If barcode is a ?, match anything
				continue
			} else if pv == '?' {
				// If prefix was a ?, but barcode needs a specific character, bind it now
				p[p_idx] = barcode[i]
			} else {
				log.infof("\tFailed at idx %v. Expected %c, Found %c", i, bv, pv)
				return false
			}
		}

	}

	return true
}

find_long_prefix :: proc(barcode: string) -> int {
	for i in 1 ..< len(barcode) {
		prefix := barcode[:i]
		log.infof("Testing prefix of length %v. Prefix is %v", i, prefix)
		if test_prefix(prefix, barcode) {
			return i
		}
	}

	return -1
}

part2 :: proc(input: ^util.Input) {
	b: strings.Builder
	defer strings.builder_destroy(&b)

	for line in util.next_line(input) {
		strings.write_string(&b, line)
	}

	barcode := strings.to_string(b)
	log.info("Barcode is: ", barcode)

	i := find_long_prefix(barcode)
	fmt.println(i)
}
