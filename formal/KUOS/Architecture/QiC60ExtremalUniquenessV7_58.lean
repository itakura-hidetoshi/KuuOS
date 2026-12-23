import KUOS.Architecture.QiC60FactorOrderV7_57

/-! Extremal uniqueness and genuine Five witnesses for strict factorization.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV758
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
set_option maxHeartbeats 64000000
noncomputable section

open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV675
open KUOS.Architecture.QiC60SharedEdgeV676
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV621

section Native
universe uD vD uE vE

variable {D : Type uD} [Category.{vD} D]
variable {E : Type uE} [Category.{vE} E]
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


def selectedV758Unit {r s : Rte} (f g : Tri r s) {X Y : S f g} (a : X ⟶ Y) : Prop :=
  ∃ (M : S f g) (w : Five X.as.val M.as.val) (c : M ⟶ Y),
    SelectedV754Form w ∧ selectedV676Weight w = 1 ∧ step w ≫ c = a

theorem selectedV758Positive {r s : Rte} (f g : Tri r s) {X Y : S f g} (a : X ⟶ Y) :
    selectedV758Unit f g a ↔ 0 < selectedV677Weight f g a := by
  constructor
  · rintro ⟨M,w,c,_,h,rfl⟩
    rw [selectedV677WeightComp,selectedV677WeightStep,h]
    omega
  · intro pos
    have ne : ¬ IsIso a := fun i => (Nat.ne_of_gt pos) ((selectedV679IsIso_iff_weight_zero f g a).mp i)
    obtain ⟨M,b,c,e,h⟩ := (selectedV753First f g a).resolve_left ne
    obtain ⟨w,hw⟩ := selectedV748Realize f g b
    subst b
    obtain ⟨v,hv,eq⟩ := selectedV754Normal w ((selectedV677WeightStep w).symm.trans h)
    exact ⟨M,v,c,hv,selectedV754Weight v hv,by rw [eq,e]⟩
end Native

variable {a b : Fin 9} {A B : SelectedV688Vertex a b}

section SiteTrace
variable (s : Site)
local notation "Hₛ" => selectedV700Site s
local notation "Pₛ" => SelectedV688Space (selectedV700Site s) A B

def selectedV758At {U : SelectedV688Vertex a b} :
    {V : SelectedV688Vertex a b} → (p : Quiver.Path U V) →
    {x y : selectedV688Fibre Hₛ p} → (x ⟶ y) → SelectedV623Over s → Edge → Nat → Prop
  | _, .nil, _, _, _, _, _, _ => False
  | _, .cons _ _, _, _, f, q, e, 0 => selectedV758Unit _ _ ((f.2 q).app e)
  | _, .cons p _, _, _, f, q, e, n+1 => selectedV758At p f.1 q e n

theorem selectedV758Part (p : Quiver.Path A B) (x y : selectedV688Fibre Hₛ p)
    (f : x ⟶ y) (q : SelectedV623Over s) (e : Edge) (n : Nat) :
    selectedV758At s p f q e n ↔ 0 < selectedV741Part s p f q e n := by
  induction p generalizing n with
  | nil => simp [selectedV758At,selectedV741Part]
  | cons p d ih =>
    cases n with
    | zero => exact selectedV758Positive _ _ ((f.2 q).app e)
    | succ n => exact ih x.1 y.1 f.1 n

def selectedV758Trace {X Y : Pₛ} (f : X ⟶ Y) : Prop := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨r,y⟩
  change CategoryTheory.Sigma.SigmaHom (C := fun l : Quiver.Path A B =>
    (selectedV688Fibre Hₛ l : Type)) ⟨p,x⟩ ⟨r,y⟩ at f
  cases f with
  | mk f => exact ∃ q e n, selectedV758At s p f q e n

theorem selectedV758Read {X Y : Pₛ} (f : X ⟶ Y) :
    selectedV758Trace s f ↔ ∃ q e n, 0 < selectedV741Weight s f q e n := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨r,y⟩
  change CategoryTheory.Sigma.SigmaHom (C := fun l : Quiver.Path A B =>
    (selectedV688Fibre Hₛ l : Type)) ⟨p,x⟩ ⟨r,y⟩ at f
  cases f with
  | mk f =>
    exact exists_congr fun q => exists_congr fun e => exists_congr fun n =>
      selectedV758Part s p x _ f q e n

