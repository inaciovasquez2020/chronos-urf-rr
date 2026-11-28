#!/usr/bin/env python3
"""Exact arithmetic audit of the symmetric-cone separation theorem.
The all-rank analytic estimates and imported beta identity are in PROOF.md.
"""
from fractions import Fraction as F
from math import factorial
from time import monotonic
from sys import version_info
start=monotonic()

def need(b,label):
    if not b: raise SystemExit('FAIL: '+label)

def gamma_half(t):
    # Gamma(t/2) = rational * sqrt(pi)**exponent, t positive integer.
    need(t>0,'gamma argument')
    if t%2==0: return F(factorial(t//2-1)),0
    k=(t-1)//2
    return F(factorial(2*k),4**k*factorial(k)),1

def cone_chains(r,d,k):
    a2=2+(r-1)*d
    out=F(factorial(k)); power=0
    for j in range(r):
        for t,mul in [(2*a2-j*d,k),(a2-j*d,1-k),((k+1)*a2-j*d,-1)]:
            z,e=gamma_half(t); out*=z**mul;power+=e*mul
    need(power==0,'pi cancellation')
    return out

def score(p,q): return q-p/16+F(19,5600)

def product(factors):
    p,q=F(2),F(6)
    for a,b in factors:p*=a/2;q*=b/6
    return p,q

ray=(F(1),F(1)); L3=(F(8,35),F(4,175));L4=(F(1,10),F(1,350))
gap=F(1,16800)
need(score(*L4)==0,'target score')
need(score(*product([L3,ray]))==gap,'sharp witness')
rows=[]
for r in range(1,6): rows.append(('orthant_'+str(r),*product([ray]*r)))
for r in range(3): rows.append(('L3_times_'+str(r)+'_rays',*product([L3]+[ray]*r)))
need(all(score(p,q)>=gap for _,p,q in rows),'finite exceptional cases')
need(F(19,5600)-F(1,320)==F(3,11200)>gap,'small-p tail')
need(F(16,27)**4/3==F(65536,1594323)<F(1,20),'rank >=3 tail')
need(2*(L3[0]/2)**2<F(1,20),'two nonray factors')
need(L3[0]/8<F(1,20),'three ray factors')
need(L4[0]/2==F(1,20),'L4 with ray')
need(F(2)**(-5)<F(1,20),'six rays')
print('EXCEPTIONAL_CASES :=',len(rows))
for label,p,q in rows:print(label,'p=',p,'q=',q,'score=',score(p,q))
print('SHARP_GAP :=',gap)
print('HIGH_RANK_P_BOUND :=',F(16,27)**4/3)
# Rank-two Gamma formula vs separate Minkowski recurrence and factorial chain ratio.
p={1:F(1),2:F(1,2)}
for d in range(3,129):
    j=d-2;p[d]=p[j]*F(4*(j+1)*(j+2),3*(3*j+2)*(3*j+4))
for dim in range(3,129):
    if monotonic()-start>20: raise SystemExit('INCOMPLETE: time guard')
    pp=cone_chains(2,dim-2,2);qq=cone_chains(2,dim-2,3)
    need(pp==p[dim],'rank-two pair identity')
    need(qq==pp*F(factorial(dim)*factorial(dim-1),factorial(2*dim-1)),'rank-two triple identity')
    need(score(pp,qq)>=(0 if dim==4 else gap),'rank-two separator')
print('RANK_TWO_CROSSCHECKS :=',126)
# All irreducible matrix ranks 3..20 for R,C,H, plus exceptional Albert cone.
count=0
for r,d in [(r,d) for r in range(3,21) for d in (1,2,4)]+[(3,8)]:
    if monotonic()-start>20: raise SystemExit('INCOMPLETE: time guard')
    pp=cone_chains(r,d,2);qq=cone_chains(r,d,3)
    need(0<pp<F(1,20),'high rank pair')
    need(0<qq<=pp,'high rank triple')
    need(score(pp,qq)>gap,'high rank separator')
    count+=1
print('HIGH_RANK_EXACT_CHECKS :=',count)
for j in range(1001):
    w=F(j,1000); p0,q0=product([L3,ray]);p1,q1=L4
    need(score(w*p0+(1-w)*p1,w*q0+(1-w)*q1)==w*gap,'sharp mixture')
print('SHARP_MIXTURE_CHECKS := 1001')
print('COMPUTATION := PASS_EXACT_RATIONAL')
print('LEAN := NOT_RUN')
print('INTRINSIC_SYMMETRIC_CONE_SELECTION := OPEN')
