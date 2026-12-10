"""Exact audit of a duality-symmetrized four-poset identity and all rational motif inputs.
No Lean claims. SymPy used for exact polynomial coefficient extraction only.
"""
from fractions import Fraction as Q
from itertools import combinations, permutations, product
from math import factorial
import sys
import sympy as S
assert __debug__
print('Python',sys.version.split()[0],'SymPy',S.__version__)
V=range(4); PERMS=list(permutations(V)); PAIRS=list(combinations(V,2))
N={(0,1),(2,1),(2,3)}; C={(0,3),(1,2),(2,3)}
D={(3,0),(3,1),(0,2),(1,2)}; B={(0,2),(0,3),(1,2),(1,3)}
def dual(E): return {(b,a) for a,b in E}
def canon(E): return min(tuple(sorted((p[a],p[b]) for a,b in E)) for p in PERMS)
def motif(E,M): return Q(sum(all((p[a],p[b]) in E for a,b in M) for p in PERMS),24)
def prefix(E):
    ex=[p for p in PERMS if all(p.index(a)<p.index(b) for a,b in E)]
    return Q(sum((p[0],p[1]) in E for p in ex),len(ex))
def features(E):
    ins=[sum(b==x for a,b in E) for x in V]; outs=[sum(a==x for a,b in E) for x in V]
    return [len(E),sum(n*(n-1)//2 for n in ins+outs),sum(a*b for a,b in zip(ins,outs)),sum(n==3 for n in ins+outs),sum((a,b) in ((1,2),(2,1)) for a,b in zip(ins,outs)),int(len(E)==6),motif(E,N),(motif(E,C)+motif(E,dual(C)))/2,motif(E,D),motif(E,B)]
weights=[Q(1,6),Q(-1,12),Q(1,6),Q(1,4),Q(-11,60),Q(2,15),Q(-16,5),Q(12,5),Q(-6,5),Q(6,5)]
classes=set(); count=0
for ss in product(range(3),repeat=6):
    E={(a,b) if s==1 else (b,a) for (a,b),s in zip(PAIRS,ss) if s}
    if any((a,c) not in E for a,b in E for bb,c in E if b==bb): continue
    count+=1; classes.add(canon(E))
    assert (prefix(E)+prefix(dual(E)))/2==sum(w*x for w,x in zip(weights,features(E)))
assert (count,len(classes))==(219,16)
print('CANDIDATE_ASSIGNMENTS := 729; LABELED :=',count,'; CLASSES :=',len(classes))
print('SYMMETRIZED_IDENTITY := PASS (every labeled order)')
# Independent beta mixed-moment formula from 12(b-a)^2 density.
def beta(a,b): return Q(factorial(a-1)*factorial(b-1),factorial(a+b-1))
def moment(r,s):
    a,b=2*r+1,2*s+1
    return 12*a*b*beta(a,b)**2/Q((a+b)**2*(a+b+1))
assert [moment(r,s) for r,s in [(1,0),(2,0),(3,0),(1,1),(2,1)]]==[Q(1,20),Q(1,105),Q(1,336),Q(1,2100),Q(1,35280)]
# N-motif: exact polynomial simplex integrations in ordered null coordinates.
a,b,c,d=S.symbols('a b c d')
F=(1-a)**2*(1-b)**2*c**2*d**2
Pfull=F*(b-a)**2*(d-c)**2
Ppart=F*(b-a)*(d-c)*(c-a)*(d-b)
def simplex(p, order):
    res=Q(0)
    for ex,coef in S.Poly(p,*order).terms():
        den=1; cum=0
        for i,k in enumerate(ex,1): cum+=k; den*=cum+i
        res+=Q(int(coef.p),int(coef.q))/den
    return res
I= simplex(Pfull,(a,b,c,d)); II=simplex(Ppart,(a,c,b,d))
assert (I,II)==(Q(29663,5189184000),Q(266113,72648576000))
Nval=144*(I+II); assert Nval==Q(953,705600)
# Exact expected features by IID and time-reversal symmetry.
expected=[12*moment(1,0),24*moment(2,0),24*moment(1,1),8*moment(3,0),24*moment(2,1),24*moment(3,0)*moment(1,1),Nval,moment(3,0)*moment(1,0),moment(3,0)*moment(2,0)]
assert expected==[Q(3,5),Q(8,35),Q(2,175),Q(1,42),Q(1,1470),Q(1,29400),Q(953,705600),Q(1,6720),Q(1,35280)]
base=sum(w*x for w,x in zip(weights,expected));assert base==Q(3557,42000)
comp=2*moment(1,2);assert comp==Q(1,17640)
# J = a*pi^2 + b; use exact rational coefficient pairs.
J=(Q(80,21),Q(-3316139,88200))
p=(weights[-1]*J[0],base+weights[-1]*(J[1]+comp))
assert p==(Q(32,7),Q(-13239637,294000))
print('MIXED_MOMENTS := PASS; N_SIMPLEX :=',I,II)
print('EXPECTED_FEATURES :=',', '.join(map(str,expected)))
print('COMPARABLE :=',comp,'; BASE :=',base)
print('P42_COEFFICIENTS :=',p[0],p[1]); print('MOTIF_ARITHMETIC := PASS; LEAN := NOT_RUN')
