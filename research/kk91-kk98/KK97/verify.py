from fractions import Fraction as Q
from itertools import product

print("=== MEAN-SOURCE COMPATIBILITY ===")

cases=0

for d in range(2,25):

    for n in range(1,d):

        w=Q(n,d)

        for J1,J2 in product(
            range(-4,5),repeat=2
        ):

            mean=w*J1+(1-w)*J2

            f1=J1-mean
            f2=J2-mean

            assert w*f1+(1-w)*f2==0

            for chi,charge in product(
                [Q(1,2),Q(1),Q(3)],
                [Q(1,3),Q(1),Q(2)]
            ):

                Z=charge**2/chi**2

                lam=-chi*mean/(2*charge**2)

                assert 2*lam*Z*chi==-mean

                assert 2*lam*Z*chi-f1+J1==0
                assert 2*lam*Z*chi-f2+J2==0

                cases+=1

assert cases==sum(
    d-1 for d in range(2,25)
)*81*9

print("EXACT_MEAN_SOURCE_CASES :=",cases)
print("ZERO_MEAN_COMPATIBILITY := PASS")
print("LOCAL_COMPENSATOR_EQUATION := PASS")

print("=== EXACT FOURIER POISSON INVERSION ===")

cases=0
rank_cases=0

for n,m in product(range(-24,25),repeat=2):

    if not (n or m):
        continue

    for b in [
        Q(1,4),Q(1,2),Q(1),Q(2),Q(4)
    ]:

        # h_ab = b^2 delta_ab.
        #
        # Laplacian eigenvalue:
        # -(n^2+m^2)/b^2.

        eig=Q(n*n+m*m)/(b*b)

        assert eig>0

        for J in [
            Q(-3),Q(-1),Q(0),
            Q(1,7),Q(1),Q(3)
        ]:

            phi=-J/eig

            assert -eig*phi==J

            # Represent L = i*v exp(i*k*y).
            #
            # v = h^(-1) k phi.
            #
            # Divergence coefficient = -k dot v.

            v1=Q(n)*phi/(b*b)
            v2=Q(m)*phi/(b*b)

            divergence=-n*v1-m*v2

            assert divergence==J

            cases+=1

        # Transverse kernel vector.

        T1=-m
        T2=n

        assert n*T1+m*T2==0
        assert T1*T1+T2*T2>0

        # Longitudinal/transverse basis
        # determinant is nonzero.

        determinant=n*T2-m*T1

        assert determinant==n*n+m*m
        assert determinant>0

        rank_cases+=1

assert cases==(49**2-1)*5*6
assert rank_cases==(49**2-1)*5

print("EXACT_FOURIER_INVERSION_CASES :=",cases)
print("EXACT_MODE_RANK_CASES :=",rank_cases)
print("NONZERO_MODE_POISSON_INVERSION := PASS")
print("DIVERGENCE_OPERATOR_RANK := ONE")
print("TRANSVERSE_KERNEL_DIMENSION := ONE")

print("=== REDUCED VARIATIONAL IDENTITY ===")

cases=0

# Finite-dimensional diagnostic:
#
# S(x,a,lam) =
# W(x) + V(a) + lam*(a-f(x)).
#
# Auxiliary equations:
#
# a=f(x)
# lam=-V'(a)
#
# Retained derivative:
#
# partial_x S = W'(x)-lam*f'(x).
#
# Reduced derivative:
#
# dS_red/dx = W'(x)+V'(a)*f'(x).

grid=[
    Q(-3),Q(-1),Q(-1,2),Q(0),
    Q(1,2),Q(1),Q(3)
]

for Wp,Vp,fp in product(grid,repeat=3):

    lam=-Vp

    assert Vp+lam==0

    retained=Wp-lam*fp

    reduced=Wp+Vp*fp

    assert retained==reduced

    cases+=1

assert cases==len(grid)**3

print("EXACT_VARIATIONAL_CHAIN_CASES :=",cases)
print("AUXILIARY_REACTION_RETAINED := PASS")
print("REDUCED_VARIATIONAL_IDENTITY := PASS")

print("=== FINAL STATUS ===")

print("STATIC_AUXILIARY_GAUGE_EQUATION := PASS")
print("MEAN_MULTIPLIER_COMPATIBILITY := PASS")
print("NONUNIFORM_SOURCE_POISSON_SOLVABILITY := PASS")
print("STATIC_LONGITUDINAL_ELIMINATION := PASS")
print("TRANSVERSE_MULTIPLIER_KERNEL := PRESENT")
print("STATIC_VARIATIONAL_REDUCTION := CONDITIONAL")
print("FULL_TIME_DEPENDENT_BIANCHI_CONSTRAINT := OPEN")
print("DYNAMICAL_PROJECTOR_REALIZATION := OPEN")
print("HAMILTONIAN_CONSTRAINT_ALGEBRA := OPEN")
print("GHOST_FREE_COMPLETION := OPEN")
print("KK_SPECTRUM_PRESERVATION := OPEN")
print("OBSERVATIONAL_VIABILITY := OPEN")
