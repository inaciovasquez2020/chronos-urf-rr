"""Exact bounded replay for additive order-invariant finite growth."""
from collections import Counter
from fractions import Fraction as F
from functools import cache
from itertools import combinations, permutations, product
from math import comb
from time import monotonic

MAX_N = 6
MAX_STATES = 500_000
DEADLINE = monotonic() + 20
states = 0


def guard():
    global states
    states += 1
    if states > MAX_STATES or monotonic() > DEADLINE:
        raise SystemExit("INCOMPLETE: enumeration guard")


def edges(past):
    return tuple((i, j) for j, mask in enumerate(past)
                 for i in range(len(past)) if mask & (1 << i))


def canonical(past):
    relation = edges(past)
    groups = {}
    for i, mask in enumerate(past):
        degree = (bin(mask).count("1"), sum(bool(m & (1 << i)) for m in past))
        groups.setdefault(degree, []).append(i)
    keys = []
    for group_orders in product(*(permutations(groups[d]) for d in sorted(groups))):
        order = sum(group_orders, ())
        index = {v: i for i, v in enumerate(order)}
        keys.append(tuple(sorted((index[a], index[b]) for a, b in relation)))
    return len(past), min(keys)


def is_ideal(past, mask):
    return all(not (mask & (1 << j)) or not (pred & ~mask)
               for j, pred in enumerate(past))


def append_maximal(past):
    for mask in range(1 << len(past)):
        guard()
        if is_ideal(past, mask):
            yield past + (mask,)


def prefix_table(past):
    n = len(past)
    full = (1 << n) - 1

    @cache
    def extensions(mask):
        guard()
        if mask == 0:
            return 1
        return sum(extensions(mask ^ (1 << j)) for j, pred in enumerate(past)
                   if mask & (1 << j) and not (pred & mask))

    totals = [Counter() for _ in range(n + 1)]
    for mask in range(full + 1):
        if is_ideal(past, mask):
            totals[bin(mask).count("1")][mask] = extensions(mask) * extensions(full ^ mask)
    count = extensions(full)
    assert all(sum(row.values()) == count for row in totals)
    return count, totals


def direct_table(past):
    n = len(past)
    relation = edges(past)
    totals = [Counter() for _ in range(n + 1)]
    for order in permutations(range(n)):
        guard()
        positions = {v: i for i, v in enumerate(order)}
        if any(positions[a] > positions[b] for a, b in relation):
            continue
        mask = 0
        totals[0][mask] += 1
        for i, v in enumerate(order, 1):
            mask |= 1 << v
            totals[i][mask] += 1
    return totals


def moments(past, mask):
    chosen = [i for i in range(len(past)) if mask & (1 << i)]
    n = len(chosen)
    pairs = sum(bin(past[j] & mask).count("1") for j in chosen)
    triples = sum(bool(past[j] & (1 << i)) and bool(past[k] & (1 << j))
                  for i, j, k in combinations(chosen, 3))
    height = {}
    for j in chosen:
        height[j] = 1 + max((height[i] for i in height if past[j] & (1 << i)), default=0)
    h = max(height.values(), default=0)
    # n^(1/4)/2 <= h <= 2*n^(1/4), without floating point.
    outside = 16 * h**4 < n or h**4 > 16*n
    return F(pairs, comb(n, 2)), F(triples, comb(n, 3)), int(outside)


def run():
    levels = {(): ()}
    classes = {}
    for n in range(1, MAX_N + 1):
        new = {}
        for p in levels.values():
            for child in append_maximal(p):
                new.setdefault(canonical(child), child)
        levels = new
        classes[n] = tuple(levels.values())
    assert [len(classes[n]) for n in classes] == [1, 2, 5, 16, 63, 318]
    tables = {}
    comparisons = 0
    for n in classes:
        for p in classes[n]:
            total, rows = prefix_table(p)
            direct = direct_table(p)
            assert rows == direct
            comparisons += len(rows)
            tables[p] = total, rows

    q2 = F(1, 10)
    q3 = {0: F(53, 70), 1: F(33, 175), 2: F(9, 350), 3: F(1, 350)}
    scores = []
    naturalized = F(0)
    weights = {}
    for p in classes[3]:
        total, rows = tables[p]
        prefix = F(sum(w for mask, w in rows[2].items()
                       if any(mask & (1 << a) and mask & (1 << b) for a, b in edges(p))), total)
        key = canonical(p)
        weights[key] = q3[len(edges(p))]
        naturalized += weights[key] * prefix
        scores.append((1-prefix, prefix))
    assert sum(weights.values()) == 1
    delta = q2 - naturalized
    assert naturalized == F(16, 175) and delta == F(3, 350)
    # At zero tolerances, e2 requires 1-E[prefix] <= 1-q2;
    # exact Q3 implies E[prefix] <= naturalized. Lambda=(1,1).
    minimum = min(sum(v) for v in scores)
    bound = 1-q2+naturalized
    assert minimum - bound == delta

    # One delayed schedule prefix. Enforce expectations of absolute
    # pair and triple density errors and probability of height-band failure.
    passing = []
    for p in classes[MAX_N]:
        total, rows = tables[p]
        vector = []
        for n in range(4, MAX_N+1):
            errors = []
            for mask, weight in rows[n].items():
                p2, p3, outside = moments(p, mask)
                errors.append((weight, (abs(p2-q2), abs(p3-F(1,350)), outside)))
            v = tuple(sum(w*f[j] for w, f in errors)/F(total) for j in range(3))
            vector.append(v)
        if all(max(v) <= F(1,2*n) for n,v in enumerate(vector, 4)):
            passing.append((p, vector))
    assert passing
    witness, vector = passing[0]
    print("UNLABELED_COUNTS", [len(classes[n]) for n in classes])
    print("INDEPENDENT_PREFIX_TABLE_ROWS", comparisons)
    print("THREE_BIRTH_DUAL lambda=(1,1)", "min", minimum, "bound", bound, "gap", delta)
    print("DELAYED_SCHEDULE", "n=4..6", "bound=1/(2n)", "unit_weight_past_masks", witness)
    for n, v in enumerate(vector, 4):
        print("PREFIX", n, "expected_abs_pair_error, expected_abs_triple_error, outside_height", *v)
    print("PASSING_PURE_TERMINALS", len(passing), "of", len(classes[MAX_N]))
    print("STATES", states, "STATE_LIMIT", MAX_STATES, "SECONDS_LIMIT", 20)
    print("COMPUTATION_PASS; LARGER_HORIZONS_NOT_RUN")


if __name__ == "__main__":
    run()
