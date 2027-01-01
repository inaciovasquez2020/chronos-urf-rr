from fractions import Fraction as Q
from itertools import product

grid=sorted({
    Q(i,j)
    for i in range(1,13)
    for j in range(1,13)
})

print("=== LOCAL COVARIANT FLUX COMPENSATION ===")

cases=0

for b,flux,u in product(
    grid,
    [Q(1,3),Q(1),Q(2),Q(5)],
    grid
):

    Z=flux**2*b**(-4)*u**2

    sqrt_Z=flux*b**(-2)*u

    assert sqrt_Z**2==Z

    C=flux/sqrt_Z

    assert C==b*b/u

    visible=b**(-2)*C

    assert visible==1/u

    if u==1:
        assert visible==1
    else:
        assert visible!=1

    cases+=1

assert cases==4*len(grid)**2

print("EXACT_FLUX_COMPENSATION_CASES :=",cases)
print("HOMOGENEOUS_RADION_CANCELLATION := PASS")
print("DIRECT_WINDING_INDEPENDENCE := PASS")
print("LOCAL_FLUX_DENSITY_COUPLING := PRESENT")

print("=== FLUX-PRESERVING REDISTRIBUTION ===")

cases=0
strict=0

for d in range(2,33):

    for n in range(1,d):

        w=Q(n,d)

        for j in range(-16,17):

            a=Q(j,32)

            # Positive normalized matter profile.

            f1=1+(1-w)*a
            f2=1-w*a

            assert f1>0 and f2>0
            assert w*f1+(1-w)*f2==1

            # Flux direction delta u = f-1.

            du1=f1-1
            du2=f2-1

            assert w*du1+(1-w)*du2==0

            variance=(
                w*du1**2
                +(1-w)*du2**2
            )

            assert variance==w*(1-w)*a*a

            for rho in [
                Q(1,100),Q(1),Q(100)
            ]:

                matter_first=-rho/2*(
                    w*f1*du1
                    +(1-w)*f2*du2
                )

                assert matter_first==-rho*variance/2

                # Maxwell first variation vanishes
                # for every positive stiffness K.

                for K in [
                    Q(1,100),Q(1),Q(100)
                ]:

                    flux_first=K*(
                        w*du1+(1-w)*du2
                    )

                    assert flux_first==0

                    total=flux_first+matter_first

                    assert total<=0

                    if a:
                        assert total<0
                        strict+=1
                    else:
                        assert total==0

                    cases+=1

assert cases==sum(
    d-1 for d in range(2,33)
)*33*9

print("EXACT_REDISTRIBUTION_CASES :=",cases)
print("STRICT_FLUX_DESCENT_CASES :=",strict)
print("TOTAL_FLUX_PRESERVATION := PASS")
print("HOMOGENEOUS_FLUX_TADPOLE := PRESENT")

print("=== SIX-DIMENSIONAL ACTION SCALING ===")

cases=0

for b,flux,g in product(
    grid,
    [Q(1,3),Q(1),Q(2)],
    [Q(1,2),Q(1),Q(3)]
):

    # Absolute determinant of the metric:
    #
    # four external directions: b^-2 each
    # two internal directions: b^2 each.

    abs_det_G=b**(-8)*b**4

    sqrt_abs_det_G=b**(-2)

    assert sqrt_abs_det_G**2==abs_det_G

    F_squared=2*flux**2*b**(-4)

    potential=(
        sqrt_abs_det_G*F_squared
        /(4*g*g)
    )

    A=flux**2/(2*g*g)

    assert potential==A*b**(-6)

    # q = 2 log(b)
    # V(q) = A exp(-3q)

    Vq=-3*potential
    Vqq=9*potential

    assert Vq<0
    assert Vqq>0
    assert Vqq==-3*Vq

    cases+=1

assert cases==9*len(grid)

print("EXACT_ACTION_SCALING_CASES :=",cases)
print("MAXWELL_RADION_POTENTIAL_B_MINUS_6 := PASS")
print("ADDITIONAL_RADION_FORCE := NONZERO")

print("=== FINAL STATUS ===")

print("LOCAL_FLUX_COMPENSATOR_ALGEBRA := PASS")
print("INDEPENDENT_WINDING_CANCELLATION := PASS")
print("FIXED_TOTAL_FLUX_CONSTRAINT := PASS")
print("NONUNIFORM_MATTER_FLUX_STATIONARITY := FAIL")
print("STANDARD_MAXWELL_REPAIR := OBSTRUCTED_CONDITIONAL")
print("ORIGINAL_RADION_POTENTIAL_PRESERVATION := NOT_ESTABLISHED")
print("FULL_GAUGE_GRAVITY_CONSTRAINT_REDUCTION := OPEN")
print("OBSERVATIONAL_VIABILITY := OPEN")
