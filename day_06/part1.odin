package main

import "../util"
import "core:container/queue"
import "core:fmt"
import "core:log"
import "core:slice"
import "core:strconv"
import "core:strings"

Connections :: struct {
	values: [dynamic; 4]int,
}

ConnectionMap :: map[int]Connections

add_connections :: proc(m: ^ConnectionMap, line: string) {
	log.info("Adding: ", line)
	tokens := line

	id_part, _ := strings.split_iterator(&tokens, "-")
	id, _ := strconv.parse_int(id_part)

	connections: Connections
	for c in strings.split_iterator(&tokens, ",") {
		con, _ := strconv.parse_int(c)
		append(&connections.values, con)
	}

	assert(id != 0, "Found 0 id")
	m[id] = connections
}

fill_connections :: proc(m: ^ConnectionMap) {
	keys, err := slice.map_keys(m^)
	assert(err == nil, "Failed to allocated keys")
	defer delete(keys)

	for k in keys {
		current := m[k]

		for link in current.values {
			con := m[link]
			if !slice.contains(con.values[:], k) {
				append(&con.values, k)
				m[link] = con
			}
		}
	}
}

find_middle :: proc(m: ConnectionMap) -> int {
	distances := make(map[int]int)
	to_visit: queue.Queue(int)
	queue.init(&to_visit)

	defer {
		queue.destroy(&to_visit)
		delete(distances)
	}

	for k, v in m {
		if len(v.values) < 4 {
			// Lights with less than 4 connections are already on the edge
			distances[k] = 0
			for c in v.values {
				queue.append(&to_visit, c)
			}
		}
	}

	for queue.len(to_visit) > 0 {
		current := queue.pop_front(&to_visit)
		if current in distances {
			continue
		}

		best := max(int)
		for neighbor in m[current].values {
			if neighbor in distances {
				best = min(best, distances[neighbor])
			}
			queue.append(&to_visit, neighbor)
		}
		distances[current] = best + 1
	}

	high_id := 0
	high_val := 0
	for k, v in distances {
		if v > high_val {
			high_val = v
			high_id = k
		}
	}

	log.infof("High ID: %v, High Value: %v", high_id, high_val)

	return high_id
}


part1 :: proc(input: ^util.Input) {
	connections := make(ConnectionMap)
	defer delete(connections)

	for line in util.next_line(input) {
		add_connections(&connections, line)
	}
	fill_connections(&connections)
	mid := find_middle(connections)

	fmt.println(mid)
}
