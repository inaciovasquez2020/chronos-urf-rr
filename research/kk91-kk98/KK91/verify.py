from fractions import Fraction as Q

print("=== EXACT COMPENSATING METRIC ===")

grid=sorted({
    Q(i,j)
    for i in range(1,17)
    for j in range(1,17)
})

cases=0
nontrivial=0

for b in grid:

    for r in grid:

        # J = r^2 ensures all relevant square
        # roots are exact rational numbers.

        J=r*r

        D=b**(-4)*J**2

        sqrt_D=b**(-2)*J

        assert sqrt_D**2==D

        C=1/sqrt_D

        visible_metric=b**(-2)*C

        assert visible_metric==1/J

        mass_ratio=1/r

        assert mass_ratio**2==visible_metric

        if J!=1:

            assert visible_metric!=1
            assert mass_ratio!=1

            nontrivial+=1

        else:

            assert visible_metric==1
            assert mass_ratio==1

        cases+=1

assert cases==len(grid)**2

print("RATIONAL_GRID_SIZE :=",len(grid))
print("EXACT_METRIC_CASES :=",cases)
print("NONTRIVIAL_DEFORMATION_CASES :=",nontrivial)
print("HOMOGENEOUS_RADION_CANCELLATION := PASS")
print("INVERSE_JACOBIAN_VISIBLE_METRIC := PASS")
print("INVERSE_SQUARE_ROOT_MASS := PASS")

print("=== SAME-INVARIANT OBSTRUCTION ===")

# A deformed configuration (b,J) has the
# same determinant invariant as the homogeneous
# configuration with radius b/sqrt(J).
#
# Homogeneous cancellation fixes the value
# of C at that invariant.
#
# The deformed visible metric is therefore
# forced to equal 1/J.

cases=0

for b in grid:

    for r in grid:

        J=r*r

        if J==1:
            continue

        b_equivalent=b/r

        D_deformed=b**(-4)*J**2

        D_homogeneous=b_equivalent**(-4)

        assert D_deformed==D_homogeneous

        C_required=b_equivalent**2

        C_needed_for_mass_independence=b**2

        assert C_required!=C_needed_for_mass_independence

        assert b**(-2)*C_required==1/J

        cases+=1

assert cases==nontrivial

print("EXACT_INVARIANT_COLLISION_CASES :=",cases)
print("DETERMINANT_ONLY_SIMULTANEOUS_CANCELLATION := IMPOSSIBLE")

print("=== FIRST AND SECOND VARIATIONS ===")

# For m(J)=J^(-1/2):
#
# m'(1)  = -1/2
# m''(1) = 3/4
#
# Along J(t)=1+a*t:
#
# m'(0)  = -a/2
# m''(0) = 3*a^2/4

cases=0

for i in range(-128,129):

    a=Q(i,64)

    first=-a/2
    second=3*a*a/4

    assert second>=0

    if a:
        assert first!=0
        assert second>0
    else:
        assert first==second==0

    cases+=1

print("EXACT_VARIATION_CASES :=",cases)
print("MASS_COUPLING_EXPONENT := 1/2")
print("NONZERO_LOCAL_MASS_RESPONSE := PASS")

print("=== FINAL STATUS ===")

print("DETERMINANT_COMPENSATOR_ALGEBRA := PASS")
print("SAME_INVARIANT_OBSTRUCTION := PASS")
print("ORIGINAL_COUPLING_RECONSTRUCTION := CONDITIONAL")
print("DETERMINANT_ONLY_REPAIR := EXCLUDED")
print("ADDITIONAL_INDEPENDENT_INVARIANT := OPEN")
print("FULL_GRAVITATIONAL_CONSTRAINT_REDUCTION := OPEN")
print("OBSERVATIONAL_VIABILITY := OPEN")
