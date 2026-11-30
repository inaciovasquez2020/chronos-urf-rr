# Chronos generalized growth audit

Paper proofs and exact finite replay. The Lean source snapshots are inputs. No Lean compiler was available in this execution environment.

## Scalar normalization and covariance

Write (B_r(m)=\sum_{j=0}^r\binom rj t_{m+j}), (D_r(m)=\sum_{j=0}^r\binom rj |t_{m+j}|^2), and (R_r(m)=|B_r(m)|^2-D_r(m)).

In a finite poset (P), the subsets with down-closure (I) are precisely the subsets of (I) that contain every maximal element of (I). Grouping by closure therefore yields (\sum_I\Lambda(|I|,|\max I|)=Z_n). For the antichain, diagonal normalization is exactly (R_n(0)=0). For every other (P), its unnormalized diagonal mass minus the antichain mass is the sum over ideals (I) of (R_{|I|-|\max I|}(|\max I|)). In particular, when (P) is a star with (r) leaves below a single top and (j) isolated elements, the sum is (\sum_{h=0}^j\binom jh R_r(1+h)). The inverse binomial transform has coefficients ((-1)^{j-h}\binom jh). Equivalently, use triangular induction since the coefficient of (R_r(1+j)) is one.

The predecessor ideal for each birth is exactly its strict past in the terminal poset, under any natural labeling. Its numerator depends only on that past, and the denominator product has one factor (Z_n) for each size. This proves covariance of complex history products, including vanishing products. Diagonal normalization additionally gives an additive cylinder law on naturally labeled histories by assigning the squared product. Sum these masses when observing unlabeled events.

When all finite states are normalized, (R_1(m)=R_2(m)=0) for (m\ge0), using the antichain for (m=0). For any sequence (v), its first residual is (2\operatorname{Re}(v_m\overline{v_{m+1}})). Its second residual, with the first residuals zero, is (2|v_{m+1}|^2+2\operatorname{Re}(v_m\overline{v_{m+2}})). Hence the requested identities. In any complex sequence with those identities and (v_0\ne0), if (v_1=0), a first later nonzero term would have zero preceding term in the second-neighbor equation centered there, a contradiction. If (v_1\ne0), the second-neighbor identity forces each subsequent term nonzero. Consecutive terms lie on orthogonal real lines, so (v_{m+2}=-|v_{m+1}|^2v_m/|v_m|^2). This fixes the common ratio (iy), where (y\in\mathbb R). Applying this with (v=t) gives (t_k=(iy)^k).

Conversely (B_r(m)=(iy)^m(1+iy)^r), so every residual vanishes and all denominators are nonzero. A normalized squared transition is (p^m(1-p)^{n-s}) with (p=y^2/(1+y^2)). Independent forward edges of probability (p) produce this kernel after taking transitive closure, because the chosen subset must contain the maxima of (I) and exclude everything outside (I).

## Reachable states suffice

Reachability means positive squared cylinder mass from the empty poset. Every antichain is reachable by empty-ideal births. Suppose (d\ge1) is the first index with (t_d\ne0). The star on (d+1) points, with (d) incomparable leaves, is reachable via its final amplitude (t_d/Z_d). Adding (j) isolates maintains reachability. The star transform gives (R_d(m)=0) for (m\ge1), and the antichain gives (m=0).

Inductively, let (P) be the reachable poset with (d) leaves below a chain, of total size (k+1), and assume (R_r(m)=0) for (d\le r\le k) and all (m). Appending a top above (P) is possible because its numerator is (B_k(1)) and (|B_k(1)|^2=D_k(1)\ge\binom{k}{d-1}|t_d|^2>0). Call the result (Q). An ideal in (Q) missing its new top contributes only residuals with first index zero or between (d) and (k), even with additional isolates. Every ideal containing the new top contains all of (Q) plus some isolates. For (Q) with (j) isolates, diagonal normalization gives (\sum_h\binom jh R_{k+1}(1+h)=0). Inverting the transform and using the antichain establishes the induction.

Let (v_m=B_d(m)). Pascal's identity implies its residual in row (r) vanishes, because (|B_{d+r}(m)|^2=D_{d+r}(m)=\sum_j\binom rj |v_{m+j}|^2). Since (|v_0|^2=D_d(0)\ge1), the earlier classification gives (v_m=A(iy)^m). Solving the constant-coefficient difference equation ((1+E)^d t=v), where (E) shifts (m) forward, yields
$$
t_m=a(iy)^m+(-1)^m P(m),\qquad a=A/(1+iy)^d,\qquad \deg P<d.
$$
Indeed the homogeneous equation becomes a vanishing (d)-th forward difference after multiplying by ((-1)^m). The formula includes (y=0), with powers at exponent zero defined as one.

