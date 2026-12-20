import KUOS.Architecture.QiC60HigherCancellationV7_50

/-! Exact facewise confluence and atomic incidence tests.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV751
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
variable (D : SelectedV721Object A B)
local notation "R₂" => selectedV722Comparison A B
local notation "E₂" => CostructuredArrow (selectedV722Comparison A B) D


/-- A square exists separately at each incident site, even before joining the peak. -/
theorem selectedV751Site {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) (s : Site)
    (hs : s ≤ Site.face P) :
    selectedV750View D f P ≫ (selectedV750Cone D Y P).val s hs =
      selectedV750View D g P ≫ (selectedV750Cone D Z P).val s hs :=
  (selectedV750Prefix D f P s hs).trans (selectedV750Prefix D g P s hs).symm

theorem selectedV751Positive {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon)
    (n : Nat) (q : SelectedV623Over (Site.face P)) (e : Edge)
    (h : selectedV750Missing (Site.face P) (selectedV750View D f P) (selectedV750View D g P) n q e)
    (s : Site) (hs : s ≤ Site.face P) :
    0 < selectedV741Weight (Site.face P) ((selectedV750Cone D Z P).val s hs) q e n :=
  selectedV750Square (Site.face P) _ _ _ _ (selectedV751Site D f g P s hs) n q e h

def selectedV751At {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon)
    (V : SelectedV688Space (selectedV700Site (Site.face P)) A B) : Prop :=
  ∃ (c : selectedV738Cone A B D P V)
    (i : ((R₂).obj Y.left).family (Site.face P) ⟶ V)
    (j : ((R₂).obj Z.left).family (Site.face P) ⟶ V),
    selectedV750View D f P ≫ i = selectedV750View D g P ≫ j ∧
    (∀ s h, i ≫ c.val s h = (selectedV750Cone D Y P).val s h) ∧
    (∀ s h, j ≫ c.val s h = (selectedV750Cone D Z P).val s h)

def selectedV751Face {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) : Prop :=
  ∃ V, selectedV751At D f g P V

theorem selectedV751Map {Y : E₂} {W : SelectedV688Space selectedV688GlobalH A B}
    (i : ∀ P : Polygon, ((R₂).obj Y.left).family (Site.face P) ⟶
      ((R₂).obj W).family (Site.face P))
    (r : (R₂).obj W ⟶ D)
    (fac : ∀ P s h, i P ≫ (selectedV738Extract A B D r P
      (selectedV727Zero A B W)).val s h = (selectedV750Cone D Y P).val s h) :
    ∃ u : Y.left ⟶ W, (R₂).map u ≫ r = Y.hom ∧
      ∀ P, ((R₂).map u).val (Site.face P) = i P := by
  obtain ⟨v,hv,_⟩ := selectedV727Lift A B (X := (R₂).obj Y.left) (Y := (R₂).obj W)
    (selectedV727Zero A B W) i
  let F := selectedV723Full A B
  refine ⟨F.preimage v,?_,?_⟩
  · refine (congrArg (fun w => w ≫ r) (F.map_preimage v)).trans ?_
    apply (selectedV738Equiv A B D _ (selectedV727Zero A B Y.left)).injective
    funext P
    apply Subtype.ext
    funext s h
    exact (selectedV738Comp A B D (selectedV727Zero A B Y.left)
      (selectedV727Zero A B W) v r P s h).trans
        ((congrArg (fun w => w ≫ (selectedV738Extract A B D r P
          (selectedV727Zero A B W)).val s h) (hv P)).trans (fac P s h))
  · intro P
    exact (congrArg (fun w : (R₂).obj Y.left ⟶ (R₂).obj W => w.val (Site.face P))
      (F.map_preimage v)).trans (hv P)

