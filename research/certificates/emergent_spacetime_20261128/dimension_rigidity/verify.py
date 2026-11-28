#!/usr/bin/env python3
"""Exact rational checks for the dimension-mixture rigidity theorem.
The all-dimension argument is the recurrence and parity-tail proof in PROOF.md.
No claim of deriving Minkowski geometry or independently checking Meyer's formula.
"""
from fractions import Fraction as Q
from math import comb, factorial
from time import monotonic
start=monotonic()
def check(ok, msg):
    if not ok: raise SystemExit('FAIL: '+msg)
# A gamma value at a positive half-integer is rational times sqrt(pi).
# Return the rational factor and exponent of sqrt(pi); no approximation.
def gamma_half(n):
    check(n>=1,'positive gamma argument')
    if n%2==0: return Q(factorial(n//2-1)),0
    k=(n-1)//2
    return Q(factorial(2*k),4**k*factorial(k)),1

def p_gamma(d):
    a,ea=gamma_half(d); b,eb=gamma_half(3*d)
    check(ea==eb,'sqrt(pi) cancellation')
    return Q(factorial(d),2)*a/b

N=256
p={1:Q(1),2:Q(1,2)}
for d in range(1,N-1):
    if monotonic()-start>15: raise SystemExit('INCOMPLETE: time guard')
    den=3*(3*d+2)*(3*d+4); num=4*(d+1)*(d+2)
    check(den-num==23*d*d+42*d+16>0,'recurrence polynomial')
    p[d+2]=p[d]*Q(num,den)
margin=Q(11,2800)
check(p[4]==Q(1,10),'4D pair')
check(p[5]==Q(128,3003) and p[6]==Q(1,56),'tail seeds')
check(max(p[5],p[6])==p[5],'tail maximum')
check(Q(27,2800)-p[5]/8>margin,'uniform tail gap')
zeros=[]; sharp=[]
for d in range(1,N+1):
    if monotonic()-start>15: raise SystemExit('INCOMPLETE: time guard')
    check(p[d]==p_gamma(d),'independent factorial evaluation')
    q=p[d]/comb(2*d-1,d)
    score=q-p[d]/8+Q(27,2800)
    check(score>=margin*(d!=4),'dimension margin')
    if score==0: zeros.append(d)
    if score==margin: sharp.append(d)
    if d<=6: print('DIMENSION',d,'PAIR',p[d],'CHAIN',q,'SCORE',score)
check(zeros==[4] and sharp==[3],'extremal dimensions')
check(p[4]/comb(7,4)==Q(1,350),'4D triple')
# Sharpness on rational mixtures of d=3 and d=4.
for i in range(1001):
    w=Q(i,1000)
    pp=w*p[3]+(1-w)*p[4]
    qq=w*p[3]/comb(5,3)+(1-w)*Q(1,350)
    check(qq-pp/8+Q(27,2800)==w*margin,'sharp mixture')
print('GAMMA_RECURRENCE_CROSSCHECK :=',N)
print('UNIFORM_TAIL_BASE :=',Q(27,2800)-p[5]/8)
print('SHARP_MARGIN :=',margin)
print('SHARP_MIXTURE_CHECKS := 1001')
print('ZERO_DIMENSION := 4')
print('SHARP_NONFOUR_DIMENSION := 3')
print('COMPUTATION := PASS_EXACT_RATIONAL')
print('LEAN := NOT_RUN')
print('INDEPENDENT_DYNAMICAL_SELECTION := OPEN')
