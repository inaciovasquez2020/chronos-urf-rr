#!/usr/bin/env python3
"""Finite arithmetic and sampler audit, not a numerical proof of convergence."""
from random import Random
from itertools import combinations
from math import isqrt
from fractions import Fraction as Q
from time import monotonic
import sys
start = monotonic()
def guard():
    if monotonic()-start > 20: raise SystemExit('INCOMPLETE: time guard')
def require(p, label):
    if not p: raise SystemExit('FAIL: '+label)
def inside(p,m):
    a,b,x,y=p
    return 0<a<m and 0<b<m and x*x+y*y<min(a*b,(m-a)*(m-b))
def rel(p,q):
    a,b,x,y=(v-u for u,v in zip(p,q))
    return a>0 and b>0 and a*b>x*x+y*y
def host_count(m):
    N=0
    for a in range(1,m):
        for b in range(1,m):
            R=min(a*b,(m-a)*(m-b))-1
            N+=sum(2*isqrt(R-x*x)+1 for x in range(-isqrt(R),isqrt(R)+1))
    return N
for m in range(8,513):
    lo=(m+3)//4; hi=3*m//4; r=m//8
    require(lo>0 and hi<m and 2*r*r<min(lo*lo,(m-hi)**2),'central box inside')
    C=(hi-lo+1)**2*(2*r+1)**2
    B=(m-1)**2*(2*(m//2)+1)**2
    require(4096*C>=9*m**4,'host lower bound')
    require(576*C>=B,'acceptance bound')
for m in range(8,25):
    N=host_count(m); B=(m-1)**2*(2*(m//2)+1)**2
    require(4096*N>=9*m**4 and 576*N>=B,'exact host count bounds')
print('PYTHON :=',sys.version.split()[0])
print('CENTRAL_BOX_SIZES := 505')
print('EXACT_HOST_COUNTS := 17')
# Conservative rational domination of the coupling bound, with c<2 and pi/24>1/8.
for n in (2,3,4,8,16,64,256,1024,10**6):
    m=n**3
    e=Q(512*n+64*n*(n-1),m)+Q(2048*n*(n-1),9*m**4)
    require(e<=Q(512,n)+Q(228,n**10),'full-order bound')
print('COUPLING_BOUND_ARITHMETIC := PASS')
# Rejection sampling only stores accepted events. The ideal uniform integer proposal
# is the mathematical law; fixed PRNG seed here makes the implementation replayable.
rng=Random(20261128)
pairs=0
for exponent in (2,3):
    for n in (16,64,256,1024):
        m=n**exponent; S=set(); tries=0
        while len(S)<n:
            tries+=1
            if tries>1_000_000: raise SystemExit('INCOMPLETE: proposal guard')
            if tries%1024==0: guard()
            p=(rng.randrange(1,m),rng.randrange(1,m),rng.randint(-(m//2),m//2),rng.randint(-(m//2),m//2))
            if inside(p,m): S.add(p)
        require(len(S)==n and all(inside(p,m) for p in S),'sample validity')
        P=sorted(S,key=lambda p:(p[0]+p[1],p)); h=[1]*n; E=[]
        for j,q in enumerate(P):
            if j%64==0: guard()
            for i in range(j):
                p=P[i]; a,b,x,y=(v-u for u,v in zip(p,q)); r=rel(p,q)
                require(r==((a+b)>0 and (a+b)**2>(a-b)**2+4*(x*x+y*y)),'cone identity')
                if r: h[j]=max(h[j],h[i]+1); E.append((i,j))
                pairs+=1
        # Independent height by repeated deletion of all minimal elements.
        succ=[[] for _ in P]; indeg=[0]*n
        for i,j in E: succ[i].append(j); indeg[j]+=1
        layer=[i for i,d in enumerate(indeg) if d==0]; rounds=0; removed=0
        while layer:
            rounds+=1; nxt=[]; removed+=len(layer)
            for i in layer:
                for j in succ[i]:
                    indeg[j]-=1
                    if indeg[j]==0: nxt.append(j)
            layer=nxt
        require(removed==n and rounds==max(h),'independent height')
        print('SAMPLE',exponent,n,'MESH',m,'PROPOSALS',tries,'HEIGHT',rounds)
print('PAIR_CHECKS :=',pairs)
print('COMPUTATION := PASS_FINITE')
print('LEAN := NOT_RUN')
