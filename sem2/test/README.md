# Python test-vector generator

Create or use the local environment:

```sh
python3 -m venv test/.venv
test/.venv/bin/python test/generate_tests.py
```

The generator has no third-party dependencies. It writes `test/test.txt`; the
file contains Verilog calls of the form:

```verilog
run_test(A, B, C, D, expected_re, expected_im);
```

The first vectors reproduce the examples from `tb/tb_sem3.v`. Every vector is
calculated by both the direct formula and Gauss' method, and generation stops
if the results differ.
