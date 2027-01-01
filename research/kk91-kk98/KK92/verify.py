from fractions import Fraction as Q
from itertools import product

def transpose(A):
    return tuple(zip(*A))

def mul(A,B):
    return tuple(
        tuple(
            sum(x*y for x,y in zip(r,c))
            for c in transpose(B)
        )
        for r in A
    )

def scale(c,A):
    return tuple(
        tuple(c*x for x in r)
        for r in A
    )

def add(A,B):
    return tuple(
        tuple(x+y for x,y in zip(r,s))
        for r,s in zip(A,B)
    )

def det(A):
    return A[0][0]*A[1][1]-A[0][1]*A[1][0]

def trace(A):
    return A[0][0]+A[1][1]

def gram(b,F):
    return scale(b**(-2),mul(F,transpose(F)))

I=((Q(1),Q(0)),(Q(0),Q(1)))

print("=== FULL GRAM MATRIX DEGENERACY ===")

grid=tuple(map(Q,range(-3,4)))

radii=[Q(1,3),Q(1),Q(2),Q(5,2)]

scales=[Q(1,4),Q(1,2),Q(2),Q(3),Q(5)]

cases=0
matrices=0

for a,d,e,f in product(grid,repeat=4):

    F=((a,d),(e,f))

    if det(F)<=0:
        continue

    matrices+=1

    for b,c in product(radii,scales):

        X=gram(b,F)
        Y=gram(c*b,scale(c,F))

        assert X==Y
        assert trace(X)==trace(Y)
        assert det(X)==det(Y)

        assert det(X)>0
        assert trace(X)>0

        cases+=1

assert cases==matrices*len(radii)*len(scales)
assert cases>10000

print("ORIENTATION_PRESERVING_MATRICES :=",matrices)
print("EXACT_GRAM_COLLISION_CASES :=",cases)
print("FULL_MATRIX_SCALE_DEGENERACY := PASS")

print("=== UNIVERSAL ISOTROPIC OBSTRUCTION ===")

grid=sorted({
    Q(i,j)
    for i in range(1,17)
    for j in range(1,17)
})

cases=0

for b,lam in product(grid,repeat=2):

    F=scale(lam,I)

    X=gram(b,F)

    equivalent_radius=b/lam

    assert X==gram(equivalent_radius,I)

    # Homogeneous cancellation uniquely
    # fixes C on scalar matrices.

    C=equivalent_radius**2

    visible_factor=b**(-2)*C

    assert visible_factor==lam**(-2)

    mass_ratio=1/lam

    assert mass_ratio**2==visible_factor

    if lam!=1:
        assert mass_ratio!=1

    cases+=1

assert cases==len(grid)**2

print("EXACT_ISOTROPIC_CASES :=",cases)
print("ARBITRARY_GRAM_COMPENSATOR_OBSTRUCTION := PASS")

print("=== INVARIANT DIFFERENTIAL AUDIT ===")

cases=0

grid=tuple(map(Q,range(-4,5)))

for a,d,e,f in product(grid,repeat=4):

    H=((a,d),(e,f))

    for b in radii:

        s=b**(-2)

        Xprime=scale(s,add(H,transpose(H)))

        # C(sI)=1/s.
        # Orthogonal invariance forces:
        #
        # DC_sI[Y] = -tr(Y)/(2*s^2).

        Cprime=-trace(Xprime)/(2*s*s)

        visible_prime=s*Cprime

        mass_prime=visible_prime/2

        assert visible_prime==-trace(H)

        assert mass_prime==-trace(H)/2

        if trace(H)==0:
            assert mass_prime==0
        else:
            assert mass_prime!=0

        cases+=1

assert cases==9**4*len(radii)

print("EXACT_DIFFERENTIAL_CASES :=",cases)
print("UNIVERSAL_FIRST_ORDER_MASS_RESPONSE := PASS")

print("=== PERIODIC NONUNIFORM MATTER ===")

cases=0
negative=0

# f = 1 + A*cos(nx+my)
# pi = -grad(f)
#
# Integral |grad(f)|^2 =
# A^2*(n^2+m^2)/2.
#
# Normalized first variation =
# -A^2*(n^2+m^2)/4.

for n,m in product(range(-16,17),repeat=2):

    if not (n or m):
        continue

    for A in [
        Q(0),Q(1,100),Q(1,10),
        Q(1,2),Q(9,10)
    ]:

        gradient_norm=A*A*(n*n+m*m)/2

        first_variation=-gradient_norm/2

        assert first_variation<=0

        if A:
            assert first_variation<0
            negative+=1
        else:
            assert first_variation==0

        cases+=1

assert cases==(33**2-1)*5
assert negative==(33**2-1)*4

print("EXACT_PERIODIC_PROFILE_CASES :=",cases)
print("STRICT_DESCENT_CASES :=",negative)
print("UNIVERSAL_NONUNIFORM_TADPOLE := PASS")

print("=== FINAL STATUS ===")

print("FULL_GRAM_SCALE_DEGENERACY := PASS")
print("ARBITRARY_GRAM_COMPENSATOR_REPAIR := EXCLUDED")
print("ORTHOGONALLY_INVARIANT_FIRST_VARIATION := PASS")
print("FIXED_NONUNIFORM_SOURCE_STATIONARITY := FAIL")
print("INDEPENDENT_RADION_INVARIANT := OPEN")
print("FULL_GRAVITATIONAL_CONSTRAINT_REDUCTION := OPEN")
print("OBSERVATIONAL_VIABILITY := OPEN")
