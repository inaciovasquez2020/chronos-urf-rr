# Chronos p42: mathematical closure checkpoint — 2026-12-10

**Status:** paper derivation from the archived physical integral, exact finite enumeration and arithmetic PASS; new Lean compilation NOT_RUN; GLOBAL_P42_LEAN OPEN. No repository changes or publication. Reference remote revision from parent receipt: 0e4fb7d8ce1d6c7a48ad03685539e56f7163f9d3. Actual Mac state unknown. This runtime lacks Lean and Lake, and GitHub DNS resolution failed. The parent archive and its SHA-256 manifest were successfully checked. The radial candidate is a localized uncompiled repair, not a verified theorem.

## Exact experiment and geometric input
Four IID volume-uniform events in the unit 3+1 Minkowski diamond; conditionally uniform linear extension. Null boundaries and coincidences have measure zero. Let P and F denote normalized causal past and future volumes of an event. In ordered null coordinates 0<a<b<1, density is 12(b-a)^2, P=a^2 b^2 and F=(1-a)^2(1-b)^2. These follow by radial angular integration and the fourth-power scaling of diamond volume. Conditional samples in a causal subdiamond are IID uniform in that subdiamond, which is related to the unit diamond by translation, Lorentz transformation and scaling.

For nonnegative integers r,s put A=2r+1, B=2s+1. By symmetry and expanding (b-a)^2, E[P^r F^s]=12(Beta(A+2,B)Beta(A,B)-Beta(A+1,B)^2)=12AB Beta(A,B)^2/((A+B)^2(A+B+1)). In particular the moments (1,0),(2,0),(3,0),(1,1),(2,1) are 1/20,1/105,1/336,1/2100,1/35280; time reversal swaps r,s.

## Reduced finite identity
For a strict poset R on four labels, f(R) is the fraction of its linear extensions whose first two vertices are comparable. Write R^op for its dual; time reversal gives equal expected f. Let e count ordered strict relations, w count all pairs of incoming or outgoing relations at a vertex, t count directed length-two paths, h count vertices with indegree 3 plus vertices with outdegree 3, k count vertices with degree pairs (1,2) or (2,1), and q indicate a total order. For motif M let m_M be its fraction of label permutations embedding all edges. Motifs use the following directed edges:
- N: 01,21,23.
- C: 03,12,23; use c=(m_C+m_Cop)/2.
- D: 30,31,02,12.
- B: 02,03,12,13.

The following identity is checked on every one of the 219 labeled strict posets by motif_audit.py (729 candidates, 16 isomorphism classes):

(f(R)+f(R^op))/2 = e/6 - w/12 + t/6 + h/4 - 11k/60 + 2q/15 - 16m_N/5 + 12c/5 - 6m_D/5 + 6m_B/5.

The first five feature expectations are respectively 12 E[P], 24 E[P^2], 24 E[PF], 8 E[P^3], 24 E[P^2F], i.e. 3/5,8/35,2/175,1/42,1/1470. These follow by conditioning on the central vertex and counting distinct labels. For q, choose the top (4 possibilities) and order the remaining three (6 possibilities); the probability of a prescribed chain of three in a diamond is E[PF]=1/2100. Thus E[q]=24 E[P^3]/2100=1/29400. The C motif has 3 events below its top, of which two must be in a prescribed causal order, so E[c]=E[P^3]/20=1/6720. D has 3 events above its bottom, of which two must lie below the third, so E[m_D]=E[F^3]/105=1/35280.

For N, condition on central ordered events X<Y. Its probability is E[1_{X<Y} F(X) P(Y)]. Use ordered null coordinates (a,b) for X and (c,d) for Y. The conditional relative cosine is uniform on [-1,1]. The causal probability is 1 on a<b<c<d, is (c-a)(d-b)/((b-a)(d-c)) on a<c<b<d, and is zero outside these two ordered regions up to null boundaries. This follows by solving the Minkowski separation inequality for the cosine; the conditions c>a,d>b are necessary. Integrate the corresponding polynomials with common factor (1-a)^2(1-b)^2 c^2 d^2, times 144. The full-region factor is (b-a)^2(d-c)^2, the partial-region factor is (b-a)(d-c)(c-a)(d-b). For ordered coordinates x1<...<x4 in (0,1), the integral of product x_i^k_i is product of 1/(i+sum_{j<=i}k_j). Exact integrations give 29663/5189184000 and 266113/72648576000, hence E[m_N]=953/705600.

