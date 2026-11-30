#!/usr/bin/env python3
"""Exact bounded audit. No floating-point mathematical predicates."""
from fractions import Fraction as F
from itertools import combinations, product
from functools import lru_cache
from math import comb, factorial
from time import monotonic

start = monotonic()
checks = 0

def check(test):
    global checks
    if monotonic()-start > 30:
        raise SystemExit('INCOMPLETE: time guard')
    assert test
    checks += 1

def moments(x):
    v = [(1-x)/21]*21+[x]
    s = [sum((a**k for a in v), F(0)) for k in range(5)]
    c = F(2,5)-2*s[2]
    p = s[2]/2+c/4
    q = s[3]/4+(c+c*c)*s[2]/8
    q4 = s[4]/8+(c+c**3)*s[3]/16+c*c*s[2]**2/16
    return p,q,q4,c

lo,hi=F(0),F(1,22)
check(moments(lo)[1]==F(2717,926100))
check(moments(hi)[1]==F(1499,532400))
check(moments(lo)[1]>F(1,350)>moments(hi)[1])
# Lower bound on derivative of (c+c^2)*S2 as a function of S2.
check(F(32,105)-F(2,21)*(1+2*F(17,55))>0)
q4lb=F(1,8*22**3)+F(32,105)/ (16*22**2)
check(q4lb==F(457,8944320))
check(q4lb-F(1,29400)==F(5347,313051200))
for _ in range(80):
    mid=(lo+hi)/2
    p,q,q4,c=moments(mid)
    check(p==F(1,10))
    check(F(32,105)<=c<=F(17,55))
    check(q4>=q4lb)
    if q>F(1,350): lo=mid
    else: hi=mid
    check(moments(lo)[1]>=F(1,350)>=moments(hi)[1])
check(0<lo<hi<F(1,22))
print('ROOT_BRACKET :=',str(lo),str(hi))
print('OVERLAP_BRACKET :=',str(moments(lo)[3]),str(moments(hi)[3]))
print('FOUR_CHAIN_GAP_LOWER :=',q4lb-F(1,29400))
print('CALIBRATION_CHECKS :=',checks)

# Independent finite-rank model: direct subset chain count vs aggregated formula.
# Four streams; weights rational; all A->B comparisons have a common threshold.
base=checks
w=[F(1,10),F(2,5),F(1,5),F(3,10)]
for m in [3,4,5]:
  for c in [F(1,4),F(2,5),F(3,4)]:
    V=list(product(range(4),range(1,m+1)))
    def rel(a,b):
        return (a[0]==b[0] and a[1]<b[1]) or (a[0]<2<=b[0] and a[1]<c*b[1])
    for k in [2,3,4]:
      direct=F(0)
      for subset in combinations(V,k):
        if all(rel(a,b) or rel(b,a) for a,b in combinations(subset,2)):
          wt=F(1)
          for i,_ in subset: wt*=w[i]/m
          direct+=wt
      aggregated=sum((F(comb(m,k))* (wi/m)**k for wi in w),F(0))
      limit=sum((wi**k for wi in w),F(0))
      for i in range(2):
        for j in range(2,4):
          for a in range(1,k):
            b=k-a
            count=sum(comb(sum(r<c*t for r in range(1,m+1)),a)*comb(m-t,b-1) for t in range(1,m+1))
            aggregated+=count*(w[i]/m)**a*(w[j]/m)**b
            limit+=c**a*w[i]**a*w[j]**b
      check(direct==aggregated)
      # Couple iid continuous rank U to ceil(m U)/m. A pair can change only
      # by same-stream grid collision or within (1+c)/m of a cross boundary.
      check(abs(factorial(k)*direct-limit)<=comb(k,2)*2*(1+c)/m)
print('FINITE_RANK_CHECKS :=',checks-base)

