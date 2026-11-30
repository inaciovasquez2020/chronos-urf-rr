from itertools import combinations, product
from fractions import Fraction as F
from collections import defaultdict
from time import monotonic
start=monotonic()
# Gaussian rational arithmetic via pairs
add=lambda a,b:(a[0]+b[0],a[1]+b[1])
mul=lambda a,b:(a[0]*b[0]-a[1]*b[1],a[0]*b[1]+a[1]*b[0])
def power(a,k):
 r=(F(1),F(0))
 for _ in range(k):r=mul(r,a)
 return r
p=(F(1,2),F(1,2)); q=(F(1,2),-F(1,2))
for n in range(3,7):
 edges=list(combinations(range(n),2)); triples=list(combinations(range(n),3)); counts=defaultdict(int); valid=equal=0
 for mask in range(1<<len(edges)):
  if monotonic()-start>25:raise SystemExit('INCOMPLETE: time guard')
  E={e for i,e in enumerate(edges) if mask>>i&1}
  if any((a,b) in E and (b,c) in E and (a,c) not in E for a,b,c in triples):continue
  valid+=1
  T=sum((a,b) in E and (b,c) in E for a,b,c in triples)
  sizes=[sum((a,b) in E and (b,c) in E for b in range(a+1,c)) for a,c in E]
  B=max(sizes,default=0); assert T==sum(sizes) and T<=B*len(E)
  assert F(T,len(triples))<=F(3*B,n-2)*F(len(E),len(edges))
  equal+=T==B*len(E)
 print('POSET',n,valid,'EQUALITY',equal)
# independent enumeration of all DAG edge subsets, compare closure amplitudes to cover formula
for n in range(1,6):
 edges=list(combinations(range(n),2)); weights=defaultdict(lambda:(F(0),F(0))); m=len(edges)
 for mask in range(1<<m):
  E={e for i,e in enumerate(edges) if mask>>i&1}; C=set(E)
  for b in range(n):
   for a in range(b):
    for c in range(b+1,n):
     if (a,b) in C and (b,c) in C:C.add((a,c))
  key=frozenset(C); weights[key]=add(weights[key],mul(power(p,len(E)),power(q,m-len(E))))
 total=(F(0),F(0)); diag=F(0)
 for C,w in weights.items():
  links=sum(not any((a,b) in C and (b,c) in C for b in range(a+1,c)) for a,c in C)
  assert w==mul(power(p,links),power(q,m-len(C)))
  total=add(total,w); diag+=w[0]**2+w[1]**2
 assert total==(1,0)
 print('AMPLITUDE',n,len(weights),'DIAGONAL_SUM',diag)
print('PASS_EXACT_BOUNDED')
