# Vacuum Alexandrov volume: Kasner and plane-wave benchmarks

Date: 2026-12-10. Proposed research certificate, not a completed Chronos gravity theorem.
Target repository: inaciovasquez2020/chronos-urf-rr. Remote revision inspected: 0e4fb7d8ce1d6c7a48ad03685539e56f7163f9d3. Local Mac state not inspected.

## Exact coefficient calculation
For the Kasner metric `ds² = -dt² + t^(-2/3) dx² + t^(4/3)(dy²+dz²)`, center t=1 and endpoints t=1±ell, the support function of a light-reachable spatial section is the time integral of `sqrt(t^(2/3)n_x² + t^(-4/3)(n_y²+n_z²))`. The radial function is its minimum on `n·e=1`. The diamond cross-section is the radial minimum of the two reachable sets; the coordinate volume density is t. The symbolic script expands the normalized radial minimizer and accounts for the moving intersection of the two cones. Its exact arithmetic gives constant term 1, quadratic term 0, quartic coefficient 68/8505. The electric norm is E²=8/27, hence the candidate electric coefficient is 17/630.

For the Brinkmann metric `ds² = -2 du dv + dx²+dy²+a(x²-y²)du²`, endpoints (0,0,0,0) and (L,L,0,0), set z=sqrt(a)L, s=u/L. Before the first conjugate point, the normalized volume integral is 6 times the integral from 0 to 1 of `sqrt(sinh(zs)sin(zs)sinh(z(1-s))sin(z(1-s))/(z² sinh(z)sin(z)) )`. Since sinh(x)sin(x)=x²-x⁶/90+O(x¹⁰), the quartic coefficient in z is the integral of `6s(1-s)(1-s⁴-(1-s)⁴)/180`, equal to 1/252. Here ell=L/sqrt(2) and E²=B²=a²/2. If the universal fourth-order term is alpha E²+beta B², then alpha+beta=2/63, giving beta=1/210.

## Scope and limitations
- Exact symbolic coefficient computation: COMPUTATION_PASS (replayed, matching archived output). This does not constitute a Lean proof or a formal analytic remainder bound.
- Plane-wave coefficient: paper derivation under stated geometric hypotheses.
- Universal candidate: V/V_flat = 1 + ell^4(17 E²+3 B²)/630 + O(ell^5), CONDITIONAL on the local expansion and invariant classification, including derivative terms and moving boundaries.
- Comparison target: Jinzhao Wang, Geometry of Small Causal Diamonds, arXiv:1904.01034, Eq. (79). Suspected coefficient discrepancy; no confirmed erratum or novelty claim. Independent reviewer reproduced the plane-wave integral numerically and checked Kasner curvature normalization, but did not audit Wang's equations or the Kasner expansion.
- Physical density calibration, intrinsic gravitational dynamics, and observational fitting: OPEN / NOT_RUN. Lean: NOT_RUN.
- No repository writes or publication from this staging operation.

## Reproduce
Python 3.13.5, SymPy 1.14.0. Run `python3 verify.py > replay.txt` and `diff -u expected.txt replay.txt`. The optional numerical source is preserved as prior evidence and was not replayed in this staging audit.
