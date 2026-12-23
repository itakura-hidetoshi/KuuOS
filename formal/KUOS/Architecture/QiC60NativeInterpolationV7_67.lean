import KUOS.Architecture.QiC60SimultaneousIncidenceV7_66

/-! Native minimal extensions and simultaneous interpolation obstructions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV767
open KUOS.Architecture.QiC60SharedEdgeV766
open KUOS.Architecture.QiC60SharedEdgeV765
open KUOS.Architecture.QiC60SharedEdgeV764
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV763
open KUOS.Architecture.QiC60SharedEdgeV762
open KUOS.Architecture.QiC60SharedEdgeV761
open KUOS.Architecture.QiC60SharedEdgeV760
open KUOS.Architecture.QiC60SharedEdgeV759
open KUOS.Architecture.QiC60SharedEdgeV758
open KUOS.Architecture.QiC60SharedEdgeV757
open KUOS.Architecture.QiC60SharedEdgeV753
open KUOS.Architecture.QiC60SharedEdgeV754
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
set_option maxHeartbeats 96000000
noncomputable section

open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV675
open KUOS.Architecture.QiC60SharedEdgeV676
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV621







section Native



variable {D : Type} [Category.{0} D]
variable {E : Type} [Category.{0} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "Four" => NativeV621Four (p := p) (first := first) (last := last)
local notation "Five" => NativeV621Five (p := p) (first := first) (last := last)
local notation "S" => SelectedV675Space
local notation "step" => selectedV675Step




def selectedV767Min {r s : Rte} (f g : Tri r s) {X Y Z T : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) (w : X ⟶ T) : Prop :=
  selectedV763Upper f g u v w ∧ ∀ (W : S f g) (z : X ⟶ W),
    selectedV763Upper f g u v z → ∀ k : W ⟶ T, z ≫ k = w → IsIso k

/-- Minimize inside the divisors of the given upper bound. -/
theorem selectedV767Below {r s : Rte} (f g : Tri r s) {X Y Z T : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) (w : X ⟶ T)
    (hw : selectedV763Upper f g u v w) :
    ∃ (M : S f g) (m : X ⟶ M), selectedV767Min f g u v m ∧ selectedV761Div m w := by
  classical
  have ex : ∃ n : Nat, ∃ (M : S f g) (m : X ⟶ M),
      selectedV763Upper f g u v m ∧ selectedV761Div m w ∧ selectedV677Weight f g m = n :=
    ⟨_,T,w,hw,⟨𝟙 _,Category.comp_id _⟩,rfl⟩
  obtain ⟨M,m,hm,div,wt⟩ := Nat.find_spec ex
  refine ⟨M,m,⟨hm,?_⟩,div⟩
  intro W z hz k hk
  have le : selectedV677Weight f g m ≤ selectedV677Weight f g z :=
    wt.le.trans (Nat.find_min' ex ⟨W,z,hz,selectedV766Trans ⟨k,hk⟩ div,rfl⟩)
  rw [← hk,selectedV677WeightComp] at le
  exact (selectedV679IsIso_iff_weight_zero f g k).mpr (by omega)

def selectedV767Fits {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) {I : Type}
    (R : I → S f g) (l : ∀ i, X ⟶ R i) : Prop :=
  ∃ (M : S f g) (m : X ⟶ M), selectedV767Min f g u v m ∧ ∀ i, selectedV761Div m (l i)

theorem selectedV767Interpolate {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) {I : Type}
    (R : I → S f g) (l : ∀ i, X ⟶ R i) :
    selectedV766Between u v R l ↔ selectedV767Fits f g u v R l := by
  constructor
  · rintro ⟨W,w,a,b,h⟩
    obtain ⟨M,m,hm,k⟩ := selectedV767Below f g u v w ⟨a,b⟩
    exact ⟨M,m,hm,fun i => selectedV766Trans k (h i)⟩
  · rintro ⟨M,m,hm,h⟩
    exact ⟨M,m,hm.1.1,hm.1.2,h⟩

theorem selectedV767Failure {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) {I : Type}
    (R : I → S f g) (l : ∀ i, X ⟶ R i) :
    ¬ selectedV766Between u v R l ↔
      ∀ (M : S f g) (m : X ⟶ M), selectedV767Min f g u v m →
        ∃ i, ¬ selectedV761Div m (l i) := by
  rw [selectedV767Interpolate f g]
  constructor
  · intro h M m hm
    exact not_forall.mp (fun all => h ⟨M,m,hm,all⟩)
  · rintro h ⟨M,m,hm,k⟩
    obtain ⟨i,bad⟩ := h M m hm
    exact bad (k i)

theorem selectedV767Pair {r s : Rte} (f g : Tri r s) {X Y Z T W : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z)
    (w : X ⟶ T) (z : X ⟶ W)
    (hw : selectedV767Min f g u v w) (hz : selectedV767Min f g u v z) :
    (∃ (M : S f g) (m : X ⟶ M), selectedV763Upper f g u v m ∧
      selectedV761Div m w ∧ selectedV761Div m z) ↔ ∃! i : T ≅ W, w ≫ i.hom = z := by
  constructor
  · rintro ⟨M,m,hm,⟨i,hi⟩,⟨j,hj⟩⟩
    haveI : IsIso i := hw.2 M m hm i hi
    haveI : IsIso j := hz.2 M m hm j hj
    haveI : Epi w := selectedV755AllEpi f g X T w
    let e := (asIso i).symm ≪≫ asIso j
    have he : w ≫ e.hom = z := by
      change w ≫ inv i ≫ j = z
      rw [← hi,Category.assoc,IsIso.hom_inv_id_assoc,hj]
    exact ⟨e,he,fun k h => Iso.ext ((cancel_epi w).mp (h.trans he.symm))⟩
  · rintro ⟨i,h,_⟩
    exact ⟨T,w,hw.1,⟨𝟙 _,Category.comp_id _⟩,⟨i.hom,h⟩⟩

theorem selectedV767Diamond {r s : Rte} (f g : Tri r s) {X Y Z T : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z)
    (hu : selectedV677Weight f g u = 1) (hv : selectedV677Weight f g v = 1)
    (bad : ¬ selectedV761Compare u v) (w : X ⟶ T)
    (hw : selectedV763Diamond f g u v w) : selectedV767Min f g u v w :=
  ⟨((selectedV763Exact f g u v hu hv w).mp hw).1,
    fun _ z hz k hk => selectedV763Minimal f g u v hu hv bad w hw z hz k hk⟩

theorem selectedV767Anchor {r s : Rte} (f g : Tri r s) {X Y Z T : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) {I : Type}
    (R : I → S f g) (l : ∀ i, X ⟶ R i) (w : X ⟶ T)
    (hw : selectedV767Min f g u v w) (atLeg : ∃ i, selectedV761Div (l i) w) :
    selectedV766Between u v R l ↔ ∀ i, selectedV761Div w (l i) := by
  constructor
  · rintro ⟨M,m,a,b,h⟩ i
    obtain ⟨j,hj⟩ := atLeg
    obtain ⟨k,hk⟩ := selectedV766Trans (h j) hj
    haveI : IsIso k := hw.2 M m ⟨a,b⟩ k hk
    obtain ⟨t,ht⟩ := h i
    exact ⟨inv k ≫ t,by rw [← hk,Category.assoc,IsIso.hom_inv_id_assoc,ht]⟩
  · exact fun h => ⟨T,w,hw.1.1,hw.1.2,h⟩

def selectedV767Unique {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) : Prop :=
  ∀ (T W : S f g) (w : X ⟶ T) (z : X ⟶ W),
    selectedV767Min f g u v w → selectedV767Min f g u v z →
      ∃! i : T ≅ W, w ≫ i.hom = z

theorem selectedV767Least {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) :
    (∃ (M : S f g) (m : X ⟶ M), selectedV763Least f g u v m) ↔
      selectedV765Join u v ∧ selectedV767Unique f g u v := by
  constructor
  · rintro ⟨M,m,h⟩
    refine ⟨(selectedV765Native f g u v).mpr ⟨M,m,h.1⟩,?_⟩
    intro T W w z hw hz
    exact (selectedV767Pair f g u v w z hw hz).mp
      ⟨M,m,h.1,h.2 T w hw.1,h.2 W z hz.1⟩
  · rintro ⟨h,unique⟩
    obtain ⟨T,w,hw⟩ := (selectedV765Native f g u v).mp h
    obtain ⟨M,m,hm,_⟩ := selectedV767Below f g u v w hw
    refine ⟨M,m,hm.1,?_⟩
    intro W z hz
    obtain ⟨N,n,hn,k⟩ := selectedV767Below f g u v z hz
    obtain ⟨i,hi,_⟩ := unique M N m n hm hn
    exact selectedV766Trans ⟨i.hom,hi⟩ k

theorem selectedV767All {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) :
    selectedV767Unique f g u v ↔
      ∀ (I : Type) (_ : Nonempty I) (R : I → S f g) (l : ∀ i, X ⟶ R i),
        (∀ i, selectedV763Upper f g u v (l i)) → selectedV766Between u v R l := by
  constructor
  · intro h I ne R l hl
    obtain ⟨i⟩ := ne
    have join := (selectedV765Native f g u v).mpr ⟨_,l i,hl i⟩
    obtain ⟨M,m,hm⟩ := (selectedV767Least f g u v).mpr ⟨join,h⟩
    exact ⟨M,m,hm.1.1,hm.1.2,fun j => hm.2 _ _ (hl j)⟩
  · intro h T W w z hw hz
    let R : Bool → S f g := fun b => if b then T else W
    let l : ∀ b, X ⟶ R b := fun b => by cases b; exact z; exact w
    have hl : ∀ b, selectedV763Upper f g u v (l b) := by
      intro b
      cases b
      · exact hz.1
      · exact hw.1
    obtain ⟨M,m,a,b,k⟩ := h Bool inferInstance R l hl
    exact (selectedV767Pair f g u v w z hw hz).mp ⟨M,m,⟨a,b⟩,k true,k false⟩

theorem selectedV767Conflict {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) {I : Type}
    (R : I → S f g) (l : ∀ i, X ⟶ R i)
    (hl : ∀ i, selectedV763Upper f g u v (l i)) (bad : ¬ selectedV766Between u v R l)
    (i : I) :
    ∃ (j : I) (M N : S f g) (m : X ⟶ M) (n : X ⟶ N),
      selectedV767Min f g u v m ∧ selectedV767Min f g u v n ∧
      selectedV761Div m (l i) ∧ selectedV761Div n (l j) ∧
      ¬ selectedV761Div m (l j) ∧ ¬ ∃ e : M ≅ N, m ≫ e.hom = n := by
  obtain ⟨M,m,hm,a⟩ := selectedV767Below f g u v (l i) (hl i)
  obtain ⟨j,hj⟩ := (selectedV767Failure f g u v R l).mp bad M m hm
  obtain ⟨N,n,hn,b⟩ := selectedV767Below f g u v (l j) (hl j)
  refine ⟨j,M,N,m,n,hm,hn,a,b,hj,?_⟩
  rintro ⟨e,h⟩
  exact hj (selectedV766Trans ⟨e.hom,h⟩ b)

theorem selectedV767Parallel {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (u v : Five alpha beta) (hu : selectedV754Root u) (hv : selectedV754Root v)
    {I : Type} (R : I → S f g) (l : ∀ i, (selectedV675Project f g).obj ⟨alpha⟩ ⟶ R i) :
    selectedV766Between (step u) (step v) R l ↔
    ∃ (M : S f g) (k : (selectedV675Project f g).obj ⟨beta⟩ ⟶ M),
      step u ≫ k = step v ≫ k ∧ ∀ i, selectedV761Div (step u ≫ k) (l i) := by
  constructor
  · rintro ⟨M,w,⟨a,ha⟩,⟨b,hb⟩,d⟩
    have eq := selectedV764Parallel u v hu hv a b (ha.trans hb.symm)
    subst b
    exact ⟨M,a,ha.trans hb.symm,fun i => by rw [ha]; exact d i⟩
  · rintro ⟨M,k,h,d⟩
    exact ⟨M,step u ≫ k,⟨k,rfl⟩,⟨k,h.symm⟩,d⟩

end Native

variable {a b : Fin 9} {A B : SelectedV688Vertex a b} {I : Type}
section Site
variable (s : Site)
local notation "Hₛ" => selectedV700Site s
local notation "Pₛ" => SelectedV688Space (selectedV700Site s) A B

def selectedV767At {U : SelectedV688Vertex a b} :
    {V : SelectedV688Vertex a b} → (p : Quiver.Path U V) →
    {X Y Z : selectedV688Fibre Hₛ p} → (X ⟶ Y) → (X ⟶ Z) →
    (R : I → selectedV688Fibre Hₛ p) → (∀ i, X ⟶ R i) →
    Nat → SelectedV623Over s → Edge → Prop
  | _, .nil, _, _, _, _, _, _, _, _, _, _ => True
  | _, .cons _ _, _, _, _, f, g, R, l, 0, q, e =>
    selectedV767Fits _ _ ((f.2 q).app e) ((g.2 q).app e)
      (fun i => selectedV685Object ((R i).2 q) e) (fun i => ((l i).2 q).app e)
  | _, .cons p _, _, _, _, f, g, R, l, n+1, q, e =>
    selectedV767At p f.1 g.1 (fun i => (R i).1) (fun i => (l i).1) n q e

theorem selectedV767Path (p : Quiver.Path A B)
    (X Y Z : selectedV688Fibre Hₛ p) (f : X ⟶ Y) (g : X ⟶ Z)
    (R : I → selectedV688Fibre Hₛ p) (l : ∀ i, X ⟶ R i)
    (n : Nat) (q : SelectedV623Over s) (e : Edge) :
    selectedV766At s p f g R l n q e ↔ selectedV767At s p f g R l n q e := by
  induction p generalizing n with
  | nil => exact Iff.rfl
  | cons p d ih =>
    cases n with
    | zero =>
      exact selectedV767Interpolate _ _ ((f.2 q).app e) ((g.2 q).app e)
        (fun i => selectedV685Object ((R i).2 q) e) (fun i => ((l i).2 q).app e)
    | succ n => exact ih X.1 Y.1 Z.1 f.1 g.1 (fun i => (R i).1) (fun i => (l i).1) n

def selectedV767Component {X Y Z : Pₛ} (f : X ⟶ Y) (g : X ⟶ Z)
    (R : I → Pₛ) (l : ∀ i, X ⟶ R i)
    (n : Nat) (t : SelectedV623Over s) (e : Edge) : Prop := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨q,y⟩
  rcases Z with ⟨r,z⟩
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre Hₛ t : Type)) ⟨p,x⟩ ⟨q,y⟩ at f
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre Hₛ t : Type)) ⟨p,x⟩ ⟨r,z⟩ at g
  cases f with
  | mk f =>
    cases g with
    | mk g =>
      exact selectedV767At s p f g (fun i => (selectedV766Decode s p x (l i)).1)
        (fun i => (selectedV766Decode s p x (l i)).2) n t e

