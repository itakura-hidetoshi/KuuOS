import KUOS.Architecture.QiC60ContextCancellationV7_55

/-! Automatic incidence stability and a common factor criterion for confluence.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV756
open KUOS.Architecture.QiC60SharedEdgeV755
open KUOS.Architecture.QiC60SharedEdgeV752
open KUOS.Architecture.QiC60SharedEdgeV751
open KUOS.Architecture.QiC60SharedEdgeV750
open KUOS.Architecture.QiC60SharedEdgeV723
open KUOS.Architecture.QiC60SharedEdgeV749
open KUOS.Architecture.QiC60SharedEdgeV748
open KUOS.Architecture.QiC60SharedEdgeV742
open KUOS.Architecture.QiC60SharedEdgeV741
open KUOS.Architecture.QiC60SharedEdgeV738
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV678
open KUOS.Architecture.QiC60SharedEdgeV747
open KUOS.Architecture.QiC60SharedEdgeV746
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV713
open KUOS.Architecture.QiC60SharedEdgeV720
open KUOS.Architecture.QiC60SharedEdgeV727
open KUOS.Architecture.QiC60SharedEdgeV745
open KUOS.Architecture.QiC60SharedEdgeV711
open KUOS.Architecture.QiC60SharedEdgeV719
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV699
open KUOS.Architecture.QiC60SharedEdgeV721
open KUOS.Architecture.QiC60SharedEdgeV722
open KUOS.Architecture.QiC60SharedEdgeV743
open KUOS.Architecture.QiC60SharedEdgeV744
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV675
open KUOS.Architecture.QiC60SharedEdgeV676
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV621

variable {a b : Fin 9} {A B : SelectedV688Vertex a b}

section Flags
variable {F G : SelectedV665Receiver a b} {L : SelectedV671Steps F} {M : SelectedV671Steps G}
variable {q : SelectedV623Flag} {X Y Z : SelectedV685Local L M q}

theorem selectedV756Stable (f : X ⟶ Y) (e : Edge) : selectedV749Stable f e := by
  apply (selectedV750Stable f e).mpr
  exact ⟨fun w _ => selectedV755NoKernel w, fun _ _ w _ => selectedV755NoKernel w⟩

theorem selectedV756Order (f : X ⟶ Y) (g : X ⟶ Z) (e : Edge) :
    selectedV749Order f g e ↔ ∃ u, f.app e ≫ u = g.app e :=
  ⟨fun h => h.2, fun h => ⟨selectedV756Stable f e,h⟩⟩

theorem selectedV756Flag (f : X ⟶ Y) : Epi f := by
  constructor
  intro W u v eq
  apply selectedV685Hom_ext
  intro e
  haveI := (selectedV756Stable f e).1
  exact (cancel_epi (f.app e)).mp (congrArg (fun k : X ⟶ W => k.app e) eq)
end Flags

section Detection
variable (s : Site)
local notation "Hₛ" => selectedV700Site s
local notation "Pₛ" => SelectedV688Space (selectedV700Site s) A B

theorem selectedV756At (p : Quiver.Path A B) (X Y Z : selectedV688Fibre Hₛ p)
    (f : X ⟶ Y) (u v : Y ⟶ Z) (n : Nat) (q : SelectedV623Over s) (e : Edge) :
    ¬ selectedV752At s p f u v n q e := by
  induction p generalizing n with
  | nil => exact fun h => h
  | cons p d ih =>
    cases n with
    | zero =>
      intro h
      obtain ⟨w,_,bad⟩ := h.2.2
      exact selectedV755NoKernel w bad
    | succ n => exact ih X.1 Y.1 Z.1 f.1 u.1 v.1 n

theorem selectedV756Path (p : Quiver.Path A B) (X Y : selectedV688Fibre Hₛ p)
    (f : X ⟶ Y) : Epi f := by
  constructor
  intro Z u v eq
  by_contra ne
  obtain ⟨n,q,e,h⟩ := selectedV752Path s p X Y Z f u v eq ne
  exact selectedV756At s p X Y Z f u v n q e h

theorem selectedV756NoCollision {X Y Z : Pₛ} (f : X ⟶ Y) (u v : Y ⟶ Z) :
    ¬ selectedV752Collision s f u v := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨r,y⟩
  rcases Z with ⟨t,z⟩
  change Sigma.SigmaHom (C := fun l : Quiver.Path A B =>
    (selectedV688Fibre Hₛ l : Type)) ⟨p,x⟩ ⟨r,y⟩ at f
  change Sigma.SigmaHom (C := fun l : Quiver.Path A B =>
    (selectedV688Fibre Hₛ l : Type)) ⟨r,y⟩ ⟨t,z⟩ at u v
  cases f with
  | mk f =>
    cases u with
    | mk u =>
      cases v with
      | mk v =>
        rintro ⟨n,q,e,h⟩
        exact selectedV756At s p x _ _ f u v n q e h

