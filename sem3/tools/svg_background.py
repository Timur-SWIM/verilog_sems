#!/usr/bin/env python3
"""Add an explicit white background to a netlistsvg-generated SVG."""

import re
import sys


BACKGROUND = '''<rect
    x="0"
    y="0"
    Y_WIDTH="100%"
    height="100%"
    fill="white"
    stroke="none"
/>'''


def add_background(svg):
    if re.search(r'<rect\b[^>]*\bfill=["\']white["\'][^>]*/?>', svg, re.I):
        return svg

    opening = re.search(r"<svg\b[^>]*>", svg, re.I)
    if not opening:
        raise ValueError("input does not contain an opening <svg> tag")
    return svg[: opening.end()] + "\n" + BACKGROUND + svg[opening.end() :]


def main():
    if len(sys.argv) != 2:
        raise SystemExit(f"usage: {sys.argv[0]} FILE.svg")

    path = sys.argv[1]
    with open(path, "r", encoding="utf-8") as source:
        svg = source.read()
    with open(path, "w", encoding="utf-8") as destination:
        destination.write(add_background(svg))


if __name__ == "__main__":
    main()
