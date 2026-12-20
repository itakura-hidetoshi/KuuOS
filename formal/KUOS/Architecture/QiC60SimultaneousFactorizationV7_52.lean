import KUOS.Architecture.QiC60FacewiseConfluenceV7_51

/-! Simultaneous factorization and genuine cancellation obstructions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV752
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
section Detection
variable (s : Site)
local notation "Hₛ" => selectedV700Site s
local notation "Pₛ" => SelectedV688Space (selectedV700Site s) A B

/-- Retain the very component at which the given tails disagree. -/
def selectedV752At {A : SelectedV688Vertex a b} :
    {B : SelectedV688Vertex a b} → (p : Quiver.Path A B) →
    {x y z : selectedV688Fibre Hₛ p} → (x ⟶ y) → (y ⟶ z) → (y ⟶ z) →
    Nat → SelectedV623Over s → Edge → Prop
  | _, .nil, _, _, _, _, _, _, _, _, _ => False
  | _, .cons _ _, _, _, _, f, u, v, 0, q, e =>
    (u.2 q).app e ≠ (v.2 q).app e ∧
    (f.2 q).app e ≫ (u.2 q).app e = (f.2 q).app e ≫ (v.2 q).app e ∧
    ∃ w, selectedV675Step w = (f.2 q).app e ∧ selectedV750Kernel w
  | _, .cons p _, _, _, _, f, u, v, n+1, q, e => selectedV752At p f.1 u.1 v.1 n q e

theorem selectedV752Path (p : Quiver.Path A B) (X Y Z : selectedV688Fibre Hₛ p)
    (f : X ⟶ Y) (u v : Y ⟶ Z) (eq : f ≫ u = f ≫ v) (ne : u ≠ v) :
    ∃ n q e, selectedV752At s p f u v n q e := by
  classical
  induction p with
  | nil =>
    letI : IsIso f := (selectedV699Factors Hₛ Quiver.Path.nil X Y f).mpr trivial
    exact (ne ((cancel_epi f).mp eq)).elim
  | cons p d ih =>
    by_cases h : u.1 = v.1
    · by_contra no
      apply ne
      refine _root_.Prod.ext h ?_
      funext q
      apply selectedV685Hom_ext
      intro e
      by_contra bad
      have k : (f.2 q).app e ≫ (u.2 q).app e = (f.2 q).app e ≫ (v.2 q).app e :=
        congrArg (fun m : X ⟶ Z => (m.2 q).app e) eq
      apply no
      refine ⟨0,q,e,bad,k,?_⟩
      obtain ⟨w,hw⟩ := selectedV748Realize _ _ ((f.2 q).app e)
      refine ⟨w,hw,?_⟩
      by_contra hn
      have he := (selectedV750Epi w).mpr hn
      rw [hw] at he
      exact bad ((cancel_epi ((f.2 q).app e)).mp k)
    · obtain ⟨n,q,e,b⟩ := ih X.1 Y.1 Z.1 f.1 u.1 v.1 (congrArg _root_.Prod.fst eq) h
      exact ⟨n+1,q,e,b⟩

def selectedV752Collision {X Y Z : Pₛ} (f : X ⟶ Y) (u v : Y ⟶ Z) : Prop := by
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
      | mk v => exact ∃ n q e, selectedV752At s p f u v n q e

theorem selectedV752Detect {X Y Z : Pₛ} (f : X ⟶ Y) (u v : Y ⟶ Z)
    (eq : f ≫ u = f ≫ v) (ne : u ≠ v) : selectedV752Collision s f u v := by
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
        let J := CategoryTheory.Sigma.incl (C := fun l : Quiver.Path A B =>
          (selectedV688Fibre Hₛ l : Type)) p
        refine selectedV752Path s p x _ _ f u v ?_ ?_
        · apply (Functor.FullyFaithful.ofFullyFaithful J).map_injective
          rw [J.map_comp,J.map_comp]
          exact eq
        · exact fun h => ne (congrArg J.map h)
end Detection
variable (D : SelectedV721Object A B)
local notation "R₂" => selectedV722Comparison A B
local notation "E₂" => CostructuredArrow (selectedV722Comparison A B) D

def selectedV752Div (W : E₂) (Q : Polygon) (i : Site) (hi : i ≤ Site.face Q) : Prop :=
  ∀ t ht, ∃ u, (selectedV750Cone D W Q).val i hi ≫ u = (selectedV750Cone D W Q).val t ht