Use (R_d(m)=0), cancel the squared geometric part, and denote the degree of a hypothetical nonzero (P) by (h). The remaining equation is a weighted sum of (|P(m+j)|^2), with leading term (2^d|c|^2m^{2h}) for leading coefficient (c), plus
$$
2\operatorname{Re}\left[a(-iy)^m\sum_{j=0}^d\binom dj(-iy)^j\overline{P(m+j)}\right]=0.
$$
For (|y|<1) the cross term tends to zero. For (|y|>1) its leading coefficient after extracting ((-iy)^m m^h) is (a(1-iy)^d\overline c\ne0), so on some residue class modulo four the real cross term dominates. For (|y|=1) and (h>0), the squared term dominates. For (|y|=1) and (h=0), sum over four consecutive (m) to cancel the cross term and retain a strictly positive squared term. These contradictions give (P=0). Then (t_0=1) gives (a=1), and the existence of (t_d\ne0) forces (d=1). If no (d) exists the law is the antichain. Thus the reachable and all-state classifications coincide.

## Asymptotic and exchangeability tests

For fixed (p>0), vertices with birth gap (g) fail to be comparable with probability at most ((1-p^2)^{g-1}), by independent two-edge paths through the (g-1) intermediates. For a suitable (L_n=O(\log n)), a union bound over (n^2) pairs gives a summable failure probability for gaps at least (L_n). Almost surely eventually every such pair is comparable. A uniform fixed-size sample then induces a chain with conditional probability (1-O(\log n/n)), since only (O(n\log n)) pairs are close. An adversarial adjacent pair has comparability probability (p), so convergence here concerns uniform sampling. Spacing by (L_n) proves the requested height bound. A stronger bound follows by scanning vertices and appending the next one when its direct edge from the current endpoint exists. Each trial uses a fresh edge, with conditional success probability (p), so the strong law gives \(\liminf H_n/n\ge p\) almost surely. Hence (H_n/n^{1/4}\to\infty). At (p=0), the height is one for every nonempty prefix.

For a fixed-coupling mixture, bounded convergence gives the same limiting probability (\Pr(p>0)) for pair comparability and triple chains. This precludes the distinct target values (1/10) and (1/350).

For a random strict order on \(\mathbb N\) invariant under finite relabelings, fix distinct (x,z). Enumerate all other labels as (b_n). The measurable indicators of (x\prec b_n\prec z) have equal expectations by transpositions fixing (x,z). If each open interval is a.s. finite, the indicators tend to zero almost surely. Dominated convergence forces their common expectation to vanish. For incomparable endpoints the interval is empty by transitivity. Every distinct ordered triple thus has probability zero of being a chain in that orientation. Taking the countable union over ordered triples gives almost surely no three-chain. Strictness ensures no repeated-label chain. This gives the paper specialization of the supplied Lean lemma. Finite-window endpoint counting independently gives the interval population bound in the other supplied source.

## Operator covariance and observations

Let (F_h=K_n\cdots K_1) on history (h). For two independent maximal births (a,b) with old-past ideals (I,J), strict operator covariance follows from
$$
K(P+a,J)K(P,I)=K(P+b,I)K(P,J).
$$
Natural labelings are connected by adjacent swaps of incomparable vertices, and the transitions must also transport equivariantly under relabeling. For root histories, equality need only hold after right multiplication by the preceding product, and this weaker equality is necessary on the actual prefix images. Equality up to a unit scalar gives the same instrument. For probability covariance at a given terminal prefix for every input density matrix, the exact condition is equality of (F_h^\dagger F_h) across its natural labelings. To preserve all future probabilities with fixed future instruments, the same effect equality must hold after each common continuation, or equality of the whole instruments suffices.

Completeness implies \(\sum_I \operatorname{tr}(K(P,I)F_h\rho F_h^\dagger K(P,I)^\dagger)=\operatorname{tr}(F_h\rho F_h^\dagger)\). It yields a consistent additive cylinder law and can be pushed forward to unlabeled observations. It does not imply that coherent sums over cylinder amplitudes are additive. Ideals and maximal insertions preserve transitivity and earlier strict pasts.

