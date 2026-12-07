package main

import "core:fmt"
import "core:math"
import "core:mem"
import "core:os"
import "core:strings"
import "core:testing"

Main_Error :: enum u32 {
	None,
	Bad_Argument,
}

Error :: union #shared_nil {
	Main_Error,
	os.Error,
}

TEST1_1: string : `
#...#
.....
.....
.....
#...#
`

TEST2_1: string : `
.#..#
.....
.....
.#..#
.....
`


TEST3_1: string : `
.....
.....
.##..
.##..
.....
`


TEST4_1: string : `
#.###
.##.#
##.##
.#.#.
.##.#
`


TEST5_2: string : `
#..#
.##.
.##.
#..#
`


TEST6_2: string : `
#...#
.....
..#.#
.....
#.#.#
`


TEST7_2: string : `
#...#..
.......
..#...#
.......
#...#..
.......
..#...#
`


TEST8_2: string : `
.##..
.##.#
.....
#.##.
..##.
`


TEST9_5: string : `
#.#.#
.....
#.#.#
.....
#.#.#
`

TEST10_30: string : `
#####
#####
#####
#####
#####
`

TEST11_1: string : `
#...#
.....
.....
.....
#...#
`

TEST12_1: string : `
.#...
....#
.....
#....
...#.
`

TEST13_1: string : `
..#..
.....
#...#
.....
..#..
`

TEST14_1: string : `
....#..
.......
#......
.......
......#
.......
..#....
`

TEST15_6: string : `
#..#..#
.......
.......
#..#..#
.......
.......
#..#..#
`

TEST16_6: string : `
..#....
....#..
.#....#
...#...
#....#.
..#....
....#..
`

TEST17_5: string : `
#.###
.##.#
##.##
.#.#.
.##.#
`


TEST18_196: string : `
#######
#######
#######
#######
#######
#######
#######
`

test_print :: proc(args: ..any, sep := " ", flush := true) -> (ret: int) {
	ret = 0
	when ODIN_DEBUG {
		ret = fmt.print(..args, sep = sep, flush = flush)
	}
	return
}

test_printfln :: proc(fmts: string, args: ..any, flush := true) -> (ret: int) {
	ret = 0
	when ODIN_DEBUG {
		ret = fmt.printfln(fmts, ..args, flush = flush)
	}
	return
}

Grid :: struct {
	grid:       [dynamic]bool,
	row_length: int,
}

grid_from_string :: proc(str: string, allocator := context.allocator) -> (res: Grid) {
	trim := strings.trim_space(str)
	res.row_length = strings.index_rune(trim, '\n')
	res.grid = make([dynamic]bool, res.row_length * res.row_length, allocator)
	index := 0
	for char in trim {
		if char == '\n' {
			continue
		}
		res.grid[index] = true if char == '#' else false
		index += 1
	}
	return
}

@(test)
test_grid_from_string :: proc(t: ^testing.T) {
	//odinfmt: disable
	gold := [16]bool {
		true, false, false, true,
		false, true, true, false,
		false, true, true, false,
		true, false, false, true,
	}
	//odinfmt: enable
	test := grid_from_string(TEST5_2, context.temp_allocator)
	defer free_all(context.temp_allocator)

	testing.expect(t, len(gold) == len(test.grid))
	testing.expect(t, int(math.round(math.sqrt_f64(len(gold)))) == test.row_length)
	testing.expect(t, gold[0] == test.grid[0])
	testing.expect(t, gold[1] == test.grid[1])
	testing.expect(t, gold[2] == test.grid[2])
	testing.expect(t, gold[3] == test.grid[3])
	testing.expect(t, gold[4] == test.grid[4])
	testing.expect(t, gold[5] == test.grid[5])
	testing.expect(t, gold[6] == test.grid[6])
	testing.expect(t, gold[7] == test.grid[7])
	testing.expect(t, gold[8] == test.grid[8])
	testing.expect(t, gold[9] == test.grid[9])
	testing.expect(t, gold[10] == test.grid[10])
	testing.expect(t, gold[11] == test.grid[11])
	testing.expect(t, gold[12] == test.grid[12])
	testing.expect(t, gold[13] == test.grid[13])
	testing.expect(t, gold[14] == test.grid[14])
	testing.expect(t, gold[15] == test.grid[15])
}

grid_delete :: proc(grid: Grid) {
	delete(grid.grid)
}

