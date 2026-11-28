#!/usr/bin/env python3
"""Exact finite checks, not a proof of the continuum limit. Python stdlib."""
from fractions import Fraction as Q
from itertools import permutations, combinations
from math import comb, isqrt
from time import monotonic
from sys import version_info
START=monotonic()
def require(p,msg):
    if not p: raise SystemExit('FAIL: '+msg)
def guard():
    if monotonic()-START>30: raise SystemExit('INCOMPLETE: time guard')

def pd(a,b,x,y): return a>0 and b>0 and a*b>x*x+y*y

def points(m):
    # H=[[a,x+iy],[x-iy,b]], 0 < H < mI in the PD order.
    p=[]
    for a in range(1,m):
        for b in range(1,m):
            lim=min(a*b,(m-a)*(m-b))-1
            for x in range(-isqrt(lim),isqrt(lim)+1):
                d=isqrt(lim-x*x)
                p.extend((a,b,x,y) for y in range(-d,d+1))
    return sorted(p,key=lambda h:(h[0]+h[1],h))

def relation(h,g):
    a,b,x,y=(g[i]-h[i] for i in range(4))
    return pd(a,b,x,y)

def moment(r,s):
    # Integral 12(b-a)^2 a^(2r)b^(2r)(1-a)^(2s)(1-b)^(2s)
    # over 0<a<b<1, expanded exactly as polynomials.
    total=Q(0)
    for i in range(2*s+1):
        for j in range(2*s+1):
            inn=sum(Q(c,2*r+i+k+1) for k,c in enumerate((1,-2,1)))
            total+=Q(12*(-1)**(i+j)*comb(2*s,i)*comb(2*s,j),4*r+i+j+4)*inn
    return total
require(moment(0,0)==1,'normalization')
require([moment(i,0) for i in (1,2,3)]==[Q(1,20),Q(1,105),Q(1,336)],'moments')
require(moment(2,1)==Q(1,35280),'mixed moment')
p2=2*moment(1,0); p3=3*moment(2,0)*p2; p4=4*moment(3,0)*p3
fork=3*moment(2,0)-p3; edge=3*p2-3*p3-4*fork; anti=1-edge-2*fork-p3
require((p2,p3,p4)==(Q(1,10),Q(1,350),Q(1,29400)),'chain targets')
require((anti,edge,fork)==(Q(53,70),Q(33,175),Q(9,350)),'triple law')
target=(p2,p3,p4,4*moment(3,0),12*moment(2,1))
print('PYTHON :=', '.'.join(map(str,version_info[:3])))
print('EXACT_MINKOWSKI_TARGETS :=',*(str(x) for x in target))
print('TRIPLE_LAW_A_E_V_L_C :=',anti,edge,fork,fork,p3)
# Mixture inequality: for d>=6, p<=1/32 and affine lower bound is negative.
a,b=Q(5,81),Q(1,324)
for d in range(1,6):
    p,q=Q(1,2)**(d-1),Q(1,6)**(d-1)
    require(q>=a*p-b,'dimension inequality')
require(a*Q(1,32)-b<0,'tail inequality')
require(Q(3,5)*Q(1,8)+Q(2,5)*Q(1,16)==p2,'pair-matching mixture')
qmix=Q(3,5)*Q(1,216)+Q(2,5)*Q(1,1296)
require(qmix==a*p2-b==Q(1,324),'sharp triple bound')
require(qmix-p3==Q(13,56700),'gap')
print('MIXED_D_ORDER_GAP :=',qmix-p3)
# For each grid, count all strict pairs and dynamic-programming chains.
# Full pairwise check of determinant vs Minkowski inequality uses integers.
# Guard: <= 5 million pairs per grid, <= 30 seconds total.
for m in (3,4,5,6,8,10):
    P=points(m); n=len(P); require(n*(n-1)//2<=5_000_000,'pair guard')
    indeg=[0]*n; outdeg=[0]*n; c3=[0]*n; c4=[0]*n
    for j,(a1,b1,x1,y1) in enumerate(P):
        if j%64==0: guard()
        for i in range(j):
            a0,b0,x0,y0=P[i]
            a,b,x,y=a1-a0,b1-b0,x1-x0,y1-y0
            r=pd(a,b,x,y)
            require(r==((a+b)>0 and (a+b)**2>(a-b)**2+4*x*x+4*y*y),'Lorentz equivalence')
            if r:
                indeg[j]+=1; outdeg[i]+=1; c3[j]+=indeg[i]; c4[j]+=c3[i]
    ans=(Q(2*sum(indeg),n**2), Q(6*sum(c3),n**3), Q(24*sum(c4),n**4), Q(4*sum(o**3 for o in outdeg),n**4), Q(12*sum(i*i*o for i,o in zip(indeg,outdeg)),n**4))
    # Cross-check pair and triple chain DP by direct subsets on small grids.
    if m<=4:
        require(sum(indeg)==sum(relation(h,g) for h,g in combinations(P,2)),'pair independent')
        require(sum(c3)==sum(relation(h,g) and relation(g,l) for h,g,l in combinations(P,3)),'triple independent')
        require(sum(c4)==sum(relation(h,g) and relation(g,l) and relation(l,k) for h,g,l,k in combinations(P,4)),'four-chain independent')
    print('GRID',m,'POINTS',n,'PAIRS_CHECKED',n*(n-1)//2,'P2_P3_P4_LEAST4_CENTER4',*(str(x) for x in ans))
    print('GRID_DECIMAL',m,*(f'{float(x):.8f}' for x in ans))
print('COMPUTATION := PASS_EXACT_INTEGER_RATIONAL')
print('LEAN := NOT_RUN')
print('INDEPENDENT_4D_SELECTION := OPEN')
