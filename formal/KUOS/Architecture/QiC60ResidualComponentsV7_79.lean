import KUOS.Architecture.QiC60CommonRightFactorsV7_78

/-! Residual face legs and coordinate obstructions to connectivity.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV779
open KUOS.Architecture.QiC60SharedEdgeV778
open KUOS.Architecture.QiC60SharedEdgeV773
open KUOS.Architecture.QiC60SharedEdgeV772
open KUOS.Architecture.QiC60SharedEdgeV707
open KUOS.Architecture.QiC60SharedEdgeV777
open KUOS.Architecture.QiC60SharedEdgeV776
open KUOS.Architecture.QiC60SharedEdgeV775
open KUOS.Architecture.QiC60SharedEdgeV774
open KUOS.Architecture.QiC60SharedEdgeV771
open KUOS.Architecture.QiC60SharedEdgeV739
open KUOS.Architecture.QiC60SharedEdgeV770
open KUOS.Architecture.QiC60SharedEdgeV769
open KUOS.Architecture.QiC60SharedEdgeV768
open KUOS.Architecture.QiC60SharedEdgeV767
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

local notation "π₅" => selectedV675Project



theorem selectedV779Change {r s : Rte} {f g : Tri r s} {A W V : S f g} {I : Type}
    (R : I → S f g) (x : ∀ i, A ⟶ R i) (p₀ : A ⟶ W) (q₀ : A ⟶ V)
    (hp : selectedV778Prefix R x p₀) (hq : selectedV778Prefix R x q₀)
    (z : ∀ i, W ⟶ R i) (t : ∀ i, V ⟶ R i)
    (hz : ∀ i, p₀ ≫ z i = x i) (ht : ∀ i, q₀ ≫ t i = x i) :
    ∃! e : W ≅ V, p₀ ≫ e.hom = q₀ ∧ ∀ i, e.hom ≫ t i = z i := by
  obtain ⟨e,he,hu⟩ := selectedV778Unique R x p₀ q₀ hp hq
  refine ⟨e,⟨he,fun i => (selectedV755Cancel p₀ _ _).mp ?_⟩,fun a ha => hu a ha.1⟩
  rw [← Category.assoc,he,ht,hz]

def selectedV779Pass {r s : Rte} {f g : Tri r s} {A B : S f g} {I : Type}
    (R : I → S f g) (x : ∀ i, A ⟶ R i) (y : ∀ i, B ⟶ R i) (o : I) : Prop :=
  ∀ W, ∀ p₀ : A ⟶ W, selectedV778Prefix R x p₀ →
    ∀ z : ∀ i, W ⟶ R i, (∀ i, p₀ ≫ z i = x i) → ∃ j : B ⟶ W, j ≫ z o = y o

theorem selectedV779Factor {r s : Rte} {f g : Tri r s} {A B W : S f g} {I : Type}
    (R : I → S f g) (x : ∀ i, A ⟶ R i) (y : ∀ i, B ⟶ R i) (o : I)
    (p₀ : A ⟶ W) (hp : selectedV778Prefix R x p₀)
    (z : ∀ i, W ⟶ R i) (hz : ∀ i, p₀ ≫ z i = x i) :
    selectedV779Pass R x y o ↔ ∃! j : B ⟶ W, j ≫ z o = y o := by
  constructor
  · intro h
    obtain ⟨j,hj⟩ := h W p₀ hp z hz
    exact ⟨j,hj,fun k hk => (selectedV777Cancel (z o) _ _).mp (hk.trans hj.symm)⟩
  · rintro ⟨j,hj,_⟩ V q₀ hq t ht
    obtain ⟨e,⟨_,he⟩,_⟩ := selectedV779Change R x p₀ q₀ hp hq z t hz ht
    exact ⟨j ≫ e.hom,by rw [Category.assoc,he,hj]⟩

