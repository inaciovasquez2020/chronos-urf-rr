import sympy as S
m,k,l,x,s=S.symbols('m k l x s'); Q=S.Rational
# support function of n = (mu*(1+(1-m)*k), sqrt(1-m)*(1-m*k))
A=sum(S.binomial(Q(2,3),j)*(l*x)**j for j in range(5)); B=sum(S.binomial(-Q(4,3),j)*(l*x)**j for j in range(5))
def trunc(p,n=4):
 p=S.Poly(S.expand(p),l,k);return S.expand(sum(v*l**i*k**j for (i,j),v in p.terms() if i+j<=n))
P=trunc(A*m*(1+(1-m)*k)**2+B*(1-m)*(1-m*k)**2-1)
H=1;power=1
for j in range(1,5):
 power=trunc(power*P); H+=S.binomial(Q(1,2),j)*power
H=S.expand(H)
H=S.expand(sum(v*sum(s**i*(-1)**(j-i) for i in range(j+1))/Q(j+1) for (j,),v in S.Poly(H,x).terms()))
print('support formed',flush=True)
# H=1 + sum total degrees 1..4; plug k= l*c1 + l²*c2 using homogeneous coefficients
h=lambda i,j: H.coeff(l,i).coeff(k,j)
c1=S.cancel(-h(1,1)/(2*h(0,2))); c2=S.cancel(-(h(2,1)+2*h(1,2)*c1+3*h(0,3)*c1**2)/(2*h(0,2)))
print('c1',S.factor(c1),'c2',S.factor(c2),flush=True)
# evaluate via coeff polynomial in l only
r=[S.Integer(1),h(1,0),S.expand(h(2,0)+h(1,1)*c1+h(0,2)*c1**2),S.expand(h(3,0)+h(2,1)*c1+h(1,2)*c1**2+h(0,3)*c1**3),S.expand(h(4,0)+h(3,1)*c1+h(2,2)*c1**2+h(1,3)*c1**3+h(0,4)*c1**4+(h(2,1)+2*h(1,2)*c1+3*h(0,3)*c1**2)*c2+h(0,2)*c2**2)]
for i,v in enumerate(r):print('r',i,S.factor(v),flush=True)
# density factor t=1+ls; normalized volume 2 int_0^1 dmu int_{-1}^1 ds (1+ls)min(Rleft,Rright)^3
f=[]
for j in range(5):
 v=sum(r[a]*r[b]*r[j-a-b] for a in range(j+1) for b in range(j-a+1));v+=s*sum(r[a]*r[b]*r[j-1-a-b] for a in range(j) for b in range(j-a)) if j else 0
 f.append(S.expand((s+1)**3*v))
# right(s,l)=left(-s,-l). base integral even powers doubled.
def avg(p):return sum(v/Q(2*j+1) for (j,),v in S.Poly(S.expand(p),m).terms())
base=[S.expand(2*S.integrate(f[j],(s,-1,0))) if j%2==0 else 0 for j in range(5)]
D=[S.expand(f[j]-(-1)**j*f[j].subs(s,-s)) for j in range(5)]
d1=S.factor(-D[1].subs(s,0)/S.diff(D[0],s).subs(s,0)); print('d1',d1,flush=True)
# boundary integral D(s,l) from 0 to l*d1; actual shift order l³, error O(l^6)
cor=[0]*5
for j in range(5):
 for (i,),v in S.Poly(D[j],s).terms():
  if i+j+1<=4:cor[i+j+1]+=v*d1**(i+1)/Q(i+1)
for j in (0,2,4):
 print('order',j,'base',S.factor(base[j]),'boundary',S.factor(cor[j]),'avg normalized',2*avg(base[j]+cor[j]),flush=True)
assert 2*avg(base[0]+cor[0])==1
assert 2*avg(base[2]+cor[2])==0
assert 2*avg(base[4]+cor[4])==Q(68,8505)
print('quartic bulk',2*avg(base[4]),'quartic switching correction',2*avg(cor[4]))
print('electric coefficient',Q(68,8505)/Q(8,27))
assert Q(68,8505)/Q(8,27)==Q(17,630)
assert Q(2,63)-Q(17,630)==Q(1,210)
print('EXACT_COEFFICIENTS := PASS')
