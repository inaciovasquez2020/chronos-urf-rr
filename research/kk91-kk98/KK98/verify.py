from fractions import Fraction as Q
from itertools import product

print("=== DYNAMICAL FLUX NORMALIZATION ===")

cases=0
nonuniform=0

for d in range(2,25):

    for n in range(1,d):

        w=Q(n,d)

        for j in range(-8,9):

            t=Q(j,16)

            U=1+(1-w)*t
            V=1-w*t

            assert U>0 and V>0
            assert w*U+(1-w)*V==1

            for b,bdot,tdot in product(
                [Q(1,2),Q(1),Q(2)],
                [Q(-1),Q(0),Q(1)],
                [Q(-1),Q(0),Q(1)]
            ):

                v1=b*b*U
                v2=b*b*V

                dv1=(
                    2*b*bdot*U
                    +b*b*(1-w)*tdot
                )

                dv2=(
                    2*b*bdot*V
                    -b*b*w*tdot
                )

                volume=w*v1+(1-w)*v2

                dvolume=w*dv1+(1-w)*dv2

                assert volume==b*b
                assert dvolume==2*b*bdot

                F1=v1/volume
                F2=v2/volume

                dF1=(
                    dv1*volume-v1*dvolume
                )/volume**2

                dF2=(
                    dv2*volume-v2*dvolume
                )/volume**2

                assert w*F1+(1-w)*F2==1
                assert w*dF1+(1-w)*dF2==0

                assert dF1==(1-w)*tdot
                assert dF2==-w*tdot

                if tdot:
                    assert dF1!=0
                    assert dF2!=0
                    nonuniform+=1
                else:
                    assert dF1==0
                    assert dF2==0

                cases+=1

assert cases==sum(
    d-1 for d in range(2,25)
)*17*27

print("EXACT_DYNAMICAL_FLUX_CASES :=",cases)
print("NONUNIFORM_FLUX_EVOLUTION_CASES :=",nonuniform)
print("TOTAL_FLUX_TIME_DERIVATIVE := ZERO")
print("PURE_MAGNETIC_DYNAMIC_ANSATZ := OBSTRUCTED")

print("=== EXACT FOURIER BIANCHI SOLUTION ===")

cases=0

# For magnetic time derivative
#
# f = A*cos(nx+my)
#
# choose
#
# E1 = -m*A*sin(nx+my)/(n^2+m^2)
# E2 =  n*A*sin(nx+my)/(n^2+m^2)
#
# Then curl(E)=f.

for n,m in product(range(-24,25),repeat=2):

    if not (n or m):
        continue

    norm=n*n+m*m

    for A in [
        Q(-3),Q(-1),Q(0),
        Q(1,7),Q(1),Q(3)
    ]:

        E1=-m*A/norm
        E2=n*A/norm

        curl=n*E2-m*E1

        assert curl==A

        norm_E=E1*E1+E2*E2

        assert norm_E==A*A/norm

        if A:
            assert norm_E>0
        else:
            assert norm_E==0

        cases+=1

assert cases==(49**2-1)*6

print("EXACT_BIANCHI_MODE_CASES :=",cases)
print("NONZERO_MODE_BIANCHI_SOLVABILITY := PASS")

print("=== LORENTZIAN ELECTRIC CONTAMINATION ===")

cases=0
contaminated=0

# Parameterize sqrt(1-epsilon)=r exactly.
#
# This avoids floating-point square roots.

grid=sorted({
    Q(i,j)
    for i in range(1,17)
    for j in range(i,17)
})

for b,charge,r in product(
    [Q(1,4),Q(1,2),Q(1),Q(2),Q(4)],
    [Q(1,3),Q(1),Q(3)],
    grid
):

    volume=b*b
    B=charge/volume

    epsilon=1-r*r

    assert 0<=epsilon<1

    electric_norm=B*B*epsilon

    Z=B*B-electric_norm
    Zperp=B*B

    assert Z==B*B*r*r
    assert Z>0

    chi_full=charge/(B*r)
    chi_projected=charge/B

    assert Z*chi_full**2==charge**2

    assert (
        Zperp*chi_projected**2
        ==charge**2
    )

    assert chi_projected==volume

    assert chi_full/volume==1/r

    if epsilon:
        assert chi_full>volume
        contaminated+=1
    else:
        assert chi_full==volume

    cases+=1

assert cases==15*len(grid)

print("EXACT_INVARIANT_CASES :=",cases)
print("CONTAMINATED_COMPENSATOR_CASES :=",contaminated)
print("FULL_LORENTZIAN_VOLUME_IDENTITY := FAIL_GENERAL")
print("PROJECTED_MAGNETIC_VOLUME_IDENTITY := PASS")

print("=== PROJECTED TENSOR CONTRACTION ===")

cases=0

for N,a,c,B,E1,E2 in product(
    [Q(1,2),Q(1),Q(2)],
    [Q(1,2),Q(1),Q(2)],
    [Q(1,2),Q(1),Q(2)],
    [Q(1,3),Q(1),Q(3)],
    [Q(-1),Q(0),Q(1)],
    [Q(-1),Q(0),Q(1)]
):

    # Metric diag(-N^2,a^2,c^2).

    Ginv=[
        -1/N**2,
        1/a**2,
        1/c**2
    ]

    Pinv=[
        Q(0),
        1/a**2,
        1/c**2
    ]

    F12=B*a*c

    F=[
        [Q(0),E1,E2],
        [-E1,Q(0),F12],
        [-E2,-F12,Q(0)]
    ]

    Z=sum(
        Ginv[i]*Ginv[j]*F[i][j]**2
        for i,j in product(range(3),repeat=2)
    )/2

    Zperp=sum(
        Pinv[i]*Pinv[j]*F[i][j]**2
        for i,j in product(range(3),repeat=2)
    )/2

    electric=(
        E1**2/a**2+E2**2/c**2
    )/N**2

    assert Z==B**2-electric
    assert Zperp==B**2

    if E1 or E2:
        assert Z<Zperp
    else:
        assert Z==Zperp

    cases+=1

assert cases==3**6

print("EXACT_TENSOR_CONTRACTION_CASES :=",cases)
print("PROJECTED_ELECTRIC_EXCLUSION := PASS")

print("=== FINAL STATUS ===")

print("DYNAMICAL_FLUX_NORMALIZATION := PASS")
print("BIANCHI_COMPATIBILITY := PASS")
print("PURE_MAGNETIC_DYNAMIC_ANSATZ := OBSTRUCTED")
print("LORENTZIAN_ELECTRIC_CONTAMINATION := PRESENT")
print("PROJECTED_MAGNETIC_REPAIR := PASS_ALGEBRAIC")
print("DYNAMICAL_VOLUME_RECOVERY := CONDITIONAL")
print("PROJECTED_AUXILIARY_FIELD_EQUATIONS := OPEN")
print("DYNAMICAL_PROJECTOR_REALIZATION := OPEN")
print("HAMILTONIAN_CONSTRAINT_ALGEBRA := OPEN")
print("GHOST_FREE_COMPLETION := OPEN")
print("KK_SPECTRUM_PRESERVATION := OPEN")
print("OBSERVATIONAL_VIABILITY := OPEN")
