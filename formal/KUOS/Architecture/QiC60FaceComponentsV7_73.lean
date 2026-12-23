import KUOS.Architecture.QiC60NormalFormsV7_72

/-! Face cones and component obstructions for genuine C60 entrances.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV773
open KUOS.Architecture.QiC60SharedEdgeV772
open KUOS.Architecture.QiC60SharedEdgeV751
open KUOS.Architecture.QiC60SharedEdgeV750
open KUOS.Architecture.QiC60SharedEdgeV771
open KUOS.Architecture.QiC60SharedEdgeV746
open KUOS.Architecture.QiC60SharedEdgeV743
open KUOS.Architecture.QiC60SharedEdgeV742
open KUOS.Architecture.QiC60SharedEdgeV741
open KUOS.Architecture.QiC60SharedEdgeV740
open KUOS.Architecture.QiC60SharedEdgeV739
open KUOS.Architecture.QiC60SharedEdgeV738
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV737
open KUOS.Architecture.QiC60SharedEdgeV736
open KUOS.Architecture.QiC60SharedEdgeV734
open KUOS.Architecture.QiC60SharedEdgeV733
open KUOS.Architecture.QiC60SharedEdgeV732
open KUOS.Architecture.QiC60SharedEdgeV731
open KUOS.Architecture.QiC60SharedEdgeV730
open KUOS.Architecture.QiC60SharedEdgeV729
open KUOS.Architecture.QiC60SharedEdgeV728
open KUOS.Architecture.QiC60SharedEdgeV727
open KUOS.Architecture.QiC60SharedEdgeV726
open KUOS.Architecture.QiC60SharedEdgeV725
open KUOS.Architecture.QiC60SharedEdgeV717
open KUOS.Architecture.QiC60SharedEdgeV724
open KUOS.Architecture.QiC60SharedEdgeV716
open KUOS.Architecture.QiC60SharedEdgeV715
open KUOS.Architecture.QiC60SharedEdgeV723
open KUOS.Architecture.QiC60SharedEdgeV722
open KUOS.Architecture.QiC60SharedEdgeV721
open KUOS.Architecture.QiC60SharedEdgeV667
open KUOS.Architecture.QiC60SharedEdgeV709
open KUOS.Architecture.QiC60SharedEdgeV710
open KUOS.Architecture.QiC60SharedEdgeV711
open KUOS.Architecture.QiC60SharedEdgeV712
open KUOS.Architecture.QiC60SharedEdgeV713
open KUOS.Architecture.QiC60SharedEdgeV714
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV720
open KUOS.Architecture.QiC60SharedEdgeV719
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV696
open KUOS.Architecture.QiC60SharedEdgeV718
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV699
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV701
open KUOS.Architecture.QiC60SharedEdgeV702
open KUOS.Architecture.QiC60SharedEdgeV703
open KUOS.Architecture.QiC60SharedEdgeV690
open KUOS.Architecture.QiC60SharedEdgeV704
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV707
open KUOS.Architecture.QiC60SharedEdgeV708
open KUOS.Architecture.QiC60SharedEdgeV656N
open CategoryTheory.Limits
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

variable {a b : Fin 9}
variable (A B : SelectedV688Vertex a b) (D : SelectedV721Object A B)
local notation "R₂" => selectedV722Comparison A B
local notation "E₂" => CostructuredArrow (selectedV722Comparison A B) D


section Fibre
variable (P : Polygon)
local notation "S₃" => Site.face P
local notation "H₃" => selectedV700Site (Site.face P)

theorem selectedV773Fibre (p : Quiver.Path A B) (hp : ∀ s, (D.family s).1 = p) :
    ∃ X : ∀ s : Site, s ≤ S₃ → selectedV688Fibre H₃ p, ∃ d : SelectedV739Arrows P X,
      (∃ V, Nonempty (selectedV738Cone A B D P V)) ↔
      ∃ W, Nonempty (selectedV739Cone P X d W) := by
  obtain ⟨X,d,he⟩ := selectedV739Reduce A B D P p hp
  refine ⟨X,d,?_⟩
  constructor
  · rintro ⟨V,⟨c⟩⟩
    have h : V.1 = p := (selectedV688ShapeHom H₃
      (c.val S₃ le_rfl)).trans (hp S₃)
    rcases V with ⟨q,w⟩
    change q = p at h
    subst q
    obtain ⟨e⟩ := he w
    exact ⟨w,⟨e c⟩⟩
  · rintro ⟨W,⟨l⟩⟩
    obtain ⟨e⟩ := he W
    exact ⟨⟨p,W⟩,⟨e.symm l⟩⟩

