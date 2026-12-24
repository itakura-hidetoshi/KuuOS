import KUOS.Architecture.QiC60RightAdjointV7_84

/-! The adjoint triple, its canonical direction and the least comparison weight.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV785
open KUOS.Architecture.QiC60SharedEdgeV784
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
variable (A B : SelectedV688Vertex a b)



theorem selectedV785Triple : Nonempty ((selectedV728Reflection A B) ⊣ (selectedV722Comparison A B)) ∧ Nonempty ((selectedV722Comparison A B) ⊣ (selectedV784Right A B)) :=
  ⟨⟨selectedV728Adjunction A B⟩,⟨selectedV784Adj A B⟩⟩

theorem selectedV785Unit : IsIso (selectedV784Adj A B).unit := by
  letI := (selectedV723Full A B).full
  letI := (selectedV723Full A B).faithful
  infer_instance

def selectedV785Coretract : 𝟭 _ ≅ (selectedV722Comparison A B) ⋙ (selectedV784Right A B) := by
  letI := selectedV785Unit A B
  exact asIso (selectedV784Adj A B).unit

variable (D : SelectedV721Object A B)

theorem selectedV785Zero : IsIso ((selectedV784Adj A B).counit.app D) ↔ selectedV720Zero A B D.family D.glue := by
  letI := (selectedV723Full A B).full
  letI := (selectedV723Full A B).faithful
  exact (selectedV784Adj A B).isIso_counit_app_iff_mem_essImage.trans
    ((selectedV728Image A B D).symm.trans (selectedV728Zero A B D))

def selectedV785Compare : (selectedV784Right A B) ⟶ (selectedV728Reflection A B) where
  app X := (selectedV723Full A B).preimage ((selectedV784Adj A B).counit.app X ≫ (selectedV728Adjunction A B).unit.app X)
  naturality X Y f := by
    let F := selectedV723Full A B
    apply (Functor.FullyFaithful.map_injective F)
    change (selectedV722Comparison A B).map ((selectedV784Right A B).map f ≫ F.preimage ((selectedV784Adj A B).counit.app Y ≫ (selectedV728Adjunction A B).unit.app Y)) =
      (selectedV722Comparison A B).map (F.preimage ((selectedV784Adj A B).counit.app X ≫ (selectedV728Adjunction A B).unit.app X) ≫ (selectedV728Reflection A B).map f)
    rw [CategoryTheory.Functor.map_comp,CategoryTheory.Functor.map_comp,F.map_preimage,F.map_preimage,
      ← Category.assoc,selectedV784Counit,Category.assoc,Category.assoc,
      selectedV728Factor]


theorem selectedV785Image : (selectedV722Comparison A B).map ((selectedV785Compare A B).app D) = (selectedV784Adj A B).counit.app D ≫ (selectedV728Adjunction A B).unit.app D :=
  (selectedV723Full A B).map_preimage _

theorem selectedV785Unique :
    ∃! f : (selectedV784Right A B).obj D ⟶ (selectedV728Reflection A B).obj D, (selectedV722Comparison A B).map f = (selectedV784Adj A B).counit.app D ≫ (selectedV728Adjunction A B).unit.app D :=
  selectedV723Factor A B ((selectedV784Adj A B).counit.app D) ((selectedV728Adjunction A B).unit.app D)

theorem selectedV785Reverse :
    Nonempty ((selectedV728Reflection A B).obj D ⟶ (selectedV784Right A B).obj D) ↔ selectedV720Zero A B D.family D.glue := by
  constructor
  · rintro ⟨f⟩
    exact (selectedV728Zero A B D).mp ((selectedV723Return A B ((selectedV728Adjunction A B).unit.app D)).mp
      ⟨(selectedV722Comparison A B).map f ≫ (selectedV784Adj A B).counit.app D⟩)
  · intro h
    letI := (selectedV728Zero A B D).mpr h
    letI := (selectedV785Zero A B D).mpr h
    exact ⟨(selectedV723Full A B).preimage (inv ((selectedV728Adjunction A B).unit.app D) ≫ inv ((selectedV784Adj A B).counit.app D))⟩

theorem selectedV785Iso : IsIso ((selectedV785Compare A B).app D) ↔ selectedV720Zero A B D.family D.glue := by
  constructor
  · intro h
    exact (selectedV785Reverse A B D).mp ⟨inv ((selectedV785Compare A B).app D)⟩
  · intro h
    obtain ⟨f⟩ := (selectedV785Reverse A B D).mpr h
    have rigid {U : SelectedV688Space selectedV688GlobalH A B} (u : U ⟶ U) : u = 𝟙 U := by
      apply (selectedV723Full A B).map_injective
      rw [CategoryTheory.Functor.map_id]
      exact selectedV723End A B _
    exact ⟨⟨f,rigid _,rigid _⟩⟩

