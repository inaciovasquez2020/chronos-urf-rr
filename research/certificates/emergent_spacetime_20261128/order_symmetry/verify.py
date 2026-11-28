#!/usr/bin/env python3
"""Exact nested finite-set proxy and rational dimension-selection arithmetic."""
from fractions import Fraction as Q
from math import comb
from itertools import product
from collections import defaultdict

def law(r,k):
    out=defaultdict(Q)
    for x in product(range(2),repeat=k):
        w=r**sum(x)*(1-r)**(k-sum(x))
        key=tuple(x[i]<x[j] for i in range(k) for j in range(k))
        out[key]+=w
    return out

checks=0
for m in range(1,9):
    for n in range(m,13):
        # Uniform nested two-level sets. Inner and outer pair laws agree.
        p=Q(1,2); a=Q(m,n)
        for b0 in range(m,n+1):
            for b1 in range(m,n+1):
                pb=Q(2*b0*b1,(b0+b1)**2)
                assert a*a*p<=pb<=p/(a*a)
                for k in range(2,6):
                    l1,l2=law(Q(1,2),k),law(Q(b1,b0+b1),k)
                    tv=sum(abs(l1[z]-l2[z]) for z in l1.keys()|l2.keys())/2
                    assert tv<=1-a**k+comb(k,2)*p*(1-a*a)
                    checks+=1
print('NESTED_FINITE_PROXY_CHECKS :=',checks)
s=Q(11,10)
vals={'d2_lower':Q(1,2)/s**2,'d3_lower':Q(8,35)/s**4,'d5_upper':Q(128,3003)*s**8,'d6_upper':Q(1,56)*s**10,'recurrence_factor_bound':s**4/3}
for k,v in vals.items(): print(k,':=',v)
assert min(vals['d2_lower'],vals['d3_lower'])>Q(21,200)
assert max(vals['d5_upper'],vals['d6_upper'])<Q(19,200)
assert vals['recurrence_factor_bound']<1
print('DIMENSION_SELECTION_WITH_RADIAL_SPREAD_11/10 := PASS')
print('COMPUTATION := PASS_EXACT_RATIONAL')
print('LEAN := NOT_RUN')
print('INTRINSIC_DYNAMICS := OPEN')