theorem selectedV773Nil (X : ∀ s : Site, s ≤ S₃ → Discrete PUnit)
    (d : SelectedV739Arrows P X) :
    ∃ W, Nonempty (selectedV739Cone P X d W) := by
  let W : Discrete PUnit := Discrete.mk PUnit.unit
  obtain ⟨l,_⟩ := (selectedV739Nil P X d W).exists
  exact ⟨W,⟨l⟩⟩

theorem selectedV773Split {U V : SelectedV688Vertex a b}
    (p : Quiver.Path A U) (e : U ⟶ V)
    (X : ∀ s : Site, s ≤ S₃ → selectedV688Fibre H₃ (p.cons e))
    (d : SelectedV739Arrows P X) :
    (∃ W, Nonempty (selectedV739Cone P X d W)) ↔
      (∃ W, Nonempty (selectedV739Cone P (C := selectedV688Fibre H₃ p)
        (fun s i => (X s i).1) (fun s t h k => (d s t h k).1) W)) ∧
      ∀ q : SelectedV623Over S₃, ∃ W, Nonempty (selectedV739Cone P
        (C := SelectedV685Local U.steps V.steps q.val)
        (fun s i => (X s i).2 q) (fun s t h k => (d s t h k).2 q) W) := by
  constructor
  · rintro ⟨W,⟨l⟩⟩
    obtain ⟨u,v⟩ := selectedV739Split A P p e X d W l
    exact ⟨⟨W.1,⟨u⟩⟩,fun q => ⟨W.2 q,⟨v q⟩⟩⟩
  · rintro ⟨⟨W,⟨u⟩⟩,h⟩
    choose Y hy using h
    exact ⟨(W,Y),⟨(selectedV739Split A P p e X d (W,Y)).symm
      ⟨u,fun q => Classical.choice (hy q)⟩⟩⟩
end Fibre

def selectedV773Common (P : Polygon) {U V : SelectedV688Space (selectedV700Site (Site.face P)) A B}
    (x : selectedV738Cone A B D P U) (y : selectedV738Cone A B D P V) : Prop :=
  ∃ W, ∃ c : selectedV738Cone A B D P W, ∃ i : U ⟶ W, ∃ j : V ⟶ W,
    (∀ s h, i ≫ c.val s h = x.val s h) ∧ (∀ s h, j ≫ c.val s h = y.val s h)

def selectedV773Directed (P : Polygon) : Prop :=
  ∀ U V, ∀ x : selectedV738Cone A B D P U, ∀ y : selectedV738Cone A B D P V,
    selectedV773Common A B D P x y

theorem selectedV773Descent (Y Z : E₂) :
    Zigzag Y Z ↔ ∀ P, selectedV773Common A B D P
      (selectedV750Cone D Y P) (selectedV750Cone D Z P) := by
  constructor
  · intro h P
    obtain ⟨T,⟨i⟩,ht⟩ := selectedV743Reach A B D Y
    obtain ⟨j⟩ := selectedV772Transport A B D ht h ⟨i⟩
    exact ⟨_,selectedV750Cone D T P,selectedV750View D i P,selectedV750View D j P,
      selectedV750Prefix D i P,selectedV750Prefix D j P⟩
  · intro h
    classical
    unfold selectedV773Common at h
    choose V c i j spec using h
    obtain ⟨W,hw⟩ := selectedV738Assemble A B D V c
    have atW (P : Polygon) : ∃ l : selectedV738Cone A B D P (((R₂).obj W).family (Site.face P)),
        ∃ u : ((R₂).obj Y.left).family (Site.face P) ⟶ ((R₂).obj W).family (Site.face P),
        ∃ v : ((R₂).obj Z.left).family (Site.face P) ⟶ ((R₂).obj W).family (Site.face P),
        (∀ s k, u ≫ l.val s k = (selectedV750Cone D Y P).val s k) ∧
        (∀ s k, v ≫ l.val s k = (selectedV750Cone D Z P).val s k) := by
      rw [hw P]
      exact ⟨c P,i P,j P,spec P⟩
    choose l u v fac using atW
    obtain ⟨r,hr,_⟩ := selectedV738Realize A B D (X := (R₂).obj W) l (selectedV727Zero A B W)
    have hc (P : Polygon) : selectedV738Extract A B D r P (selectedV727Zero A B W) = l P :=
      congrFun hr P
    obtain ⟨m,hm,_⟩ := selectedV751Map D (Y := Y) (W := W) u r (by
      intro P s k
      rw [hc]
      exact (fac P).1 s k)
    obtain ⟨n,hn,_⟩ := selectedV751Map D (Y := Z) (W := W) v r (by
      intro P s k
      rw [hc]
      exact (fac P).2 s k)
    let T : E₂ := CostructuredArrow.mk r
    let f : Y ⟶ T := CostructuredArrow.homMk m hm
    let g : Z ⟶ T := CostructuredArrow.homMk n hn
    exact (Zigzag.of_hom f).trans (Zigzag.of_inv g)