The exact rational replay uses (K(P,I)=U_{n+1}\operatorname{diag}(a_p(P,I),1_{I=\varnothing})U_n^T) with (a_p=(3/5)^m(4/5)^{n-s}), (p=9/25), and rational orthogonal gauges. Its products include noncommuting matrices, but a change of moving frame diagonalizes the process. Its observed law is a fixed-percolation mixture. This example tests strict diamonds and completeness exhaustively through parent size five.

A different qubit construction gives incompatible effects and a law outside every fixed-percolation mixture. Take four covariant scalar cylinder laws (q_j(P)): percolation (p=9/25), deterministic chain, deterministic antichain, and two disjoint chains generated by fair IID binary colors, ordering each color in birth order. For the last law each prescribed naturally labeled cylinder with at most two chain components has mass (2^{1-n}) for (n\ge1), and all other cylinders have zero mass. Use
$$
E_0=I/4,\quad E_1=\operatorname{diag}(1,0)/8,\quad
E_2=\begin{pmatrix}1&1\\1&1\end{pmatrix}/8,\quad
E_3=I-E_0-E_1-E_2.
$$
The effects are positive, sum to identity, and (E_3) is positive definite. Set (M(P)=\sum_j q_j(P)E_j). It is positive definite even on adversarial finite posets, because (q_0(P)>0). Take (K(P,I)=M(P+I)^{1/2}M(P)^{-1/2}). The products telescope and strict diamonds hold. Cylinder consistency of each scalar law gives \(\sum_I M(P+I)=M(P)\) and hence completeness.

At the two-point antichain, the birth over both points has child matrix ((1-p)p^2 E_0). The empty birth has child matrix ((1-p)^3E_0+E_2). Since (M(P)=(1-p)E_0+E_2+E_3/2) fails to commute with (E_2), the two conditional effects fail to commute. The replay checks this witness using the rational adjugate of (M(P)), avoiding square-root rounding. The recorded causal cylinder law remains a classical mixture with sector weights (\operatorname{tr}(\rho E_j)), although the transition effects have no simultaneous diagonalization in the same parent basis.

In the color sector, pair and triple-chain probabilities tend to (1/2,1/4), by the strong law for color frequencies. Its weight is strictly positive for every input state, so the observed distribution cannot be a mixture of fixed percolations, whose limiting pair densities take only values zero and one. Disjoint uniformly sampled pairs have limiting covariance equal to the variance of the sector pair density, which is positive, for example at maximally mixed input. The color sector height is at least (n/2) deterministically. For any input the limiting triple-chain probability is at least half the limiting pair comparability, so this family fails both the joint statistics and almost-sure microscopic height targets. The construction encodes no spacetime distribution or dimension.

The general operator test still requires a dimension-free covariant instrument with a proof of both target densities and nondegenerate (n^{1/4}) height. Completeness and covariance alone also encompass every classical covariant cylinder law via scalar square roots, so a universal operator obstruction would need correspondingly stronger hypotheses or a theorem for classical covariant growth as well.

## Integration with the pinned Chronos certificates

Remote revision 0e4fb7d8ce1d6c7a48ad03685539e56f7163f9d3. The repository benchmark in docs/math/EVENT_FIRST_SPACETIME_AUDIT.md uses unoriented subsets and establishes the target pair and triple probabilities. Its finite-prefix mismatch p versus p² is a separate rejection from the induced-sample limit proved here. Rideout and Sorkin's classical sequential-growth paper (DOI 10.1103/PhysRevD.61.024002) supplies prior context for the subset-selection percolation interpretation.

The height_obstruction certificate under research/certificates/emergent_spacetime_20261128 shows that antichain inflation can preserve all fixed-size induced limits and force normalized height to zero. Hence any operator candidate needs a separate height proof even if its induced laws agree with the reference. The order_symmetry certificate requires transitivity on all boundary rays in a limiting ordered vector space, with an order unit. Diamond covariance on growth histories supplies no such vector-space hypothesis. The dimension_rigidity certificate identifies dimension four from both moments inside the model class of mixtures of exact flat Minkowski diamonds. It cannot infer cone structure or justify height from those moments in general posets.

The exchangeability no-three-chain result applies to an infinite law invariant on a fixed countable label set and with a.s. finite open intervals. Covariance under natural histories does not impose that joint condition. Establishing an applicable weaker symmetry condition, with a topology and scale for the limit, remains a distinct problem.