theorem selectedV785Coincide :
    Nonempty ((selectedV784Right A B).obj D ≅ (selectedV728Reflection A B).obj D) ↔ selectedV720Zero A B D.family D.glue := by
  constructor
  · rintro ⟨i⟩
    exact (selectedV785Reverse A B D).mp ⟨i.inv⟩
  · intro h
    letI := (selectedV785Iso A B D).mpr h
    exact ⟨asIso ((selectedV785Compare A B).app D)⟩

theorem selectedV785Obstruction :
    IsEmpty ((selectedV728Reflection A B).obj D ⟶ (selectedV784Right A B).obj D) ↔
      ∃ (s t : Site) (h : s ≤ t) (q : SelectedV623Over t) (e : Edge),
        0 < selectedV720Weight A B D.family D.glue h q e := by
  classical
  rw [← not_nonempty_iff,selectedV785Reverse]
  simp only [selectedV720Zero,not_forall,← Nat.pos_iff_ne_zero]

variable {U V : SelectedV688Space selectedV688GlobalH A B}
variable (r : (selectedV722Comparison A B).obj U ⟶ D) (l : D ⟶ (selectedV722Comparison A B).obj V)

theorem selectedV785Sandwich (f : U ⟶ V) :
    (selectedV722Comparison A B).map f = r ≫ l ↔
      f = (selectedV784Adj A B).homEquiv U D r ≫ ((selectedV785Compare A B).app D) ≫
        ((selectedV728Adjunction A B).homEquiv D V).symm l := by
  let i := (selectedV784Adj A B).homEquiv U D r
  let j := ((selectedV728Adjunction A B).homEquiv D V).symm l
  have hi : (selectedV722Comparison A B).map i ≫ (selectedV784Adj A B).counit.app D = r :=
    ((selectedV784Adj A B).homEquiv U D).symm_apply_apply r
  have hj : (selectedV728Adjunction A B).unit.app D ≫ (selectedV722Comparison A B).map j = l :=
    ((selectedV728Adjunction A B).homEquiv D V).apply_symm_apply l
  have eq : (selectedV722Comparison A B).map (i ≫ ((selectedV785Compare A B).app D) ≫ j) = r ≫ l := by
    rw [CategoryTheory.Functor.map_comp,CategoryTheory.Functor.map_comp,selectedV785Image,Category.assoc,hj,
      ← Category.assoc,hi]
  exact ⟨fun h => (selectedV723Full A B).map_injective (h.trans eq.symm),
    fun h => (congrArg (selectedV722Comparison A B).map h).trans eq⟩

theorem selectedV785Vertical {W : SelectedV688Space selectedV688GlobalH A B}
    (f : U ⟶ V) (g : V ⟶ W) (p : SelectedV623Flag) (e : Edge) :
    selectedV709Weight A B (f ≫ g) p e =
      selectedV709Weight A B f p e + selectedV709Weight A B g p e := by
  let t := Site.face (selectedV623Face p)
  let q : SelectedV623Over t := ⟨p,le_rfl⟩
  exact (selectedV718Project A B t (f ≫ g) q e).symm.trans (by
    rw [CategoryTheory.Functor.map_comp,selectedV718Vertical,selectedV718Project,selectedV718Project])

theorem selectedV785Least (f : U ⟶ V) (hf : (selectedV722Comparison A B).map f = r ≫ l)
    (p : SelectedV623Flag) (e : Edge) :
    selectedV709Weight A B ((selectedV785Compare A B).app D) p e ≤ selectedV709Weight A B f p e := by
  rw [(selectedV785Sandwich A B D r l f).mp hf,selectedV785Vertical,selectedV785Vertical]
  omega

theorem selectedV785Budget {s t : Site} (h : s ≤ t) (q : SelectedV623Over t) (e : Edge) :
    selectedV709Weight A B ((selectedV785Compare A B).app D) q.val e =
      selectedV718Weight A B s (((selectedV784Adj A B).counit.app D).val s) (selectedV623Include h q) e +
      selectedV720Weight A B D.family D.glue h q e +
      selectedV718Weight A B t (((selectedV728Adjunction A B).unit.app D).val t) q e :=
  selectedV723Budget A B ((selectedV784Adj A B).counit.app D) ((selectedV728Adjunction A B).unit.app D) h q e ((selectedV785Compare A B).app D)

