#!/usr/bin/env python3
"""Make Yosys JSON cell types readable for netlistsvg."""

import json
import re
import sys


PARAM_LONG_MULT = re.compile(r"^\$paramod\\long_mult\\Y_WIDTH=.*$")


def clean(data):
    modules = data.get("modules", {})
    if not isinstance(modules, dict):
        return data

    for module in modules.values():
        if not isinstance(module, dict):
            continue
        cells = module.get("cells", {})
        if not isinstance(cells, dict):
            continue
        for cell_name, cell in cells.items():
            if not isinstance(cell, dict):
                continue
            cell_type = cell.get("type")
            if isinstance(cell_type, str) and PARAM_LONG_MULT.match(cell_type):
                cell["type"] = cell_name
    return data


def main():
    if len(sys.argv) != 3:
        raise SystemExit(f"usage: {sys.argv[0]} INPUT_JSON OUTPUT_JSON")

    input_path, output_path = sys.argv[1:]
    with open(input_path, "r", encoding="utf-8") as source:
        data = json.load(source)

    with open(output_path, "w", encoding="utf-8") as destination:
        json.dump(clean(data), destination, indent=2)
        destination.write("\n")


if __name__ == "__main__":
    main()
