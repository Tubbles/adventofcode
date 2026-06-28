#!/usr/bin/env python

from os.path import realpath, dirname
from pathlib import Path
from json import dumps


def is_safe(report: list[int]) -> bool:
    diff = [report[index + 1] - report[index] for (index, _) in enumerate(report[1:])]
    if min(diff) < -3:
        return False
    elif max(diff) > 3:
        return False
    elif min(diff) < 0 and max(diff) < 0:
            return True
    elif min(diff) > 0 and max(diff) > 0:
            return True
    return False

def is_safe_dampened(report: list[int]) -> bool:
    if is_safe(report):
        return True
    # First check if removing the first element improves things
   if is_safe(report[1:]):
        return True
    diff = [report[index + 1] - report[index] for (index, _) in enumerate(report[1:])]
    trim_low = list(report)
    next((trim_low.pop(index + 1) for index, _ in enumerate(trim_low[1:]) if diff[index] == min(diff)), None)
    trim_high = list(report)
    next((trim_high.pop(index + 1) for index, _ in enumerate(trim_high[1:]) if diff[index] == max(diff)), None)
    # print(dumps({"report": report, "diff": diff, "trim_low": trim_low, "trim_high": trim_high}), end=" ")
    if is_safe(trim_low) or is_safe(trim_high):
        # print("safe")
        return True
    # print("not safe")
    return False

assert is_safe([7, 6, 4, 2, 1])
assert not is_safe([1, 2, 7, 8, 9])
assert not is_safe([9, 7, 6, 2, 1])
assert not is_safe([1, 3, 2, 4, 5])
assert not is_safe([8, 6, 4, 4, 1])
assert is_safe([1, 3, 6, 7, 9])

assert is_safe_dampened([7, 6, 4, 2, 1])
assert not is_safe_dampened([1, 2, 7, 8, 9])
assert not is_safe_dampened([9, 7, 6, 2, 1])
assert is_safe_dampened([1, 3, 2, 4, 5])
assert is_safe_dampened([8, 6, 4, 4, 1])
assert is_safe_dampened([1, 3, 6, 7, 9])

mydir = dirname(realpath(__file__))
with open(Path(f"{mydir}/input.txt")) as f:
    input = f.read().strip()

reports: list[list[int]] = []
for line in input.splitlines():
    reports.append([int(val) for val in line.split()])

num_safe = len([report for report in reports if is_safe(report)])
print(num_safe)
num_safe = len([report for report in reports if is_safe_dampened(report)])
print(num_safe)
