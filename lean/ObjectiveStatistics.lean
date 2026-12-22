import EncodingCompleteness

namespace ChronosFinite

abbrev Perm4 := Nat × Nat × Nat × Nat

def permutations4 : List Perm4 :=
  [(0,1,2,3),
   (0,1,3,2),
   (0,2,1,3),
   (0,2,3,1),
   (0,3,1,2),
   (0,3,2,1),
   (1,0,2,3),
   (1,0,3,2),
   (1,2,0,3),
   (1,2,3,0),
   (1,3,0,2),
   (1,3,2,0),
   (2,0,1,3),
   (2,0,3,1),
   (2,1,0,3),
   (2,1,3,0),
   (2,3,0,1),
   (2,3,1,0),
   (3,0,1,2),
   (3,0,2,1),
   (3,1,0,2),
   (3,1,2,0),
   (3,2,0,1),
   (3,2,1,0)]

def orderedExtension (n : Nat) (p : Perm4) : Bool :=
  let (a,b,c,d) := p
  !(precedes n b a ||
    precedes n c a ||
    precedes n d a ||
    precedes n c b ||
    precedes n d b ||
    precedes n d c)

def extensionCount (n : Nat) : Nat :=
  (permutations4.filter (orderedExtension n)).length

def prefixCount (n : Nat) : Nat :=
  (permutations4.filter fun p =>
    orderedExtension n p &&
      precedes n p.1 p.2.1).length

def weakK22 (n : Nat) (p : Perm4) : Bool :=
  let (a,b,c,d) := p
  precedes n a c &&
  precedes n a d &&
  precedes n b c &&
  precedes n b d

def weakK22Count (n : Nat) : Nat :=
  (permutations4.filter (weakK22 n)).length

def objectiveStatistics (n : Nat) :
    Nat × Nat × Nat :=
  (extensionCount n, prefixCount n, weakK22Count n)

theorem permutation_count :
    permutations4.length = 24 := by
  decide

theorem empty_statistics :
    objectiveStatistics 0 = (24,0,0) := by
  decide

#print axioms permutation_count
#print axioms empty_statistics

end ChronosFinite