theorem selectedV779Failure {r s : Rte} {f g : Tri r s} {A B W : S f g} {I : Type}
    (R : I → S f g) (x : ∀ i, A ⟶ R i) (y : ∀ i, B ⟶ R i) (o : I)
    (p₀ : A ⟶ W) (hp : selectedV778Prefix R x p₀)
    (z : ∀ i, W ⟶ R i) (hz : ∀ i, p₀ ≫ z i = x i) :
    ¬ selectedV779Pass R x y o ↔ ∀ j : B ⟶ W, j ≫ z o ≠ y o := by
  constructor
  · intro h j hj
    exact h ((selectedV779Factor R x y o p₀ hp z hz).mpr
      ⟨j,hj,fun k hk => (selectedV777Cancel (z o) _ _).mp (hk.trans hj.symm)⟩)
  · intro h a
    obtain ⟨j,hj⟩ := a W p₀ hp z hz
    exact h j hj

/-- One face factorization identifies both reduced families up to a unique isomorphism. -/
theorem selectedV779Compare {r s : Rte} {f g : Tri r s} {A B W V : S f g} {I : Type}
    (R : I → S f g) (x : ∀ i, A ⟶ R i) (y : ∀ i, B ⟶ R i)
    (o : I) (d : ∀ i, R i ⟶ R o) (hx : ∀ i, x i ≫ d i = x o)
    (hy : ∀ i, y i ≫ d i = y o)
    (p₀ : A ⟶ W) (q₀ : B ⟶ V) (hp : selectedV778Prefix R x p₀)
    (hq : selectedV778Prefix R y q₀) (z : ∀ i, W ⟶ R i) (t : ∀ i, V ⟶ R i)
    (hz : ∀ i, p₀ ≫ z i = x i) (ht : ∀ i, q₀ ≫ t i = y i) :
    selectedV779Pass R x y o ↔ ∃! e : W ≅ V, ∀ i, e.hom ≫ t i = z i := by
  constructor
  · intro h
    obtain ⟨j,hj⟩ := h W p₀ hp z hz
    have a (i : I) : j ≫ z i = y i := by
      have b : z i ≫ d i = z o := (selectedV755Cancel p₀ _ _).mp (by
        rw [← Category.assoc,hz,hx,hz])
      exact (selectedV777Cancel (d i) _ _).mp (by rw [Category.assoc,b,hj,hy])
    obtain ⟨k,hk⟩ := hq.2 W j (fun i => ⟨z i,a i⟩)
    have b (i : I) : k ≫ t i = z i := (selectedV755Cancel j _ _).mp (by
      rw [← Category.assoc,hk,ht,a])
    haveI := selectedV778Reduced R x p₀ hp z hz k (fun i => ⟨t i,b i⟩)
    refine ⟨asIso k,b,?_⟩
    intro e he
    exact CategoryTheory.Iso.ext ((selectedV777Cancel (t o) e.hom k).mp
      ((he o).trans (b o).symm))
  · rintro ⟨e,he,_⟩
    apply (selectedV779Factor R x y o p₀ hp z hz).mpr
    have a : (q₀ ≫ e.inv) ≫ z o = y o := by
      rw [Category.assoc,← he o,Iso.inv_hom_id_assoc,ht]
    exact ⟨_,a,fun k hk => (selectedV777Cancel (z o) _ _).mp (hk.trans a.symm)⟩
end Native


