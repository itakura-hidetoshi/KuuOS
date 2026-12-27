import R85CG
open R85CG R85CE R85CB
namespace R85CH
variable {I X : Type} (E F : I → I → Prop)

def Detours := ∀ i j, E i j → ¬ F i j → Route F i j

theorem replacement (h : Detours E F) : ∀ i j, E i j → Route F i j := by
  intro i j e
  by_cases f : F i j
  · exact .step f (.stay _)
  · exact h i j e f

theorem pruneIff (subgraph : ∀ i j, F i j → E i j) :
    (∀ i j, Route E i j ↔ Route F i j) ↔ Detours E F := by
  constructor
  · exact fun r i j e _ => (r i j).mp (.step e (.stay _))
  · exact fun h => shortcuts F E subgraph (replacement E F h)

theorem allVisibleIff (subgraph : ∀ i j, F i j → E i j) :
    (∀ (P : I → Prop) i, Visible E P i = Visible F P i) ↔ Detours E F := by
  constructor
  · intro h i j e _
    have v : Visible E (fun _ => True) i j :=
      (discovery E _ i j).mpr ⟨.step e (.stay _),trivial⟩
    rw [h] at v
    exact ((discovery F _ i j).mp v).1
  · intro h P i
    funext k
    apply propext
    unfold Visible
    rw [discovery,discovery,(pruneIff E F subgraph).mpr h i k]

theorem merged (P : I → Prop) (rank : I → Nat)
    (inj : ∀ i j, rank i = rank j → i = j)
    (i j : I) (r : Route E i j) (s : Route E j i)
    (a : Leads E P rank i) (b : Leads E P rank j) : i = j :=
  inj i j (Nat.le_antisymm (a.2 j r b.1) (b.2 i s a.1))

variable (D : X → X → Prop) (U : I → Region X) (Y : Type)
abbrev Global := ∀ x y, D x y → Y
structure Local (P : I → Prop) where
  val : ∀ i, P i → ∀ x y, D x y → U i x → U i y → Y
  compatible : ∀ i j pi pj x y d a b c e, val i pi x y d a b = val j pj x y d c e

def restrictData (P : I → Prop) (g : Global D Y) : Local D U Y P where
  val _ _ x y d _ _ := g x y d
  compatible _ _ _ _ _ _ _ _ _ _ _ := rfl

variable (P : I → Prop)
noncomputable def glue (hP : Covers D U P) (v : Local D U Y P) : Global D Y :=
  fun x y d =>
    let w := Classical.choose_spec (hP x y d)
    v.val _ w.1 x y d w.2.1 w.2.2

theorem localExt {v w : Local D U Y P} (e : v.val = w.val) : v = w := by
  cases v
  cases w
  cases e
  rfl

theorem reconstruct (hP : Covers D U P) (v : Local D U Y P) :
    restrictData D U Y P (glue D U Y P hP v) = v := by
  have eq : (restrictData D U Y P (glue D U Y P hP v)).val = v.val := by
    funext i pi x y d a b
    let w := Classical.choose_spec (hP x y d)
    exact v.compatible _ i w.1 pi x y d w.2.1 w.2.2 a b
  exact localExt D U Y P (v := restrictData D U Y P (glue D U Y P hP v)) (w := v) eq
theorem globalRound (hP : Covers D U P) (g : Global D Y) :
    glue D U Y P hP (restrictData D U Y P g) = g := rfl

#print axioms replacement
#print axioms pruneIff
#print axioms allVisibleIff
#print axioms merged
#print axioms localExt
#print axioms reconstruct
#print axioms globalRound
end R85CH
