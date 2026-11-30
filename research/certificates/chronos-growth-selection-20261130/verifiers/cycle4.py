from fractions import Fraction as F
from itertools import combinations
from math import factorial, comb
from time import monotonic
start=monotonic()
def guard():
    if monotonic()-start>15: raise SystemExit('INCOMPLETE: time guard')
checks=0
# Exhaustive adaptive edge law: conditional edge chance <= b_j; correlation within each birth allowed.
for n in range(2,7):
    edges=list(combinations(range(n),2)); states={():F(1)}
    for j in range(1,n):
        nxt={}
        for hist,w in states.items():
            # Pick one or two parents (each inclusion <= 2/j); mixture depends on past.
            k=min(j,1+sum(bin(x).count("1") for x in hist)%2)
            for S in combinations(range(j),k):
                mask=sum(1<<i for i in S); nxt[hist+(mask,)]=w/comb(j,k)
        states=nxt
    assert sum(states.values())==1;checks+=1
    A=sum((min(F(1),F(2,j)) for j in range(1,n)),F(0))
    ex=[F(0)]*n;tail=[F(0)]*n
    for hist,w in states.items():
        guard(); prev=(0,)+hist; path=[[1]+[0]*(n-1) for _ in range(n)]
        for j in range(1,n):
            for i in range(j):
                if prev[j]>>i&1:
                    for l in range(1,n):path[j][l]+=path[i][l-1]
        h=max(l for row in path for l,v in enumerate(row) if v)+1
        for l in range(1,n):
            ex[l]+=w*sum(row[l] for row in path);tail[l]+=w*(h>=l+1)
        # independent direct enumeration
        for l in range(1,n):
            direct=sum(all(prev[b]>>a&1 for a,b in zip(seq,seq[1:])) for seq in combinations(range(n),l+1))
            assert direct==sum(row[l] for row in path);checks+=1
    for l in range(1,n):
        assert tail[l]<=ex[l]<=n*A**l/factorial(l);checks+=2
    print('ADAPTIVE',n,'histories',len(states))
# Equal-size sectors, layer sizes j^3. Counts via independent elementary symmetric sums.
for r in (1,2,3,5,10,20,50,100):
    guard();sizes=[j**3 for j in range(1,r+1)];m=sum(sizes);n=10*m
    E=sum(a*b for a,b in combinations(sizes,2));T=sum(a*b*c for a,b,c in combinations(sizes,3))
    S2=sum(a*a for a in sizes);S3=sum(a*a*a for a in sizes)
    assert m==(r*(r+1)//2)**2;assert 2*E==m*m-S2;assert 6*T==m**3-3*m*S2+2*S3;checks+=3
    p=F(10*E,comb(n,2));q=F(10*T,comb(n,3))
    assert 0<=p<=F(1,10) and 0<=q<=F(1,100);checks+=2
    print('LAYER',r,'n',n,'height',r,'p',str(p),'q',str(q))
print('EXACT_ASSERTIONS',checks,'PASS')
