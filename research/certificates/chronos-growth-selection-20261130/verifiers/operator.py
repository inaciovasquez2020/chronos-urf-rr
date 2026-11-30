from fractions import Fraction as F
from itertools import combinations
import json

Id = (1, 0, 0, 1)
Z = (0, 0, 0, 0)
X = (0, 1, 1, 0)
H = (F(3, 5), F(4, 5), F(4, 5), F(-3, 5))

def mul(a, b):
    return tuple(sum(a[2*i+k] * b[2*k+j] for k in range(2))
                 for i in range(2) for j in range(2))

def transpose(a):
    return a[0], a[2], a[1], a[3]

def add(a, b):
    return tuple(x+y for x, y in zip(a, b))

def gauge(n):
    return (Id, X, H)[n % 3]

def ideals(p):
    for mask in range(1 << len(p)):
        if all(not (mask >> j & 1) or ancestors & mask == ancestors
               for j, ancestors in enumerate(p)):
            yield mask

def transition(p, mask):
    n = len(p)
    nonmax = 0
    for j, ancestors in enumerate(p):
        if mask >> j & 1:
            nonmax |= ancestors
    s = bin(mask).count("1")
    m = bin(mask & ~nonmax).count("1")
    a = F(3, 5)**m * F(4, 5)**(n-s)
    b = int(mask == 0)
    return mul(gauge(n+1), mul((a, 0, 0, b), transpose(gauge(n))))

def valid(p):
    return all(anc < 1 << j and
               all(not (anc >> i & 1) or earlier & anc == earlier
                   for i, earlier in enumerate(p[:j]))
               for j, anc in enumerate(p))

def check():
    level = {(): Id}
    counts = {'parents': 0, 'births': 0, 'diamonds': 0}
    levels = [1]
    for n in range(6):
        nxt = {}
        mass = Z
        for p, path in level.items():
            counts['parents'] += 1
            assert valid(p)
            total = Z
            mass = add(mass, mul(transpose(path), path))
            outcomes = list(ideals(p))
            for mask in outcomes:
                k = transition(p, mask)
                total = add(total, mul(transpose(k), k))
                child = p + (mask,)
                nxt[child] = mul(k, path)
                assert valid(child)
                counts['births'] += 1
            assert total == Id
            for a, b in combinations(outcomes, 2):
                assert mul(transition(p+(a,), b), transition(p, a)) == mul(
                    transition(p+(b,), a), transition(p, b))
                counts['diamonds'] += 1
        assert mass == Id
        level = nxt
        levels.append(len(level))
    for a in (gauge(1), gauge(2)):
        assert mul(transpose(a), a) == Id
    k = transition((0,), 1)
    l = transition((0, 1), 3)
    assert mul(k, l) != mul(l, k)
    assert transition((0, 0), 3) != Z
    assert transition((0, 0), 1) != Z
    def scale(c, a):
        return tuple(c*x for x in a)

    e0 = scale(F(1, 4), Id)
    e1 = (F(1, 8), 0, 0, 0)
    e2 = (F(1, 8),) * 4
    e3 = add(Id, scale(-1, add(add(e0, e1), e2)))
    assert e3[0] > 0 and e3[0]*e3[3] - e3[1]*e3[2] > 0
    q = F(16, 25)
    p = F(9, 25)
    parent = add(add(scale(q, e0), e2), scale(F(1, 2), e3))
    antichain = add(scale(q**3, e0), e2)
    fork = scale(q*p**2, e0)
    a, b, c, d = parent
    adjugate = (d, -b, -c, a)
    assert mul(antichain, mul(adjugate, fork)) != mul(
        fork, mul(adjugate, antichain))
    counts['incompatible_effect_witnesses'] = 1
    counts['levels'] = levels
    counts['status'] = 'COMPUTATION_PASS'
    print(json.dumps(counts, sort_keys=True))

if __name__ == '__main__':
    check()
