# Chronos: sharp dimension-mixture rigidity from two chain statistics

Date: 2026-11-28. Extension of the algebraic continuum checkpoint. Prior repository source inspected at 64fbf6662c16efdc395c83c2a29eaeac0afefa92; local Mac state and current remote branch heads not inspected in this extension. No repository writes. Paper proof conditional on the flat-diamond model family and the published chain-abundance formula. Exact computation PASS; Lean NOT_RUN; novelty NOT_ESTABLISHED. Independent dynamical selection of Lorentzian geometry remains OPEN.

## Model and imported formula

For each positive integer d let nu_(d,k) be the induced k-event poset law of iid normalized volume samples in a flat d-dimensional Minkowski diamond. For d=1 take a total order almost surely. This model class presupposes flat Lorentzian causality but does not fix dimension. Write p_d=Pr(comparable pair), q_d=Pr(three-event chain). From Meyer's chain-abundance formula, as reproduced in Surya, *The causal set approach to quantum gravity*, Living Reviews in Relativity (2019), equation (19), https://doi.org/10.1007/s41114-019-0023-1, the expected k-chain count for Poisson density rho is rho^k V^k chi_k with chi_k=(1/k)(Gamma(d+1)/2)^(k-1) Gamma(d/2) Gamma(d)/(Gamma(kd/2) Gamma((k+1)d/2)). The unordered k-point chain probability is k! chi_k, since the expected number of unordered k-subsets is (rho V)^k/k!. Therefore p_d=Gamma(d+1) Gamma(d/2)/(2 Gamma(3d/2)), and q_d/p_d=Gamma(d+1) Gamma(d)/Gamma(2d)=1/binom(2d-1,d). Both formulas extend to d=1, where p_1=q_1=1 directly. This imports the flat-space geometric formula, rather than independently proving it or deriving spacetime.

## Sharp all-dimension inequality

Define s_d=q_d-p_d/8+27/2800. Then for all positive integer d,

    s_d >= (11/2800) * 1{d != 4}.

By the gamma recurrence, p_(d+2)/p_d=4(d+1)(d+2)/(3(3d+2)(3d+4)). The denominator minus numerator equals 23d^2+42d+16>0, so the two parity subsequences strictly decrease. The initial values p_1=1, p_2=1/2 imply p_3=8/35, p_4=1/10, p_5=128/3003, p_6=1/56. For d>=5, p_d<=max(p_5,p_6)=128/3003. Since q_d>=0, s_d>=27/2800-p_5/8=5183/1201200>11/2800. Direct substitution gives s_1=2477/2800, s_2=239/2100, s_3=11/2800, and s_4=0. This proves the inequality for every dimension, not only those checked by the verifier, and establishes sharpness at dimension 3. Equality is attained at d=3,4 only.

For any distribution w on positive integer dimensions, choose D according to w once per sampled poset, then sample conditional on D. Let p=E[p_D], q=E[q_D]. These expectations exist because probabilities are bounded. Taking expectations yields Pr(D!=4) <= (2800/11)(q-p/8+27/2800). The bound is attained for every mixture supported on {3,4}. In particular matching p=1/10 and q=1/350 forces D=4 almost surely. This is stronger than identifying a single dimension from a monotone pair statistic: arbitrary dimension mixtures cannot conceal a non-four component if both benchmarks match. It does not identify a Lorentzian cone among general posets.

## Quantitative propagation to every fixed induced law

Let e_2 and e_3 denote total variation distances of the mixture's induced two- and three-event distributions to the corresponding 4D targets. Since event probability errors are bounded by TV, |p-1/10|<=e_2, |q-1/350|<=e_3. The above inequality implies

    Pr(D!=4) <= min(1, (2800/11)(e_3+e_2/8)).

For any fixed k>=1 the mixture law is nu_k=sum_d w_d nu_(d,k); subtract nu_(4,k), and use convexity of TV, to get TV(nu_k,nu_(4,k)) <= Pr(D!=4). Thus e_2,e_3 -> 0 implies convergence of every fixed-size induced law even for n-dependent dimension distributions, PROVIDED each conditional model is the exact corresponding flat-diamond sampling law. This is not a universal low-moment convergence theorem for arbitrary posets or arbitrary dimension-varying lattice approximations. An approximate model requires control of its separate approximation errors. The sharpness asserted above is for the score-to-off-target-mass inequality, not necessarily the bound in terms of both TV errors or the full-k TV distance.

## Finite sample identification (optional consequence)

For n>=3 iid points conditional on D, let phat and qhat be the proportions of comparable unordered pairs and total-order unordered triples. Their expectations are p_D and q_D. Define shat=qhat-phat/8+27/2800. Replacing one iid point affects at most a 2/n fraction of pair indicators and 3/n fraction of triple indicators; consequently shat has bounded differences <=13/(4n). McDiarmid gives each one-sided deviation probability at threshold t>0 at most exp(-32 n t^2/169). Declare the dimension to be four if shat<11/5600 and not four otherwise. If D=4, s_D=0; if D!=4, s_D>=11/2800. Hence for either conditional case the misclassification probability is <=exp(-8 n (11/2800)^2/169). This nonoptimized finite-sample guarantee is uniform in integer d; taking expectations also covers a random latent dimension. This is statistical identification within the specified family, not a generative selection mechanism. It only tests whether dimension is four, not which other dimension applies.

## Verification and boundary

The stdlib exact verifier independently evaluates the gamma ratios via rational half-integer factorial factors (sqrt(pi) cancels) and via two-step recurrence for dimensions 1..256. Checks the parity-tail base, polynomial sign identity, sharp score gap, and 1001 rational mixtures of dimensions 3 and 4. Finite tests support the proof; the symbolic parity argument establishes the unrestricted positive-integer result. No Lean executable in the execution environment; full Lean formalization of the imported formula and mixture argument has not run. The earlier algebraic continuum checkpoint was also replayed byte-exactly, including its six lattice computations, and its original four-file manifest was checked. No Codex or Claude invoked. No claims of novel physical prediction, geometry-free emergence, intrinsic calibrated density, curved spacetime or Einstein dynamics. The remaining weakest missing object is a geometry-independent event law that forces flat Lorentzian-family membership and predicts the benchmark statistics rather than fitting them. The present theorem eliminates dimension ambiguity conditional on that model family; it cannot supply family membership or the benchmarks from bare event dynamics.