theorem selectedV752Agree {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) (s : Site) (hs : s ≤ Site.face P)
    (t : Site) (ht : t ≤ Site.face P)
    (u v : (selectedV706Restrict A B hs).obj (D.family s) ⟶ (selectedV706Restrict A B ht).obj (D.family t))
    (hu : (selectedV750Cone D Y P).val s hs ≫ u = (selectedV750Cone D Y P).val t ht) (hv : (selectedV750Cone D Z P).val s hs ≫ v = (selectedV750Cone D Z P).val t ht) :
    (selectedV750Cone D X P).val s hs ≫ u = (selectedV750Cone D X P).val t ht ∧ (selectedV750Cone D X P).val s hs ≫ v = (selectedV750Cone D X P).val t ht := by
  constructor
  · rw [← selectedV750Prefix D f P s hs,Category.assoc,hu,selectedV750Prefix]
  · rw [← selectedV750Prefix D g P s hs,Category.assoc,hv,selectedV750Prefix]

theorem selectedV752Tail {X Y : E₂} (f : X ⟶ Y) (P : Polygon) (s : Site) (hs : s ≤ Site.face P)
    (epi : Epi ((selectedV750Cone D X P).val s hs)) :
    Epi ((selectedV750Cone D Y P).val s hs) := epi_of_epi_fac (selectedV750Prefix D f P s hs)

theorem selectedV752Separate {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) (s : Site) (hs : s ≤ Site.face P)
    (epi : Epi ((selectedV750Cone D X P).val s hs)) :
    selectedV751Pair D Y Z P s hs ↔
    selectedV752Div D Y P s hs ∧ selectedV752Div D Z P s hs := by
  constructor
  · intro h
    exact ⟨fun t ht => (h t ht).imp (fun _ k => k.1),
      fun t ht => (h t ht).imp (fun _ k => k.2)⟩
  · rintro ⟨a,b⟩ t ht
    obtain ⟨u,hu⟩ := a t ht
    obtain ⟨v,hv⟩ := b t ht
    obtain ⟨i,j⟩ := selectedV752Agree D f g P s hs t ht u v hu hv
    have k := (cancel_epi ((selectedV750Cone D X P).val s hs)).mp (i.trans j.symm)
    exact ⟨u,hu,by rw [k,hv]⟩

theorem selectedV752Mismatch {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) (s : Site) (hs : s ≤ Site.face P)
    (t : Site) (ht : t ≤ Site.face P)
    (u v : (selectedV706Restrict A B hs).obj (D.family s) ⟶ (selectedV706Restrict A B ht).obj (D.family t))
    (hu : (selectedV750Cone D Y P).val s hs ≫ u = (selectedV750Cone D Y P).val t ht) (hv : (selectedV750Cone D Z P).val s hs ≫ v = (selectedV750Cone D Z P).val t ht) (ne : u ≠ v) :
    ¬ Epi ((selectedV750Cone D X P).val s hs) ∧ selectedV752Collision (Site.face P) ((selectedV750Cone D X P).val s hs) u v := by
  obtain ⟨i,j⟩ := selectedV752Agree D f g P s hs t ht u v hu hv
  have eq := i.trans j.symm
  exact ⟨fun h => ne ((cancel_epi ((selectedV750Cone D X P).val s hs)).mp eq),selectedV752Detect _ _ _ _ eq ne⟩

theorem selectedV752Empty {Y Z : E₂} (P : Polygon) (s : Site) (hs : s ≤ Site.face P)
    (dy : selectedV752Div D Y P s hs)
    (dz : selectedV752Div D Z P s hs) :
    ¬ selectedV751Pair D Y Z P s hs ↔
    ∃ (t : Site) (ht : t ≤ Site.face P), ∃ u v : (selectedV706Restrict A B hs).obj (D.family s) ⟶ (selectedV706Restrict A B ht).obj (D.family t),
      (selectedV750Cone D Y P).val s hs ≫ u = (selectedV750Cone D Y P).val t ht ∧ (selectedV750Cone D Z P).val s hs ≫ v = (selectedV750Cone D Z P).val t ht ∧
      ∀ w, (selectedV750Cone D Y P).val s hs ≫ w = (selectedV750Cone D Y P).val t ht → (selectedV750Cone D Z P).val s hs ≫ w ≠ (selectedV750Cone D Z P).val t ht := by
  classical
  constructor
  · intro bad
    by_contra no
    apply bad
    intro t ht
    obtain ⟨u,hu⟩ := dy t ht
    obtain ⟨v,hv⟩ := dz t ht
    by_contra nh
    exact no ⟨t,ht,u,v,hu,hv,fun w i j => nh ⟨w,i,j⟩⟩
  · rintro ⟨t,ht,_,_,_,_,h⟩ pair
    obtain ⟨w,i,j⟩ := pair t ht
    exact h w i j

