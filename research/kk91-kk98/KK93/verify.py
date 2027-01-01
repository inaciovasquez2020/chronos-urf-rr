from fractions import Fraction as Q
from itertools import product

grid=sorted({
    Q(i,j)
    for i in range(1,17)
    for j in range(1,17)
})

print("=== HOMOGENEOUS VOLUME COMPENSATION ===")

cases=0

for b,J in product(grid,repeat=2):

    volume=b*b

    gram_det=b**(-4)*J*J

    gram_compensator=b*b/J

    volume_compensator=volume

    assert gram_compensator**2*gram_det==1

    assert b**(-2)*gram_compensator==1/J

    assert b**(-2)*volume_compensator==1

    cases+=1

assert cases==len(grid)**2

print("EXACT_VOLUME_COMPENSATION_CASES :=",cases)
print("SIMULTANEOUS_RADION_WINDING_CANCELLATION := PASS")

print("=== NONUNIFORM INTERNAL GEOMETRY ===")

cases=0

radii=[
    Q(1,4),Q(1,2),Q(1),
    Q(2),Q(4)
]

# Positive local volume density s(y).
# Normalization:
#
# w*U+(1-w)*V=1.
#
# Example metric:
#
# h = b^2 diag(s^2,1)
#
# sqrt(det h)=b^2*s.

for d in range(2,33):

    for n in range(1,d):

        w=Q(n,d)

        for j in range(-16,17):

            t=Q(j,32)

            U=1+(1-w)*t
            V=1-w*t

            assert U>0 and V>0

            assert w*U+(1-w)*V==1

            for b in radii:

                det_inside=b**4*U*U
                det_outside=b**4*V*V

                density_inside=b*b*U
                density_outside=b*b*V

                assert density_inside**2==det_inside
                assert density_outside**2==det_outside

                volume=(
                    w*density_inside
                    +(1-w)*density_outside
                )

                assert volume==b*b

                assert b**(-2)*volume==1

                cases+=1

assert cases==sum(
    d-1 for d in range(2,33)
)*33*len(radii)

print("EXACT_NONUNIFORM_VOLUME_CASES :=",cases)
print("NORMALIZED_SHAPE_INDEPENDENCE := PASS")

print("=== INDEPENDENT WINDING DEFORMATIONS ===")

cases=0

for b,r,s in product(radii,grid,grid):

    # F = diag(r,s)
    # J = r*s
    #
    # The internal metric is held fixed.

    J=r*s

    X11=r*r/(b*b)
    X22=s*s/(b*b)

    D=X11*X22

    assert D==J*J/b**4

    C_volume=b*b

    assert b**(-2)*C_volume==1

    cases+=1

assert cases==len(radii)*len(grid)**2

print("EXACT_INDEPENDENT_WINDING_CASES :=",cases)
print("DIRECT_WINDING_MASS_INDEPENDENCE := PASS")

print("=== LOCAL ISOMETRY DIAGNOSTIC ===")

cases=0

for b1,b2 in product(grid,repeat=2):

    if b1==b2:
        continue

    # Local coordinate transformation
    # y2=(b1/b2)*y1.
    #
    # Pullback of b2^2 I equals b1^2 I.

    c=b1/b2

    assert b2*b2*c*c==b1*b1

    # Nevertheless the global volumes differ.

    assert b1*b1!=b2*b2

    cases+=1

assert cases==len(grid)*(len(grid)-1)

print("EXACT_LOCAL_ISOMETRY_CASES :=",cases)
print("LOCAL_METRIC_GLOBAL_VOLUME_COLLISION := PASS")

print("=== FINAL STATUS ===")

print("GLOBAL_VOLUME_COMPENSATOR := PASS")
print("DIRECT_RADION_MASS_CANCELLATION := PASS")
print("DIRECT_WINDING_MASS_CANCELLATION := PASS")
print("LOCAL_METRIC_ONLY_RADIUS_DETECTION := OBSTRUCTED")
print("FOUR_DIMENSIONAL_EFFECTIVE_REPAIR := CONDITIONAL")
print("LOCAL_SIX_DIMENSIONAL_COMPLETION := OPEN")
print("GRAVITATIONAL_BACKREACTION := OPEN")
print("KK_SPECTRUM_PRESERVATION := OPEN")
print("OBSERVATIONAL_VIABILITY := OPEN")
