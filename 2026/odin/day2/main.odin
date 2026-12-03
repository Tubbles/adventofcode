package main

import "core:fmt"
import "core:mem"
import "core:os"
import "core:slice"
// import "core:unicode/utf8"

Main_Error :: enum u32 {
	None,
	Bad_Argument,
}

Error :: union #shared_nil {
	Main_Error,
	os.Error,
}

Waypoint :: enum {
	Red,
	Orange,
	Yellow,
	Green,
	Blue,
	Violet,
}

waypoint_from_rune :: proc(r: rune) -> (waypoint: Waypoint, err: Error) {
	switch (r) {
	case 'r':
		waypoint = .Red
	case 'o':
		waypoint = .Orange
	case 'y':
		waypoint = .Yellow
	case 'g':
		waypoint = .Green
	case 'b':
		waypoint = .Blue
	case 'v':
		waypoint = .Violet
	case:
		err = Main_Error.Bad_Argument
	}
	return
}

waypoints_from_string :: proc(str: string, allocator := context.allocator) -> (res: [dynamic]Waypoint) {
	res = make([dynamic]Waypoint, allocator)
	for r in str {
		if waypoint, err := waypoint_from_rune(r); err == nil {
			append(&res, waypoint)
		}
	}
	return
}

// will release waypoints ?
part1 :: proc(waypoints: [dynamic]Waypoint) -> (res: int) {
	res = 0
	current_index := 0

	for waypoint in waypoints {
		if int(waypoint) <= current_index {
			res += len(Waypoint)
		}
		res += int(waypoint) - current_index // add the diff
		current_index = int(waypoint)
	}
	return
}

waypoint_sort_max_length :: proc(lhs, rhs: Waypoint) -> bool {
	left := int(lhs)
	right := int(rhs)
	if left == 0 {left = len(Waypoint)}
	if right == 0 {right = len(Waypoint)}
	return left < right
}

part2 :: proc(waypoints: [dynamic]Waypoint) -> (res: int) {

	slice.reverse_sort_by(waypoints[:], waypoint_sort_max_length)
	return part1(waypoints)
}

main :: proc() {
	// Set up tracking allocator
	when ODIN_DEBUG {
		track: mem.Tracking_Allocator
		mem.tracking_allocator_init(&track, context.allocator)
		context.allocator = mem.tracking_allocator(&track)

		defer {
			if len(track.allocation_map) > 0 {
				for _, entry in track.allocation_map {
					fmt.eprintf("%v leaked %v bytes\n", entry.location, entry.size)
				}
			}
			mem.tracking_allocator_destroy(&track)
		}
	}

	assert(part1(waypoints_from_string("obbvb", context.temp_allocator)) == 16, "fail")
	assert(part1(waypoints_from_string("roygbv", context.temp_allocator)) == 11, "fail")
	assert(part1(waypoints_from_string("vbgyor", context.temp_allocator)) == 30, "fail")
	assert(part1(waypoints_from_string("vvvvvv", context.temp_allocator)) == 35, "fail")
	assert(part2(waypoints_from_string("rybryb", context.temp_allocator)) == 32, "fail")
	assert(part2(waypoints_from_string("vrvbvg", context.temp_allocator)) == 33, "fail")
	assert(part2(waypoints_from_string("groovyyoyo", context.temp_allocator)) == 55, "fail")
	assert(part2(waypoints_from_string("roygbvroygbvroygbv", context.temp_allocator)) == 103, "fail")
	free_all(context.temp_allocator)

	data, err := os.read_entire_file("input.txt", context.allocator)
	if err != nil {
		fmt.printfln("failed read file: {}", os.error_string(err))
		return
	}
	defer delete(data)

	waypoints := waypoints_from_string(string(data))
	defer delete(waypoints)

	fmt.printfln("part1: %v", part1(waypoints))
	fmt.printfln("part2: %v", part2(waypoints))
}
