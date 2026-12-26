import R85CK
import R85CJSite
open R85CI R85CJ R85CB R85CE R85CFSite
namespace R85CK
variable {X A Y I : Type} {R : X → A → Y} (p q r s t : Stage R I)

noncomputable def send (h : ReflectsW R p.obs q.obs) : Sections p → Sections q :=
  restore q p h

theorem sendComp (h : ReflectsW R p.obs q.obs) (k : ReflectsW R q.obs r.obs) :
    send q r k ∘ send p q h = send p r (fun x y e => k x y (h x y e)) := by
  funext v
  unfold send restore carry
  exact congrArg (writeIn r) ((congrArg (raiseData R q.obs r.obs k)
    (readWrite q (raiseData R p.obs q.obs h (readOut p v)))).trans
    (raiseComp R _ _ _ h k (readOut p v)))

theorem sendUnit : send p p (fun _ _ e => e) = id := by
  funext v
  have u := restoreMove p p (fun _ h => h) (fun _ _ e => e) v
  rw [unitLaw] at u
  exact u

theorem sendRound (h : ReflectsW R p.obs q.obs) (k : ReflectsW R q.obs p.obs) :
    send q p k ∘ send p q h = id :=
  (sendComp p q p h k).trans (sendUnit p)

theorem sendFive (a : ReflectsW R p.obs q.obs) (b : ReflectsW R q.obs r.obs)
    (c : ReflectsW R r.obs s.obs) (d : ReflectsW R p.obs t.obs)
    (e : ReflectsW R t.obs s.obs) :
    send r s c ∘ send q r b ∘ send p q a = send t s e ∘ send p t d := by
  rw [sendComp,sendComp,sendComp]

def common (cover : R85CH.Good (demand R (both p.obs q.obs)) r.regions r.live) : Stage R I :=
  ⟨both p.obs q.obs,r.regions,r.live,cover⟩

variable (cover : R85CH.Good (demand R (both p.obs q.obs)) r.regions r.live)

theorem commonIff :
    (Function.Injective (move (common p q r cover) p (fun _ b => Or.inl b)) ∧
     Function.Injective (move (common p q r cover) q (fun _ c => Or.inr c))) ↔
    (ReflectsW R p.obs q.obs ∧ ReflectsW R q.obs p.obs) := by
  rw [localIff, localIff]
  exact and_congr (unionIff R p.obs q.obs) (unionRight R p.obs q.obs)

theorem viaCommon (h : ReflectsW R p.obs q.obs) :
    move (common p q r cover) q (fun _ c => Or.inr c) ∘
    send p (common p q r cover) ((unionIff R p.obs q.obs).mpr h) = send p q h := by
  let m := common p q r cover
  let k : ReflectsW R m.obs q.obs := fun _ _ e a c => e a (Or.inr c)
  have eq : move m q (fun _ c => Or.inr c) = send m q k := by
    funext v
    unfold move send restore carry
    apply congrArg (writeIn q)
    funext x y d
    have key (z : Q R m.obs) :
        R85BE.project R q.obs (C := m.obs) (fun _ c => Or.inr c) z =
        back R m.obs q.obs k z := Quotient.inductionOn z (fun _ => rfl)
    exact key (readOut m v x y (fun e => d (k x y e)))
  exact (congrArg (fun f => f ∘ send p m ((unionIff R p.obs q.obs).mpr h)) eq).trans
    (sendComp p m q ((unionIff R p.obs q.obs).mpr h) k)

#print axioms sendComp
#print axioms sendUnit
#print axioms sendRound
#print axioms sendFive
#print axioms commonIff
#print axioms viaCommon
end R85CK
