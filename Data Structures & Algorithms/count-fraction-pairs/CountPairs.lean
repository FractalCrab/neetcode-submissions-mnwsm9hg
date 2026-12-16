import Std

namespace CountPairs

abbrev Fraction := Nat × Nat
-- A signed numerator keeps the complement negative when x > y.
abbrev Key := Int × Nat
abbrev Counts := Key → Nat

def reduce (p : Fraction) : Key :=
  let g := Nat.gcd p.1 p.2
  (Int.ofNat (p.1 / g), p.2 / g)

def complement (k : Key) : Key := (Int.ofNat k.2 - k.1, k.2)

def bump (seen : Counts) (k : Key) : Counts :=
  fun q => if q = k then seen q + 1 else seen q

structure State where
  seen : Counts
  total : Nat

def initial : State := ⟨fun _ => 0, 0⟩

def step (s : State) (k : Key) : State :=
  let hits := s.seen (complement k)
  ⟨bump s.seen k, s.total + hits⟩

def countPairs (xs ys : List Nat) : Nat :=
  (((xs.zip ys).map reduce).foldl step initial).total

-- A simple reference algorithm scans all earlier keys for each new key.
def scan (prior : List Key) (q : Key) : Nat :=
  (prior.filter (fun p => decide (q = p))).length

def slow (prior : List Key) : List Key → Nat
  | [] => 0
  | k :: ks => scan prior (complement k) + slow (k :: prior) ks

-- The frequency table gives exactly the same result as rescanning the prefix.
theorem fold_correct (ks prior : List Key) (s : State)
    (inv : ∀ q, s.seen q = scan prior q) :
    (ks.foldl step s).total = s.total + slow prior ks := by
  induction ks generalizing prior s with
  | nil => simp [slow]
  | cons k ks ih =>
    have next : ∀ q, (step s k).seen q = scan (k :: prior) q := by
      intro q
      by_cases h : q = k <;> simp [step, bump, scan, h, inv]
    rw [List.foldl_cons, ih (k :: prior) (step s k) next]
    simp [step, slow, inv, Nat.add_assoc]

theorem countPairs_correct (xs ys : List Nat) :
    countPairs xs ys = slow [] ((xs.zip ys).map reduce) := by
  unfold countPairs
  rw [fold_correct _ [] initial (by intro q; rfl)]
  simp [initial]

def xs := [1, 1, 2, 2, 3]
def ys := [2, 3, 3, 4, 6]

-- Each row shows the reduced key, lookup key, hits, and running total.
abbrev Row := Key × Key × Nat × Nat

def dryRun (s : State) : List Fraction → List Row
  | [] => []
  | p :: ps =>
    let k := reduce p
    let q := complement k
    let t := step s k
    (k, q, s.seen q, t.total) :: dryRun t ps

theorem trace_checked : dryRun initial (xs.zip ys) = [
    ((1, 2), (1, 2), 0, 0),
    ((1, 3), (2, 3), 0, 0),
    ((2, 3), (1, 3), 1, 1),
    ((1, 2), (1, 2), 1, 2),
    ((1, 2), (1, 2), 2, 4)] := by decide

theorem result_checked : countPairs xs ys = 4 := by decide

-- Independently check the original fractions using a/b + c/d = 1
-- iff a*d + c*b = b*d for positive denominators.
def sumsToOne (p q : Fraction) : Bool :=
  decide (0 < p.2 ∧ 0 < q.2 ∧ p.1 * q.2 + q.1 * p.2 = p.2 * q.2)

def pairs (i : Nat) : List Fraction → List (Nat × Nat)
  | [] => []
  | p :: ps =>
    let later := ps.zip ((List.range ps.length).map (fun j => i + 1 + j))
    let hits := later.filter (fun q => sumsToOne p q.1)
    hits.map (fun q => (i, q.2)) ++ pairs (i + 1) ps

theorem pairs_checked : pairs 1 (xs.zip ys) =
    [(1, 4), (1, 5), (2, 3), (4, 5)] := by decide

#eval dryRun initial (xs.zip ys)
#eval pairs 1 (xs.zip ys)
#eval countPairs xs ys

end CountPairs