Taking expectations gives p42=3557/42000+(6/5)E[m_B]. By conditioning on the two lower events, E[m_B]=E[W^+(X,Y)^2]. On comparable pairs the later event determines the common future. The contribution is 2E[PF^2]=1/17640. Thus p42=24919/294000+(6/5)J, with J the spacelike contribution.

## Spacelike integral evaluation
Start from the parent's freshly reproduced spacelikeMoment_explicit_integral. Let lambda,mu be logarithmic proper radii; x,z radial rapidities; eta relative rapidity; s=lambda+mu, d=lambda-mu. The radial slice H(s,d,eta) integrates sinh(x)sinh(z) over 0<x<lambda,0<z<mu, |x-z|<eta<x+z. With u=x+z,v=x-z, H is 1/4 times the integral of cosh(u)-cosh(v) over -eta<v<eta and eta<u<s-|v-d|, treating empty inner intervals as empty sets. For eta>0, |d|<eta, use Tonelli:

K=integral_{s>eta} exp(-8s) H ds = (1/32) integral_{-eta<v<eta, u>eta} exp(-8(u+|v-d|))(cosh(u)-cosh(v)) du dv.

The u-integrals of exp(-8u)cosh(u) and exp(-8u) equal exp(-8eta)(8cosh(eta)+sinh(eta))/63 and exp(-8eta)/8. Split the v-integrals at d. Their boundary terms cancel in K, giving exp(-8eta)[8(cosh(eta)-cosh(d))+sinh(eta)]/8064.

Set A=sinh(eta)+2cosh(eta)-2cosh(d). Normalization 96^2/4 and the mass squared give J=(2/7) integral_{eta>0, |d|<eta} exp(-12eta) A^2(4A-3sinh(eta))/sinh(eta) dd d_eta. Substitute r=exp(-eta), v=exp(d). Then A=(3/r+r)/2-v-v^-1. Integrate the finite Laurent expansion in v with dv/v on (r,1/r). The exact resulting inner integral, multiplied by 12r^3, is C(r^2)-L(r^2)log(r), where L(w)=243+1143w+513w^2+21w^3 and C(w)=-374-162w+486w^2+50w^3. With w=r^2, J=(1/42) integral_0^1 w^4[C(w)-L(w)log(w)/2]/(1-w) dw. Since C(w)/(1-w)=-374-536w-50w^2, the rational term is polynomial. The log term uses the Basel-tail identity for exponent n: integral_0^1 -w^n log(w)/(1-w) dw=pi^2/6-sum_{k=1}^n k^-2. The parent has a Lean-verified theorem of this form. Endpoint integrability follows from the cancellation and log(w)/(1-w) -> -1 at w=1, and w^4 log(w) -> 0 at w=0.

The exact result is J=80 pi^2/21-3316139/88200, hence p42=32 pi^2/7-13239637/294000. This is a mathematical derivation with exhaustive finite computational validation, not an end-to-end Lean theorem. The underlying physical integral is taken from the archived verified source, not recompiled in this runtime.

## Files
- archived_check.py: unchanged parent checker, replay output archived-replay.log.
- motif_audit.py: exact reduced finite identity and all rational physical moment values; two identical replays.
- TruncatedRadial.lean and radial-repair.diff: candidate only, NOT_RUN.
- parent-manifest-replay.log and parent-archive.sha256: parent integrity.

Remaining formalization: compile radialSlice_change, combine the existing domain/Tonelli/log moment lemmas with the exact scale and Laurent evaluations, formalize the reduced finite identity and rational motif bridges, and connect to actual IID sampling and uniform extensions. Full Lean build, axiom audit for new declarations and publication gates remain open. No novelty claim or external review.
