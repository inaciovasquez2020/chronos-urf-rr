#!/usr/bin/env python3
"""Exact finite checks of antichain inflation; no continuum simulation or Lean claims."""
from itertools import combinations, permutations, product
from collections import Counter
from functools import lru_cache
from fractions import Fraction as Q
from math import comb
from time import monotonic
start=monotonic()
def guard():
    if monotonic()-start>25: raise SystemExit('INCOMPLETE: time guard')
def check(x,label):
    if not x: raise SystemExit('FAIL: '+label)
def posets(m):
    pairs=list(combinations(range(m),2))
    for bits in product((0,1),repeat=len(pairs)):
        E=frozenset(p for p,b in zip(pairs,bits) if b)
        if all((a,c) in E for a,b in E for d,c in E if b==d): yield E
@lru_cache(None)
def canonical(k,E):
    return min(tuple(int((p[i],p[j]) in E) for i in range(k) for j in range(k) if i!=j) for p in permutations(range(k)))
def pattern(E,vs):
    k=len(vs)
    return canonical(k,frozenset((i,j) for i in range(k) for j in range(k) if (vs[i],vs[j]) in E))
def height(E,m):
    dp=[]
    for j in range(m): dp.append(1+max((dp[i] for i in range(j) if (i,j) in E),default=0))
    return max(dp,default=0)
def tv(a,b): return sum((abs(a.get(x,0)-b.get(x,0)) for x in a.keys()|b.keys()),Q(0))/2
hosts=cases=tuples=0
for m in range(2,5):
    for E in posets(m):
        hosts+=1
        for r in (2,3,4):
            F=frozenset((a,b) for a in range(m*r) for b in range(m*r) if (a//r,b//r) in E)
            check(height(F,m*r)==height(E,m),'height preservation')
            for k in range(2,m+1):
                A=Counter(pattern(E,s) for s in combinations(range(m),k))
                B=Counter(); G=Counter(); total=comb(m*r,k); good=comb(m,k)*r**k
                for s in combinations(range(m*r),k):
                    pat=pattern(F,s); B[pat]+=1; tuples+=1
                    if len({x//r for x in s})==k: G[pat]+=1
                check(sum(G.values())==good,'collision count')
                check(G==Counter({p:c*r**k for p,c in A.items()}),'exact conditional law')
                dist=tv({p:Q(c,comb(m,k)) for p,c in A.items()},{p:Q(c,total) for p,c in B.items()})
                bound=1-Q(good,total)
                check(dist<=bound<=comb(k,2)*Q(r-1,m*r-1)<=Q(comb(k,2),m),'TV bound')
                cases+=1; guard()
# Exact pairwise occupancy covariance for r=2..12 equal disjoint subdiamonds.
# N=r^4; each has volume fraction 1/r^4. P(empty_i)=a; P(empty_i and empty_j)=b.
occ=0
for r in range(2,13):
    n=r**4; p=Q(1,n)
    # Compare base factors exactly; positive powers preserve inequality.
    check(0<=1-2*p<=(1-p)**2,'negative occupancy covariance base')
    # Bernoulli inequality (1+1/(n-1))^n >= 1+n/(n-1)>2.
    check(1+Q(n,n-1)>2,'occupied probability > 1/2')
    if r<=4:
        a=(1-p)**n; b=(1-2*p)**n
        check(b<=a*a and a<Q(1,2),'direct occupancy probability')
        check(r*a*(1-a)+r*(r-1)*(b-a*a)<=Q(r,4),'variance upper bound')
    occ+=1
print('NATURAL_TEMPLATE_POSETS :=',hosts)
print('EXACT_BLOWUP_CASES :=',cases)
print('EXPANDED_SUBSETS :=',tuples)
print('HEIGHT_PRESERVATION := PASS')
print('COLLISION_AND_TV_BOUND := PASS')
print('OCCUPANCY_CASES :=',occ)
print('OCCUPANCY_ARITHMETIC := PASS')
print('COMPUTATION := PASS_EXACT_FINITE')
print('LEAN := NOT_RUN')
