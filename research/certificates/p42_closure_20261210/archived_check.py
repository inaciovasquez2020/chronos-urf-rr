"""Independent exact audit. Python 3, SymPy. Run with assertions enabled."""
from itertools import combinations, permutations, product
from sys import version
import sympy as S
from sympy import Rational as Q

assert __debug__
print("Python", version.split()[0], "SymPy", S.__version__, "deterministic; no random seed")
s,d,u,v,r,w,l,m = S.symbols("s d u v r w l m", real=True)
for a,b in [(s,d),(u,v)]:
    inverse = S.Matrix([(a+b)/2,(a-b)/2])
    assert abs(inverse.jacobian([a,b]).det()) == Q(1,2)
# Exact equivalence on the integer lattice, including all equality cases.
n = 0
for s0,d0,e,u0,v0 in product(range(8),range(-5,6),range(5),range(-1,8),range(-5,6)):
    physical = (0<u0+v0<s0+d0 and 0<u0-v0<s0-d0 and abs(v0)<e<u0 and abs(d0)<e)
    transformed = (abs(d0)<e and abs(v0)<e<u0<s0-abs(v0-d0))
    assert physical == transformed
    n+=1
print("domain boundary cases",n)
# r = exp(-eta), v = exp(d). Integrate tails as exponential monomials.
ch = (1/r+r)/2
sh = (1/r-r)/2
cd = (v+1/v)/2
def tail(k):
    return r**(8-k)/(8-k)
U=(tail(1)+tail(-1))/2
V=tail(0)
# Integral of exp(-8 abs(t-d)+k*t), split at d, finite end points.
def convolution(k):
    return (v**k-r**(8+k)/v**8)/(8+k)+(v**k-r**(8-k)*v**8)/(8-k)
B0=convolution(0)
B1=(convolution(-1)+convolution(1))/2
assert S.cancel(U-r**8*(8*ch+sh)/63)==0
assert S.cancel(B0-(1-r**8*(v**8+v**(-8))/2)/4)==0
assert S.cancel(B1-16*cd/63+r**8*(v**8+v**(-8))*(8*ch+sh)/63)==0
K=S.factor((U*B0-V*B1)/32)
assert S.cancel(K-r**8*(8*(ch-cd)+sh)/8064)==0
assert Q(96**2,4*8064)==Q(2,7)
A=sh+2*(ch-cd)
poly=S.expand(A**2*(4*A-3*sh))
assert len(poly.args)==16
total=0
for term in poly.args:
    k=term.as_powers_dict().get(v,0)
    moment=(r**(-k)-r**k)/k if k else -2*l
    total+=term/v**k*moment
L=243+1143*w+513*w**2+21*w**3
C=-374-162*w+486*w**2+50*w**3
assert S.expand(12*r**3*total-(C-L*l).subs(w,r**2))==0
D=-374-536*w-50*w**2
assert S.expand(C-(1-w)*D)==0
assert S.cancel(Q(2,7)*r**12/sh/(12*r**3)/(2*r**2)-(w**4/(42*(1-w))).subs(w,r**2))==0
assert S.limit(w**4*(C-L*S.log(w)/2)/(1-w),w,0,dir='+')==0
assert S.limit(w**4*(C-L*S.log(w)/2)/(1-w),w,1)==D.subs(w,1)+L.subs(w,1)/2
P=S.symbols('pi_squared')
J=S.integrate(w**4*D,(w,0,1))/42+sum(L.coeff(w,i)*(P/6-S.harmonic(i+4,2))/84 for i in range(4))
assert J==80*P/21-Q(3316139,88200)
# Fold time across 1/2 and integrate the physical radial polynomial independently.
t,h=S.symbols("t h")
past=(t*t-h*h)**2
future=past.subs(t,1-t)
def radial(expr):
    f=S.Poly(S.expand(96*h**2*(expr+expr.subs(t,1-t))),h,t)
    return sum(c*Q(1,2)**(a+b+2)/((a+1)*(a+b+2)) for (a,b),c in f.terms())
assert radial(S.Integer(1))==1
comp=radial(2*past*future**2)
assert comp==Q(1,17640)
# Generate all naturally ordered DAGs and close transitively, then relabel.
vertices=range(4)
pairs=list(combinations(vertices,2))
perms=list(permutations(vertices))
classes={}
labeled=set()
for bits in product([0,1],repeat=6):
    E={p for p,b in zip(pairs,bits) if b}
    for k in vertices:
        E|={(a,b) for a in vertices for b in vertices if (a,k) in E and (k,b) in E}
    orbit={tuple(sorted((p[a],p[b]) for a,b in E)) for p in perms}
    classes[min(orbit)]=True
    labeled.update(orbit)