theorem selectedV758Detect {X Y : Pₛ} (f : X ⟶ Y) :
    selectedV758Trace s f ↔ ¬ IsIso f := by
  rw [selectedV758Read]
  constructor
  · rintro ⟨q,e,n,h⟩
    exact selectedV750Noniso s f q e n h
  · intro ne
    by_contra no
    apply ne
    apply (selectedV718Classification A B s f).mpr
    intro q e
    rw [← selectedV741Sum]
    apply Finset.sum_eq_zero
    intro n _
    exact Nat.eq_zero_of_not_pos (fun h => no ⟨q,e,n,h⟩)
end SiteTrace

section Order
variable {s : Site} {X : SelectedV688Space (selectedV700Site s) A B}
local notation "Arr" => SelectedV757Arrow X

/-- The component witness is taken from a genuine factor of the entire arrow. -/
def selectedV758Strict (p q : Arr) : Prop :=
  ∃ u, p.hom ≫ u = q.hom ∧ selectedV758Trace s u

theorem selectedV758Compare (p q : Arr) :
    selectedV758Strict p q ↔ p ≤ q ∧ ¬ q ≤ p := by
  constructor
  · rintro ⟨u,hu,h⟩
    have le : p ≤ q := ⟨u,hu⟩
    refine ⟨le,fun rev => ?_⟩
    obtain ⟨i,hi⟩ := (selectedV757Iso p q).mp ⟨le,rev⟩
    haveI := selectedV756Site s p.hom
    have eq : u = i.hom := (cancel_epi p.hom).mp (hu.trans hi.symm)
    exact (selectedV758Detect s u).mp h (by rw [eq]; infer_instance)
  · rintro ⟨⟨u,hu⟩,ne⟩
    refine ⟨u,hu,(selectedV758Detect s u).mpr ?_⟩
    intro iso
    exact ne ⟨inv u,by rw [← hu,Category.assoc,IsIso.hom_inv_id,Category.comp_id]⟩

def selectedV758Min (S : Arr → Prop) (p : Arr) : Prop :=
  S p ∧ ∀ q, S q → ¬ selectedV758Strict q p

def selectedV758Max (S : Arr → Prop) (p : Arr) : Prop :=
  S p ∧ ∀ q, S q → ¬ selectedV758Strict p q

theorem selectedV758MinIff (S : Arr → Prop) (p : Arr) :
    selectedV758Min S p ↔ S p ∧ ∀ q, S q → q ≤ p → p ≤ q := by
  simp only [selectedV758Min,selectedV758Compare,not_and,not_not]

theorem selectedV758MaxIff (S : Arr → Prop) (p : Arr) :
    selectedV758Max S p ↔ S p ∧ ∀ q, S q → p ≤ q → q ≤ p := by
  simp only [selectedV758Max,selectedV758Compare,not_and,not_not]

def selectedV758Unique (T : Arr → Prop) : Prop :=
  ∀ p q, T p → T q → ∃ i : p.dst ≅ q.dst, p.hom ≫ i.hom = q.hom

theorem selectedV758Least (S : Arr → Prop) (a : Arr) (ha : S a) :
    (∃ p, S p ∧ ∀ q, S q → p ≤ q) ↔ selectedV758Unique (selectedV758Min S) := by
  constructor
  · rintro ⟨p,hp,l⟩ u v hu hv
    obtain ⟨x,m⟩ := (selectedV758MinIff S u).mp hu
    obtain ⟨y,n⟩ := (selectedV758MinIff S v).mp hv
    exact (selectedV757Iso u v).mp ⟨(m p hp (l u x)).trans (l v y),(n p hp (l v y)).trans (l u x)⟩
  · intro h
    obtain ⟨p,hp,_,m⟩ := selectedV757Min S a ha
    refine ⟨p,hp,fun q hq => ?_⟩
    obtain ⟨r,hr,i,n⟩ := selectedV757Min S q hq
    have k := h p r ((selectedV758MinIff S p).mpr ⟨hp,m⟩) ((selectedV758MinIff S r).mpr ⟨hr,n⟩)
    exact ((selectedV757Iso p r).mpr k).1.trans i

