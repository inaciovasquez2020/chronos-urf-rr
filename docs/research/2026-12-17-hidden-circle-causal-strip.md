# Hidden-circle causal strip: exact conditional probability

Research note — 2026-12-17. Status: **PAPER_PROVED for a specified flat product model**. Fresh Lean, numerical integration, physical-model identification and independent review: NOT_RUN / OPEN.

## Setup

Use units with speed of light 1. Consider flat (1+4)-dimensional product spacetime with one compact spatial circle of circumference L and visible coordinates (t,x) with x in R^3. Sample two independent points uniformly in the Alexandrov diamond between (-delta,0,0) and (+delta,0,0) with delta>0 and 2delta<L. The hidden-coordinate representatives in the diamond are unique in the interval centered at zero. For visible coordinates satisfying ||x|| <= delta-|t|, define

$$a=\sqrt{(\delta-|t|)^2-\|x\|^2}.$$

Define b in the same way for the other point. Hidden coordinates are independently uniform on [-a,a] and [-b,b] conditional on the two visible points (away from the measure-zero degenerate fibers). The projected density is proportional to 2a, not uniform in the four-dimensional visible diamond. The full five-dimensional diamond volume is V_5 = pi^2 delta^5 / 5: the radius of each spatial four-ball is delta-|t|.

For a visibly causally separated pair (in either time ordering), put c = sqrt((Delta t)^2-||Delta x||^2). If visibly spacelike, conditional causal comparability is zero. Nonwinding for the pair, not merely for each endpoint, follows from a+b+|Delta t| <= 2delta < L. Any longer deck translate has hidden distance at least L-(a+b)>|Delta t|, hence cannot provide an extra causal link.

## Exact strip area

Write x_+ = max(x,0). For a,b,c>=0,

$$A(a,b,c)=4ab-(a+b-c)_+^2+(|a-b|-c)_+^2.$$

This is the Lebesgue area of the rectangle [-a,a] x [-b,b] restricted by |y-z| <= c. Proof: the two complementary tails have equal area by simultaneous sign reversal. With y in [-a,a], z in [-b,b], transform to u=a-y, v=z+b. One tail is u+v < a+b-c in [0,2a] x [0,2b]. Its area is half of [(a+b-c)_+^2 - (b-a-c)_+^2 - (a-b-c)_+^2], by subtracting the portions beyond each side of the rectangle; a double-overlap term vanishes since c>=0. Subtract twice this tail from 4ab to obtain A.

The exact conditional probability for a,b>0 and visibly causal separation is

$$p_{\rm causal}=A(a,b,c)/(4ab).$$

It vanishes at c=0 and equals one for c>=a+b. For c<=|a-b|, A=4 min(a,b)c. These are conditional comparability probabilities, not a spacetime detection claim.

Under zero-one loss, the visible-only Bayes classifier chooses the larger of A and 4ab-A on the visibly causal domain. Its minimum error is the integral of min(A,4ab-A) over the two visible coordinates in that domain, divided by V_5^2. The error is strictly positive: at x_1=x_2=0, t_1=-delta/4 and t_2=delta/4 one has a=b=3delta/4, c=delta/2 and p=5/9. The integrand is positive on an open neighborhood by continuity, so no measurable visible-only decoder is perfect under this law.

## Boundaries

This derives the physical-coordinate formula for the explicitly flat, uniform, compact product model on paper. It does not identify a curved metric, justify actual event sampling, establish a fifth dimension, or assert the same law for a different weighting. It does not evaluate the full integrated error in closed form or supersede the separately scoped formal continuum-law certificate. See [PR #1401](https://github.com/inaciovasquez2020/chronos-urf-rr/pull/1401) for existing measure-theoretic work; the link is contextual, not an audit of its present source. Formal integration and empirical interpretation remain OPEN.

Base revision inspected: `868b7a7adf1d6a1ba5925bbac9e009c2d9026e4f` (remote main at preparation; no local checkout inspected).
