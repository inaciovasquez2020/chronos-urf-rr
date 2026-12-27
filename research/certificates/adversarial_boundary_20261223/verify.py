"""Exact rational finite scale-observation check, not continuum formalization."""
from fractions import Fraction as Q
from itertools import product

grid = list(product((Q(-1), Q(0), Q(1)), repeat=4))
scales = (Q(1,3),Q(1,2),Q(1),Q(2),Q(3))
def interval(a,b):
    d = tuple(y-x for x,y in zip(a,b))
    return d[0], d[0]**2-sum(x*x for x in d[1:])
def sign(x):
    return (x>0)-(x<0)
counts = {s:0 for s in (-1,0,1)}
for a,b in product(grid, repeat=2):
    if a == b: continue
    dt,q = interval(a,b)
    counts[sign(q)] += 1
    for c in scales:
        scaled = c*c*q
        assert sign(scaled) == sign(q)
        assert (dt>0 and q>=0) == (dt>0 and scaled>=0)
assert all(counts.values())
masses = [Q(i,7) for i in range(1,8)]
for c in scales:
    scaled = [c**4*m for m in masses]
    assert [x/sum(scaled) for x in scaled] == [x/sum(masses) for x in masses]
    assert sum(scaled) == c**4*sum(masses)
    if c != 1:
        assert sum(scaled) != sum(masses)
        assert c*Q(2) != Q(2)
print("pairs",sum(counts.values()),"sign_counts",counts,"scales",len(scales),"pair_scale_checks",sum(counts.values())*len(scales))
print("COMPUTATION_PASS: exact rational sampling-scale witness only")
