# Full-sequence pair-density obstruction for ordinal blocks

**Status** PROVED_ON_PAPER. Lean NOT_RUN. Independent novelty and review
are unestablished.

Let an infinite order be the chronological ordinal sum of nonempty finite
blocks. Write $D_n=E_n/\binom n2$, where $E_n$ counts comparable unordered
pairs in the first $n$ births. If $D_n$ converges, its limit is one.
The same conclusion holds for convergence in probability to a constant
when block boundaries are deterministic and the internal orders are random.

Let $S_j$ be the population before block $j$ and $b_j$ its size. At any
$0\le t\le b_j$ we have
$$
E_{S_j+t}\ge E_{S_j}+S_jt.
$$
Suppose $D_n\to p<1$. If $b_j/S_j\not\to0$, choose a subsequence on
which $b_j\ge cS_j$ for some $c>0$. Pick $0<x<\min(c,2(1-p))$
and put $t=\lfloor xS_j\rfloor$. The inequality after normalization
implies in the limit
$$
p\ge \frac{p+2x}{(1+x)^2}>p.
$$
For deterministic boundaries the two index subsequences are
deterministic, so the same inequality passes to limits in probability.
Thus $b_j=o(S_j)$.

Every incomparable pair belongs to one block. Let $m_n$ be the largest
number of observed births in any block. For each $\epsilon>0$ all but
finitely many blocks satisfy $b_j\le\epsilon S_j\le\epsilon n$ whenever
they have started at time $n$. The exceptional blocks have bounded
size, so $m_n/n\to0$. Writing $s_i$ for the observed block sizes gives
$$
1-D_n\le \frac{\sum_i\binom{s_i}{2}}{\binom n2}
\le\frac{m_n-1}{n-1}\to0.
$$
This contradicts $p<1$. Consequently a chronological ordinal sum
cannot realize the Chronos target pair density $1/10$ by full-sequence
convergence. The proof permits arbitrary internal orders and natural
labelings and uses neither covariance nor a height assumption.

This extends cycle V's particular midpoint obstruction to arbitrary
finite block sizes. Feasibility for overlapping adaptive births with
full fixed-size pattern convergence and microscopic height remains open.
