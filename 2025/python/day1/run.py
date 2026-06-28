#!/usr/bin/env python

pos = 50
ans = 0
with open("input.txt") as file:
    for line in file.readlines():
        line = line.strip()
        print(line)
        num = int(line[1:])
        posdir = line[0] == "R"
        pos += num if posdir else -num
        if pos > 99:
            pos -= 100
        if pos < 0:
            pos += 100
        if pos == 0:
            ans += 1
        print(pos)
        print(ans)
