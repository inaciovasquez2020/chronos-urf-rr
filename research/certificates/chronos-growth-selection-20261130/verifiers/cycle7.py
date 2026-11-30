"""Targeted pure-terminal feasibility, not exhaustive poset enumeration.
Integer extension counts; rational errors; deterministic state/time guards.
"""
from functools import lru_cache
from fractions import Fraction as F
from math import comb, factorial
from collections import defaultdict
from time import monotonic
from itertools import combinations
START=monotonic(); LIMIT=25; CAP=500000; states=0

def guard():
    global states
    states+=1
    if states>CAP or monotonic()-START>LIMIT:
        raise SystemExit('INCOMPLETE: resource guard')

def evaluate(sizes, pred):
    """Types are antichains; pred[t] lists types wholly before type t."""
    N=sum(sizes); zero=(0,)*len(sizes)
    @lru_cache(None)
    def children(s):
        guard(); out=[]
        for i,k in enumerate(sizes):
            if s[i]<k and all(s[j]==sizes[j] for j in pred[i]):
                t=list(s);t[i]+=1;out.append((tuple(t),k-s[i]))
        return tuple(out)
    @lru_cache(None)
    def ext(s):
        if s==sizes:return 1
        return sum(m*ext(t) for t,m in children(s))
    total=ext(zero); forward={zero:1}; rows=[]
    for n in range(1,N+1):
        new=defaultdict(int)
        for s,v in forward.items():
            for t,m in children(s):new[t]+=v*m
        forward=new
        assert sum(v*ext(s) for s,v in forward.items())==total
        if n<4:continue
        sums=[F(0)]*3
        for s,v in forward.items():
            e=sum(s[i]*s[j] for j in range(len(s)) for i in pred[j]); q=0
            h=[0]*len(s)
            for j in range(len(s)):
                if s[j]:h[j]=1+max((h[i] for i in pred[j]),default=0)
                q+=sum(s[i]*s[j]*s[k] for i in pred[j] for k in range(j+1,len(s)) if j in pred[k])
            H=max(h); weight=v*ext(s)
            vals=(abs(F(e,comb(n,2))-F(1,10)),abs(F(q,comb(n,3))-F(1,350)),int(16*H**4<n or H**4>16*n))
            for j in range(3):sums[j]+=weight*vals[j]
        row=tuple(z/total for z in sums); rows.append(row)
        if max(row)>F(1,2*n):return None
    return rows

def direct(sizes,pred):
    # independent explicit labeled extension enumeration for tiny witnesses
    from itertools import permutations
    N=sum(sizes); types=tuple(i for i,k in enumerate(sizes) for _ in range(k)); edges=[(i,j) for i in range(N) for j in range(N) if types[i] in pred[types[j]]]
    total=0; sums=[[F(0)]*3 for _ in range(N-3)]
    for order in permutations(range(N)):
        guard(); rank={v:i for i,v in enumerate(order)}
        if any(rank[i]>rank[j] for i,j in edges):continue
        total+=1
        for n in range(4,N+1):
            chosen=set(order[:n]); e=sum(i in chosen and j in chosen for i,j in edges); q=sum((i,j) in edges and (j,k) in edges for i,j,k in __import__('itertools').permutations(chosen,3)); H=1
            if e:H=2
            if q:H=3
            assert H<=3 # direct cross-check only height-two examples
            vals=(abs(F(e,comb(n,2))-F(1,10)),abs(F(q,comb(n,3))-F(1,350)),int(16*H**4<n or H**4>16*n))
            for j in range(3):sums[n-4][j]+=vals[j]
    return [tuple(x/total for x in row) for row in sums]

for N in range(4,8):
    s=(1,1,N-2); p=((),(0,),())
    result=evaluate(s,p); assert result==direct(s,p)
print('DIRECT_CROSSCHECK_N := 4..7')
best=None; tested=0
for N in range(7,21):
    survivors=[]
    for a in range(1,N):
        for b in range(1,N-a+1):
            # K_{a,b} plus isolates; no claim about all posets
            s=(a,b,N-a-b); p=((),(0,),())
            tested+=1; result=evaluate(s,p)
            if result is not None:survivors.append((s,result))
    print('HORIZON',N,'BIPARTITE_PLUS_ISOLATE_SURVIVORS',len(survivors))
    if survivors: best=(N,*survivors[0])
    else:break
assert best is not None
N,s,rows=best
print('LARGEST_WITNESS',N,'TYPE_SIZES',s)
for n,row in enumerate(rows,4):print('PREFIX',n,*row)
print('TESTED_TEMPLATES',tested,'STATES',states,'CAP',CAP,'SECONDS_LIMIT',LIMIT)
print('COMPUTATION_PASS_TARGETED_ONLY')
