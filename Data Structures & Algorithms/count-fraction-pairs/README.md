# Count fraction pairs that sum to one

Given nonnegative numerators `X` and positive denominators `Y`, count pairs of
positions `i < j` whose fractions sum to one. The inputs are paired with `zip`.

Reduce each fraction to `x/y`. Its partner is `(y - x)/y`, which is already
reduced because any common divisor of `y - x` and `y` also divides `x`.
Look up the partner **before** recording the current fraction. This prevents
a half from matching itself and counts every pair at its later position.

## Dry run

```python
X = [1, 1, 2, 2, 3]
Y = [2, 3, 3, 4, 6]
```

Start with an empty dictionary and a running total of zero.

| Position | Input | GCD | Reduced | Partner | Earlier matches | Total | Count of reduced key after insertion |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 1/2 | 1 | 1/2 | 1/2 | 0 | 0 | 1 |
| 2 | 1/3 | 1 | 1/3 | 2/3 | 0 | 0 | 1 |
| 3 | 2/3 | 1 | 2/3 | 1/3 | 1 | 1 | 1 |
| 4 | 2/4 | 2 | 1/2 | 1/2 | 1 | 2 | 2 |
| 5 | 3/6 | 3 | 1/2 | 1/2 | 2 | 4 | 3 |

Positions 1, 4 and 5 each represent a half. They contribute three pairs
`(1, 4)`, `(1, 5)` and `(4, 5)`. Positions 2 and 3 contribute the fourth pair,
since `1/3 + 2/3 = 1`.

## Run the example

From this directory, run these commands with Python 3 and Lean 4.12.0.

```sh
python3 submission-0.py
lean CountPairs.lean
```

Python prints `4`. Lean prints the trace, the pairs using one-based indices,
and the result. The proof uses only the Lean standard library.

- `countPairs_correct` proves that the Lean frequency table counts the same
  matches as scanning all earlier reduced keys for each complement.
- `trace_checked` and `result_checked` verify the five steps and the total.
- `pairs_checked` independently checks all ten possible pairs in this example
  using the original fractions and the equation `a*d + c*b = b*d`.

The general proof covers the counting logic in the Lean model. The independent
check against fraction arithmetic covers this example.