grid_get_point :: proc(grid: Grid, x, y: int) -> (res: int, err: Error) {
	grid_width := grid.row_length
	grid_height := len(grid.grid) / grid.row_length
	if x < 0 {
		err = .Bad_Argument
		return
	}
	if y < 0 {
		err = .Bad_Argument
		return
	}
	if x >= grid_width {
		err = .Bad_Argument
		return
	}
	if y >= grid_height {
		err = .Bad_Argument
		return
	}
	res = x + y * grid_width
	return
}

grid_print :: proc(grid: Grid) {
	for element, index in grid.grid {
		if index % grid.row_length == 0 {
			test_printfln("")
		}
		if element {
			test_print("#")
		} else {
			test_print(".")
		}
	}
	test_printfln("")
}

Corner :: struct {
	start_pos: int,
	delta_x:   int,
	delta_y:   int,
}

corners_print :: proc(grid: Grid, corner: Corner) {
	nw := corner.start_pos
	ne := nw + corner.delta_x + corner.delta_y * grid.row_length
	se := ne + corner.delta_x * grid.row_length - corner.delta_y
	sw := se - corner.delta_x - corner.delta_y * grid.row_length
	// test_printfln("delta_x = %v, delta_y = %v", corner.delta_x, corner.delta_y)
	nw_x := nw % grid.row_length
	nw_y := nw / grid.row_length
	ne_x := ne % grid.row_length
	ne_y := ne / grid.row_length
	se_x := se % grid.row_length
	se_y := se / grid.row_length
	sw_x := sw % grid.row_length
	sw_y := sw / grid.row_length
	test_printfln(
		"corners = {{(%v, %v),(%v, %v),(%v, %v),(%v, %v)}}",
		nw_x,
		nw_y,
		ne_x,
		ne_y,
		se_x,
		se_y,
		sw_x,
		sw_y,
	)
}

corners_print_list :: proc(grid: Grid, corners: []Corner) {
	for corner in corners {
		corners_print(grid, corner)
	}
}

// start_pos is the top-most (and left-most) corner
check_is_square :: proc(grid: Grid, start_pos: int, delta_x: int, delta_y: int) -> (res: bool) {
	res = false

	if start_pos % grid.row_length == grid.row_length - 1 {
		// skip the last position of each row since a square cannot fit
		test_printfln("last pos in row")
		return
	}

	if start_pos / grid.row_length == grid.row_length - 1 {
		// skip the last row since a square cannot fit
		test_printfln("last row")
		return
	}

	nw_x := start_pos % grid.row_length
	nw_y := start_pos / grid.row_length
	ne_x := nw_x + delta_x
	ne_y := nw_y + delta_y
	se_x := ne_x - delta_y
	se_y := ne_y + delta_x
	sw_x := se_x - delta_x
	sw_y := se_y - delta_y

	nw, ne, se, sw : int
	err : Error

	// check for points outside the grid
	if nw, err = grid_get_point(grid, nw_x, nw_y); err != nil {
		test_printfln("nw point outside grid")
		return
	}
	if ne, err = grid_get_point(grid, ne_x, ne_y); err != nil {
		test_printfln("ne point outside grid")
		return
	}
	if se, err = grid_get_point(grid, se_x, se_y); err != nil {
		test_printfln("se point outside grid")
		return
	}
	if sw, err = grid_get_point(grid, sw_x, sw_y); err != nil {
		test_printfln("sw point outside grid")
		return
	}

	if !grid.grid[nw] {
		test_printfln("nw point is not tree")
		return
	}
	if !grid.grid[ne] {
		test_printfln("ne point is not tree")
		return
	}
	if !grid.grid[se] {
		test_printfln("se point is not tree")
		return
	}
	if !grid.grid[sw] {
		test_printfln("sw point is not tree")
		return
	}

	res = true
	return
}

part1 :: proc(grid: Grid, name := "main") -> (res: int) {
	res = 0
	corners := make([dynamic]Corner)
	defer delete(corners)

	for _, start_pos in grid.grid {
		for delta_x in 1 ..< (grid.row_length - (start_pos % grid.row_length)) {
			test_printfln("start_pos = %v, delta_x = %v", start_pos, delta_x)
			if check_is_square(grid, start_pos, delta_x, 0) {
				res += 1
				append(&corners, Corner{start_pos = start_pos, delta_x = delta_x, delta_y = 0})
			}
		}
	}
	test_printfln("%v", name)
	grid_print(grid)
	corners_print_list(grid, corners[:])
	test_printfln("res = %v", res)
	return
}

