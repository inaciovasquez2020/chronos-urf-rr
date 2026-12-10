# Chronos: local causal sphere and independent-spike obstruction

Date: 2026-12-10. Research note and exact-arithmetic benchmark; not a new physical theory or a derivation of gravity. Base revision: 0e4fb7d8ce1d6c7a48ad03685539e56f7163f9d3.

![Schematic: local null directions and causal relationships](causal-sphere.svg)

## 1. Local geometry (conditional on a Lorentzian continuum)

At an event p in a time-oriented four-dimensional Lorentzian manifold, the future null cone modulo positive rescaling is homeomorphic to S². Choose a unit future timelike vector U and normalize future null vectors k by -g(U,k)=1. Then k=U+n with n orthogonal to U and g(n,n)=1. Conversely each such n gives a normalized future null vector. This is a local sphere of directions, not a global spatial topology, physical spikes, or a preferred universal rest frame.

In flat spacetime, in an inertial frame with c=1, two events with radial spatial coordinates r₁,r₂ and separation angle θ are chronologically related (in time order) when Δt²>r₁²+r₂²−2r₁r₂ cos θ and Δt>0; use ≥ for causal order. Thus different radial directions can be causally related. For independently uniform directions on S² and fixed positive radii, the conditional comparability probability is clamp((|Δt|²−(r₁−r₂)²)/(4r₁r₂),0,1), because cos θ is uniform on [-1,1]. If a radius vanishes, comparability is determined by the remaining radius and |Δt|; coincident events are excluded in strict order.

A constructive, geometry-supplied benchmark: in the Minkowski diamond between (0,0) and (1,0), choose a fair side and X uniform on [0,1], set t=X^(1/4)/2 or 1−X^(1/4)/2 accordingly, R=min(t,1−t), and r=R Y^(1/3) for an independent uniform Y. Choose an independent uniform direction n on S² and set spatial position rn. This samples uniform four-volume: t has density 32R³, and each spatial slice is uniform on the ball. Apply the flat chronological relation above to independent samples. This construction assumes the geometry; it does not select it from intrinsic events.

## 2. Obstruction (paper proof)

Let an event model have a strict order given by a disjoint union of totally ordered chains, with no cross-chain relations. For an IID nonatomic sampling law, let w_i be its masses on positive-mass chains; allow zero-mass chains with no same-chain probability contribution. Distinct samples almost surely do not coincide. For countably many measurable chains (or under the stated same-chain probability formula), p₂=Σw_i² and p₃=Σw_i³. Cauchy–Schwarz gives p₂²≤(Σw_i)(Σw_i³)≤p₃. The unit four-dimensional Minkowski diamond instead has p₂=1/10 and p₃=1/350, with p₂²−p₃=1/140>0.

More generally every three distinct elements of a disjoint union of chains induce an antichain, a single comparable pair, or a chain; neither orientation of the two-edge fork can occur. The Minkowski probability of the union of the two fork types is 9/175. Taking this event in the definition of total variation gives d_TV≥9/175 for any three-event law supported on disjoint-chain orders, without a pair-matching hypothesis or any countability assumption. This does not exclude general interacting event networks, branching orders, or models containing a positive-mass common root.

## 3. Independent exact arithmetic replay

For the unit-duration diamond its volume is π/24, and the joint radial law is 96r² dr dt on 0≤r≤min(t,1−t). At a sampled event define A=(t²−r²)² and B=((1−t)²−r²)², the normalized past and future interval volumes (by Lorentz invariance and fourth-power volume scaling). Direct polynomial integration gives E[A]=E[B]=1/20, E[A²]=E[B²]=1/105 and E[AB]=1/2100.

Then p₂=2E[A], three-chain probability is 6E[AB], each fork probability is 3E[A²]−p₃ (or use B), one-pair probability follows from expected comparable pairs 3p₂, and the remaining mass is the antichain probability. The exact distribution in the order antichain, single pair, V, inverted V, chain is (53/70,33/175,9/350,9/350,1/350).

These probabilities already occur in the archived Lean-verified certificate [Minkowski three-event distribution](../minkowski_three_distribution_20261126/README.md). Its reported Lean status is not a fresh compilation of this note. The disjoint-chain exclusion and TV bound above are elementary paper consequences; novelty is not established.

Run `python3 -B verify.py` and compare with `expected.txt`. Python 3.13.5 standard library only; two fresh identical runs in the preparation environment. No stochastic tests, no external dependencies, and no new Lean build.

## 4. Research boundary and literature

PROVED: local null-sphere characterization under the metric hypotheses, conditional angular law, disjoint-chain obstruction. COMPUTATION_PASS: exact rational benchmark and bound arithmetic. OPEN: intrinsic event-generation law selecting a Lorentzian geometry, physical volume calibration, curved continuum reconstruction and gravitational dynamics. NOT_RUN: new Lean formalization and astronomical data fits. NOT_ESTABLISHED: novelty.

Background: Surya, The causal set approach to quantum gravity, https://doi.org/10.1007/s41114-019-0023-1 ; Roy, Sinha and Surya, Discrete geometry of a small causal diamond, https://doi.org/10.1103/PhysRevD.87.044046 ; Bautista, Ibort and Lafuente, On the space of light rays of a spacetime and a reconstruction theorem by Low, https://arxiv.org/abs/1309.7774 .

The accompanying vacuum-volume checkpoint is separate and conditional on a universal local expansion; neither note establishes an independently predictive Chronos gravity theory. The schematic is suitable for a public research page only with its scope caption intact.