assert (len(labeled),len(classes))==(219,16)
def canon(E):
    return min(tuple(sorted((p[a],p[b]) for a,b in E)) for p in perms)
def embed(E,edges):
    return Q(sum(all((p[a],p[b]) in E for a,b in edges) for p in perms),24)
keys=sorted(classes)
duals=[(i,j) for i,E in enumerate(keys) if (j:=keys.index(canon([(b,a) for a,b in E])))>i]
rows=[]
obs=[]
m22=[]
for i,E in enumerate(keys):
    ex=[p for p in perms if all(p.index(a)<p.index(b) for a,b in E)]
    obs.append(Q(sum((p[0],p[1]) in E for p in ex),len(ex)))
    triples=[]
    for subset in combinations(vertices,3):
        es=[e for e in E if set(e)<=set(subset)]
        triples.append(('empty','single','fork' if len({a for a,b in es})==1 else 'join','chain')[len(es)])
    indeg=[sum(b==x for a,b in E) for x in vertices]
    outdeg=[sum(a==x for a,b in E) for x in vertices]
    match=sum(1 for a,b in E for c,d in E if len({a,b,c,d})==4)//2
    rows.append([1]+[Q(triples.count(k),4) for k in ['empty','single','fork','join','chain']]
        +[int(3 in indeg),int(3 in outdeg)]+[int(i==a)-int(i==b) for a,b in duals]
        +[int((2,1) in zip(indeg,outdeg)),match,int(len(E)==6),
          embed(E,[(0,1),(2,1),(2,3)]),embed(E,[(0,3),(1,2),(2,3)]),
          embed(E,[(3,0),(3,1),(0,2),(1,2)])])
    m22.append(embed(E,[(0,2),(0,3),(1,2),(1,3)]))
rhs=[1,Q(53,70),Q(33,175),Q(9,350),Q(9,350),Q(1,350),Q(1,84),Q(1,84)]+[0]*len(duals)+[Q(1,2940),Q(3,100),Q(1,29400),Q(953,705600),Q(1,6720),Q(1,35280)]
M=S.Matrix(rows)
weights=S.linsolve((M,S.Matrix(obs)-Q(6,5)*S.Matrix(m22)))
z=next(iter(weights))
base=S.expand(S.Matrix(z).dot(S.Matrix(rhs)))
assert base==Q(3557,42000)
prob=base+Q(6,5)*(J+comp)
assert prob==32*P/7-Q(13239637,294000)
print("common-scale cancellation, 16 monomials, L, C, endpoint limits, Basel-tail arithmetic, comparable integral: PASS")
print("219 labeled; 16 classes; moment rank", M.rank(),"; physical motif inputs used as premises")
print("J =",J,"; comparable =",comp,"; p42 =",prob)
# Geometric adversaries. Rational time/space values, strict causal order.
for delta,sign in [(0,0),(Q(1,10**20),1),(-Q(1,10**20),-1)]:
    dt=Q(1,8)+delta
    dx=Q(1,8)
    assert S.sign(dt**2-dx**2)==sign
def precedes(a,b):
    # One spatial axis suffices for exact null and coincidence examples.
    return abs(b[1]-a[1]) <= b[0]-a[0]
a=(Q(1,2),Q(0))
b=(Q(5,8),Q(1,8))
assert precedes(a,b) and not precedes(b,a)
assert precedes(a,a)  # the archive uses the reflexive causal relation
assert not (a != a and precedes(a,a))  # irreflexive part
# Independent positive quadrature of the v-integral after only the u tail;
# resolve the convolution cusp explicitly and compare with the closed K.
import mpmath as mp
mp.mp.dps=70
for eta in [mp.mpf('1e-12'),mp.mpf('0.75'),mp.mpf(5)]:
    for ratio in [mp.mpf('-1'),mp.mpf('-.999999999999'),mp.mpf('0'),mp.mpf('.999999999999'),mp.mpf('1')]:
        delta=eta*ratio
        Utail=mp.exp(-7*eta)/14+mp.exp(-9*eta)/18
        Vtail=mp.exp(-8*eta)/8
        integrand=lambda b: mp.exp(-8*abs(b-delta))*(Utail-mp.cosh(b)*Vtail)/32
        actual=mp.quad(integrand,sorted(set([-eta,delta,eta])))
        expected=mp.exp(-8*eta)*(8*(mp.cosh(eta)-mp.cosh(delta))+mp.sinh(eta))/8064
        assert abs(actual/expected-1)<mp.mpf('1e-42')
print("15 high-precision common-scale boundary diagnostics; precision 70; relative tolerance 1e-42")
