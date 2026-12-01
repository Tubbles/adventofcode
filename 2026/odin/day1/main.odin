package main

import "core:fmt"
import "core:os"
import "core:strings"

main :: proc() {
	data, err := os.read_entire_file("input.txt", context.allocator)
	if err != nil {
		fmt.printfln("failed read file: {}", os.error_string(err))
		return
	}
	defer delete(data)

	counts := make(map[string]int)
	defer delete(counts)

	it := string(data)
	for line in strings.split_lines_iterator(&it) {
		counts[strings.trim_space(line)] += 1
	}

	list = make()

	fmt.printfln("counts = %v", counts)
}
