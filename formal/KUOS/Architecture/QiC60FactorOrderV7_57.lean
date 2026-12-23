import KUOS.Architecture.QiC60IncidenceStabilityV7_56

/-! Factor order, bounded extremal witnesses and confluence.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV757
open KUOS.Architecture.QiC60SharedEdgeV756
open KUOS.Architecture.QiC60SharedEdgeV718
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

section Order
variable {s : Site} {X : SelectedV688Space (selectedV700Site s) A B}

/-- Actual arrows with fixed source. No quotient by mutual divisibility. -/
structure SelectedV757Arrow (X : SelectedV688Space (selectedV700Site s) A B) where
  dst : SelectedV688Space (selectedV700Site s) A B
  hom : X ⟶ dst

local notation "Arr" => SelectedV757Arrow X

instance selectedV757Order : Preorder (SelectedV757Arrow X) where
  le p q := ∃ u, p.hom ≫ u = q.hom
  le_refl p := ⟨𝟙 _,Category.comp_id _⟩
  le_trans p q r := by
    rintro ⟨u,hu⟩ ⟨v,hv⟩
    exact ⟨u ≫ v,by rw [← Category.assoc,hu,hv]⟩

theorem selectedV757Unique (p q : Arr) (h : p ≤ q) :
    ∃! u, p.hom ≫ u = q.hom := by
  obtain ⟨u,hu⟩ := h
  haveI := selectedV756Site s p.hom
  exact ⟨u,hu,fun _ hv => (cancel_epi p.hom).mp (hv.trans hu.symm)⟩

theorem selectedV757Iso (p q : Arr) :
    p ≤ q ∧ q ≤ p ↔ ∃ i : p.dst ≅ q.dst, p.hom ≫ i.hom = q.hom := by
  constructor
  · rintro ⟨⟨u,hu⟩,⟨v,hv⟩⟩
    haveI := selectedV756Site s p.hom
    haveI := selectedV756Site s q.hom
    refine ⟨⟨u,v,?_,?_⟩,hu⟩
    · apply (cancel_epi p.hom).mp
      rw [← Category.assoc,hu,hv,Category.comp_id]
    · apply (cancel_epi q.hom).mp
      rw [← Category.assoc,hv,hu,Category.comp_id]
  · rintro ⟨i,h⟩
    exact ⟨⟨i.hom,h⟩,⟨i.inv,by rw [← h,Category.assoc,i.hom_inv_id,Category.comp_id]⟩⟩

def selectedV757Rank (p : Arr) : Nat := by
  classical
  exact ∑ i : SelectedV623Over s × Edge, selectedV718Weight A B s p.hom i.1 i.2

theorem selectedV757Mono (p q : Arr) (h : p ≤ q) : selectedV757Rank p ≤ selectedV757Rank q := by
  classical
  obtain ⟨u,hu⟩ := h
  unfold selectedV757Rank
  apply Finset.sum_le_sum
  intro i _
  rw [← hu,selectedV718Vertical]
  exact Nat.le_add_right _ _

/-- Equal rank only gives the reverse comparison after exhibiting a factor. -/
theorem selectedV757Rigid (p q : Arr) (h : p ≤ q) (r : selectedV757Rank q ≤ selectedV757Rank p) :
    q ≤ p := by
  classical
  have eq := Nat.le_antisymm (selectedV757Mono p q h) r
  obtain ⟨u,hu⟩ := h
  haveI : IsIso u := by
    apply (selectedV718Classification A B s u).mpr
    intro t e
    have point (i : SelectedV623Over s × Edge) :
        selectedV718Weight A B s p.hom i.1 i.2 ≤ selectedV718Weight A B s q.hom i.1 i.2 := by
      rw [← hu,selectedV718Vertical]
      exact Nat.le_add_right _ _
    have he : selectedV718Weight A B s p.hom t e = selectedV718Weight A B s q.hom t e :=
      (Finset.sum_eq_sum_iff_of_le (s := Finset.univ) (fun i _ => point i)).mp eq (t,e) (Finset.mem_univ _)
    rw [← hu,selectedV718Vertical] at he
    exact Nat.add_left_cancel (he.symm.trans (Nat.add_zero _).symm)
  exact ⟨inv u,by rw [← hu,Category.assoc,IsIso.hom_inv_id,Category.comp_id]⟩

