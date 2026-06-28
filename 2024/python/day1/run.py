#!/usr/bin/env python

from os.path import realpath, dirname
from pathlib import Path

mydir = dirname(realpath(__file__))
with open(Path(f"{mydir}/input.txt")) as f:
    input = f.read().strip()

lista: list[int] = []
listb: list[int] = []
for line in input.splitlines():
    (a, b) = tuple(line.split())
    lista.append(int(a))
    listb.append(int(b))

lista = sorted(lista)
listb = sorted(listb)
tot = list(zip(lista, listb))
difference = [abs(a - b) for (a, b) in tot]
ans = sum(difference)
print(ans)

similarity = 0
for num in lista:
    count = len([val for val in listb if val == num])
    similarity += num * count

print(similarity)
