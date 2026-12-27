import R85BZ
namespace R85CA
open R85BE
variable {X A Y : Type} (R : X → A → Y) (E : X → X → Prop)

def safe (a : A) := ∀ x y, E x y → R x a = R y a
def close := (W R (safe R E)).r

theorem polarity (B : A → Prop) :
    (∀ a, B a → safe R E a) ↔ (∀ x y, E x y → (W R B).r x y) :=
  ⟨fun h x y e a b => h a b x y e, fun h a b x y e => h x y e a b⟩

theorem extensive (x y : X) (e : E x y) : close R E x y :=
  fun _ h => h x y e

theorem closedTests : safe R (close R E) = safe R E := by
  funext a
  exact propext ⟨fun h x y e => h x y (extensive R E x y e),
    fun h _ _ e => e a h⟩

theorem idem : close R (close R E) = close R E := by
  change (W R (safe R (close R E))).r = (W R (safe R E)).r
  rw [closedTests R E]

theorem localGlobal {I : Type} (D : I → X → X → Prop) (a : A) :
    safe R (fun x y => ∃ i, D i x y) a ↔ ∀ i, safe R (D i) a := by
  constructor
  · exact fun h i x y d => h x y ⟨i,d⟩
  · rintro h x y ⟨i,d⟩
    exact h i x y d

theorem exactTest (a : A) :
    safe R E a ↔
    ∃ F : Quotient (W R (safe R E)) → Y,
      (∀ x, F (Quotient.mk (W R (safe R E)) x) = R x a) ∧
      ∀ G : Quotient (W R (safe R E)) → Y,
        (∀ x, G (Quotient.mk (W R (safe R E)) x) = R x a) → G = F := by
  constructor
  · intro h
    exact universal R (safe R E) (fun x => R x a)
      (fun x y e => (kernel R (safe R E) x y).mpr e a h)
  · rintro ⟨F,h,_⟩ x y e
    exact (h x).symm.trans ((congrArg F (Quotient.sound (show
      (W R (safe R E)).r x y from extensive R E x y e))).trans (h y))

def near (n x y : Nat) := x ≤ y+n ∧ y ≤ x+n

theorem chain {m n x y z : Nat} (a : near m x y) (b : near n y z) :
    near (m+n) x z := by
  unfold near at *
  omega

theorem gap : near 1 0 1 ∧ near 1 1 2 ∧ ¬ near 1 0 2 := by
  unfold near
  omega

theorem margin {m n x y z t : Nat} (a : near m x y) (b : near n y z)
    (h : t+m+n ≤ x ∨ x+m+n < t) :
    R85BW.high (z,t) = R85BW.high (x,t) := by
  have c := chain a b
  unfold near at c
  rcases h with hi | lo
  · exact (R85BZ.certify z t t t (by omega) (by omega) (by omega)).trans
      (R85BZ.certify x t t t (by omega) (by omega) (by omega)).symm
  · exact (R85BZ.reject z t z t (by omega) (by omega) (by omega)).trans
      (R85BZ.reject x t x t (by omega) (by omega) (by omega)).symm

theorem blocked {M : Type} (s : X → M) (x y : X) (a : A)
    (e : s x = s y) (n : ¬ safe R (fun u v => u = x ∧ v = y) a) :
    ¬ ∃ D : M → A → Y, ∀ z u, D (s z) u = R z u := by
  apply noGo R s x y a e
  intro h
  apply n
  rintro _ _ ⟨rfl,rfl⟩
  exact h

#print axioms polarity
#print axioms extensive
#print axioms closedTests
#print axioms idem
#print axioms localGlobal
#print axioms exactTest
#print axioms chain
#print axioms gap
#print axioms margin
#print axioms blocked
end R85CA
