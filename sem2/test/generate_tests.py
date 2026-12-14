#!/usr/bin/env python3
"""Generate testbench calls for complex multiplication.

The RTL represents a complex number as ``A + B*j`` and multiplies it by
``C + D*j``.  Each generated line can be pasted directly into the Verilog
testbench::

    run_test(A, B, C, D, expected_re, expected_im);

Both the direct formula and Gauss' three-multiplication algorithm are used
for every vector.  A mismatch between them aborts generation so that the
expected values cannot silently become inconsistent.
"""

from __future__ import annotations

import argparse
import random
from dataclasses import dataclass
from pathlib import Path


MIN_INT8 = -128
MAX_INT8 = 127


@dataclass(frozen=True)
class TestVector:
    """One complex multiplication input and its expected result."""

    a: int
    b: int
    c: int
    d: int


def complex_multiply_standard(a: int, b: int, c: int, d: int) -> tuple[int, int]:
    """Multiply ``(a + b*j)`` and ``(c + d*j)`` directly."""

    return a * c - b * d, a * d + b * c


def complex_multiply_gauss(a: int, b: int, c: int, d: int) -> tuple[int, int]:
    """Multiply two complex numbers with Gauss' three-multiplication method."""

    ac = a * c
    bd = b * d
    ab_cd = (a + b) * (c + d)

    real = ac - bd
    imaginary = ab_cd - ac - bd
    return real, imaginary


def _validate_input(value: int, name: str) -> None:
    if not MIN_INT8 <= value <= MAX_INT8:
        raise ValueError(f"{name}={value} is outside the signed 8-bit range")


def expected_result(vector: TestVector) -> tuple[int, int]:
    """Return the result after cross-checking both implementations."""

    for name, value in zip("ABCD", (vector.a, vector.b, vector.c, vector.d)):
        _validate_input(value, name)

    standard = complex_multiply_standard(vector.a, vector.b, vector.c, vector.d)
    gauss = complex_multiply_gauss(vector.a, vector.b, vector.c, vector.d)
    if standard != gauss:
        raise AssertionError(
            f"algorithm mismatch for {vector}: standard={standard}, gauss={gauss}"
        )
    return standard


def build_vectors(random_count: int, seed: int) -> list[TestVector]:
    """Build reproducible boundary, representative, and random test cases."""

    # Keep the examples from the original testbench at the beginning of the
    # generated file, followed by cases that exercise sign and overflow edges.
    vectors = [
        TestVector(3, 2, 4, 5),
        TestVector(-3, 2, 4, -5),
        TestVector(-3, -2, -4, -5),
        TestVector(0, 0, 4, 5),
        TestVector(127, 0, 127, 0),
        TestVector(-128, 0, 127, 0),
        TestVector(127, 127, 127, 127),
        TestVector(-128, -128, -128, -128),
        TestVector(0, 127, -128, -1),
        TestVector(-128, 127, 127, -128),
        TestVector(1, -1, -1, 1),
        TestVector(-1, 1, -1, 1),
    ]

    # These values cover zero, both signed limits, and sign changes without
    # making the generated file unnecessarily large.
    boundary_values = (MIN_INT8, -127, -1, 0, 1, 2, 127)
    for a, b, c, d in (
        (a, b, c, d)
        for a in boundary_values
        for b in boundary_values
        for c, d in ((-128, 127), (127, -128), (0, 127), (127, 0))
    ):
        vectors.append(TestVector(a, b, c, d))

    generator = random.Random(seed)
    vectors.extend(
        TestVector(
            generator.randint(MIN_INT8, MAX_INT8),
            generator.randint(MIN_INT8, MAX_INT8),
            generator.randint(MIN_INT8, MAX_INT8),
            generator.randint(MIN_INT8, MAX_INT8),
        )
        for _ in range(random_count)
    )
    return vectors


def format_test(vector: TestVector) -> str:
    """Format one vector as a Verilog ``run_test`` call."""

    real, imaginary = expected_result(vector)
    return (
        f"run_test({vector.a:4d}, {vector.b:3d}, {vector.c:4d}, {vector.d:3d},"
        f" {real:7d}, {imaginary:7d});"
    )


def generate_file(output: Path, random_count: int, seed: int) -> int:
    vectors = build_vectors(random_count, seed)
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text("\n".join(format_test(vector) for vector in vectors) + "\n")
    return len(vectors)


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "-o",
        "--output",
        type=Path,
        default=Path(__file__).with_name("test.txt"),
        help="output file (default: test/test.txt)",
    )
    parser.add_argument(
        "--random-count",
        type=int,
        default=128,
        help="number of reproducible random vectors (default: 128)",
    )
    parser.add_argument(
        "--seed",
        type=int,
        default=20260917,
        help="random seed (default: 20260917)",
    )
    return parser.parse_args()


def main() -> None:
    args = parse_args()
    if args.random_count < 0:
        raise SystemExit("--random-count must be non-negative")

    count = generate_file(args.output, args.random_count, args.seed)
    print(f"Generated {count} test vectors in {args.output}")


if __name__ == "__main__":
    main()