theorem selectedV751Descent {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) :
    selectedV746Lift D f g ↔ ∀ P, selectedV751Face D f g P := by
  constructor
  · intro h P
    obtain ⟨W,i,j,sq⟩ := (selectedV746Square D f g).mpr h
    refine ⟨_,selectedV750Cone D W P,selectedV750View D i P,selectedV750View D j P,?_,
      selectedV750Prefix D i P,selectedV750Prefix D j P⟩
    have eq : f.left ≫ i.left = g.left ≫ j.left := congrArg (fun u : X ⟶ W => u.left) sq
    have k : (R₂).map f.left ≫ (R₂).map i.left = (R₂).map g.left ≫ (R₂).map j.left := by
      rw [← Functor.map_comp,← Functor.map_comp,eq]
    exact congrArg (fun u : (R₂).obj X.left ⟶ (R₂).obj W.left => u.val (Site.face P)) k
  · intro h
    classical
    have ex (P : Polygon) : ∃ V, selectedV751At D f g P V := h P
    choose V hv using ex
    have cones (P : Polygon) : Nonempty (selectedV738Cone A B D P (V P)) := by
      obtain ⟨c,_⟩ := hv P
      exact ⟨c⟩
    obtain ⟨W,hw⟩ := selectedV738Assemble A B D V (fun P => Classical.choice (cones P))
    have atW (P : Polygon) : selectedV751At D f g P (((R₂).obj W).family (Site.face P)) := by
      rw [hw P]
      exact hv P
    unfold selectedV751At at atW
    choose c i j spec using atW
    obtain ⟨r,hr,_⟩ := selectedV738Realize A B D (X := (R₂).obj W) c (selectedV727Zero A B W)
    have hc (P : Polygon) : selectedV738Extract A B D r P (selectedV727Zero A B W) = c P :=
      congrFun hr P
    obtain ⟨u,hu,ui⟩ := selectedV751Map D (Y := Y) (W := W) i r (by
      intro P s h
      rw [hc]
      exact (spec P).2.1 s h)
    obtain ⟨v,hv,vj⟩ := selectedV751Map D (Y := Z) (W := W) j r (by
      intro P s h
      rw [hc]
      exact (spec P).2.2 s h)
    refine ⟨W,u,v,?_,r,hu,hv⟩
    apply (selectedV723Full A B).map_injective
    rw [Functor.map_comp,Functor.map_comp]
    apply selectedV727Ext A B (selectedV727Zero A B W)
    intro P
    change selectedV750View D f P ≫ ((R₂).map u).val (Site.face P) =
      selectedV750View D g P ≫ ((R₂).map v).val (Site.face P)
    rw [ui,vj]
    exact (spec P).1

section Anchor


def selectedV751Pair (Y Z : E₂) (P : Polygon) (s : Site) (hs : s ≤ Site.face P) : Prop :=
  ∀ t ht, ∃ u,
    (selectedV750Cone D Y P).val s hs ≫ u = (selectedV750Cone D Y P).val t ht ∧
    (selectedV750Cone D Z P).val s hs ≫ u = (selectedV750Cone D Z P).val t ht

theorem selectedV751Coherent (Y Z : E₂) (P : Polygon) (s : Site) (hs : s ≤ Site.face P)
    (epi : Epi ((selectedV750Cone D Z P).val s hs))
    (pair : selectedV751Pair D Y Z P s hs) :
    ∃ c : selectedV738Cone A B D P ((selectedV706Restrict A B hs).obj (D.family s)),
      (∀ t ht, (selectedV750Cone D Y P).val s hs ≫ c.val t ht =
        (selectedV750Cone D Y P).val t ht) ∧
      (∀ t ht, (selectedV750Cone D Z P).val s hs ≫ c.val t ht =
        (selectedV750Cone D Z P).val t ht) := by
  classical
  unfold selectedV751Pair at pair
  choose u h using pair
  refine ⟨⟨u,?_⟩,fun t ht => (h t ht).1,fun t ht => (h t ht).2⟩
  intro t v i k
  apply (cancel_epi ((selectedV750Cone D Z P).val s hs)).mp
  rw [← Category.assoc,(h t (le_trans i k)).2,(h v k).2]
  exact (selectedV750Cone D Z P).property t v i k
end Anchor

theorem selectedV751Build {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) (s : Site)
    (hs : s ≤ Site.face P) (epi : Epi ((selectedV750Cone D Z P).val s hs))
    (pair : selectedV751Pair D Y Z P s hs) : selectedV751Face D f g P := by
  obtain ⟨c,hi,hj⟩ := selectedV751Coherent D Y Z P s hs epi pair
  exact ⟨_,c,(selectedV750Cone D Y P).val s hs,(selectedV750Cone D Z P).val s hs,
    selectedV751Site D f g P s hs,hi,hj⟩

theorem selectedV751Necessary {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon)
    (n : Nat) (q : SelectedV623Over (Site.face P)) (e : Edge)
    (h : selectedV750Missing (Site.face P) (selectedV750View D f P) (selectedV750View D g P) n q e)
    (s : Site) (hs : s ≤ Site.face P)
    (atom : selectedV745Atom ((selectedV750Cone D Z P).val s hs))
    (join : selectedV751Face D f g P) : selectedV751Pair D Y Z P s hs := by
  obtain ⟨V,c,i,j,sq,hi,hj⟩ := join
  have pos := selectedV750Square (Site.face P) _ _ i j sq n q e h
  have ne := selectedV750Noniso _ _ q e n pos
  letI : IsIso (c.val s hs) := (atom.2 _ _ _ (hj s hs)).resolve_left ne
  intro t ht
  refine ⟨inv (c.val s hs) ≫ c.val t ht,?_,?_⟩
  · rw [← hi s hs,Category.assoc,IsIso.hom_inv_id_assoc,hi]
  · rw [← hj s hs,Category.assoc,IsIso.hom_inv_id_assoc,hj]

