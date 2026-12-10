"""Exact polynomial moments for the unit-duration 3+1 Minkowski diamond."""
from fractions import Fraction as F
from math import comb


def half(i, j):
    # A=(t^2-r^2)^2, B=((1-t)^2-r^2)^2, 0<=r<=t<=1/2.
    result = F(0)
    for k in range(2*i+1):
        for l in range(2*j+1):
            for m in range(4*j-2*l+1):
                d = 4*i+4+2*l+m
                result += F((-1)**(k+l+m)*comb(2*i,k)*comb(2*j,l)*comb(4*j-2*l,m), (3+2*k+2*l)*d*2**d)
    return result


def moment(i, j):
    return 96*(half(i,j)+half(j,i))


assert moment(0,0) == 1
assert moment(1,0) == moment(0,1) == F(1,20)
assert moment(2,0) == moment(0,2) == F(1,105)
assert moment(1,1) == F(1,2100)
p2 = 2*moment(1,0)
chain = 6*moment(1,1)
fork = 3*moment(2,0)-chain
edges2 = 2*fork
edges1 = 3*p2-2*edges2-3*chain
edges0 = 1-edges1-edges2-chain
assert (p2,edges0,edges1,fork,chain) == (F(1,10),F(53,70),F(33,175),F(9,350),F(1,350))
assert p2*p2-chain == F(1,140)
assert edges2 == F(9,175)
print('MINKOWSKI_P2', p2)
print('THREE_EVENT_MOTIFS', edges0, edges1, fork, fork, chain)
print('INDEPENDENT_SPIKE_CHAIN_GAP', p2*p2-chain)
print('INDEPENDENT_SPIKE_TV_LOWER_BOUND', edges2)
print('EXACT_MOMENTS := PASS')