theorem selectedV767Site {X Y Z : Pₛ} (f : X ⟶ Y) (g : X ⟶ Z)
    (R : I → Pₛ) (l : ∀ i, X ⟶ R i)
    (n : Nat) (t : SelectedV623Over s) (e : Edge) :
    selectedV766Component s f g R l n t e ↔ selectedV767Component s f g R l n t e := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨q,y⟩
  rcases Z with ⟨r,z⟩
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre Hₛ t : Type)) ⟨p,x⟩ ⟨q,y⟩ at f
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre Hₛ t : Type)) ⟨p,x⟩ ⟨r,z⟩ at g
  cases f with
  | mk f =>
    cases g with
    | mk g =>
      exact selectedV767Path s p x _ _ f g (fun i => (selectedV766Decode s p x (l i)).1)
        (fun i => (selectedV766Decode s p x (l i)).2) n t e

end Site


variable (D : SelectedV721Object A B)
local notation "R₂" => selectedV722Comparison A B
local notation "E₂" => CostructuredArrow (selectedV722Comparison A B) D

def selectedV767Check {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon)
    (n : Nat) (t : SelectedV623Over (Site.face P)) (e : Edge) : Prop :=
  selectedV767Component (Site.face P) (selectedV750View D f P) (selectedV750View D g P)
    (fun i : {s : Site // s ≤ Site.face P} => (selectedV757Leg D X P i.val i.property).dst)
    (fun i => (selectedV757Leg D X P i.val i.property).hom) n t e

theorem selectedV767Face {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) :
    selectedV751Face D f g P ↔ ∀ n t e, selectedV767Check D f g P n t e := by
  rw [selectedV766Face]
  unfold selectedV766Check selectedV767Check
  exact forall_congr' fun n => forall_congr' fun t => forall_congr' fun e =>
    selectedV767Site _ _ _ _ _ n t e

theorem selectedV767Obstruction {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) :
    ¬ selectedV751Face D f g P ↔ ∃ n t e, ¬ selectedV767Check D f g P n t e := by
  simp only [selectedV767Face,not_forall]

theorem selectedV767Global {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) :
    selectedV746Lift D f g ↔ ∀ P n t e, selectedV767Check D f g P n t e :=
  (selectedV751Descent D f g).trans (forall_congr' fun P => selectedV767Face D f g P)

theorem selectedV767Adjunction :
    (∃ G, Nonempty ((R₂) ⊣ G)) ↔ ∀ T : SelectedV721Object A B,
      Nonempty (CostructuredArrow R₂ T) ∧ selectedV743Single A B T ∧
      ∀ (U V W : CostructuredArrow R₂ T) (f : U ⟶ V) (g : U ⟶ W),
        selectedV743Atom A B T f → selectedV743Atom A B T g → ∀ P n t e, selectedV767Check T f g P n t e := by
  rw [selectedV761Adjunction]
  simp only [← selectedV761Face,selectedV767Face]

#print axioms selectedV767Min
#print axioms selectedV767Below
#print axioms selectedV767Fits
#print axioms selectedV767Interpolate
#print axioms selectedV767Failure
#print axioms selectedV767Pair
#print axioms selectedV767Diamond
#print axioms selectedV767Anchor
#print axioms selectedV767Unique
#print axioms selectedV767Least
#print axioms selectedV767All
#print axioms selectedV767Conflict
#print axioms selectedV767Parallel
#print axioms selectedV767At
#print axioms selectedV767Path
#print axioms selectedV767Component
#print axioms selectedV767Site
#print axioms selectedV767Check
#print axioms selectedV767Face
#print axioms selectedV767Obstruction
#print axioms selectedV767Global
#print axioms selectedV767Adjunction
end
end KUOS.Architecture.QiC60SharedEdgeV767
