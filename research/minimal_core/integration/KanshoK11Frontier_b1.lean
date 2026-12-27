import K11
open KanshoK8 KanshoK9 KanshoK10 K11
namespace K11Frontier
set_option autoImplicit false
set_option maxHeartbeats 12000000
variable {X : Type} (root : X) (lo hi : X → X → Prop)

def frontier (u v : X) := Reached lo root u ∧ hi u v ∧ ¬ Reached lo root v

theorem sourceIff (le : ∀ a b, lo a b → hi a b) :
    (∃ x, ask root lo hi x) ↔ ∃ u v, frontier root lo hi u v := by
  constructor
  · rintro ⟨x,need⟩
    obtain ⟨possible,missing⟩ := (emergent root lo hi le x).mp need
    by_contra none
    have all : ∀ y, Reached hi root y → Reached lo root y := by
      intro y route
      induction route with
      | here => exact .here
      | @more a b _ edge ih =>
        by_contra no
        exact none ⟨a,b,ih,edge,no⟩
    exact missing (all x possible)
  · rintro ⟨u,v,hu,step,miss⟩
    exact ⟨v,(emergent root lo hi le v).mpr
      ⟨.more (reachableMono root lo hi le u hu) step,miss⟩⟩

theorem safeStop (le : ∀ a b, lo a b → hi a b) :
    stop (fun e => Reached e root) (completion lo hi) (Reached lo root) ↔
      ¬ ∃ u v, frontier root lo hi u v := by
  rw [settled root lo hi le,← sourceIff root lo hi le]
  exact ⟨fun h ⟨x,q⟩ => h x q,fun h x q => h ⟨x,q⟩⟩

def readAt (e : X → X → Prop) (z : X × X) := e z.1 z.2

theorem unused (u v : X) (f : frontier root lo hi u v)
    (seen : X → Prop) (closed : ∀ a, seen a → ∀ b, lo a b ↔ hi a b) : ¬ seen u :=
  fun k => f.2.2 (.more f.1 ((closed u k v).mpr f.2.1))

theorem discriminate (u v : X) (f : frontier root lo hi u v) :
    readAt hi (u,v) ≠ readAt lo (u,v) :=
  fun eq => f.2.2 (.more f.1 (Eq.mp eq f.2.1))

-- The question, witness and test coordinate come from one boundary.
theorem produce (le : ∀ a b, lo a b → hi a b)
    (unfinished : ¬ stop (fun e => Reached e root) (completion lo hi) (Reached lo root)) :
    ∃ u v, Reached lo root u ∧ ask root lo hi v ∧
      readAt hi (u,v) ≠ readAt lo (u,v) ∧
      ∀ e, completion lo hi e →
        learn readAt e (completion lo hi) (u,v) e ∧
        (¬ learn readAt e (completion lo hi) (u,v) lo ∨
          ¬ learn readAt e (completion lo hi) (u,v) hi) := by
  have ex : ∃ u v, frontier root lo hi u v := by
    by_contra no
    exact unfinished ((safeStop root lo hi le).mpr no)
  obtain ⟨u,v,f⟩ := ex
  have ne := discriminate root lo hi u v f
  refine ⟨u,v,f.1,(emergent root lo hi le v).mpr
    ⟨.more (reachableMono root lo hi le u f.1) f.2.1,f.2.2⟩,ne,?_⟩
  intro e real
  refine ⟨⟨real,rfl⟩,?_⟩
  by_cases h : learn readAt e (completion lo hi) (u,v) lo
  · exact Or.inr (fun k => ne (k.2.trans h.2.symm))
  · exact Or.inl h

theorem nonrepeating (u v : X) (lo' hi' : X → X → Prop)
    (measured : ∀ y, lo' u y ↔ hi' u y) :
    ¬ frontier root lo' hi' u v := by
  intro h
  exact h.2.2 (.more h.1 ((measured v).mpr h.2.1))

-- An unanswered request cannot shrink the space of possible worlds.
theorem silenceFixed {Q A : Type} (answer : (X → X → Prop) → Q → Option A)
    (e : X → X → Prop) (q : Q) (real : completion lo hi e)
    (silent : ∀ w, completion lo hi w → answer w q = none) :
    learn answer e (completion lo hi) q = completion lo hi := by
  funext w
  apply propext
  exact ⟨fun h => h.1,fun h => ⟨h,(silent w h).trans (silent e real).symm⟩⟩

open Kuu.F112.Physical KanshoK3
theorem c60Direction (env : Env) (p : Polygon) (l : List Step)
    (h : l ∈ k8Branches env p [true]) :
    ∃ a b : Bool, a ≠ b ∧ l ∈ k8Branches env p [a] ∧ l ∈ k8Branches env p [b] := by
  obtain ⟨b,hb,bad⟩ := reviewBarrier (fun _ : Bool => 0) env p l h true [] id
  exact ⟨true,b,bad,h,hb⟩
end K11Frontier

#print axioms K11Frontier.sourceIff
#print axioms K11Frontier.safeStop
#print axioms K11Frontier.unused
#print axioms K11Frontier.discriminate
#print axioms K11Frontier.produce
#print axioms K11Frontier.nonrepeating
#print axioms K11Frontier.silenceFixed
#print axioms K11Frontier.c60Direction