theorem selectedV756Site {X Y : Pₛ} (f : X ⟶ Y) : Epi f := by
  constructor
  intro Z u v eq
  by_contra ne
  exact selectedV756NoCollision s f u v (selectedV752Detect s f u v eq ne)
end Detection

variable (D : SelectedV721Object A B)
local notation "R₂" => selectedV722Comparison A B
local notation "E₂" => CostructuredArrow (selectedV722Comparison A B) D

section Faces


/-- A common extension of the branches which divides every source leg.
No cone or compatibility condition is assumed on the individual factors. -/
def selectedV756Common {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) : Prop :=
  ∃ (V : SelectedV688Space (selectedV700Site (Site.face P)) A B)
    (i : ((R₂).obj Y.left).family (Site.face P) ⟶ V)
    (j : ((R₂).obj Z.left).family (Site.face P) ⟶ V),
    selectedV750View D f P ≫ i = selectedV750View D g P ≫ j ∧
    ∀ (s : Site) (hs : s ≤ Site.face P), ∃ u : V ⟶ (selectedV706Restrict A B hs).obj (D.family s),
      (selectedV750View D f P ≫ i) ≫ u = (selectedV750Cone D X P).val s hs

theorem selectedV756Face {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) : selectedV751Face D f g P ↔ selectedV756Common D f g P := by
  classical
  constructor
  · rintro ⟨V,c,i,j,sq,hi,_⟩
    refine ⟨V,i,j,sq,fun s hs => ⟨c.val s hs,?_⟩⟩
    rw [Category.assoc,hi,selectedV750Prefix]
  · rintro ⟨V,i,j,sq,h⟩
    choose u hu using h
    haveI := selectedV756Site (Site.face P) (selectedV750View D f P)
    haveI := selectedV756Site (Site.face P) (selectedV750View D g P)
    haveI := selectedV756Site (Site.face P) (selectedV750View D f P ≫ i)
    refine ⟨V,⟨u,?_⟩,i,j,sq,?_,?_⟩
    · intro t v a k
      apply (cancel_epi (selectedV750View D f P ≫ i)).mp
      rw [← Category.assoc,hu,hu]
      exact (selectedV750Cone D X P).property t v a k
    · intro s hs
      apply (cancel_epi (selectedV750View D f P)).mp
      change selectedV750View D f P ≫ i ≫ u s hs = _
      rw [← Category.assoc,hu,selectedV750Prefix]
    · intro s hs
      apply (cancel_epi (selectedV750View D g P)).mp
      change selectedV750View D g P ≫ j ≫ u s hs = _
      rw [← Category.assoc,← sq,hu,selectedV750Prefix]