part2 :: proc(grid: Grid, name := "main") -> (res: int) {
	res = 0
	corners := make([dynamic]Corner)
	defer delete(corners)

	for _, start_pos in grid.grid {
		for delta_x in 1 ..< (grid.row_length - (start_pos % grid.row_length)) {
			for delta_y in 0 ..< (len(grid.grid) / grid.row_length) {
				test_printfln(
					"start_pos = %v, delta_x = %v, delta_y = %v",
					start_pos,
					delta_x,
					delta_y,
				)
				if check_is_square(grid, start_pos, delta_x, delta_y) {
					res += 1
					append(
						&corners,
						Corner{start_pos = start_pos, delta_x = delta_x, delta_y = delta_y},
					)
				}
			}
		}
	}
	test_printfln("%v", name)
	grid_print(grid)
	corners_print_list(grid, corners[:])
	test_printfln("res = %v", res)
	return
}

@(test)
test_main :: proc(t: ^testing.T) {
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

	testing.expect(
		t,
		part1(grid_from_string(TEST1_1, context.temp_allocator), "TEST1_1") == 1,
		"fail",
	)
	testing.expect(
		t,
		part1(grid_from_string(TEST2_1, context.temp_allocator), "TEST2_1") == 1,
		"fail",
	)
	testing.expect(
		t,
		part1(grid_from_string(TEST3_1, context.temp_allocator), "TEST3_1") == 1,
		"fail",
	)
	testing.expect(
		t,
		part1(grid_from_string(TEST4_1, context.temp_allocator), "TEST4_1") == 1,
		"fail",
	)
	testing.expect(
		t,
		part1(grid_from_string(TEST5_2, context.temp_allocator), "TEST5_2") == 2,
		"fail",
	)
	testing.expect(
		t,
		part1(grid_from_string(TEST6_2, context.temp_allocator), "TEST6_2") == 2,
		"fail",
	)
	testing.expect(
		t,
		part1(grid_from_string(TEST7_2, context.temp_allocator), "TEST7_2") == 2,
		"fail",
	)
	testing.expect(
		t,
		part1(grid_from_string(TEST8_2, context.temp_allocator), "TEST8_2") == 2,
		"fail",
	)
	testing.expect(
		t,
		part1(grid_from_string(TEST9_5, context.temp_allocator), "TEST9_5") == 5,
		"fail",
	)
	testing.expect(
		t,
		part1(grid_from_string(TEST10_30, context.temp_allocator), "TEST10_30") == 30,
		"fail",
	)
	testing.expect(
		t,
		part2(grid_from_string(TEST11_1, context.temp_allocator), "TEST11_1") == 1,
		"fail",
	)
	testing.expect(
		t,
		part2(grid_from_string(TEST12_1, context.temp_allocator), "TEST12_1") == 1,
		"fail",
	)
	testing.expect(
		t,
		part2(grid_from_string(TEST13_1, context.temp_allocator), "TEST13_1") == 1,
		"fail",
	)
	testing.expect(
		t,
		part2(grid_from_string(TEST14_1, context.temp_allocator), "TEST14_1") == 1,
		"fail",
	)
	testing.expect(
		t,
		part2(grid_from_string(TEST15_6, context.temp_allocator), "TEST15_6") == 6,
		"fail",
	)
	testing.expect(
		t,
		part2(grid_from_string(TEST16_6, context.temp_allocator), "TEST16_6") == 6,
		"fail",
	)
	testing.expect(
		t,
		part2(grid_from_string(TEST17_5, context.temp_allocator), "TEST17_5") == 5,
		"fail",
	)
	testing.expect(
		t,
		part2(grid_from_string(TEST18_196, context.temp_allocator), "TEST18_196") == 196,
		"fail",
	)
	free_all(context.temp_allocator)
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

	data, err := os.read_entire_file("input.txt", context.allocator)
	if err != nil {
		test_printfln("failed read file: {}", os.error_string(err))
		return
	}
	defer delete(data)

	grid := grid_from_string(string(data), context.temp_allocator)
	defer free_all(context.temp_allocator)

	assert(part1(grid) == 316, "fail")
	fmt.printfln("part1: %v", part1(grid))
	fmt.printfln("part2: %v", part2(grid))
}
