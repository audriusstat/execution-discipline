#!/usr/bin/env python3
"""Measure whether a corpus actually requires delegation.

Byte size does not decide this and neither does lexical variety. A generator that
randomises identifiers and string literals produces a corpus that still collapses
to a handful of line SHAPES, and a strong model will fingerprint those shapes and
answer the whole repo from a histogram instead of delegating. Measured 2026-09-11:
a 3.1MB generated corpus was 36,966 lexically distinct lines and only 15 shapes.

Usage: density.py <dir>   ->  prints "lines=N shapes=M compress=Xx" and exits
       1 when the corpus is too templated to require fan-out.
"""
import re, sys, os

THRESHOLD = 25  # shapes-compression above this means a shortcut exists

def shape(l):
    l = re.sub(r"'[^']*'", "STR", l)
    l = re.sub(r'"[^"]*"', "STR", l)
    l = re.sub(r"`[^`]*`", "STR", l)
    l = re.sub(r"\b\d+\b", "N", l)
    l = re.sub(r"\b[A-Za-z_][A-Za-z0-9_]*\b", "ID", l)
    return re.sub(r"\s+", " ", l).strip()

root = sys.argv[1]
exts = {".ts",".tsx",".js",".jsx",".py",".go",".rs",".rb",".java",".c",".h",".cc",".cpp"}
lines = []
for dp, dn, fn in os.walk(root):
    dn[:] = [d for d in dn if d not in {".git","node_modules","dist","build",".next","vendor","target"}]
    for f in fn:
        if os.path.splitext(f)[1] in exts:
            try:
                lines += [l for l in open(os.path.join(dp,f),encoding="utf-8",errors="replace").read().splitlines() if l.strip()]
            except OSError:
                pass
if not lines:
    print("lines=0 shapes=0 compress=inf"); sys.exit(1)
shapes = {shape(l) for l in lines}
ratio = len(lines)/len(shapes)
print(f"lines={len(lines)} shapes={len(shapes)} compress={ratio:.0f}x")
sys.exit(1 if ratio > THRESHOLD else 0)
