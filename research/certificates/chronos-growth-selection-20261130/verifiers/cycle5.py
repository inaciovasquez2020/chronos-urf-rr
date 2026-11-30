#!/usr/bin/env python3
from fractions import Fraction as F
from itertools import product, combinations
from time import monotonic
start=monotonic(); checks=0

def check(x):
    global checks
    if monotonic()-start>25: raise SystemExit('INCOMPLETE: time guard')
    if not x: raise AssertionError(checks)
    checks+=1

r=F(1,8)
for m in (2,3,4,5,8,12,16,24,32,48,64):
    T=2*r-r/F(8*m*m); e=r/F(128*m*m)
    U=[((1-t*t)/(1+t*t),2*t/(1+t*t)) for t in (F(i,m) for i in range(m))]
    A=[(F(1,2)-T/2,r*x,r*y,F(0)) for x,y in U]
    B=[(F(1,2)+T/2,-r*x,-r*y,F(0)) for x,y in U]
    X=A+B
    def ds(x,y): return sum((a-b)**2 for a,b in zip(x[1:],y[1:]))
    for x in X:
        check((min(x[0],1-x[0])-3*e)**2>sum(v*v for v in x[1:]))
    for i,j in combinations(range(2*m),2):
        x,y=X[i],X[j]; d=y[0]-x[0]; s=ds(x,y)
        if i<m<=j and i!=j-m:
            check(d>6*e and (d-6*e)**2>s)
        else:
            check(s>(d+6*e)**2)
    # Exact explicit realizer: each extension reverses one matched pair.
    ranks=[]
    for i in range(m):
        L=[j for j in range(m) if j!=i]+[m+i,i]+[m+j for j in range(m) if j!=i]
        ranks.append({v:k for k,v in enumerate(L)})
    for i in range(2*m):
        for j in range(2*m):
            if i!=j: check(all(R[i]<R[j] for R in ranks)==(i<m<=j and i!=j-m))
print('STANDARD_EXAMPLE_ROBUST_REALIZATION := PASS; m=2..64 (11 sizes); checks=',checks)
old=checks; orders=0; laws=0
for n in range(1,5):
    E=list(combinations(range(n),2))
    for mask in range(1<<len(E)):
        R={e for k,e in enumerate(E) if mask>>k&1}
        if any((i,j) in R and (j,k) in R and (i,k) not in R for i,j,k in combinations(range(n),3)): continue
        orders+=1
        for raw in ([1]*n,list(range(1,n+1)),list(range(n,0,-1))):
            w=[F(v,sum(raw)) for v in raw]; laws+=1
            theta=sum(w[i]*w[j] for i,j in R)
            P=[F(0)]*8; residual=F(0)
            for i,j,k in product(range(n),repeat=3):
                a,b,c=(i,j) in R,(i,k) in R,(j,k) in R
                mass=w[i]*w[j]*w[k]; P[int(a)+2*int(b)+4*int(c)]+=mass
                if a and not b and (k,j) in R: residual+=mass
            check(sum(P)==1)
            check(P[1]-P[2]==residual)
            check(residual>=theta*theta/2)
            check((P[1]==P[2])==(theta==0))
print('IID_FORWARD_FILTER_COVARIANCE := PASS; orders=',orders,'weighted laws=',laws,'checks=',checks-old)
# Finite-size benchmark witness: template weights exactly match p2 and c3.
a,b,c,d,e,f=map(F,['1/10','1/10','1/21','1/5','16/105','2/5'])
check(a+b+c+d+e+f==1)
check(2*(a*b+a*c+b*c+d*e)==F(1,10))
check(6*a*b*c==F(1,350))
print('CALIBRATED_TEMPLATE := PASS; p2=1/10; c3=1/350; c4=0')
# Independent weighted-ideal identity: enumerate extensions and compare with
# the product of exact subposet-extension counts for every prefix ideal.
from itertools import permutations
from collections import Counter
from math import comb, isqrt
old=checks; cases=0
for n in range(1,6):
    E=list(combinations(range(n),2)); perms=list(permutations(range(n)))
    for mask in range(1<<len(E)):
        R={e for k,e in enumerate(E) if mask>>k&1}
        if any((i,j) in R and (j,k) in R and (i,k) not in R for i,j,k in combinations(range(n),3)): continue
        def ext(S):
            edges=[(i,j) for i,j in R if i in S and j in S]
            return sum(all(p.index(i)<p.index(j) for i,j in edges) for p in permutations(sorted(S)))
        L=[p for p in perms if all(p.index(i)<p.index(j) for i,j in R)]
        V=set(range(n))
        for k in range(n+1):
            counts=Counter(frozenset(p[:k]) for p in L)
            for I in map(frozenset,combinations(range(n),k)):
                ideal=all(j not in I or i in I for i,j in R)
                check(counts[I]==(ext(I)*ext(V-I) if ideal else 0))
                cases+=1
print('WEIGHTED_IDEAL_PREFIX_IDENTITY := PASS; cases=',cases,'checks=',checks-old)
# Aggregated benchmark block counts and ordinal concatenation.
def block(n):
    h=isqrt(isqrt(n)); N=n-h
    a,b,c,d,e=[int(N*w) for w in map(F,['1/10','1/10','1/21','1/5','16/105'])]
    f=N-a-b-c-d-e
    check(f>=0 and a+b+c+d+e+f+h==n)
    E=a*b+a*c+b*c+d*e+comb(h,2)
    Q=a*b*c+comb(h,3)
    R=comb(h,4)
    return [1,n,E,Q,R],max(h,int(a>0)+int(b>0)+int(c>0),int(d>0)+int(e>0),int(f>0))
prev=[1,0,0,0,0]; height=0
for j in range(1,7):
    n=2**(4*2**j); C,H=block(n)
    if prev[1]:
        check(n>=prev[1]); check(F(prev[1]**2,comb(2*prev[1],2))>F(1,2))
    prev=[sum(prev[i]*C[k-i] for i in range(k+1)) for k in range(5)]
    height+=H
    if j>=3:
        check(abs(F(prev[2],comb(prev[1],2))-F(1,10))<F(1,1000))
        check(abs(F(prev[3],comb(prev[1],3))-F(1,350))<F(1,1000))
        check(F(prev[4],comb(prev[1],4))<F(1,1000))
print('ORDINAL_BLOCK_AGGREGATE := PASS; six blocks; exact integer counts')
print('FINAL_TOTAL_EXACT_ASSERTIONS :=',checks)
print('ALL_COMPUTATIONS_PASS')