theorem selectedV757Min (S : Arr → Prop) (p : Arr) (hp : S p) :
    ∃ q, S q ∧ q ≤ p ∧ ∀ r, S r → r ≤ q → q ≤ r := by
  classical
  have ex : ∃ n : Nat, ∃ q, S q ∧ q ≤ p ∧ selectedV757Rank q = n := ⟨_,p,hp,le_rfl,rfl⟩
  obtain ⟨q,hq,l,k⟩ := Nat.find_spec ex
  refine ⟨q,hq,l,fun r hr a => selectedV757Rigid r q a ?_⟩
  exact k.le.trans (Nat.find_min' ex ⟨r,hr,a.trans l,rfl⟩)

theorem selectedV757Max (S : Arr → Prop) (b : Arr) (bound : ∀ q, S q → q ≤ b) (p : Arr) (hp : S p) :
    ∃ q, S q ∧ p ≤ q ∧ ∀ r, S r → q ≤ r → r ≤ q := by
  classical
  have ex : ∃ n : Nat, ∃ q, S q ∧ p ≤ q ∧ selectedV757Rank b - selectedV757Rank q = n :=
    ⟨_,p,hp,le_rfl,rfl⟩
  obtain ⟨q,hq,l,k⟩ := Nat.find_spec ex
  refine ⟨q,hq,l,fun r hr a => selectedV757Rigid q r a ?_⟩
  have small : Nat.find ex ≤ selectedV757Rank b - selectedV757Rank r :=
    Nat.find_min' ex ⟨r,hr,l.trans a,rfl⟩
  have lim := selectedV757Mono r b (bound r hr)
  omega

theorem selectedV757Least (S : Arr → Prop) (p : Arr) (hp : S p) :
    (∃ q, S q ∧ ∀ r, S r → q ≤ r) ↔ ∀ u v, S u → S v → ∃ w, S w ∧ w ≤ u ∧ w ≤ v := by
  constructor
  · rintro ⟨q,hq,l⟩ u v hu hv
    exact ⟨q,hq,l u hu,l v hv⟩
  · intro h
    obtain ⟨q,hq,_,m⟩ := selectedV757Min S p hp
    refine ⟨q,hq,fun r hr => ?_⟩
    obtain ⟨w,hw,i,j⟩ := h q r hq hr
    exact (m w hw i).trans j

theorem selectedV757Greatest (S : Arr → Prop) (b : Arr) (bound : ∀ q, S q → q ≤ b) (p : Arr) (hp : S p) :
    (∃ q, S q ∧ ∀ r, S r → r ≤ q) ↔ ∀ u v, S u → S v → ∃ w, S w ∧ u ≤ w ∧ v ≤ w := by
  constructor
  · rintro ⟨q,hq,l⟩ u v hu hv
    exact ⟨q,hq,l u hu,l v hv⟩
  · intro h
    obtain ⟨q,hq,_,m⟩ := selectedV757Max S b bound p hp
    refine ⟨q,hq,fun r hr => ?_⟩
    obtain ⟨w,hw,i,j⟩ := h q r hq hr
    exact j.trans (m w hw i)
end Order
variable (D : SelectedV721Object A B)
local notation "R₂" => selectedV722Comparison A B
local notation "E₂" => CostructuredArrow (selectedV722Comparison A B) D

def selectedV757View {X Y : E₂} (f : X ⟶ Y) (P : Polygon) :
    SelectedV757Arrow (((R₂).obj X.left).family (Site.face P)) :=
  ⟨_,selectedV750View D f P⟩

def selectedV757Leg (X : E₂) (P : Polygon) (s : Site) (hs : s ≤ Site.face P) :
    SelectedV757Arrow (((R₂).obj X.left).family (Site.face P)) :=
  ⟨_,(selectedV750Cone D X P).val s hs⟩

def selectedV757Upper {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon)
    (q : SelectedV757Arrow (((R₂).obj X.left).family (Site.face P))) : Prop :=
  selectedV757View D f P ≤ q ∧ selectedV757View D g P ≤ q

def selectedV757Lower (X : E₂) (P : Polygon)
    (q : SelectedV757Arrow (((R₂).obj X.left).family (Site.face P))) : Prop :=
  ∀ s hs, q ≤ selectedV757Leg D X P s hs

theorem selectedV757Branch {X Y : E₂} (f : X ⟶ Y) (P : Polygon) :
    selectedV757Lower D X P (selectedV757View D f P) :=
  fun s hs => ⟨(selectedV750Cone D Y P).val s hs,selectedV750Prefix D f P s hs⟩

theorem selectedV757LegUpper {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon)
    (s : Site) (hs : s ≤ Site.face P) :
    selectedV757Upper D f g P (selectedV757Leg D X P s hs) :=
  ⟨selectedV757Branch D f P s hs,selectedV757Branch D g P s hs⟩

theorem selectedV757Face {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) :
    selectedV751Face D f g P ↔ ∃ q, selectedV757Upper D f g P q ∧ selectedV757Lower D X P q := by
  rw [selectedV756Face]
  constructor
  · rintro ⟨V,i,j,sq,h⟩
    exact ⟨⟨V,selectedV750View D f P ≫ i⟩,⟨⟨i,rfl⟩,⟨j,sq.symm⟩⟩,h⟩
  · rintro ⟨q,⟨⟨i,hi⟩,⟨j,hj⟩⟩,h⟩
    change selectedV750View D f P ≫ i = q.hom at hi
    change selectedV750View D g P ≫ j = q.hom at hj
    refine ⟨q.dst,i,j,hi.trans hj.symm,fun s hs => ?_⟩
    rw [hi]
    exact h s hs

def selectedV757LeastExtension {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) : Prop :=
  ∃ q, selectedV757Upper D f g P q ∧ ∀ r, selectedV757Upper D f g P r → q ≤ r

def selectedV757GCD (X : E₂) (P : Polygon) : Prop :=
  ∃ q, selectedV757Lower D X P q ∧ ∀ r, selectedV757Lower D X P r → r ≤ q

theorem selectedV757MeetTest {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) :
    selectedV757LeastExtension D f g P ↔ ∀ u v, selectedV757Upper D f g P u →
      selectedV757Upper D f g P v → ∃ w, selectedV757Upper D f g P w ∧ w ≤ u ∧ w ≤ v :=
  selectedV757Least _ _ (selectedV757LegUpper D f g P (Site.face P) le_rfl)

theorem selectedV757JoinTest (X : E₂) (P : Polygon) :
    selectedV757GCD D X P ↔ ∀ u v, selectedV757Lower D X P u →
      selectedV757Lower D X P v → ∃ w, selectedV757Lower D X P w ∧ u ≤ w ∧ v ≤ w :=
  selectedV757Greatest (selectedV757Lower D X P) (selectedV757Leg D X P (Site.face P) le_rfl)
    (fun _ h => h _ le_rfl) _ (selectedV757Branch D (𝟙 X) P)

theorem selectedV757Extreme {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon)
    (h : selectedV757LeastExtension D f g P ∨ selectedV757GCD D X P) : selectedV751Face D f g P := by
  apply (selectedV757Face D f g P).mpr
  rcases h with ⟨q,hq,l⟩ | ⟨q,hq,l⟩
  · exact ⟨q,hq,fun s hs => l _ (selectedV757LegUpper D f g P s hs)⟩
  · exact ⟨q,⟨l _ (selectedV757Branch D f P),l _ (selectedV757Branch D g P)⟩,hq⟩

/-- Comparable minimal and maximal witnesses suffice without a least or greatest one. -/
def selectedV757Test {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) : Prop :=
  ∃ u v, (selectedV757Upper D f g P u ∧ ∀ w, selectedV757Upper D f g P w → w ≤ u → u ≤ w) ∧
    (selectedV757Lower D X P v ∧ ∀ w, selectedV757Lower D X P w → v ≤ w → w ≤ v) ∧ u ≤ v

theorem selectedV757Exact {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) :
    selectedV751Face D f g P ↔ selectedV757Test D f g P := by
  rw [selectedV757Face]
  constructor
  · rintro ⟨q,hq,kq⟩
    obtain ⟨u,hu,i,m⟩ := selectedV757Min (selectedV757Upper D f g P) q hq
    obtain ⟨v,hv,j,n⟩ := selectedV757Max (selectedV757Lower D X P)
      (selectedV757Leg D X P (Site.face P) le_rfl) (fun _ h => h _ le_rfl) q kq
    exact ⟨u,v,⟨hu,m⟩,⟨hv,n⟩,i.trans j⟩
  · rintro ⟨u,v,⟨hu,_⟩,⟨hv,_⟩,h⟩
    exact ⟨u,hu,fun s hs => h.trans (hv s hs)⟩

theorem selectedV757Global {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) :
    selectedV746Lift D f g ↔ ∀ P, selectedV757Test D f g P :=
  (selectedV751Descent D f g).trans (forall_congr' fun P => selectedV757Exact D f g P)

theorem selectedV757Block {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon)
    (bad : ¬ selectedV757Test D f g P) (hf : selectedV743Atom A B D f) (hg : selectedV743Atom A B D g) :
    ¬ selectedV757LeastExtension D f g P ∧ ¬ selectedV757GCD D X P ∧
    ¬ selectedV746Lift D f g ∧ ¬ (∃ G, Nonempty ((R₂) ⊣ G)) := by
  have no := fun h => bad ((selectedV757Exact D f g P).mp (selectedV757Extreme D f g P h))
  have block : ¬ selectedV746Lift D f g := fun h => bad ((selectedV757Global D f g).mp h P)
  exact ⟨fun h => no (.inl h),fun h => no (.inr h),block,(selectedV750NoRight D f g hf hg block).2.2⟩

def selectedV757Residual : Prop :=
  ∀ (U V W : E₂) (f : U ⟶ V) (g : U ⟶ W),
    selectedV743Atom A B D f → selectedV743Atom A B D g →
    ∀ k e, ¬ selectedV749Ready f.left g.left k e → ∀ P,
      (∀ s hs, ¬ selectedV752Div D U P s hs) →
      ¬ selectedV757LeastExtension D f g P → ¬ selectedV757GCD D U P → selectedV757Test D f g P

theorem selectedV757Local : selectedV743Local A B D ↔ selectedV757Residual D := by
  rw [selectedV756Local]
  constructor
  · intro h U V W f g hf hg k e ne P nd _ _
    exact (selectedV757Exact D f g P).mp ((selectedV756Face D f g P).mpr
      (h U V W f g hf hg k e ne P nd))
  · intro h U V W f g hf hg k e ne P nd
    apply (selectedV756Face D f g P).mp
    by_cases a : selectedV757LeastExtension D f g P ∨ selectedV757GCD D U P
    · exact selectedV757Extreme D f g P a
    · exact (selectedV757Exact D f g P).mpr (h U V W f g hf hg k e ne P nd
        (fun l => a (.inl l)) (fun r => a (.inr r)))

theorem selectedV757Adjunction :
    (∃ G, Nonempty ((R₂) ⊣ G)) ↔ ∀ T : SelectedV721Object A B,
      Nonempty (CostructuredArrow R₂ T) ∧ selectedV743Single A B T ∧ selectedV757Residual T :=
  (selectedV743Adjunction A B).trans (forall_congr' fun T =>
    and_congr Iff.rfl (and_congr Iff.rfl (selectedV757Local T)))
#print axioms SelectedV757Arrow
#print axioms selectedV757Order
#print axioms selectedV757Unique
#print axioms selectedV757Iso
#print axioms selectedV757Rank
#print axioms selectedV757Mono
#print axioms selectedV757Rigid
#print axioms selectedV757Min
#print axioms selectedV757Max
#print axioms selectedV757Least
#print axioms selectedV757Greatest
#print axioms selectedV757View
#print axioms selectedV757Leg
#print axioms selectedV757Upper
#print axioms selectedV757Lower
#print axioms selectedV757Branch
#print axioms selectedV757LegUpper
#print axioms selectedV757Face
#print axioms selectedV757LeastExtension
#print axioms selectedV757GCD
#print axioms selectedV757MeetTest
#print axioms selectedV757JoinTest
#print axioms selectedV757Extreme
#print axioms selectedV757Test
#print axioms selectedV757Exact
#print axioms selectedV757Global
#print axioms selectedV757Block
#print axioms selectedV757Residual
#print axioms selectedV757Local
#print axioms selectedV757Adjunction
end
end KUOS.Architecture.QiC60SharedEdgeV757
