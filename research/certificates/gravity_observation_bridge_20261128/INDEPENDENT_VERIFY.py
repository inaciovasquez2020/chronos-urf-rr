"""Independent exact rational audit, SymPy 1.14.0; no continuum proof claims."""
import itertools
import sympy as s
Q=s.Rational
E=[s.eye(3).col(i) for i in range(3)]
pairs=list(itertools.combinations(range(3),2))
N=[sign*u for u in E for sign in (1,-1)]+[(3*E[i]+4*E[j])/5 for i,j in pairs]
for a,b,expected in [(Q(5,3),Q(4,3),Q(45,32)),(1,1,Q(5,2))]:
    A=s.Matrix([[b*b*u[i]**2 for i in range(3)]+[2*a*b*u[i] for i in range(3)]+[2*b*b*u[i]*u[j] for i,j in pairs] for u in N])
    B=A.inv()
    assert A*B==B*A==s.eye(9)
    assert all(A.extract([j for j in range(9) if j!=i],range(9)).rank()==8 for i in range(9))
    norm=max(sum(map(abs,B.row(i))) for i in range(9))
    extreme=max(max(map(abs,B*s.Matrix(v))) for v in itertools.product([-1,1],repeat=9))
    assert norm==extreme==expected
    print('PROBE_A_B :=',a,b,'SIGNED_VERTICES := 512','EXACT_NORM :=',norm)
alpha=lambda k: -Q(4*k,12*(4*k+2)*(4*(k+1)+2))
beta=lambda k: Q(4*k,12*(4*(k+1)+2))
assert alpha(2)-2*alpha(1)==Q(2,315)
assert beta(2)-2*beta(1)==-Q(2,105)
assert Q(45,32)*105==Q(4725,32)
assert Q(16,9)/2==Q(8,9)
print('COEFFICIENT_ARITHMETIC := PASS')
print('COMPUTATION := PASS_EXACT_RATIONAL')
print('SYMPY :=',s.__version__)
