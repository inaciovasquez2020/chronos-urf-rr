#!/usr/bin/env python3
"""Exact rational algebra only; not a simulation of a continuum limit."""
from fractions import Fraction as Q
from time import monotonic
import sys
start=monotonic()
def require(p,label):
    if not p: raise SystemExit('FAIL: '+label)
def sq_interval(p,q):
    dt=q[0]-p[0]; dx=q[1]-p[1]
    require(dt>0,'future direction')
    return dt*dt-dx*dx
T=Q(7305) # 20 Julian years in days; c=1
A=(Q(0),Q(0)); B=(T,Q(0)); M=(T/2,Q(0))
checks=0
require(sq_interval(A,B)==T*T,'endpoint square')
for i in range(1,4097):
    if monotonic()-start>15: raise SystemExit('INCOMPLETE: time guard')
    q=Q(i,4096)
    v=(1-q*q)/(1+q*q)
    r=2*q/(1+q*q)
    require(0<=v<1 and 0<r<=1,'admissibility')
    require(v*v+r*r==1,'rational hyperbola identity')
    P=(T/2,v*T/2)
    s1=sq_interval(A,P); s2=sq_interval(P,B)
    require(s1==s2==(T*r/2)**2>0,'segment proper-time square')
    require(sq_interval(A,M)==sq_interval(M,B)==(T/2)**2,'stationary squares')
    # Normalized interval volume (24/pi)*V=d^4, in flat four-dimensional geometry.
    require(s1*s1==s2*s2==(T*r/2)**4,'normalized volume')
    require(s1*s1/((T/2)**4)==r**4,'volume ratio')
    checks+=1
# Exact one-day traveler: x^2=(T^2-1)/4; algebraic x is positive square root.
x2=(T*T-1)/4
require(x2>=0 and (T/2)**2-x2==Q(1,4),'one-day trajectory')
require((T*T-1)/T**2<1,'subluminal speed square')
require(T**4==2847612437150625,'20 Julian year volume ratio')
print('PYTHON :=',sys.version.split()[0])
print('RATIONAL_TRAJECTORIES :=',checks)
print('THREE_EVENT_ORDER := CHAIN_IN_ALL_CASES')
print('EXACT_ONE_DAY_TRAVELER := PASS')
print('STATIONARY_DAYS :=',T)
print('TRAVELER_DAYS := 1')
print('SEGMENT_VOLUME_RATIO :=',T**4)
print('COMPUTATION := PASS_EXACT_RATIONAL')
print('LEAN := NOT_RUN')
print('INTRINSIC_PATH_SELECTION := OPEN')
