# Chronos cycle VI — full-sequence covariant benchmark construction and diffuse-sector necessity

Remote main re-inspected: `0e4fb7d8ce1d6c7a48ad03685539e56f7163f9d3` (tree `9a71bfc635cd75a6a7976a03bf31a4543b9a8534`, merge #1414). Lean 4.29.0; mathlib 69cbc416b3f58ba11e331db067644d0508e78341 from previous pinned source inspection. Local Mac uninspected; no Lean/lake executable here. Paper proofs and bounded exact computation, no repository writes, no Codex execution in this turn. Novelty not established.

## 1. Model and exact calibrated parameters

For x in [0,1/22], define v_i=(1-x)/21 for i=1,...,21 and v_22=x. Write S_k=sum_i v_i^k, S_1=1, c=2/5-2 S_2. Two groups A,B of 22 streams each have weights w_{A,i}=w_{B,i}=v_i/2. Hence 32/105 <= c <= 17/55 < 1. Define

    p=S_2/2+c/4=1/10,
    q=S_3/4+(c+c^2)S_2/8.

At x=0, q=2717/926100>1/350; at x=1/22, q=1499/532400<1/350. Continuity gives an interior root x_* with q=1/350. Both S_2 and S_3 are strictly decreasing for 0<x<1/22, by differentiation. For s in [1/22,1/21] let c(s)=2/5-2s. Then d[(c+c^2)s]/ds = c+c^2-2s(1+2c)>0, since it is at least 32/105-(2/21)(1+34/55)>0. Thus q is strictly decreasing and the root is unique. The root is real algebraic (a polynomial equation with rational coefficients), specified exactly by the equation and isolating interval; the verifier further brackets it by rational bisection. Approximately x_*=0.01970707857, c=0.30770190860. All 44 weights are positive, and the exact bracket proves min_i w_i>1/200. The calibrated parameters are not selected by independent physics.

Let F(h)=(h(h+1)/2)^2 for integer h>=0, the total population of the first h layers of sizes 1^3,2^3,...,h^3. Each stream consists of vertices (stream,layer,slot) with slot=1,...,layer^3. Within a stream, strictly earlier layers precede strictly later layers; distinct vertices within a layer are incomparable. No comparisons between different streams of the same group. No B-to-A comparisons.

Choose the fixed population delay D=10,000,000. For an A-stream i and B-stream j define t_ij(l) to be the largest integer t>=0 satisfying

    F(t) <= c (w_i/w_j) max(0,F(l-1)-D).

This is well-defined and nondecreasing in l. Every vertex in A_i of layer a precedes every vertex in B_j of layer l exactly when a<=t_ij(l). The integer cumulative threshold is a precise implementation of the asymptotic layer slope (c w_i/w_j)^(1/4); it avoids rounding ambiguities. These are all the relations. Transitivity follows from within-stream layer order and monotonicity of thresholds. No chain can cross from B to A. Every vertex has a finite past, since all thresholds for a finite layer are finite and there are finitely many streams. The underlying countable poset has no supplied spacetime or metric.

## 2. Infinite conditioning and explicit survival bound

Generate iid stream choices with weights w, taking the next slot in the chosen stream each time. Initially this is only a scheduling process: a birth is legal if all predecessors in the fixed countable poset have already appeared. Let E be the event every birth is legal. Let N_i(n) be the stream count after n choices. Set delta=1/4 and G_n={for all i, |N_i(n)-nw_i|<=delta n w_i}.

For the next B_j birth at layer l, F(l-1)<=N_j(n). Its required population from A_i is F(t_ij(l)). When n<=D, this requirement is zero. For n>D, on G_n,

    F(t_ij(l)) <= c (w_i/w_j) N_j(n)
      <= c(1+delta)w_i n < (1-delta)w_i n <= N_i(n).

The strict inequality follows from c<=17/55. Same-stream births are legal by construction, and A births have no cross predecessors. Consequently all G_n for n>D imply E.

Hoeffding's inequality for each binomial marginal gives P(G_n^c)<=88 exp(-n/320000), using min w_i>1/200 and 2 delta^2 (1/200)^2=1/320000. A union bound and e^u>=1+u give

    P(E^c) <= 88 sum_{n>D} exp(-n/320000)
            <= 88*320001 exp(-D/320000)
            < 88*320001/2^31 = 3520011/268435456 < 1/2.

Here D/320000=31.25 and e>2. The large delay is an explicit conservative existence choice, not a physical scale or an optimized computational parameter. No population of size D is allocated by the verifier. This proves P(E)>0 (in fact >1-3520011/268435456). Condition the iid sequence on E. Every birth is legal, all stream counts still satisfy their almost-sure strong laws N_i(n)/n->w_i, and every abstract vertex is eventually born.

For finite horizon M>=D, let E_M be legality through the first M births. Then E_M\E is contained in union_{n>=M} G_n^c. The total variation distance of the conditional schedule laws given E_M and E equals 1-P(E)/P(E_M), at most 2*88 sum_{n>=M} exp(-n/320000). Thus the infinite conditioning law admits finite-horizon approximation with an explicit error bound (not an efficient algorithm). Finite conditional probabilities are algebraic, computed by summation over legal words/count states; no large-horizon calculation is claimed.

## 3. Covariance, Markov kernel, observation consistency

For a legal finite stream word u with terminal count vector N, its probability under conditioning on E is

    (product_i w_i^N_i) s(N)/P(E),

where s(N) is the probability of all future choices being legal from that ideal. Future legality depends only on counts: fixed initial slots in each stream determine the ideal, and every slot within one layer has identical predecessor and successor relations outside the layer. In particular s(N) is independent of the natural order by which the ideal was reached. On states with s(N)>0 the conditional Markov transition to stream i is w_i s(N+e_i)/s(N) for legal births and zero otherwise. The one-step survival identity normalizes the row. This is the usual conditioning (Doob transform), not a new quantum mechanism.

For any two naturally labeled presentations of the same terminal finite causet, fix an isomorphism between their event labels. For each legal word producing the first presentation, permute the stream assignments by that isomorphism. The resulting word has the same counts. Relative order of distinct layers within each stream is preserved because all cross-layer pairs in that stream are comparable. Permutations within a layer only permute indistinguishable slots, so the new presentation is exactly the relabeled order. The terminal ideal is unchanged as a subset of the fixed countable poset, and its natural extension is legal at every prefix. The inverse isomorphism gives a bijection of words; their conditional probabilities agree by the count-state formula. Summing proves natural-label covariance even when stream assignments are hidden. Consistency follows because this is a single probability measure on infinite words. The order-only law admits an additive scalar history instrument via square roots of conditional transition probabilities; no operational quantum nonclassicality or coherent interference is thereby established.

## 4. All fixed-size limits of this construction and height

Almost surely N_i(n)/n->w_i>0. For a vertex of rank r within a stream in layer l, F(l-1)<r<=F(l), and F(l)-F(l-1)=l^3. The maximum layer size in any positive-weight stream is O(n^(3/4)), hence negligible relative to its population. A uniform event from that stream has r/N_i(n) converging in law to U uniform on [0,1]; the scaled values F(l-1)/N_i(n) and F(l)/N_i(n) differ uniformly from scaled rank by o(1).

Sampling a fixed k events without replacement differs from iid sampling from the finite population by at most binom(k,2)/n in TV (collision coupling). Thus the empirical induced-order distributions converge almost surely to the order kernel with iid stream choices of weights w and iid normalized ranks U: within each stream order by rank, across A_i->B_j compare iff U_A<c U_B, and otherwise incomparable. Indeed the exact cross comparison is F(a)<=c(w_i/w_j) max(0,F(l-1)-D); divide by N_i(n), use N_j(n)/N_i(n)->w_j/w_i and the uniform rank approximations. Boundary equalities have zero probability, as do tied continuum ranks. This proves convergence of all fixed-k pattern laws to this explicit non-Minkowski limit, not to the target.

For a total k-chain, either all events are in one stream, or a>0 are in one A stream and b=k-a>0 in one B stream. In the latter case the rank condition is max(U_A)<c min(U_B). Its probability is c^a E[min(U_B)^a] = c^a a! b!/(a+b)! by the beta integral. Multiplying by binom(k,a) and stream probabilities gives c^a w_i^a w_j^b. Therefore the limit chain density is

    q_k = sum_i w_i^k + sum_{i in A,j in B} sum_{a=1}^{k-1} c^a w_i^a w_j^(k-a)
        = 2^(1-k) S_k + 2^(-k) sum_{a=1}^{k-1} c^a S_a S_(k-a).

At k=2,3 this yields the exactly calibrated p and q in Section 1.

For height, let h_i(n) be the number of started layers in stream i. F(h_i-1)<N_i<=F(h_i) for nonempty stream, so h_i/n^(1/4)->(4w_i)^(1/4). One event per started layer is a chain. For a mixed chain crossing A_i->B_j at B-layer l, its length is at most t_ij(l)+h_j-l+1. Since F(t)>=t^4/4 and F(l-1)<=l^4/4, t_ij(l)<=(c w_i/w_j)^(1/4) l. Thus mixed length <=max(h_j,(c w_i/w_j)^(1/4) h_j)+1. Its limiting upper normalized bound is max((4w_j)^(1/4),(4c w_i)^(1/4)), no larger than the largest standalone normalized height because c<1. Finitely many streams/pairs and standalone lower bounds establish almost surely

    H_n/n^(1/4) -> (4 max_i w_i)^(1/4) > 0.

The value is approximately 0.5527664 in this model. Matching the exponent, or one height constant by calibration, is not uniform local interval-distance recovery.

## 5. Four-chain rejection

At k=4 the formula gives q_4=S_4/8+(c+c^3)S_3/16+c^2 S_2^2/16. By Jensen, S_4>=1/22^3 and S_3>=1/22^2. Consequently

    q_4 >= 1/(8*22^3) + (32/105)/(16*22^2)
         = 457/8944320 > 1/29400.

The difference is at least 5347/313051200. The desired Minkowski four-chain probability is 1/29400 (prior Chronos exact chain benchmarks). Thus the limiting four-event TV discrepancy is at least this positive rational. The construction is a counterexample to sufficiency of the three low-order benchmarks even with full-sequence covariance and past-finiteness; not a viable full geometry generator.

## 6. General diffuse-sector necessity (no covariant or quantum hypothesis needed)

For a finite poset P_n of n vertices let S_n be any vertex subset of size s_n>=k, and let eta_n be the proportion of incomparable unordered pairs within S_n. Conditional on a uniform k-subset of P_n lying within S_n, each of its binom(k,2) pairs is uniform within S_n. Union bound gives

    chain_k(P_n) >= [binom(s_n,k)/binom(n,k)] max(0,1-binom(k,2) eta_n).

Assume the induced fixed-k laws converge to the 4D Minkowski diamond law for every fixed k, and eta_n->0. If limsup s_n/n=w>0, take a subsequence with ratio->w. Passing to the limit for every fixed k yields Q_chain(k)>=w^k.

For the reference diamond, the fractional future volume J has moments E[J^s]=6/((s+1)(2s+1)(2s+2)(2s+3)), as in the prior Chronos benchmark certificate. Directly, the normalized null-coordinate density 12(v-u)^2 on 0<u<v<1 and J=(1-u)^2(1-v)^2 yield this moment by substituting x=1-v, y=1-u and x/y=t. Conditioning on the least of k iid events gives Q_chain(k)=k E[J^(k-1)] Q_chain(k-1), by similarity of the future Alexandrov diamond. Thus Q_chain(1)=1 and

    Q_chain(k)/Q_chain(k-1)=6/[(2k-1)(2k)(2k+1)] -> 0.

In particular Q_chain(k)^(1/k)->0: for any epsilon>0, all ratios after a fixed index are <=epsilon, bounding the root limsup by epsilon. This contradicts w>0. Therefore every asymptotically chainlike subset must have o(n) size. The proof also applies in probability using subsequences, or to limiting expected patterns by a positive-probability lower bound on the subset mass and small eta. No exact embeddability is required. This excludes any fixed finite number of internally asymptotically chainlike streams, and any fixed countable family with a persistent positive-weight chainlike stream, regardless of arbitrary inter-stream causal overlap or quantum generation mechanism. It does not exclude an unbounded population of individually diffuse streams or models without a stream decomposition. In the present 44-stream model, one stream has mass at least 1/44, already forcing Q_chain(7)>=1/44^7=1/319277809664>1/631260630000 (reference seven-chain). Four-chain test above is stronger for the calibrated family.

## 7. Validation and scope

Run `python3 -B verify.py` with Python standard library. Actual replay: 691,254 exact assertions, 39,347 legal prefix words, 226,960 adjacent incomparable swaps, finite conditioning horizon 8, 4-stream illustrative threshold model. The finite covariance check uses a simple one-layer delay and rational weights, not the full 44-stream infinite conditioned process. Finite rank counts are independently enumerated and aggregated; rational calibration bracket and explicit survival-bound arithmetic are checked. Time guard 30 seconds; word guard 100,000. No claim of computing infinite survival or simulating the large delay. All infinite conclusions are from the paper proofs. LEAN NOT_RUN; axiom audit NOT_RUN. No fresh verification of prior archive contents is implied by this file; the consolidated replay script separately checks those receipts.

Prior art: Brightwell and Luczak, Order-invariant measures on causal sets, arXiv:0901.0240; Order-invariant measures on fixed causal sets, arXiv:0901.0242. Order invariance and conditioning are standard; no independent novelty claim. The reference chain moment formula is already part of Chronos's event-first benchmarks and is not claimed new. The construction calibrates 22 streams per group, the exponent 3, probabilities, overlap and delay. It is coordinate-free but does not independently select the desired dimension, supply physical event density, or produce Lorentzian geometry. The next genuine obstruction is intrinsic covariant growth with diffuse causal neighborhoods and simultaneous all-pattern and microscopic scaling convergence. Additive scalar lifting is not a physical quantum law. CHRONOS_GLOBAL_EMERGENCE := OPEN.
