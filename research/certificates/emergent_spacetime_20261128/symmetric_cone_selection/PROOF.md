# Chronos — four-dimensional Lorentz cone rigidity within symmetric-cone event models

2026-11-28. Paper proof with imported classical symmetric-cone classification and beta integral; exact rational computation PASS; Lean NOT_RUN. This extends the preceding dimension-mixture theorem to a strictly larger model family, including non-Lorentzian cones and reducible products. It does not derive symmetric-cone membership or predict the benchmark moments from independent event dynamics. Novelty not established. No remote writes; local Mac and current remote head not inspected. The preceding dimension-rigidity and microscopic-scaling manifests both passed (3/3 each).

## 1. Model and chain probabilities
Let Ω be the open cone of squares (interior of the closed cone of squares) of a finite-dimensional Euclidean Jordan algebra with identity e. For positive-dimensional Ω, use the strict order x<y iff y−x∈Ω and draw k IID normalized Lebesgue points from D={x: x∈Ω,e−x∈Ω}. This interval has finite positive volume; the order is transitive and the induced law on finite unlabeled posets is invariant under relabeling. For reducible algebras use the product of factor intervals. Any interior endpoint in place of e yields the same statistics by transitivity of linear cone automorphisms. The model assumes homogeneity and self-duality of a proper cone via the Jordan-algebra representation; these are substantial assumptions, not derived here.

For an irreducible cone of Jordan rank r, real dimension N, and Peirce constant b, write a=N/r=1+(r−1)b/2. For rank 1 use the real ray and a=1. The standard cone gamma and beta identities are

    G(s)=c∏_{j=0}^{r−1} Γ(s−jb/2),
    ∫_{0<x<e} Δ(x)^(s−a) Δ(e−x)^(t−a) dx=G(s)G(t)/G(s+t),

where Δ is the Jordan determinant and s,t>a−1. The constant c depends on the Lebesgue normalization and cancels in the subsequent probabilities. For the interval with upper endpoint y in Ω, substitute x=P(y^(1/2))u, where P is the Jordan quadratic representation. It sends e to y, scales Δ by Δ(y), and has absolute Jacobian Δ(y)^a. The beta integral then acquires a factor Δ(y)^(s+t−a). Iteration (or the Riesz convolution identity) gives the volume of the set of k points in one specified strict chain from 0 to e as G(a)^(k+1)/G((k+1)a). For k=1, V(D)=G(a)^2/G(2a). To see the iteration, the convolution of j constant cone densities has density G(a)^j/G(ja) times Δ(y)^((j−1)a); integrate the next increment via the beta identity at s=ja,t=a. All integrals are nonnegative; boundaries do not affect the strict chain probability. Multiplying by k! disjoint chain permutations and dividing by V(D)^k yields

    c_k = k! G(2a)^k / (G(a)^(k−1) G((k+1)a)).

In particular p=c_2 and q=c_3. For a product of cones indexed by i, the fixed labeled chain probabilities multiply, so p=2∏(p_i/2), q=6∏(q_i/6).

Classical inputs: Faraut and Korányi, Analysis on Symmetric Cones (1994), Chapter VII, https://academic.oup.com/book/54470/chapter-abstract/422569136 ; Kołodziejek, Characterization of beta distribution on symmetric cones, https://doi.org/10.1016/j.jmva.2015.10.004 (cone gamma and beta identities, dimension relation); Euclidean Jordan algebra classification / Koecher–Vinberg correspondence, see e.g. https://doi.org/10.1007/s00220-022-04621-5 . These inputs are not formalized in Lean here. The rank-two specialization is also independently checked against the Minkowski chain formulas from the preceding certificate.

## 2. Uniform bound for irreducible rank ≥3
For r≥3, the classification gives b≥1 and a≥2. Put x_j=a−jb/2, so 1≤x_j≤a and x_(r−1)=1. The pair formula becomes

    p/2=∏ R(x_j,a),   R(x,a)=Γ(x+a)^2/[Γ(x)Γ(x+2a)].

Log-convexity of Γ gives R≤1. For x≤a, the log convexity gap is

    −log R(x,a)=∫_0^a∫_0^a ψ'(x+s+t) ds dt
        ≥∫_0^a∫_0^a (a+s+t)^(-1) ds dt
        =a log(27/16).

Here the usual trigamma series ψ'(z)=∑_{h≥0}(z+h)^(-2)≥∫_0^∞(z+t)^(-2)dt=1/z for z>0. Thus R(x,a)≤(16/27)^a≤(16/27)^2. The last factor admits the better bound R(1,a)≤R(1,2)=1/6, since its log derivative in a is 2ψ(1+a)−2ψ(1+2a)≤0. There are at least two other factors; all additional factors are at most one. Hence

    p ≤ 2(16/27)^4/6 = 65536/1594323 < 1/20.