theorem selectedV756Global {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) :
    selectedV746Lift D f g ↔ ∀ Q, selectedV756Common D f g Q :=
  (selectedV751Descent D f g).trans (forall_congr' fun Q => selectedV756Face D f g Q)



theorem selectedV756Div {X Y : E₂} (f : X ⟶ Y) (P : Polygon) (s : Site) (hs : s ≤ Site.face P) : selectedV752Div D X P s hs ↔ selectedV752Div D Y P s hs := by
  haveI := selectedV756Site (Site.face P) (selectedV750View D f P)
  constructor
  · intro h t ht
    obtain ⟨u,hu⟩ := h t ht
    refine ⟨u,?_⟩
    apply (cancel_epi (selectedV750View D f P)).mp
    rw [← Category.assoc,selectedV750Prefix,hu,selectedV750Prefix]
  · intro h t ht
    obtain ⟨u,hu⟩ := h t ht
    exact ⟨u,by rw [← selectedV750Prefix D f P s hs,Category.assoc,hu,selectedV750Prefix]⟩

theorem selectedV756Pair {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) (s : Site) (hs : s ≤ Site.face P) : selectedV751Pair D Y Z P s hs ↔ selectedV752Div D X P s hs := by
  rw [selectedV752Separate D f g P s hs (selectedV756Site (Site.face P) _),
    ← selectedV756Div D f P s hs,← selectedV756Div D g P s hs,and_self]

theorem selectedV756Build {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) (s : Site) (hs : s ≤ Site.face P) (h : selectedV752Div D X P s hs) : selectedV751Face D f g P :=
  selectedV751Build D f g P s hs (selectedV756Site (Site.face P) _)
    ((selectedV756Pair D f g P s hs).mpr h)

theorem selectedV756Unique {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) (s : Site) (hs : s ≤ Site.face P) (t : Site) (ht : t ≤ Site.face P)
    (u v : (selectedV706Restrict A B hs).obj (D.family s) ⟶ (selectedV706Restrict A B ht).obj (D.family t))
    (hu : (selectedV750Cone D Y P).val s hs ≫ u = (selectedV750Cone D Y P).val t ht)
    (hv : (selectedV750Cone D Z P).val s hs ≫ v = (selectedV750Cone D Z P).val t ht) :
    u = v := by
  obtain ⟨i,j⟩ := selectedV752Agree D f g P s hs t ht u v hu hv
  haveI := selectedV756Site (Site.face P) ((selectedV750Cone D X P).val s hs)
  exact (cancel_epi ((selectedV750Cone D X P).val s hs)).mp (i.trans j.symm)

theorem selectedV756Atomic {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) (s : Site) (hs : s ≤ Site.face P)
    (n : Nat) (q : SelectedV623Over (Site.face P)) (e : Edge)
    (h : selectedV750Missing (Site.face P) (selectedV750View D f P) (selectedV750View D g P) n q e)
    (atom : selectedV745Atom ((selectedV750Cone D Z P).val s hs)) :
    selectedV751Face D f g P ↔ selectedV752Div D X P s hs :=
  (selectedV751Atomic D f g P n q e h s hs atom (selectedV756Site (Site.face P) _)).trans
    (selectedV756Pair D f g P s hs)

theorem selectedV756Block {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) (s : Site) (hs : s ≤ Site.face P)
    (n : Nat) (q : SelectedV623Over (Site.face P)) (e : Edge)
    (h : selectedV750Missing (Site.face P) (selectedV750View D f P) (selectedV750View D g P) n q e)
    (atom : selectedV745Atom ((selectedV750Cone D Z P).val s hs))
    (bad : ¬ selectedV752Div D X P s hs)
    (hf : selectedV743Atom A B D f) (hg : selectedV743Atom A B D g) :
    ¬ selectedV746Lift D f g ∧ ¬ (∃ G, Nonempty ((R₂) ⊣ G)) := by
  have block : ¬ selectedV746Lift D f g := fun l =>
    bad ((selectedV756Atomic D f g P s hs n q e h atom).mp ((selectedV751Descent D f g).mp l P))
  exact ⟨block,(selectedV750NoRight D f g hf hg block).2.2⟩
end Faces

/-- Only faces with no source leg dividing all the others need a common factor test. -/
def selectedV756Residual : Prop :=
  ∀ (U V W : E₂) (f : U ⟶ V) (g : U ⟶ W),
    selectedV743Atom A B D f → selectedV743Atom A B D g →
    ∀ k e, ¬ selectedV749Ready f.left g.left k e → ∀ P,
      (∀ s hs, ¬ selectedV752Div D U P s hs) → selectedV756Common D f g P

theorem selectedV756Local : selectedV743Local A B D ↔ selectedV756Residual D := by
  rw [selectedV751Local]
  constructor
  · intro h U V W f g hf hg k e ne P _
    exact (selectedV756Face D f g P).mp (h U V W f g hf hg k e ne P)
  · intro h U V W f g hf hg k e ne P
    by_cases d : ∃ s hs, selectedV752Div D U P s hs
    · obtain ⟨s,hs,div⟩ := d
      exact selectedV756Build D f g P s hs div
    · exact (selectedV756Face D f g P).mpr
        (h U V W f g hf hg k e ne P (fun s hs div => d ⟨s,hs,div⟩))

theorem selectedV756Adjunction :
    (∃ G, Nonempty ((R₂) ⊣ G)) ↔ ∀ T : SelectedV721Object A B,
      Nonempty (CostructuredArrow R₂ T) ∧ selectedV743Single A B T ∧ selectedV756Residual T :=
  (selectedV743Adjunction A B).trans (forall_congr' fun T =>
    and_congr Iff.rfl (and_congr Iff.rfl (selectedV756Local T)))
#print axioms selectedV756Stable
#print axioms selectedV756Order
#print axioms selectedV756Flag
#print axioms selectedV756At
#print axioms selectedV756Path
#print axioms selectedV756NoCollision
#print axioms selectedV756Site
#print axioms selectedV756Common
#print axioms selectedV756Face
#print axioms selectedV756Global
#print axioms selectedV756Div
#print axioms selectedV756Pair
#print axioms selectedV756Build
#print axioms selectedV756Unique
#print axioms selectedV756Atomic
#print axioms selectedV756Block
#print axioms selectedV756Residual
#print axioms selectedV756Local
#print axioms selectedV756Adjunction
end
end KUOS.Architecture.QiC60SharedEdgeV756