theorem selectedV785Face (p : SelectedV623Flag) (e : Edge) :
    selectedV709Weight A B ((selectedV785Compare A B).app D) p e =
      selectedV718Weight A B (Site.face (selectedV623Face p))
        (((selectedV784Adj A B).counit.app D).val (Site.face (selectedV623Face p))) ⟨p,le_rfl⟩ e := by
  let t := Site.face (selectedV623Face p)
  let q : SelectedV623Over t := ⟨p,le_rfl⟩
  have eq := selectedV785Budget A B D (le_refl t) q e
  rw [selectedV720Diagonal, (selectedV718Classification A B t _).mp
    (selectedV728Face A B D _) q e,Nat.add_zero,Nat.add_zero] at eq
  exact eq

theorem selectedV785One (X : SelectedV685Global A.steps B.steps)
    (p : SelectedV623Flag) (e : Edge) :
    selectedV709Weight A B ((selectedV785Compare A B).app (selectedV722Section A B X p)) p e = 1 := by
  let t := Site.face (selectedV623Face p)
  let q : SelectedV623Over t := ⟨p,le_rfl⟩
  let f := (selectedV688GlobalSingle A B).map (selectedV722Arrow A B X false true (fun _ => rfl))
  have one : selectedV709Weight A B f p e = 1 :=
    (selectedV718Project A B t f q e).symm.trans
      (selectedV722Cross A B X t false true (fun _ => rfl) rfl rfl q e)
  apply Nat.le_antisymm
  · exact (selectedV785Least A B _ (selectedV722Frame A B X p)
      (selectedV723Exit A B X p) f (selectedV723Move A B X p).symm p e).trans one.le
  · have h := selectedV785Budget A B (selectedV722Section A B X p)
      (selectedV623Flag_supported p) q e
    rw [selectedV722Unit] at h
    exact (Nat.le_trans (Nat.le_add_left 1 _) (Nat.le_add_right _ _)).trans h.ge

theorem selectedV785NoReturn (X : SelectedV685Global A.steps B.steps)
    (p : SelectedV623Flag) :
    IsEmpty ((selectedV728Reflection A B).obj (selectedV722Section A B X p) ⟶ (selectedV784Right A B).obj (selectedV722Section A B X p)) :=
  (selectedV785Obstruction A B _).mpr
    ⟨_,_,selectedV623Flag_supported p,⟨p,le_refl _⟩,p.1,
      lt_of_lt_of_eq Nat.zero_lt_one (selectedV722Unit A B X p ⟨p,le_refl _⟩ p.1).symm⟩

theorem selectedV785Direction (w : Nonempty (SelectedV685Global A.steps B.steps)) :
    Nonempty ((selectedV784Right A B) ⟶ (selectedV728Reflection A B)) ∧ IsEmpty ((selectedV728Reflection A B) ⟶ (selectedV784Right A B)) := by
  obtain ⟨X⟩ := w
  obtain ⟨p⟩ : Nonempty SelectedV623Flag :=
    Fintype.card_pos_iff.mp (by rw [selectedV623Flag_card]; decide)
  exact ⟨⟨selectedV785Compare A B⟩,⟨fun α =>
    (selectedV785NoReturn A B X p).false (α.app _)⟩⟩

theorem selectedV785Closed :
    ∃ T : SelectedV688Vertex 0 0,
      IsEmpty (selectedV728Reflection T T ⟶ selectedV784Right T T) ∧
      ∃ Y : SelectedV721Object T T, ∃ p : SelectedV623Flag,
        ∀ e : Edge, selectedV709Weight T T ((selectedV785Compare T T).app Y) p e = 1 := by
  let T := selectedV722Vertex 0
  let X := selectedV685SelfGlobal T.steps
  obtain ⟨p⟩ : Nonempty SelectedV623Flag :=
    Fintype.card_pos_iff.mp (by rw [selectedV623Flag_card]; decide)
  exact ⟨T,(selectedV785Direction T T ⟨X⟩).2,selectedV722Section T T X p,p,
    selectedV785One T T X p⟩

#print axioms selectedV785Triple
#print axioms selectedV785Unit
#print axioms selectedV785Coretract
#print axioms selectedV785Zero
#print axioms selectedV785Compare
#print axioms selectedV785Image
#print axioms selectedV785Unique
#print axioms selectedV785Reverse
#print axioms selectedV785Iso
#print axioms selectedV785Coincide
#print axioms selectedV785Obstruction
#print axioms selectedV785Sandwich
#print axioms selectedV785Vertical
#print axioms selectedV785Least
#print axioms selectedV785Budget
#print axioms selectedV785Face
#print axioms selectedV785One
#print axioms selectedV785NoReturn
#print axioms selectedV785Direction
#print axioms selectedV785Closed
end
end KUOS.Architecture.QiC60SharedEdgeV785
