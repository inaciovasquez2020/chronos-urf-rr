from fractions import Fraction as Q
from itertools import product

grid=sorted({
    Q(i,j)
    for i in range(1,13)
    for j in range(1,13)
})

print("=== HOMOGENEOUS MULTIPLIER EQUATION ===")

cases=0
nonzero=0

for b,charge,source in product(
    grid,
    [Q(1,3),Q(1),Q(2),Q(5)],
    [Q(-3),Q(-1),Q(0),Q(1),Q(3)]
):

    chi=b*b
    Z=charge**2/b**4

    assert Z*chi**2==charge**2

    lam=-chi*source/(2*charge**2)

    assert 2*lam*Z*chi+source==0

    pressure=-2*lam*charge**2

    assert pressure==chi*source

    if source:
        assert lam!=0
        assert pressure!=0
        nonzero+=1
    else:
        assert lam==0
        assert pressure==0

    cases+=1

assert cases==len(grid)*20

print("EXACT_MULTIPLIER_CASES :=",cases)
print("NONZERO_REACTION_CASES :=",nonzero)
print("HOMOGENEOUS_MULTIPLIER_EQUATION := PASS")

print("=== GENERAL VISIBLE ACTION CHAIN RULE ===")

cases=0

# Let s = chi*exp(-q).
#
# For any differentiable matter action W(s):
#
# partial_q W = -s*W'(s)
# partial_chi W = exp(-q)*W'(s)
#
# Their constrained combination vanishes.

for chi,r,D in product(
    grid,
    grid,
    [Q(-10),Q(-1),Q(0),Q(1),Q(10)]
):

    # r represents exp(-q).

    s=chi*r

    Wq=-s*D
    Wchi=r*D

    assert Wq+chi*Wchi==0

    cases+=1

assert cases==5*len(grid)**2

print("EXACT_CHAIN_RULE_CASES :=",cases)
print("GENERAL_VISIBLE_ACTION_CANCELLATION := PASS")

print("=== CONSTRAINED MASS RESPONSE ===")

cases=0

for b,m0 in product(grid,repeat=2):

    chi=b*b
    exp_minus_q=1/(b*b)

    s=chi*exp_minus_q

    assert s==1

    partial_q_mass=-m0/2
    partial_chi_mass=m0/(2*chi)

    chi_q=chi

    total_mass_derivative=(
        partial_q_mass
        +partial_chi_mass*chi_q
    )

    assert total_mass_derivative==0

    cases+=1

assert cases==len(grid)**2

print("EXACT_MASS_RESPONSE_CASES :=",cases)
print("CONSTRAINED_RADION_MASS_FORCE := ZERO")

print("=== MAXWELL EQUILIBRIUM OBSTRUCTION ===")

cases=0

for b,A,K in product(
    grid,
    [Q(1,1000),Q(1,100),Q(1),Q(10)],
    grid
):

    V=A/b**6

    Vq=-3*V
    Vqq=9*V

    assert V>0
    assert Vq<0
    assert Vqq>0

    # Original equilibrium derivative is zero.

    original_force=Q(0)
    new_force=original_force+Vq

    assert new_force<0

    # First-order equilibrium displacement
    # coefficient with respect to A.

    shift_coefficient=3/(K*b**6)

    assert shift_coefficient>0

    assert K*shift_coefficient==3/b**6

    cases+=1

assert cases==4*len(grid)**2

print("EXACT_EQUILIBRIUM_CASES :=",cases)
print("UNCHANGED_MAXWELL_EQUILIBRIUM := IMPOSSIBLE")
print("LEADING_RADION_DISPLACEMENT := POSITIVE")

print("=== AUXILIARY SECTOR ALGEBRA ===")

cases=0

for b,charge,lam,L in product(
    grid,
    [Q(1,3),Q(1),Q(3)],
    [Q(-2),Q(0),Q(2)],
    [Q(-3),Q(0),Q(3)]
):

    chi=b*b
    Z=charge**2/b**4

    internal_gradient=Q(0)

    L_constraint=lam*(Z*chi**2-charge**2)
    L_rigidity=L*internal_gradient

    assert L_constraint==0
    assert L_rigidity==0

    # No Maxwell term is included.

    auxiliary_on_shell=(
        L_constraint+L_rigidity
    )

    assert auxiliary_on_shell==0

    # This does not imply zero off-shell
    # metric variation or zero stress.

    pressure=-2*lam*charge**2

    if lam:
        assert pressure!=0

    cases+=1

assert cases==27*len(grid)

print("EXACT_AUXILIARY_CASES :=",cases)
print("AUXILIARY_ON_SHELL_ACTION := ZERO")
print("AUXILIARY_OFF_SHELL_STRESS := RETAINED")

print("=== FINAL STATUS ===")

print("MULTIPLIER_REACTION_IDENTITY := PASS")
print("GENERAL_VISIBLE_ACTION_CANCELLATION := PASS")
print("DIRECT_CONSTRAINED_RADION_FORCE := ZERO")
print("STANDARD_MAXWELL_POTENTIAL_PRESERVATION := FAIL")
print("AUXILIARY_SECTOR_ALGEBRA := PASS")
print("VARIATIONAL_ELIMINATION_CONSISTENCY := OPEN")
print("AUXILIARY_GAUGE_CONSTRAINT_ALGEBRA := OPEN")
print("DYNAMICAL_PROJECTOR_REALIZATION := OPEN")
print("GHOST_FREE_COMPLETION := OPEN")
print("KK_SPECTRUM_PRESERVATION := OPEN")
print("OBSERVATIONAL_VIABILITY := OPEN")
