package main

import "../util"
import "core:fmt"
import "core:log"
import "core:math"
import "core:slice"

Rule :: struct {
	id:  string,
	loc: Location,
}

System :: struct {
	ids:      map[string]i64, // map of string ids to indexes
	eq:       [dynamic][]i64, // equations
	eq_size:  int,
	xpos:     int,
	ypos:     int,
	x_values: []Maybe(i64),
	y_values: []Maybe(i64),
}

get_ids :: proc(rule: Rule) -> (res: [dynamic; 3]string) {
	append(&res, rule.id)
	switch loc in rule.loc {
	case At:
	case From:
		append(&res, loc.id)
	case Between:
		append(&res, loc.a)
		append(&res, loc.b)
	}

	return
}

make_eq :: proc(system: ^System, r: Rule) -> []i64 {
	temp := make([]i64, system.eq_size)

	switch loc in r.loc {
	case At:
		idx := system.ids[r.id]
		temp[idx] = 1
		temp[system.xpos] = i64(loc.x)
		temp[system.ypos] = i64(loc.y)

	case From:
		r_idx := system.ids[r.id]
		other_idx := system.ids[loc.id]

		// ID - OTHER_ID = x, y
		temp[r_idx] = 1
		temp[other_idx] = -1
		temp[system.xpos] = i64(loc.x)
		temp[system.ypos] = i64(loc.y)

	case Between:
		r_idx := system.ids[r.id]
		a_idx := system.ids[loc.a]
		b_idx := system.ids[loc.b]

		// (2 * ID) - A - B = 0, 0
		temp[r_idx] = 2
		temp[a_idx] = -1
		temp[b_idx] = -1
	}

	return temp
}

init_system :: proc(system: ^System, rules: []Rule) {
	system.ids = make(type_of(system.ids))

	// Find unique ids and map to indexes
	next_idx: i64 = 0
	for r in rules {
		for id in get_ids(r) {
			if id not_in system.ids {
				system.ids[id] = next_idx
				next_idx += 1
			}
		}
	}

	system.eq_size = len(system.ids) + 2 // ids + x + y
	system.xpos = len(system.ids)
	system.ypos = system.xpos + 1

	system.x_values = make([]Maybe(i64), len(system.ids))
	system.y_values = make([]Maybe(i64), len(system.ids))

	for r in rules {
		temp := make_eq(system, r)
		append(&system.eq, temp)
	}

	check_consistency(system)
}

eliminate :: proc(system: ^System) {
	current_row := 0

	for c in 0 ..< len(system.ids) {

		// Make sure the equation in the current row has a value for c
		if system.eq[current_row][c] == 0 {
			found := false
			for r in current_row + 1 ..< len(system.eq) {
				if system.eq[r][c] != 0 {
					temp := system.eq[current_row]
					system.eq[current_row] = system.eq[r]
					system.eq[r] = temp
					found = true
					break
				}
			}

			if !found {
				continue
			}
		}

		// If we make it here, the current row has a value in the target column,
		// use it to remove the column from all other rows
		for r in 0 ..< len(system.eq) {
			if r == current_row {
				continue
			}
			if system.eq[r][c] != 0 {

				c_mult := system.eq[r][c]
				r_mult := system.eq[current_row][c]

				for i in 0 ..< system.eq_size {
					temp := (system.eq[r][i] * r_mult) - (system.eq[current_row][i] * c_mult)
					system.eq[r][i] = temp
				}

			}

			assert(system.eq[r][c] == 0, "Failed to eliminate....")

			divisor: i64 = 0
			for value in system.eq[r] {
				divisor = math.gcd(divisor, value)
			}

			if divisor > 1 {
				for i in 0 ..< system.eq_size {
					system.eq[r][i] = system.eq[r][i] / divisor
				}
			}
		}

		current_row += 1
		if current_row >= len(system.eq) {
			log.infof("Out of equations, stopping")
			break
		}
	}
}

substitute :: proc(system: ^System) -> int {
	count := 0

	for eq in &system.eq {
		for c in 0 ..< len(system.ids) {
			if eq[c] != 0 && system.x_values[c] != nil {
				coeff := eq[c]
				x := system.x_values[c].?
				y := system.y_values[c].?

				eq[system.xpos] -= coeff * i64(x)
				eq[system.ypos] -= coeff * i64(y)

				eq[c] = 0
				count += 1
			}
		}
	}

	return count
}

extract_values :: proc(system: ^System) -> int {
	count := 0

	next_eq: for eq in system.eq {
		idx := -1
		for c in 0 ..< len(system.ids) {
			if eq[c] != 0 && idx == -1 {
				idx = c
			} else if eq[c] != 0 && idx >= 0 {
				continue next_eq
			}
		}

		if idx < 0 {
			continue
		}

		coeff := eq[idx]
		if (eq[system.xpos] % coeff != 0 || eq[system.ypos] % coeff != 0) {
			log.info(
				"Trying to extract index %v. Found values %v, %v, %v. Would have remaineder.",
				idx,
				coeff,
				eq[system.xpos],
				eq[system.ypos],
			)
			continue
		}
		system.x_values[idx] = eq[system.xpos] / coeff
		system.y_values[idx] = eq[system.ypos] / coeff
		count += 1
	}

	return count
}

solve :: proc(system: ^System, target: string) -> (x, y: i64) {
	target_idx := system.ids[target]
	log.infof("Target index for %v is %v", target, target_idx)

	combined := false

	for {
		if system.x_values[target_idx] != nil {
			x = system.x_values[target_idx].?
			y = system.y_values[target_idx].?
			return
		}

		subs := substitute(system)
		log.info("Performed substitutions: ", subs)
		check_consistency(system)

		new_values := extract_values(system)
		log.info("New values found: ", new_values)
		check_consistency(system)

		assert(subs != 0 || new_values != 0, "Ran out of guesses...")
	}

	return
}

check_consistency :: proc(system: ^System) {
	log.info("Checking system consistency")
	for eq in system.eq {
		if slice.all_of(eq[:len(system.ids)], 0) &&
		   (eq[system.xpos] != 0 || eq[system.ypos] != 0) {
			assert(false, "Detected impossible system")
		}
	}
}

destroy_system :: proc(system: ^System) {
	delete(system.x_values)
	delete(system.y_values)

	for eq in system.eq {
		delete(eq)
	}

	delete(system.eq)
	delete(system.ids)
}

parse_rules :: proc(input: ^util.Input) -> []Rule {
	rules: [dynamic]Rule

	for line in util.next_line(input) {
		id, loc := parse_location(line)
		append(&rules, {id, loc})
	}

	return rules[:]
}

part2 :: proc(input: ^util.Input) {
	system: System
	rules := parse_rules(input)
	defer delete(rules)

	init_system(&system, rules)
	defer destroy_system(&system)

	log.info("Performing elimination")
	eliminate(&system)
	check_consistency(&system)

	x, y := solve(&system, "X")
	fmt.printfln("%v,%v", x, y)
}
