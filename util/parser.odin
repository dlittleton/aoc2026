package util

import "core:bufio"
import "core:fmt"
import "core:os"
import "core:strconv"

Input :: struct {
	scanner: bufio.Scanner,
}

@(private)
input_init :: proc(input: ^Input) -> ^Input {
	stdin := os.to_stream(os.stdin)
	bufio.scanner_init(&input.scanner, stdin)
	return input
}

@(private)
input_destroy :: proc(input: ^Input) {
	bufio.scanner_destroy(&input.scanner)
}

next_int :: proc(input: ^Input) -> (res: int, ok: bool) {
	if bufio.scanner_scan(&input.scanner) {
		text := bufio.scanner_text(&input.scanner)
		res, ok = strconv.parse_int(text)

		if !ok {
			fmt.printfln("Wanted int, found %v", text)
			assert(false, "Invalid parse")
		}
	}

	return
}

next_line :: proc(input: ^Input) -> (res: string, ok: bool) {
	ok = bufio.scanner_scan(&input.scanner)
	if ok {
		res = bufio.scanner_text(&input.scanner)
	}
	return
}
