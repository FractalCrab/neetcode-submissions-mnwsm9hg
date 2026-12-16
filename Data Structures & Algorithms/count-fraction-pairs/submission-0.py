from collections import defaultdict
from math import gcd


def count_pairs(X, Y):
    """Count pairs of fractions that sum to one. Denominators must be positive."""
    seen = defaultdict(int)
    total = 0

    for x, y in zip(X, Y):
        g = gcd(x, y)
        x, y = x // g, y // g

        # Look up earlier partners before recording this occurrence.
        total += seen[(y - x, y)]
        seen[(x, y)] += 1

    return total


if __name__ == "__main__":
    print(count_pairs([1, 1, 2, 2, 3], [2, 3, 3, 4, 6]))  # 4
