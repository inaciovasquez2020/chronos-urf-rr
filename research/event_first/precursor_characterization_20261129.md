# Maximal-birth precursor characterization of Minkowski pattern convergence

Date: 2026-11-29. Status: PROVED_PAPER; Lean NOT_RUN; independent review and novelty NOT_ESTABLISHED. Intrinsic generation, unconditional emergence and empirical confirmation OPEN.

## Setting

Let C_n be a deterministic nested sequence of finite strict posets on n events, with each new event maximal and all old relations unchanged. Write P_i for the strict past of birth i, d_i=|P_i| and b_i=d_i/(i-1) for i>=2. Use ordered injective uniform samples for labeled induced-pattern densities t_Q; equivalently use unlabeled densities consistently. Set t_Q=0 when the sample is too large. Let M be the uniform normalized four-dimensional Minkowski diamond with strict chronological order. Write q_Q=t_Q(M).

## Theorem

Full convergence t_Q(C_n)->q_Q for every finite Q is equivalent to both:

A. The empirical probability measures (1/(n-1)) sum_{i=2}^n delta_{b_i} converge weakly to the law of B=U^2, U~Beta(1,3).

B. For every fixed nonempty finite Q, (1/(n-1)) sum_{i=2}^n (t_Q(P_i)-q_Q)^2 ->0.

This is a deterministic sequence characterization, not an intrinsic stochastic generation mechanism.

## Necessity A

The probability that j ordered distinct vertices precede one distinguished vertex is sum_i (d_i)_j/(n)_{j+1}, where (x)_j is the falling factorial. Maximal births and preservation of old relations identify each final past with P_i. Full pattern convergence gives the limit M_j=E[V^j], where V is the normalized continuum past volume. Replacing falling factorials by powers changes the normalized sum by O_j(1/n). Thus A_j(n)=sum_{i<=n}d_i^j=M_j n^{j+1}+o(n^{j+1}).

For j>=1, summation by parts with weights (i-1)^(-j) gives (1/n)sum_{i=2}^n b_i^j -> (j+1)M_j. Indeed the endpoint term divided by n tends to M_j, and the weighted difference sum divided by n tends to j M_j, since (i-1)^(-j)-i^(-j)~j i^(-j-1); the little-o errors have vanishing Cesaro average. The same argument applies to bounded marks multiplying d_i^j.

In normalized null coordinates 0<=w<=u<=1 the 4D volume density is 12(u-w)^2 and V=(uw)^2. These follow by radial integration in three spatial dimensions and the Minkowski interval-volume scaling with the fourth power of proper time. Substitution w=uv gives
M_j=12/(4j+4) integral_0^1 v^(2j)(1-v)^2 dv
=6/[(j+1)(2j+1)(2j+2)(2j+3)].
Thus (j+1)M_j equals the jth moment of U^2. The zeroth empirical moment is one. Polynomial approximation on [0,1] proves weak convergence. In particular E[B]=1/10, E[B^2]=1/35, Var(B)=13/700, and F_B(b)=1-(1-sqrt(b))^3 for 0<=b<=1.

## Necessity B

Fix a pattern Q on j>=1 vertices and put T_i=t_Q(P_i), q=q_Q. Count ordered samples with a distinguished common upper vertex, and j predecessors inducing Q. This gives sum_i (d_i)_j T_i/(n)_{j+1}. In the continuum, the strict past within the diamond of almost every root is itself a positive-volume Alexandrov diamond, with normalized order law identical to M by translation, Lorentz isometry and positive dilation.

Next count two disjoint j-tuples of predecessors of a common root, each inducing Q, leaving cross relations unrestricted. Conditional continuum probability given the root is V^(2j) q^2. The count differs from sum_i d_i^(2j) T_i^2 by O_j(n^(2j)): collisions within or between tuples contribute at most O_j(d_i^(2j-1)) per root (small pasts are harmless). Counting one Q tuple and one unrestricted j-tuple likewise gives sum_i d_i^(2j)T_i up to the same error. These partial constraints are finite unions of complete induced patterns, so convergence applies. Along with the unrestricted count, their normalized limits are M_(2j) q^2, M_(2j) q and M_(2j). Applying the marked summation-by-parts argument to each yields
(1/n)sum_{i=2}^n b_i^(2j)(T_i-q)^2 ->0.
For any 0<delta<1, the unweighted mean is bounded by the fraction with b_i<delta plus delta^(-2j) times the weighted mean. By A its limsup is at most F_B(delta), which tends to zero as delta decreases to zero. This proves B.

## Sufficiency

Fix Q of size j and 0<epsilon,delta<1. By A, the fraction of b_i>1-delta converges to p_delta=(1-sqrt(1-delta))^3>0 (the boundary has zero probability). Subtracting prefix counts at floor((1-epsilon)n) shows that the last epsilon n births contain epsilon p_delta n+o(n) such indices. By B and Markov's inequality only o(n) indices up to n have |T_i-q|>delta. Hence for all sufficiently large n there exists i in that window with b_i>1-delta and |T_i-q|<=delta.

P_i is an induced subposet of C_n, with |P_i|/n >= (1-delta)(1-epsilon)-o(1). A uniform ordered injective j-sample from C_n, conditional on lying entirely in P_i, is uniform there. The probability of a vertex outside P_i is at most j(1-|P_i|/n) by the union bound. For sufficiently large n the precursor has at least j vertices. Therefore
|t_Q(C_n)-q| <= j(1-|P_i|/n)+delta.
Taking limsup and then epsilon,delta to zero proves full pattern convergence. No separate overlap hypothesis is required for this characterization.

## Scope

The result excludes asymptotically constant precursor fractions and positive-density deviations from precursor internal pattern laws. It does not prove the existence of any maximal-birth sequence satisfying A and B, nor construct an intrinsic law. B still quantifies over all finite patterns, so this is a characterization, not a finite test or automatic simplification of geometric selection. The sufficient argument in fact uses only positive limiting density of near-full precursors and the relevant density-one internal consistency.

The previously published conditional signed-metric reconstruction certificate is unchanged: https://github.com/inaciovasquez2020/chronos-urf-rr/tree/c9db5b710d8bd9865489c31d4ff4d0f3d4d81f5c/research/certificates/minkowski-reconstruction-20261129 . Its Lean verification does not extend to this paper proof. No new Lean or computational replay is claimed.