# Finite-horizon conditioning audit. This verifies the finite analog of
# the count-state survival transform; it does not compute infinite survival.
base=checks
H=8
weights=(1,2,3,4)
@lru_cache(None)
def layer(rank):
    h=1
    while (h*(h+1)//2)**2<rank: h+=1
    return h

def nextstate(state,i):
    out=list(state);out[i]+=1
    if i>=2:
        h=layer(out[i]); t=max(0,h-1)
        required=(t*(t+1)//2)**2
        if any(state[a]<required for a in range(2)): return None
    return tuple(out)

@lru_cache(None)
def survival(state):
    if sum(state)==H: return 1
    return sum(weights[i]*survival(ns) for i in range(4) if (ns:=nextstate(state,i)) is not None)

def word_state(word):
    state=(0,0,0,0)
    for i in word:
        state=nextstate(state,i)
        if state is None:return None
    return state

def event_list(word):
    counts=[0]*4;out=[]
    for i in word:
        counts[i]+=1;out.append((i,layer(counts[i])))
    return out

def rel(a,b):
    return (a[0]==b[0] and a[1]<b[1]) or (a[0]<2<=b[0] and a[1]<=b[1]-1)

def word_weight(word):
    p=1
    for i in word:p*=weights[i]
    return p

root=(0,0,0,0);Z=survival(root)
check(Z>0)
words=[((),root,1)]
words_checked=0;swaps=0
for n in range(H+1):
    check(sum(wt*survival(s) for _,s,wt in words)==Z)
    following=[]
    for word,state,wt in words:
        words_checked+=1
        if words_checked>100_000: raise SystemExit('INCOMPLETE: word guard')
        ev=event_list(word)
        # Every legal adjacent swap of incomparable events must produce the
        # relabeled order, preserve terminal counts and preserve prefix mass.
        for j in range(n-1):
            if rel(ev[j],ev[j+1]) or rel(ev[j+1],ev[j]):continue
            swap=word[:j]+(word[j+1],word[j])+word[j+2:]
            check(word_state(swap)==state)
            evswap=event_list(swap)
            perm=list(range(n));perm[j],perm[j+1]=perm[j+1],perm[j]
            check(all(rel(evswap[a],evswap[b])==rel(ev[perm[a]],ev[perm[b]]) for a,b in combinations(range(n),2)))
            check(word_weight(swap)*survival(state)==wt*survival(state))
            swaps+=1
        if n<H:
            children=[(word+(i,),ns,wt*weights[i]) for i in range(4) if (ns:=nextstate(state,i)) is not None]
            check(sum(w*survival(s) for _,s,w in children)==wt*survival(state))
            following.extend(children)
    words=following
print('FINITE_HORIZON :=',H)
print('LEGAL_PREFIX_WORDS :=',words_checked)
print('ADJACENT_COVARIANCE_SWAPS :=',swaps)
print('FINITE_SURVIVAL_WEIGHT :=',Z,'/',10**H)
print('FINITE_CONDITIONING_CHECKS :=',checks-base)

# Reference chain decay; exact witness for any positive-weight chain sector.
base=checks
q=F(1)
for k in range(2,8):
    q*=F(6,(2*k-1)*(2*k)*(2*k+1))
    if k==2:check(q==F(1,10))
    if k==3:check(q==F(1,350))
    if k==4:check(q==F(1,29400))
check(q==F(1,631260630000))
check(q<F(1,44)**7)
print('REFERENCE_SEVEN_CHAIN :=',q)
print('MAX_STREAM_SEVEN_CHAIN_LOWER :=',F(1,44)**7)
print('REFERENCE_CHECKS :=',checks-base)
# Explicit positive-probability infinite survival bound (paper Hoeffding step).
check(lo/2>F(1,200))
check(F(3,4)>F(17,55)*F(5,4))
check(F(88*320001,2**31)<F(1,2))
print('EXPLICIT_DELAY_BIRTHS :=',10_000_000)
print('SURVIVAL_FAILURE_BOUND_UPPER :=',F(88*320001,2**31))
print('EXACT_ASSERTIONS :=',checks)
print('RESULT := PASS_EXACT_BOUNDED')
print('INFINITE_THEOREMS := PAPER_PROOFS_NOT_COMPUTATION')
print('LEAN := NOT_RUN')