theorem selectedV773Separate (Y Z : E₂) :
    ¬ Zigzag Y Z ↔ ∃ P, ¬ selectedV773Common A B D P
      (selectedV750Cone D Y P) (selectedV750Cone D Z P) := by
  rw [selectedV773Descent A B D Y Z, not_forall]

theorem selectedV773Connected : IsConnected E₂ ↔
    (∀ P : Polygon, ∃ V, Nonempty (selectedV738Cone A B D P V)) ∧
    ∀ P, selectedV773Directed A B D P := by
  constructor
  · intro hc
    obtain ⟨hn,hs⟩ := (selectedV772Connected A B D).mp hc
    refine ⟨(selectedV772Entrance A B D).mp hn,?_⟩
    intro P U V x y
    obtain ⟨W,c,ht⟩ := (selectedV743Faces A B D).mpr
      ⟨hn,hs,selectedV772Local A B D⟩ P
    obtain ⟨i,hi⟩ := (ht U x).exists
    obtain ⟨j,hj⟩ := (ht V y).exists
    exact ⟨W,c,i,j,hi,hj⟩
  · rintro ⟨hn,hd⟩
    letI := (selectedV772Entrance A B D).mpr hn
    apply zigzag_isConnected
    intro Y Z
    exact (selectedV773Descent A B D Y Z).mpr (fun P => hd P _ _ _ _)

theorem selectedV773SplitComponents :
    (Nonempty E₂ ∧ ¬ IsPreconnected E₂) ↔
    (∀ P : Polygon, ∃ V, Nonempty (selectedV738Cone A B D P V)) ∧
    ∃ P, ¬ selectedV773Directed A B D P := by
  rw [← selectedV772Single A B D, ← selectedV772Entrance A B D, ← not_forall]
  have h := selectedV773Connected A B D
  rw [selectedV772Connected A B D, ← selectedV772Entrance A B D] at h
  exact ⟨fun ⟨n,s⟩ => ⟨n,fun d => s (h.mpr ⟨n,d⟩).2⟩,
    fun ⟨n,d⟩ => ⟨n,fun s => d (h.mp ⟨n,s⟩).2⟩⟩

theorem selectedV773Witness (P : Polygon) :
    ¬ selectedV773Directed A B D P ↔
    ∃ U V, ∃ x : selectedV738Cone A B D P U, ∃ y : selectedV738Cone A B D P V,
      ¬ selectedV773Common A B D P x y := by
  unfold selectedV773Directed
  simp only [not_forall]

theorem selectedV773Obstruction : ¬ IsConnected E₂ ↔
    (∃ P : Polygon, ∀ V, IsEmpty (selectedV738Cone A B D P V)) ∨
    ((∀ P : Polygon, ∃ V, Nonempty (selectedV738Cone A B D P V)) ∧
      ∃ P, ¬ selectedV773Directed A B D P) := by
  classical
  rw [selectedV773Connected A B D, ← selectedV772Empty A B D, ← not_nonempty_iff,
    selectedV772Entrance A B D, ← not_forall]
  constructor
  · intro h
    by_cases hn : ∀ P : Polygon, ∃ V, Nonempty (selectedV738Cone A B D P V)
    · exact Or.inr ⟨hn,fun d => h ⟨hn,d⟩⟩
    · exact Or.inl hn
  · rintro (h | ⟨_,h⟩) z
    · exact h z.1
    · exact h z.2

theorem selectedV773Adjunction : (∃ G, Nonempty ((R₂) ⊣ G)) ↔
    ∀ Y : SelectedV721Object A B,
      (∀ P : Polygon, ∃ V, Nonempty (selectedV738Cone A B Y P V)) ∧
      ∀ P, selectedV773Directed A B Y P :=
  (selectedV772Adjunction A B).trans (forall_congr' fun Y => selectedV773Connected A B Y)

#print axioms selectedV773Fibre
#print axioms selectedV773Nil
#print axioms selectedV773Split
#print axioms selectedV773Common
#print axioms selectedV773Directed
#print axioms selectedV773Descent
#print axioms selectedV773Separate
#print axioms selectedV773Connected
#print axioms selectedV773SplitComponents
#print axioms selectedV773Witness
#print axioms selectedV773Obstruction
#print axioms selectedV773Adjunction
end
end KUOS.Architecture.QiC60SharedEdgeV773
