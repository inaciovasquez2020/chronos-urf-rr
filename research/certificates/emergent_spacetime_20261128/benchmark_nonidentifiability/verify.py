#!/usr/bin/env python3
"""Exact finite-type mixture witness. No geometry input, no continuum simulation."""
from collections import Counter
from fractions import Fraction as Q
from itertools import product, combinations, combinations_with_replacement, permutations
from math import factorial, prod
from time import monotonic
start=monotonic()
S=[((0,1),1,Q(52347497,1640685375)),
   ((0,1,3),3,Q(162,6125)),
   ((0,0,0,1),20,Q(270608000,1010662191)),
   ((0,0,1,3),2,Q(19857135112,126332773875)),
   ((0,0,1,7),6,Q(3277551664,14036974875)),
   ((0,1,1,7),6,Q(273600296,2807394975)),
   ((0,1,3,7),8,Q(2048,11025))]

def require(condition, message):
    if not condition: raise SystemExit('FAIL: '+message)

def edges(P,t):
    return {(i,j) for i in range(len(t)) for j in range(len(t)) if (P[t[j]]>>t[i])&1}

def features(e,k):
    if k==2: return (int(bool(e)),)
    if k==3: return (int(len(e)==3),int(len(e)==2))
    inc=Counter(j for i,j in e); out=Counter(i for i,j in e)
    return (int(len(e)==6),sum(v==3 for v in inc.values())+sum(v==3 for v in out.values()),sum((inc[i],out[i]) in ((2,1),(1,2)) for i in range(k)))

def direct(P,k):
    L=[features(edges(P,t),k) for t in product(range(len(P)),repeat=k)]
    return tuple(Q(sum(col),len(L)) for col in zip(*L))

def independent(P,k):
    # Multiset enumeration with exact multinomial multiplicity. All features are permutation invariant.
    totals=[0]*{2:1,3:2,4:3}[k]
    for t in combinations_with_replacement(range(len(P)),k):
        m=factorial(k)//prod(factorial(a) for a in Counter(t).values())
        es={(i,j) for i,j in combinations(range(k),2) if P[t[j]]>>t[i]&1}
        f=features(es,k)
        for j,a in enumerate(f): totals[j]+=m*a
    return tuple(Q(a,len(P)**k) for a in totals)

def partitions(n):
    if n==0: yield []; return
    for p in partitions(n-1):
        yield p+[[n-1]]
        for i in range(len(p)): yield p[:i]+[p[i]+[n-1]]+p[i+1:]

def prefix(e):
    l=[p for p in permutations(range(4)) if all(p.index(i)<p.index(j) for i,j in e)]
    return Q(sum((p[0],p[1]) in e for p in l),len(l))

require(sum(w for _,_,w in S)==1 and all(w>0 for _,_,w in S),'mixture normalization')
vec=[Q(0)]*6; p42=Q(0); direct_count=0; partition_count=0
for P,r,w in S:
    require(all(P[j] < 1<<j for j in range(len(P))),'irreflexive natural order')
    require(all(not (P[j]>>i&1) or P[i]&P[j]==P[i] for j in range(len(P)) for i in range(j)),'transitivity')
    require(len(P)<=4 and r>=1,'height cap')
    pos=0
    for k in (2,3,4):
        a=direct(P,k); b=independent(P,k)
        require(a==b,'independent local enumeration'); direct_count+=len(P)**k
        # Every counted configuration is connected, so all samples must choose the same component.
        for x in a:
            vec[pos]+=w*x/r**(k-1); pos+=1
    # Independent four-sample calculation on all component-equality partitions (15 partitions).
    # Counts actual full four-event order statistic, not just connected features.
    total=Q(0); sym=Q(0); v4=[Q(0)]*3
    for part in partitions(4):
        wt=Q(prod(r-i for i in range(len(part))),r**4*len(P)**4)
        if not wt: continue
        for t in product(range(len(P)),repeat=4):
            es={(i,j) for block in part for i in block for j in block if P[t[j]]>>t[i]&1}
            total+=wt; partition_count+=1
            sym+=wt*(prefix(es)+prefix({(j,i) for i,j in es}))/2
            for j,f in enumerate(features(es,4)): v4[j]+=wt*f
    require(total==1,'component partition normalization')
    require(tuple(v4)==tuple(x/r**3 for x in direct(P,4)),'component partition vs connected scaling')
    p42+=w*sym
    print('TEMPLATE :=',P,'COPIES :=',r,'WEIGHT :=',w)
    require(monotonic()-start<30,'INCOMPLETE: time guard')
expected=(Q(1,10),Q(1,350),Q(18,350),Q(1,29400),Q(2,84),Q(2,2940))
require(tuple(vec)==expected,'exact connected target moments')
p,c3,f3,c4,ext,ctr=vec
single=3*p-3*c3-2*f3; anti=1-single-c3-f3
require((anti,single,f3/2,c3)==(Q(53,70),Q(33,175),Q(9,350),Q(1,350)),'full triple law')
require(p42==Q(102683450539,1237545540000),'prefix statistic')
# In 4D flat diamonds E[J^s]=6/((s+1)(2s+1)(2s+2)(2s+3)).
chain=Q(1)
for k in range(2,6):
    s=k-1; J=Q(6,(s+1)*(2*s+1)*(2*s+2)*(2*s+3))
    chain*=k*J
    if k==2: require(chain==p,'continuum pair moment')
    if k==3: require(chain==c3,'continuum triple chain')
    if k==4: require(chain==c4,'continuum four chain')
require(chain==Q(1,4851000),'five chain gap')
print('DIRECT_LOCAL_TUPLES :=',direct_count)
print('INDEPENDENT_COMPONENT_PARTITION_CASES :=',partition_count)
print('PAIR :=',p)
print('TRIPLE_A_E_V_LAMBDA_C :=',anti,single,f3/2,f3/2,c3)
print('FOUR_CHAIN :=',c4,'LEAST_GREATEST_EACH :=',ext/2,'CENTER_EACH :=',ctr/2)
print('FOUR_PREFIX_COMPARABILITY :=',p42)
print('FIVE_CHAIN_MODEL := 0; MINKOWSKI :=',chain)
print('HEIGHT_BOUND := 4')
print('COMPUTATION := PASS_EXACT_RATIONAL')
print('LEAN := NOT_RUN')