variable {a b : Fin 9}
section Flag
variable {F G : SelectedV665Receiver a b} {L : SelectedV671Steps F} {M : SelectedV671Steps G}
variable {q : SelectedV623Flag} {U V : SelectedV685Local L M q}
variable (P : Polygon)
local notation "S₈" => Site.face P
local notation "I₈" => {s : Site // s ≤ Site.face P}


def selectedV779Edge {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U)
    (y : selectedV739Cone P X d V) (e : Edge) : Prop :=
  selectedV779Pass (fun a : I₈ => selectedV685Object (X a.val a.property) e)
    (fun a => (x.val a.val a.property).app e) (fun a => (y.val a.val a.property).app e)
    ⟨S₈,le_rfl⟩

theorem selectedV779Flag {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U)
    (y : selectedV739Cone P X d V) :
    selectedV774Common P x y ↔ ∀ e, selectedV779Edge P x y e := by
  refine (selectedV777Common P x y).trans (forall_congr' fun e => ?_)
  obtain ⟨W,p₀,z,hp,hz,h⟩ := selectedV778Edge P x e
  exact (h y).trans (selectedV779Factor
    (fun a : I₈ => selectedV685Object (X a.val a.property) e)
    (fun a => (x.val a.val a.property).app e) (fun a => (y.val a.val a.property).app e)
    ⟨S₈,le_rfl⟩ p₀ hp z hz).symm
end Flag

variable (A B : SelectedV688Vertex a b) (D : SelectedV721Object A B)
variable (P : Polygon)
local notation "S₃" => Site.face P
local notation "H₃" => selectedV700Site (Site.face P)

def selectedV779At :
    {V : SelectedV688Vertex a b} → (p : Quiver.Path A V) →
    (X : ∀ s : Site, s ≤ S₃ → selectedV688Fibre H₃ p) →
    (d : SelectedV739Arrows P X) → {L M : selectedV688Fibre H₃ p} →
    selectedV739Cone P X d L → selectedV739Cone P X d M →
    Nat → SelectedV623Over S₃ → Edge → Prop
  | _, .nil, _, _, _, _, _, _, _, _, _ => True
  | _, .cons p e, X, d, L, M, x, y, 0, q, i =>
    selectedV779Edge P ((selectedV739Split A P p e X d L x).2 q)
      ((selectedV739Split A P p e X d M y).2 q) i
  | _, .cons p e, X, d, L, M, x, y, n+1, q, i =>
    selectedV779At p (fun s k => (X s k).1) (fun s t h k => (d s t h k).1)
      ((selectedV739Split A P p e X d L x).1)
      ((selectedV739Split A P p e X d M y).1) n q i

theorem selectedV779Path (p : Quiver.Path A B)
    (X : ∀ s : Site, s ≤ S₃ → selectedV688Fibre H₃ p)
    (d : SelectedV739Arrows P X) {L M : selectedV688Fibre H₃ p}
    (x : selectedV739Cone P X d L) (y : selectedV739Cone P X d M) :
    selectedV774Common P x y ↔ ∀ n q i, selectedV779At A P p X d x y n q i := by
  induction p with
  | nil => exact ⟨fun _ _ _ _ => trivial,fun _ => selectedV774Nil P X d x y⟩
  | @cons U V p e ih =>
    rw [selectedV774Split A P p e X d x y]
    let l := selectedV739Split A P p e X d L x
    let m := selectedV739Split A P p e X d M y
    have h := ih (fun s k => (X s k).1) (fun s t u k => (d s t u k).1) l.1 m.1
    constructor
    · rintro ⟨a₀,b₀⟩ n q i
      cases n with
      | zero => exact (selectedV779Flag P (l.2 q) (m.2 q)).mp (b₀ q) i
      | succ n => exact h.mp a₀ n q i
    · intro a₀
      exact ⟨h.mpr (fun n q i => a₀ (n+1) q i),
        fun q => (selectedV779Flag P (l.2 q) (m.2 q)).mpr (fun i => a₀ 0 q i)⟩

theorem selectedV779Separate (p : Quiver.Path A B)
    (X : ∀ s : Site, s ≤ S₃ → selectedV688Fibre H₃ p)
    (d : SelectedV739Arrows P X) {L M : selectedV688Fibre H₃ p}
    (x : selectedV739Cone P X d L) (y : selectedV739Cone P X d M) :
    ¬ selectedV774Common P x y ↔ ∃ n q i, ¬ selectedV779At A P p X d x y n q i := by
  rw [selectedV779Path A B P p X d x y]
  simp only [not_forall]

/-- The coordinate belongs to a reduction of the actual face diagram.
The equivalences must preserve and reflect common cones for every pair. -/
def selectedV779Bad : Prop :=
  ∃ p : Quiver.Path A B, (∀ s, (D.family s).1 = p) ∧
    ∃ X : ∀ s : Site, s ≤ S₃ → selectedV688Fibre H₃ p, ∃ d : SelectedV739Arrows P X,
    ∃ F : ∀ W : selectedV688Fibre H₃ p,
      selectedV738Cone A B D P ⟨p,W⟩ ≃ selectedV739Cone P X d W,
    (∀ L M, ∀ x : selectedV738Cone A B D P ⟨p,L⟩, ∀ y : selectedV738Cone A B D P ⟨p,M⟩,
      selectedV773Common A B D P x y ↔ selectedV774Common P (F L x) (F M y)) ∧
    ∃ L M, ∃ x : selectedV738Cone A B D P ⟨p,L⟩, ∃ y : selectedV738Cone A B D P ⟨p,M⟩,
      ∃ n q i, ¬ selectedV779At A P p X d (F L x) (F M y) n q i

theorem selectedV779Face :
    ¬ selectedV773Directed A B D P ↔ selectedV779Bad A B D P := by
  rw [selectedV773Witness A B D P]
  constructor
  · rintro ⟨⟨r,u⟩,⟨s,v⟩,x,y,h⟩
    obtain ⟨p,hp,_⟩ := selectedV707Comparison A B D.family
      (fun i j k => Or.inl ⟨D.glue i j k⟩)
    have a₀ : r = p := (selectedV688ShapeHom H₃ (x.val S₃ le_rfl)).trans (hp S₃)
    have b₀ : s = p := (selectedV688ShapeHom H₃ (y.val S₃ le_rfl)).trans (hp S₃)
    subst r
    subst s
    obtain ⟨X,d,F,hF⟩ := selectedV774Reduce A B D P p hp
    exact ⟨p,hp,X,d,F,hF,u,v,x,y,
      (selectedV779Separate A B P p X d (F u x) (F v y)).mp (mt (hF u v x y).mpr h)⟩
  · rintro ⟨p,_,X,d,F,hF,u,v,x,y,h⟩
    exact ⟨_,_,x,y,mt (hF u v x y).mp
      ((selectedV779Separate A B P p X d (F u x) (F v y)).mpr h)⟩

local notation "E₂" => CostructuredArrow (selectedV722Comparison A B) D

theorem selectedV779Connected : IsConnected E₂ ↔
    (∀ Q : Polygon, ∃ V, Nonempty (selectedV738Cone A B D Q V)) ∧
    ∀ Q, ¬ selectedV779Bad A B D Q := by
  rw [selectedV773Connected A B D]
  simp only [← selectedV779Face,not_not]

theorem selectedV779Obstruction : ¬ IsConnected E₂ ↔
    (∃ Q : Polygon, ∀ V, IsEmpty (selectedV738Cone A B D Q V)) ∨
    ((∀ Q : Polygon, ∃ V, Nonempty (selectedV738Cone A B D Q V)) ∧
      ∃ Q, selectedV779Bad A B D Q) := by
  rw [selectedV773Obstruction A B D]
  simp only [selectedV779Face]

theorem selectedV779Normal (hn : Nonempty E₂) :
    ¬ selectedV743Single A B D ↔ ∃ Q, selectedV779Bad A B D Q := by
  rw [selectedV772Single A B D]
  have h := selectedV773SplitComponents A B D
  rw [← selectedV772Entrance A B D] at h
  simp only [selectedV779Face] at h
  exact ⟨fun a₀ => (h.mp ⟨hn,a₀⟩).2,fun a₀ => (h.mpr ⟨hn,a₀⟩).2⟩

theorem selectedV779Adjunction :
    (∃ G, Nonempty ((selectedV722Comparison A B) ⊣ G)) ↔
    ∀ Y : SelectedV721Object A B,
      (∀ Q : Polygon, ∃ V, Nonempty (selectedV738Cone A B Y Q V)) ∧
      ∀ Q, ¬ selectedV779Bad A B Y Q :=
  (selectedV772Adjunction A B).trans (forall_congr' fun Y => selectedV779Connected A B Y)

#print axioms selectedV779Change
#print axioms selectedV779Pass
#print axioms selectedV779Factor
#print axioms selectedV779Failure
#print axioms selectedV779Compare
#print axioms selectedV779Edge
#print axioms selectedV779Flag
#print axioms selectedV779At
#print axioms selectedV779Path
#print axioms selectedV779Separate
#print axioms selectedV779Bad
#print axioms selectedV779Face
#print axioms selectedV779Connected
#print axioms selectedV779Obstruction
#print axioms selectedV779Normal
#print axioms selectedV779Adjunction
end
end KUOS.Architecture.QiC60SharedEdgeV779
