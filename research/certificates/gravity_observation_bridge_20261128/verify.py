#!/usr/bin/env python3
"""Exact finite-dimensional check; no GR or continuum proof claimed."""
from fractions import Fraction as Q
from itertools import combinations
from time import monotonic
start=monotonic()
pairs=list(combinations(range(3),2))
e=[tuple(Q(i==j) for j in range(3)) for i in range(3)]
n=[tuple(s*v for v in u) for u in e for s in (1,-1)]
n += [tuple((3*e[i][k]+4*e[j][k])/5 for k in range(3)) for i,j in pairs]

def require(b,msg):
    if not b: raise SystemExit('FAIL: '+msg)

def eye(k): return [[Q(i==j) for j in range(k)] for i in range(k)]
def mm(A,B): return [[sum((a*b for a,b in zip(row,col)),Q(0)) for col in zip(*B)] for row in A]
def rank(A):
    A=[row[:] for row in A]; r=0
    for j in range(len(A[0])):
        p=next((i for i in range(r,len(A)) if A[i][j]),None)
        if p is None: continue
        A[r],A[p]=A[p],A[r]; f=A[r][j]; A[r]=[a/f for a in A[r]]
        for i in range(r+1,len(A)):
            f=A[i][j]; A[i]=[a-f*b for a,b in zip(A[i],A[r])]
        r+=1
    return r

def inverse(A):
    k=len(A); M=[row+unit for row,unit in zip(A,eye(k))]
    for j in range(k):
        p=next((i for i in range(j,k) if M[i][j]),None)
        require(p is not None,'invertibility')
        M[j],M[p]=M[p],M[j]; f=M[j][j]; M[j]=[a/f for a in M[j]]
        for i in range(k):
            if i!=j:
                f=M[i][j]; M[i]=[a-f*b for a,b in zip(M[i],M[j])]
    return [row[k:] for row in M]

def audit(a,b):
    A=[[b*b*v*v for v in u]+[2*a*b*v for v in u]+[2*b*b*u[i]*u[j] for i,j in pairs] for u in n]
    B=inverse(A)
    require(mm(A,B)==mm(B,A)==eye(9),'two-sided inverse')
    require(rank(A)==9,'rank')
    require(all(rank(A[:i]+A[i+1:])==8 for i in range(9)),'row deletion')
    norms=[sum(map(abs,row)) for row in B]; K=max(norms)
    s=[Q(1 if x>=0 else -1) for x in B[norms.index(K)]]
    require(max(abs(row[0]) for row in mm(B,[[x] for x in s]))==K,'sharpness')
    # Minkowski test-field T=diag(1/2,1/2,1/2,1/2), kappa=1.
    # Ric=0 gives quotient W_i=-1, all off-diagonals zero.
    require(mm(A,[[Q(-1)]]*3+[[Q(0)]]*6)==[[-b*b]]*9,'conserved scalar counterexample residual')
    return K

require(len(n)==9 and all(sum(x*x for x in u)==1 for u in n),'unit directions')
a,b=Q(5,3),Q(4,3)
require(-a*a+b*b==-1,'unit timelike')
kt=audit(a,b); kn=audit(Q(1),Q(1))
require(kt==Q(45,32),'timelike sharp constant'); require(kn==Q(5,2),'null sharp constant')
require(monotonic()-start<=5,'time guard')
print('DIRECTIONS := 9')
print('TIMELIKE_RANK := 9')
print('NULL_RANK := 9')
print('ROW_DELETION_RANK := 8 (all 18 checks)')
print('TWO_SIDED_INVERSES := PASS')
print('TIMELIKE_SHARP_LINF :=',kt)
print('NULL_SHARP_LINF :=',kn)
print('SCALAR_TEST_FIELD_RESIDUAL := PASS')
print('COMPUTATION := PASS_EXACT_RATIONAL')
print('LEAN := NOT_RUN')
print('INTRINSIC_EVENT_MATTER_DYNAMICS := OPEN')