theorem selectedV751Atomic {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon)
    (n : Nat) (q : SelectedV623Over (Site.face P)) (e : Edge)
    (h : selectedV750Missing (Site.face P) (selectedV750View D f P) (selectedV750View D g P) n q e)
    (s : Site) (hs : s ≤ Site.face P)
    (atom : selectedV745Atom ((selectedV750Cone D Z P).val s hs))
    (epi : Epi ((selectedV750Cone D Z P).val s hs)) :
    selectedV751Face D f g P ↔ selectedV751Pair D Y Z P s hs :=
  ⟨selectedV751Necessary D f g P n q e h s hs atom,selectedV751Build D f g P s hs epi⟩

theorem selectedV751Single {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon)
    (n : Nat) (q : SelectedV623Over (Site.face P)) (e : Edge)
    (h : selectedV750Missing (Site.face P) (selectedV750View D f P) (selectedV750View D g P) n q e)
    (s : Site) (hs : s ≤ Site.face P)
    (atom : selectedV745Atom ((selectedV750Cone D Z P).val s hs))
    (epi : Epi ((selectedV750Cone D Z P).val s hs)) (ef : Epi (selectedV750View D f P)) :
    selectedV751Face D f g P ↔
      ∀ t ht, ∃ u, (selectedV750Cone D Z P).val s hs ≫ u = (selectedV750Cone D Z P).val t ht := by
  rw [selectedV751Atomic D f g P n q e h s hs atom epi]
  constructor
  · intro pair t ht
    obtain ⟨u,_,hu⟩ := pair t ht
    exact ⟨u,hu⟩
  · intro div t ht
    obtain ⟨u,hu⟩ := div t ht
    refine ⟨u,?_,hu⟩
    apply (cancel_epi (selectedV750View D f P)).mp
    rw [← Category.assoc,selectedV751Site D f g P s hs,Category.assoc,hu,
      selectedV751Site D f g P t ht]

theorem selectedV751Block {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon)
    (n : Nat) (q : SelectedV623Over (Site.face P)) (e : Edge)
    (h : selectedV750Missing (Site.face P) (selectedV750View D f P) (selectedV750View D g P) n q e)
    (s : Site) (hs : s ≤ Site.face P)
    (atom : selectedV745Atom ((selectedV750Cone D Z P).val s hs))
    (bad : ¬ selectedV751Pair D Y Z P s hs) : ¬ selectedV746Lift D f g :=
  fun lift => bad (selectedV751Necessary D f g P n q e h s hs atom
    ((selectedV751Descent D f g).mp lift P))

def selectedV751Residual : Prop :=
  ∀ (U V W : E₂) (f : U ⟶ V) (g : U ⟶ W),
    selectedV743Atom A B D f → selectedV743Atom A B D g →
    ∀ k e, ¬ selectedV749Ready f.left g.left k e → ∀ P, selectedV751Face D f g P

theorem selectedV751Local : selectedV743Local A B D ↔ selectedV751Residual D := by
  rw [selectedV749Local]
  constructor
  · intro h U V W f g hf hg k e ne
    exact (selectedV751Descent D f g).mp (h U V W f g hf hg k e ne)
  · intro h U V W f g hf hg k e ne
    exact (selectedV751Descent D f g).mpr (h U V W f g hf hg k e ne)

theorem selectedV751Adjunction :
    (∃ G, Nonempty ((R₂) ⊣ G)) ↔ ∀ T : SelectedV721Object A B,
      Nonempty (CostructuredArrow R₂ T) ∧ selectedV743Single A B T ∧ selectedV751Residual T :=
  (selectedV743Adjunction A B).trans (forall_congr' fun T =>
    and_congr Iff.rfl (and_congr Iff.rfl (selectedV751Local T)))
#print axioms selectedV751Site
#print axioms selectedV751Positive
#print axioms selectedV751At
#print axioms selectedV751Face
#print axioms selectedV751Map
#print axioms selectedV751Descent
#print axioms selectedV751Pair
#print axioms selectedV751Coherent
#print axioms selectedV751Build
#print axioms selectedV751Necessary
#print axioms selectedV751Atomic
#print axioms selectedV751Single
#print axioms selectedV751Block
#print axioms selectedV751Residual
#print axioms selectedV751Local
#print axioms selectedV751Adjunction
end
end KUOS.Architecture.QiC60SharedEdgeV751
