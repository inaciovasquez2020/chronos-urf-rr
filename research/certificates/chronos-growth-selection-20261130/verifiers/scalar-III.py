from fractions import Fraction as F
from math import comb
from itertools import combinations

def add(x,y): return (x[0]+y[0],x[1]+y[1])
def mul(x,y): return (x[0]*y[0]-x[1]*y[1],x[0]*y[1]+x[1]*y[0])
def scale(k,x): return (k*x[0],k*x[1])
def norm(x): return x[0]**2+x[1]**2
def sm(xs): return sum((x[0] for x in xs),F(0)),sum((x[1] for x in xs),F(0))
def residual(t,r,m):
    return norm(sm([scale(comb(r,l),t[m+l]) for l in range(r+1)]))-sum(comb(r,l)*norm(t[m+l]) for l in range(r+1))
def star_delta(t,r,j):
    # Independently group all subsets by closure in a star and j isolated vertices.
    n=r+1+j; groups={}
    for mask in range(1<<n):
        closure=mask | ((1<<r)-1 if mask & (1<<r) else 0)
        groups.setdefault(closure,[]).append(t[bin(mask).count("1")])
    return sum(norm(sm(v)) for v in groups.values())-sum(comb(n,k)*norm(t[k]) for k in range(n+1))
checks=0
for y in [F(-2),F(-1,3),F(0),F(1,7),F(1),F(3)]:
    t=[(F(1),F(0))]
    for k in range(10): t.append(mul(t[-1],(F(0),y)))
    for n in range(1,10):
        assert norm(sm([scale(comb(n,k),t[k]) for k in range(n+1)]))==sum(comb(n,k)*norm(t[k]) for k in range(n+1));checks+=1
    for r in range(1,5):
        for j in range(5):
            assert star_delta(t,r,j)==sum(comb(j,k)*residual(t,r,k+1) for k in range(j+1))==0;checks+=1
for seed in range(12):
    t=[(F(1),F(0))]+[(F((seed+3*k)%7-3),F((seed*k+2)%5-2)) for k in range(1,10)]
    for r in range(1,5):
        for j in range(5):
            assert star_delta(t,r,j)==sum(comb(j,k)*residual(t,r,k+1) for k in range(j+1));checks+=1
print('EXACT_RATIONAL_ASSERTIONS',checks)
print('PASS_EXACT_BOUNDED')
