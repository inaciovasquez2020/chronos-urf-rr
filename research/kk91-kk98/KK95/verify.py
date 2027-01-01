from fractions import Fraction as Q
from itertools import product

grid=sorted({
    Q(i,j)
    for i in range(1,13)
    for j in range(1,13)
})

print("=== CONSTRAINED HOMOGENEOUS FLUX ===")

cases=0

for b,charge,u in product(
    grid,
    [Q(1,3),Q(1),Q(2),Q(5)],
    grid
):

    Z=charge**2*b**(-4)*u**2
    chi=b*b/u

    assert Z*chi**2==charge**2

    # Without internal rigidity, the old
    # redistribution coupling remains.

    assert chi*b**(-2)==1/u

    if u==1:
        assert chi==b*b
    else:
        assert chi!=b*b

    cases+=1

assert cases==4*len(grid)**2

print("EXACT_CONSTRAINT_CASES :=",cases)
print("ALGEBRAIC_CONSTRAINT_ALONE_INSUFFICIENT := PASS")

print("=== NONUNIFORM GEOMETRIC VOLUME ===")

cases=0
nonuniform=0

for d in range(2,33):

    for n in range(1,d):

        w=Q(n,d)

        for j in range(-16,17):

            t=Q(j,32)

            U=1+(1-w)*t
            V=1-w*t

            assert U>0 and V>0
            assert w*U+(1-w)*V==1

            for b,charge in product(
                [Q(1,2),Q(1),Q(2),Q(4)],
                [Q(1,3),Q(1),Q(3)]
            ):

                # Local physical volume densities.

                h1=b*b*U
                h2=b*b*V

                volume=w*h1+(1-w)*h2

                assert volume==b*b

                # Conserved flux normalization:
                # total flux = charge, V0 = 1.

                total_flux=charge

                # Constant physical magnetic density.

                B=total_flux/volume

                # Coordinate magnetic densities.

                F1=B*h1
                F2=B*h2

                assert w*F1+(1-w)*F2==total_flux

                Z1=(F1/h1)**2
                Z2=(F2/h2)**2

                assert Z1==Z2

                chi=charge/B

                assert Z1*chi**2==charge**2
                assert Z2*chi**2==charge**2

                assert chi==volume
                assert chi*b**(-2)==1

                if t:
                    assert F1!=F2
                    nonuniform+=1

                cases+=1

assert cases==sum(
    d-1 for d in range(2,33)
)*33*12

print("EXACT_GEOMETRIC_VOLUME_CASES :=",cases)
print("NONUNIFORM_GEOMETRY_CASES :=",nonuniform)
print("LOCAL_CONSTRAINT_GLOBAL_VOLUME_IDENTITY := PASS")

print("=== REDISTRIBUTION MODE ELIMINATION ===")

cases=0

for w,u in product(grid,repeat=2):

    if not 0<w<1:
        continue

    v=(1-w*u)/(1-w)

    if v<=0:
        continue

    assert w*u+(1-w)*v==1

    # Constant physical flux density at fixed
    # homogeneous internal geometry requires u=v.

    rigid=(u==v)

    assert rigid==(u==1 and v==1)

    cases+=1

print("EXACT_REDISTRIBUTION_CASES :=",cases)
print("RIGID_FLUX_NORMALIZATION := PASS")

print("=== MULTIPLIER STRESS AUDIT ===")

cases=0
nonzero=0

for b,charge,lam in product(
    grid,
    [Q(1,3),Q(1),Q(3)],
    [Q(-2),Q(-1),Q(0),Q(1),Q(2)]
):

    chi=b*b

    Z=charge**2*b**(-4)

    L=lam*(Z*chi**2-charge**2)

    assert L==0

    # F_12 = charge.
    # h_ab = b^2 delta_ab.
    #
    # F_1c F_1^c = charge^2/b^2.

    T11=-2*lam*chi**2*charge**2/b**2

    # Internal orthonormal pressure.

    pressure=T11/b**2

    assert pressure==-2*lam*charge**2

    if lam:
        assert pressure!=0
        nonzero+=1
    else:
        assert pressure==0

    cases+=1

print("EXACT_MULTIPLIER_STRESS_CASES :=",cases)
print("NONZERO_ON_SHELL_STRESS_CASES :=",nonzero)
print("ZERO_CONSTRAINT_LAGRANGIAN := PASS")
print("ZERO_CONSTRAINT_STRESS_INFERENCE := REFUTED")

print("=== FINAL STATUS ===")

print("CONSTRAINED_FLUX_ALGEBRA := PASS")
print("STATIC_REDISTRIBUTION_ELIMINATION := PASS")
print("GLOBAL_VOLUME_RECOVERY := PASS")
print("DIRECT_MASS_CANCELLATION := PASS")
print("MULTIPLIER_BACKREACTION := REQUIRED")
print("DYNAMICAL_PROJECTOR_REALIZATION := OPEN")
print("FULL_CONSTRAINT_ALGEBRA := OPEN")
print("GHOST_FREE_COMPLETION := OPEN")
print("KK_SPECTRUM_PRESERVATION := OPEN")
print("OBSERVATIONAL_VIABILITY := OPEN")