theorem selectedV752UniqueTest {Y Z : E₂} (P : Polygon) (s : Site) (hs : s ≤ Site.face P)
    (ey : Epi ((selectedV750Cone D Y P).val s hs)) (ez : Epi ((selectedV750Cone D Z P).val s hs))
    (t : Site) (ht : t ≤ Site.face P)
    (u v : (selectedV706Restrict A B hs).obj (D.family s) ⟶ (selectedV706Restrict A B ht).obj (D.family t))
    (hu : (selectedV750Cone D Y P).val s hs ≫ u = (selectedV750Cone D Y P).val t ht) (hv : (selectedV750Cone D Z P).val s hs ≫ v = (selectedV750Cone D Z P).val t ht) :
    (∃ w, (selectedV750Cone D Y P).val s hs ≫ w = (selectedV750Cone D Y P).val t ht ∧ (selectedV750Cone D Z P).val s hs ≫ w = (selectedV750Cone D Z P).val t ht) ↔ u = v := by
  constructor
  · rintro ⟨w,i,j⟩
    exact ((cancel_epi ((selectedV750Cone D Y P).val s hs)).mp (hu.trans i.symm)).trans
      ((cancel_epi ((selectedV750Cone D Z P).val s hs)).mp (j.trans hv.symm))
  · intro h
    exact ⟨u,hu,by rw [h,hv]⟩

theorem selectedV752Atomic {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) (s : Site) (hs : s ≤ Site.face P)
    (n : Nat) (q : SelectedV623Over (Site.face P)) (e : Edge)
    (h : selectedV750Missing (Site.face P) (selectedV750View D f P) (selectedV750View D g P) n q e)
    (atom : selectedV745Atom ((selectedV750Cone D Z P).val s hs)) (epi : Epi ((selectedV750Cone D X P).val s hs)) :
    selectedV751Face D f g P ↔
      selectedV752Div D Y P s hs ∧ selectedV752Div D Z P s hs :=
  (selectedV751Atomic D f g P n q e h s hs atom (selectedV752Tail D g P s hs epi)).trans
    (selectedV752Separate D f g P s hs epi)

theorem selectedV752Global {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z)

    (cover : ∀ Q, selectedV751Face D f g Q ∨ ∃ i hi,
      Epi ((selectedV750Cone D X Q).val i hi) ∧
      selectedV752Div D Y Q i hi ∧ selectedV752Div D Z Q i hi) :
    selectedV746Lift D f g := by
  apply (selectedV751Descent D f g).mpr
  intro Q
  rcases cover Q with ready | ⟨i,hi,epi,dy,dz⟩
  · exact ready
  · exact selectedV751Build D f g Q i hi (selectedV752Tail D g Q i hi epi)
      ((selectedV752Separate D f g Q i hi epi).mpr ⟨dy,dz⟩)

theorem selectedV752Block {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) (s : Site) (hs : s ≤ Site.face P)
    (n : Nat) (q : SelectedV623Over (Site.face P)) (e : Edge)
    (h : selectedV750Missing (Site.face P) (selectedV750View D f P) (selectedV750View D g P) n q e)
    (atom : selectedV745Atom ((selectedV750Cone D Z P).val s hs)) (ez : Epi ((selectedV750Cone D Z P).val s hs))
    (dy : selectedV752Div D Y P s hs) (dz : selectedV752Div D Z P s hs)
    (hf : selectedV743Atom A B D f) (hg : selectedV743Atom A B D g)
    (bad : ¬ selectedV751Face D f g P) :
    (∃ (t : Site) (ht : t ≤ Site.face P), ∃ u v : (selectedV706Restrict A B hs).obj (D.family s) ⟶ (selectedV706Restrict A B ht).obj (D.family t),
      (selectedV750Cone D Y P).val s hs ≫ u = (selectedV750Cone D Y P).val t ht ∧ (selectedV750Cone D Z P).val s hs ≫ v = (selectedV750Cone D Z P).val t ht ∧ u ≠ v ∧
      selectedV752Collision (Site.face P) ((selectedV750Cone D X P).val s hs) u v) ∧
    ¬ selectedV746Lift D f g ∧ ¬ (∃ G, Nonempty ((R₂) ⊣ G)) := by
  have no := fun pair => bad ((selectedV751Atomic D f g P n q e h s hs atom ez).mpr pair)
  have block := selectedV751Block D f g P n q e h s hs atom no
  obtain ⟨t,ht,u,v,hu,hv,dis⟩ := (selectedV752Empty D P s hs dy dz).mp no
  have ne : u ≠ v := fun eq => dis v (by rw [← eq,hu]) hv
  exact ⟨⟨t,ht,u,v,hu,hv,ne,(selectedV752Mismatch D f g P s hs t ht u v hu hv ne).2⟩,
    block,(selectedV750NoRight D f g hf hg block).2.2⟩

#print axioms selectedV752At
#print axioms selectedV752Path
#print axioms selectedV752Collision
#print axioms selectedV752Detect
#print axioms selectedV752Div
#print axioms selectedV752Agree
#print axioms selectedV752Tail
#print axioms selectedV752Separate
#print axioms selectedV752Mismatch
#print axioms selectedV752Empty
#print axioms selectedV752UniqueTest
#print axioms selectedV752Atomic
#print axioms selectedV752Global
#print axioms selectedV752Block
end
end KUOS.Architecture.QiC60SharedEdgeV752