theorem selectedV758Greatest (S : Arr → Prop) (b : Arr) (bound : ∀ q, S q → q ≤ b) (a : Arr) (ha : S a) :
    (∃ p, S p ∧ ∀ q, S q → q ≤ p) ↔ selectedV758Unique (selectedV758Max S) := by
  constructor
  · rintro ⟨p,hp,l⟩ u v hu hv
    obtain ⟨x,m⟩ := (selectedV758MaxIff S u).mp hu
    obtain ⟨y,n⟩ := (selectedV758MaxIff S v).mp hv
    exact (selectedV757Iso u v).mp ⟨(l u x).trans (n p hp (l v y)),(l v y).trans (m p hp (l u x))⟩
  · intro h
    obtain ⟨p,hp,_,m⟩ := selectedV757Max S b bound a ha
    refine ⟨p,hp,fun q hq => ?_⟩
    obtain ⟨r,hr,i,n⟩ := selectedV757Max S b bound q hq
    have k := h p r ((selectedV758MaxIff S p).mpr ⟨hp,m⟩) ((selectedV758MaxIff S r).mpr ⟨hr,n⟩)
    exact i.trans ((selectedV757Iso p r).mpr k).2

theorem selectedV758Split (T : Arr → Prop) :
    ¬ selectedV758Unique T ↔ ∃ u v, T u ∧ T v ∧ ¬ (∃ i : u.dst ≅ v.dst, u.hom ≫ i.hom = v.hom) := by
  constructor
  · intro h
    by_contra no
    apply h
    intro u v hu hv
    by_contra ne
    exact no ⟨u,v,hu,hv,ne⟩
  · rintro ⟨u,v,hu,hv,ne⟩ h
    exact ne (h u v hu hv)

theorem selectedV758Separated (S : Arr → Prop) (u v : Arr)
    (hu : selectedV758Min S u) (hv : selectedV758Min S v)
    (ne : ¬ ∃ i : u.dst ≅ v.dst, u.hom ≫ i.hom = v.hom) :
    ¬ ∃ w, S w ∧ w ≤ u ∧ w ≤ v := by
  rintro ⟨w,hw,i,j⟩
  exact ne ((selectedV757Iso u v).mp
    ⟨(((selectedV758MinIff S u).mp hu).2 w hw i).trans j,
      (((selectedV758MinIff S v).mp hv).2 w hw j).trans i⟩)

theorem selectedV758Apart (S : Arr → Prop) (u v : Arr)
    (hu : selectedV758Max S u) (hv : selectedV758Max S v)
    (ne : ¬ ∃ i : u.dst ≅ v.dst, u.hom ≫ i.hom = v.hom) :
    ¬ ∃ w, S w ∧ u ≤ w ∧ v ≤ w := by
  rintro ⟨w,hw,i,j⟩
  exact ne ((selectedV757Iso u v).mp
    ⟨i.trans (((selectedV758MaxIff S v).mp hv).2 w hw j),
      j.trans (((selectedV758MaxIff S u).mp hu).2 w hw i)⟩)
end Order

variable (D : SelectedV721Object A B)
local notation "R₂" => selectedV722Comparison A B
local notation "E₂" => CostructuredArrow (selectedV722Comparison A B) D

theorem selectedV758Extension {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) :
    selectedV757LeastExtension D f g P ↔
    selectedV758Unique (selectedV758Min (selectedV757Upper D f g P)) :=
  selectedV758Least (selectedV757Upper D f g P) _
    (selectedV757LegUpper D f g P (Site.face P) le_rfl)

theorem selectedV758Factor (X : E₂) (P : Polygon) :
    selectedV757GCD D X P ↔ selectedV758Unique (selectedV758Max (selectedV757Lower D X P)) :=
  selectedV758Greatest (selectedV757Lower D X P) (selectedV757Leg D X P (Site.face P) le_rfl)
    (fun _ h => h _ le_rfl) _ (selectedV757Branch D (𝟙 X) P)

theorem selectedV758Down {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) :
    selectedV758Unique (selectedV758Min (selectedV757Upper D f g P)) ↔
    ∀ u v, selectedV757Upper D f g P u → selectedV757Upper D f g P v →
      ∃ w, selectedV757Upper D f g P w ∧ w ≤ u ∧ w ≤ v :=
  (selectedV758Extension D f g P).symm.trans (selectedV757MeetTest D f g P)

theorem selectedV758Up (X : E₂) (P : Polygon) :
    selectedV758Unique (selectedV758Max (selectedV757Lower D X P)) ↔
    ∀ u v, selectedV757Lower D X P u → selectedV757Lower D X P v →
      ∃ w, selectedV757Lower D X P w ∧ u ≤ w ∧ v ≤ w :=
  (selectedV758Factor D X P).symm.trans (selectedV757JoinTest D X P)