This analytic inequality covers all higher ranks, including the exceptional rank-three octonionic algebra, not only the finitely many rank cases executed by the verifier.

## 3. Classification of all cases with p>1/20
A simple rank-one cone is a ray with p=q=1. Every irreducible rank-two cone is a Lorentz cone L_d of real dimension d≥3. The exact rank-two pair values are p_3=8/35, p_4=1/10, p_5=128/3003, p_6=1/56; the recurrence p_(d+2)/p_d=4(d+1)(d+2)/(3(3d+2)(3d+4)) makes both parity subsequences strictly decreasing. Therefore d≥5 implies p<1/20. The q values for L3 and L4 are 4/175 and 1/350, respectively. These identities follow from the cone gamma formula or the preceding flat Minkowski certificate.

Products can only reduce the p of any given factor, since each extra factor contributes at most 1/2. Two nonray factors have p≤2( (8/35)/2)^2<1/20, or already contain a factor with p≤1/20. A single L4 with at least one ray has p≤1/20. A single L3 with at least three rays has p≤(8/35)/8<1/20. An orthant of six or more rays has p≤1/32. Thus the only possibilities with p>1/20 are L4 itself, orthants with 1..5 rays, and L3 with 0..2 additional rays. This is an exhaustive classification for the inequality, not an assumption of bounded ambient dimension.

## 4. Sharp separation and mixture rigidity
Define s(p,q)=q−p/16+19/5600. At L4 the score is zero. For every p≤1/20, q≥0 implies s≥3/11200>1/16800. For the eight remaining cases the exact scores, in the same order as in COMPUTATION.txt, are 5269/5600, 583/4200, 1567/100800, 127/604800, 937/3628800, 67/5600, 1/16800, 23/50400. Consequently, for every nonzero finite-dimensional symmetric cone,

    s(p,q) ≥ (1/16800) * 1{Ω is not linearly isomorphic to L4}.

The bound is sharp, with equality at L3 × R_+ and L4. Linear cone isomorphisms preserve normalized interval-sampling laws (the Jacobian is constant), and L4 is linearly isomorphic to the positive-definite complex 2-by-2 Hermitian cone. Thus exact matching of p=1/10 and q=1/350 selects that order cone, up to linear isomorphism. This selects a cone, not a unique coordinate system, algebra multiplication or physical metric normalization.

Allow a random symmetric cone selected once per sampled order. Under any measurable such mixture the expected score is the score of the mixture moments. Hence Pr(Ω not isomorphic to L4) ≤ min(1,16800 s(p,q)). Equality holds for mixtures supported on L4 and L3 × R_+. In particular matching both benchmarks implies concentration on L4. If e2 and e3 are total variation errors of the two- and three-event laws from their 4D targets, then Pr(off-target cone) ≤ min(1,16800(e3+e2/16)). For every fixed k (indeed any finite k in the exact conditional IID model), the induced-order TV error is at most this probability because the on-target conditional law is the 4D law. This is conditional model selection, not a theorem for arbitrary exchangeable posets. The previous nonidentifiability and height counterexamples remain valid. A physical or discrete generating law must independently establish symmetric-cone structure and predict the two moments. Approximate lattice models also require their own coupling errors; the earlier refined Hermitian lattice theorem supplies such an error after L4 is selected.

## 5. Verification and exact open boundary
Run `python3 -B verify.py` with Python 3.13.5. The standard-library verifier computes gamma ratios using exact rational half-integer factorial formulas while tracking and checking cancellation of sqrt(pi). It checks rank-two formulas against an independent recurrence for dimensions 3..128; 55 higher-rank cases (real, complex, quaternionic ranks 3..20, plus the exceptional cone); the eight explicit score cases; the rational tail and product bounds; and 1001 exact mixtures attaining the sharp gap. An execution guard terminates as INCOMPLETE. A second execution matches COMPUTATION.txt exactly. These finite checks do not replace the unrestricted proof in sections 2–4. No Lean or lake binary available. No kernel proof or axiom audit; LEAN NOT_RUN. No Codex or Claude invoked. No external novelty review.

This strengthens the earlier conditional theorem by deriving the Lorentz cone and its dimension simultaneously within the entire symmetric-cone family. The weakest unresolved model-class bridge is to derive a finite-dimensional homogeneous self-dual proper cone (or a different sufficiently restrictive model family) from independently motivated intrinsic event axioms and to derive the observed chain probabilities rather than imposing them. No such dynamics is constructed here. EMERGENT_SPACETIME remains OPEN.