theorem selectedV758Auto {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon)
    (h : selectedV758Unique (selectedV758Min (selectedV757Upper D f g P)) ∨
      selectedV758Unique (selectedV758Max (selectedV757Lower D X P))) : selectedV751Face D f g P :=
  selectedV757Extreme D f g P (h.imp (selectedV758Extension D f g P).mpr (selectedV758Factor D X P).mpr)

/-- It suffices to test minimal common extensions against the original legs. -/
theorem selectedV758Face {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) :
    selectedV751Face D f g P ↔
      ∃ u, selectedV758Min (selectedV757Upper D f g P) u ∧ selectedV757Lower D X P u := by
  constructor
  · intro h
    obtain ⟨u,v,m,⟨l,_⟩,i⟩ := (selectedV757Exact D f g P).mp h
    exact ⟨u,(selectedV758MinIff _ _).mpr m,fun s hs => i.trans (l s hs)⟩
  · rintro ⟨u,m,l⟩
    exact (selectedV757Face D f g P).mpr ⟨u,m.1,l⟩

theorem selectedV758Dual {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) :
    selectedV751Face D f g P ↔
      ∃ v, selectedV758Max (selectedV757Lower D X P) v ∧ selectedV757Upper D f g P v := by
  constructor
  · intro h
    obtain ⟨u,v,⟨⟨l,r⟩,_⟩,m,i⟩ := (selectedV757Exact D f g P).mp h
    exact ⟨v,(selectedV758MaxIff _ _).mpr m,l.trans i,r.trans i⟩
  · rintro ⟨v,m,h⟩
    exact (selectedV757Face D f g P).mpr ⟨v,h,m.1⟩

def selectedV758Failure {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) : Prop :=
  ∀ u, selectedV758Min (selectedV757Upper D f g P) u →
    ∃ s hs, ¬ u ≤ selectedV757Leg D X P s hs

theorem selectedV758Obstruction {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) :
    ¬ selectedV751Face D f g P ↔ selectedV758Failure D f g P := by
  rw [selectedV758Face]
  constructor
  · intro no u m
    by_contra h
    apply no
    refine ⟨u,m,fun s hs => ?_⟩
    by_contra bad
    exact h ⟨s,hs,bad⟩
  · rintro h ⟨u,m,l⟩
    obtain ⟨s,hs,bad⟩ := h u m
    exact bad (l s hs)

theorem selectedV758Global {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) :
    ¬ selectedV746Lift D f g ↔ ∃ P, selectedV758Failure D f g P := by
  rw [selectedV751Descent,not_forall]
  exact exists_congr fun P => selectedV758Obstruction D f g P

theorem selectedV758Block {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon)
    (bad : selectedV758Failure D f g P) (hf : selectedV743Atom A B D f) (hg : selectedV743Atom A B D g) :
    ¬ selectedV746Lift D f g ∧ ¬ (∃ G, Nonempty ((R₂) ⊣ G)) := by
  have block := (selectedV758Global D f g).mpr ⟨P,bad⟩
  exact ⟨block,(selectedV750NoRight D f g hf hg block).2.2⟩
#print axioms selectedV758Unit
#print axioms selectedV758Positive
#print axioms selectedV758At
#print axioms selectedV758Part
#print axioms selectedV758Trace
#print axioms selectedV758Read
#print axioms selectedV758Detect
#print axioms selectedV758Strict
#print axioms selectedV758Compare
#print axioms selectedV758Min
#print axioms selectedV758Max
#print axioms selectedV758MinIff
#print axioms selectedV758MaxIff
#print axioms selectedV758Unique
#print axioms selectedV758Least
#print axioms selectedV758Greatest
#print axioms selectedV758Split
#print axioms selectedV758Separated
#print axioms selectedV758Apart
#print axioms selectedV758Extension
#print axioms selectedV758Factor
#print axioms selectedV758Down
#print axioms selectedV758Up
#print axioms selectedV758Auto
#print axioms selectedV758Face
#print axioms selectedV758Dual
#print axioms selectedV758Failure
#print axioms selectedV758Obstruction
#print axioms selectedV758Global
#print axioms selectedV758Block
end
end KUOS.Architecture.QiC60SharedEdgeV758
