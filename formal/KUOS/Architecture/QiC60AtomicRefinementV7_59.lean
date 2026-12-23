import KUOS.Architecture.QiC60ExtremalUniquenessV7_58
import Mathlib.Order.Cover

/-! Atomic refinement and local directedness. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV759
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
set_option maxHeartbeats 64000000
noncomputable section

open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV675
open KUOS.Architecture.QiC60SharedEdgeV676
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV621


section Reduction
variable {α : Type*} [Preorder α] (S : α → Prop)

def selectedV759Join (x y : α) : Prop := ∃ z, S z ∧ z ≤ x ∧ z ≤ y

def selectedV759Local : Prop :=
  ∀ x y z, S x → S y → S z → y ⋖ x → z ⋖ x → selectedV759Join S y z

def selectedV759Path :=
  Relation.ReflTransGen (fun x y => S x ∧ S y ∧ (x ≤ y ∨ y ≤ x))

def selectedV759Test : Prop :=
  selectedV759Local S ∧ ∀ x y, S x → S y → selectedV759Path S x y

variable (up : ∀ x y, S x → x ≤ y → S y)
  (r : α → Nat) (dec : ∀ x y, S x → S y → x < y → r x < r y)
include up dec

theorem selectedV759First (x y : α) (hx : S x) (h : x < y) :
    ∃ z, S z ∧ x ≤ z ∧ z ⋖ y := by
  classical
  have ex : ∃ n, ∃ z, x ≤ z ∧ z < y ∧ r y - r z = n := ⟨_,x,le_rfl,h,rfl⟩
  obtain ⟨z,l,t,e⟩ := Nat.find_spec ex
  have hz := up x z hx l
  refine ⟨z,hz,l,?_⟩
  by_contra bad
  obtain ⟨w,i,j⟩ := (not_covBy_iff t).mp bad
  have hw := up z w hz i.le
  have a := dec z w hz hw i
  have b := dec w y hw (up w y hw j.le) j
  have c := Nat.find_min' ex ⟨w,l.trans i.le,j,rfl⟩
  omega

theorem selectedV759Chain (x y : α) (hx : S x) (h : x < y) :
    Relation.TransGen (fun a b => S a ∧ S b ∧ b ⋖ a) y x := by
  suffices ∀ n : Nat, ∀ v, x < v → r v < n →
      Relation.TransGen (fun a b => S a ∧ S b ∧ b ⋖ a) v x from
    this _ y h (Nat.lt_succ_self _)
  intro n
  induction n with
  | zero => intro v _ b; exact False.elim (Nat.not_lt_zero _ b)
  | succ n ih =>
    intro v t b
    have hv := up x v hx t.le
    by_cases c : x ⋖ v
    · exact .single ⟨hv,hx,c⟩
    obtain ⟨z,hz,l,k⟩ := selectedV759First S up r dec x v hx t
    have i : x < z := by
      apply lt_of_le_not_ge l
      intro rev
      obtain ⟨w,u,d⟩ := (not_covBy_iff t).mp c
      exact ((not_covBy_iff k.lt).mpr ⟨w,lt_of_le_of_lt rev u,d⟩) k
    have a := dec z v hz hv k.lt
    exact Relation.TransGen.head ⟨hv,hz,k⟩ (ih z i (by omega))

theorem selectedV759Peak (loc : selectedV759Local S) (x y z : α)
    (hx : S x) (hy : S y) (hz : S z) (l : y ≤ x) (m : z ≤ x) :
    selectedV759Join S y z := by
  suffices ∀ n : Nat, ∀ v, S v → r v < n →
      ∀ a b, S a → S b → a ≤ v → b ≤ v → selectedV759Join S a b from
    this _ x hx (Nat.lt_succ_self _) y z hy hz l m
  intro n
  induction n with
  | zero => intro v _ b; exact False.elim (Nat.not_lt_zero _ b)
  | succ n ih =>
    intro v hv d a b ha hb i j
    by_cases e : v ≤ a
    · exact ⟨b,hb,j.trans e,le_rfl⟩
    by_cases f : v ≤ b
    · exact ⟨a,ha,le_rfl,i.trans f⟩
    obtain ⟨p,hp,u,c⟩ := selectedV759First S up r dec a v ha (lt_of_le_not_ge i e)
    obtain ⟨q,hq,w,k⟩ := selectedV759First S up r dec b v hb (lt_of_le_not_ge j f)
    obtain ⟨t,ht,tp,tq⟩ := loc v p q hv hp hq c k
    have dp := dec p v hp hv c.lt
    have dq := dec q v hq hv k.lt
    obtain ⟨s,hs,sa,st⟩ := ih p hp (by omega) a t ha ht u tp
    obtain ⟨o,ho,os,ob⟩ := ih q hq (by omega) s b hs hb (st.trans tq) w
    exact ⟨o,ho,os.trans sa,ob⟩

theorem selectedV759Component (loc : selectedV759Local S) (x y : α)
    (hx : S x) (path : selectedV759Path S x y) : selectedV759Join S x y := by
  unfold selectedV759Path at path
  induction path with
  | refl => exact ⟨x,hx,le_rfl,le_rfl⟩
  | @tail u v _ edge ih =>
    obtain ⟨w,hw,i,j⟩ := ih
    obtain ⟨hu,hv,k|k⟩ := edge
    · exact ⟨w,hw,i,j.trans k⟩
    · obtain ⟨t,ht,a,b⟩ := selectedV759Peak S up r dec loc u w v hu hw hv j k
      exact ⟨t,ht,a.trans i,b⟩

theorem selectedV759Criterion :
    selectedV759Test S ↔ ∀ x y, S x → S y → selectedV759Join S x y := by
  constructor
  · rintro ⟨loc,conn⟩ x y hx hy
    exact selectedV759Component S up r dec loc x y hx (conn x y hx hy)
  · intro h
    refine ⟨fun _ y z _ hy hz _ _ => h y z hy hz,?_⟩
    intro x y hx hy
    obtain ⟨z,hz,i,j⟩ := h x y hx hy
    have p : selectedV759Path S x z := Relation.ReflTransGen.single ⟨hx,hz,.inr i⟩
    exact Relation.ReflTransGen.tail p ⟨hz,hy,.inl j⟩
end Reduction

variable {a b : Fin 9} {A B : SelectedV688Vertex a b}
section Factor
variable {s : Site} {X : SelectedV688Space (selectedV700Site s) A B}
local notation "Arr" => SelectedV757Arrow X

theorem selectedV759Rank (p q : Arr) (t : p < q) : selectedV757Rank p < selectedV757Rank q :=
  lt_of_not_ge fun r => t.not_ge (selectedV757Rigid p q t.le r)

theorem selectedV759Strict (p q : Arr) (u : p.dst ⟶ q.dst) (h : p.hom ≫ u = q.hom) :
    p < q ↔ ¬ IsIso u := by
  constructor
  · intro t iso
    exact t.not_ge ⟨inv u,by rw [← h,Category.assoc,IsIso.hom_inv_id,Category.comp_id]⟩
  · intro n
    exact lt_iff_le_not_ge.mpr ((selectedV758Compare p q).mp ⟨u,h,(selectedV758Detect s u).mpr n⟩)

theorem selectedV759Atom (p q : Arr) (u : p.dst ⟶ q.dst) (h : p.hom ≫ u = q.hom) :
    p ⋖ q ↔ selectedV745Atom u := by
  constructor
  · intro c
    refine ⟨(selectedV759Strict p q u h).mp c.lt,?_⟩
    intro Z v w e
    let z : Arr := ⟨Z,p.hom ≫ v⟩
    have f : z.hom ≫ w = q.hom := by
      change (p.hom ≫ v) ≫ w = _
      rw [Category.assoc,e,h]
    by_cases i : IsIso v
    · exact .inl i
    right
    by_contra j
    exact ((not_covBy_iff c.lt).mpr ⟨z,(selectedV759Strict p z v rfl).mpr i,
      (selectedV759Strict z q w f).mpr j⟩) c
  · intro a
    have t := (selectedV759Strict p q u h).mpr a.1
    by_contra bad
    obtain ⟨z,i,j⟩ := (not_covBy_iff t).mp bad
    obtain ⟨v,hv⟩ := i.le
    obtain ⟨w,hw⟩ := j.le
    have e : v ≫ w = u := (selectedV757Unique p q t.le).unique
      (by rw [← Category.assoc,hv,hw]) h
    exact (a.2 _ v w e).elim ((selectedV759Strict p z v hv).mp i)
      ((selectedV759Strict z q w hw).mp j)

theorem selectedV759Five (p q : Arr) (c : p ⋖ q) :
    ∃ u, p.hom ≫ u = q.hom ∧ selectedV745Atom u ∧ selectedV758Trace s u := by
  obtain ⟨u,h,tr⟩ := (selectedV758Compare p q).mpr (lt_iff_le_not_ge.mp c.lt)
  exact ⟨u,h,(selectedV759Atom p q u h).mp c,tr⟩

theorem selectedV759Transport (p q p' q' : Arr) (a : p ≤ p' ∧ p' ≤ p)
    (b : q ≤ q' ∧ q' ≤ q) (c : p ⋖ q) : p' ⋖ q' := by
  have t := lt_of_le_of_lt a.2 (lt_of_lt_of_le c.lt b.1)
  by_contra bad
  obtain ⟨z,i,j⟩ := (not_covBy_iff t).mp bad
  exact ((not_covBy_iff c.lt).mpr ⟨z,lt_of_le_of_lt a.1 i,lt_of_lt_of_le j b.2⟩) c

theorem selectedV759DownIso (S : Arr → Prop) (up : ∀ x y, S x → x ≤ y → S y)
    (loc : selectedV759Local S) (p q : Arr) (m : selectedV758Min S p) (n : selectedV758Min S q)
    (path : selectedV759Path S p q) : ∃ i : p.dst ≅ q.dst, p.hom ≫ i.hom = q.hom := by
  obtain ⟨w,hw,i,j⟩ := selectedV759Component S up selectedV757Rank
    (fun x y _ _ => selectedV759Rank x y) loc p q m.1 path
  exact (selectedV757Iso p q).mp ⟨(((selectedV758MinIff S p).mp m).2 w hw i).trans j,
    (((selectedV758MinIff S q).mp n).2 w hw j).trans i⟩

def selectedV759Dual (S : Arr → Prop) : OrderDual (SelectedV757Arrow X) → Prop :=
  fun x => S (OrderDual.ofDual x)

theorem selectedV759Bound (S : Arr → Prop) (b : Arr) (lim : ∀ x, S x → x ≤ b)
    (x y : OrderDual (SelectedV757Arrow X)) (hx : selectedV759Dual S x)
    (_hy : selectedV759Dual S y) (t : x < y) :
    selectedV757Rank b - selectedV757Rank (OrderDual.ofDual x) <
    selectedV757Rank b - selectedV757Rank (OrderDual.ofDual y) := by
  have i := selectedV757Mono (OrderDual.ofDual x) b (lim _ hx)
  have j := selectedV759Rank (OrderDual.ofDual y) (OrderDual.ofDual x) t
  omega

theorem selectedV759UpIso (S : Arr → Prop) (down : ∀ x y, S x → y ≤ x → S y)
    (b : Arr) (lim : ∀ x, S x → x ≤ b)
    (loc : selectedV759Local (selectedV759Dual S)) (p q : Arr)
    (m : selectedV758Max S p) (n : selectedV758Max S q)
    (path : selectedV759Path (selectedV759Dual S) (OrderDual.toDual p) (OrderDual.toDual q)) :
    ∃ i : p.dst ≅ q.dst, p.hom ≫ i.hom = q.hom := by
  obtain ⟨w,hw,i,j⟩ := selectedV759Component (selectedV759Dual S)
    (fun x y => down (OrderDual.ofDual x) (OrderDual.ofDual y))
    (fun x => selectedV757Rank b - selectedV757Rank (OrderDual.ofDual x))
    (selectedV759Bound S b lim) loc _ _ m.1 path
  let v := OrderDual.ofDual w
  have l : p ≤ v := i
  have r : q ≤ v := j
  exact (selectedV757Iso p q).mp ⟨l.trans (((selectedV758MaxIff S q).mp n).2 v hw r),
    r.trans (((selectedV758MaxIff S p).mp m).2 v hw l)⟩
end Factor

variable (D : SelectedV721Object A B)
local notation "R₂" => selectedV722Comparison A B
local notation "E₂" => CostructuredArrow (selectedV722Comparison A B) D


theorem selectedV759Upper {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) :
    ∀ x y, selectedV757Upper D f g P x → x ≤ y → selectedV757Upper D f g P y :=
  fun _ _ h t => ⟨h.1.trans t,h.2.trans t⟩

theorem selectedV759Lower (X : E₂) (P : Polygon) :
    ∀ x y, selectedV757Lower D X P x → y ≤ x → selectedV757Lower D X P y :=
  fun _ _ h t s hs => t.trans (h s hs)

theorem selectedV759Down {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) :
    selectedV759Test (selectedV757Upper D f g P) ↔ selectedV757LeastExtension D f g P :=
  (selectedV759Criterion _ (selectedV759Upper D f g P) selectedV757Rank
    (fun x y _ _ => selectedV759Rank x y)).trans (selectedV757MeetTest D f g P).symm

theorem selectedV759Up (X : E₂) (P : Polygon) :
    selectedV759Test (selectedV759Dual (selectedV757Lower D X P)) ↔ selectedV757GCD D X P := by
  let S := selectedV757Lower D X P
  let b := selectedV757Leg D X P (Site.face P) le_rfl
  exact (selectedV759Criterion (selectedV759Dual S)
    (fun x y => selectedV759Lower D X P (OrderDual.ofDual x) (OrderDual.ofDual y))
    (fun x => selectedV757Rank b - selectedV757Rank (OrderDual.ofDual x))
    (selectedV759Bound S b (fun _ h => h _ le_rfl))).trans (selectedV757JoinTest D X P).symm

def selectedV759Ready {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) : Prop :=
  selectedV759Test (selectedV757Upper D f g P) ∨ selectedV759Test (selectedV759Dual (selectedV757Lower D X P))

theorem selectedV759Face {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon)
    (h : selectedV759Ready D f g P) : selectedV751Face D f g P :=
  selectedV757Extreme D f g P (h.imp (selectedV759Down D f g P).mp (selectedV759Up D X P).mp)

theorem selectedV759Global {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) :
    selectedV746Lift D f g ↔ ∀ P, ¬ selectedV759Ready D f g P → ¬ selectedV758Failure D f g P := by
  rw [selectedV751Descent]
  constructor
  · exact fun h P _ bad => (selectedV758Obstruction D f g P).mpr bad (h P)
  · intro h P
    by_cases c : selectedV759Ready D f g P
    · exact selectedV759Face D f g P c
    by_contra bad
    exact h P c ((selectedV758Obstruction D f g P).mp bad)

theorem selectedV759Obstruction {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon)
    (bad : selectedV758Failure D f g P) : ¬ selectedV759Ready D f g P :=
  fun h => (selectedV758Obstruction D f g P).mpr bad (selectedV759Face D f g P h)

def selectedV759Residual : Prop :=
  ∀ (U V W : E₂) (f : U ⟶ V) (g : U ⟶ W),
    selectedV743Atom A B D f → selectedV743Atom A B D g →
    ∀ k e, ¬ selectedV749Ready f.left g.left k e → ∀ P,
      (∀ s hs, ¬ selectedV752Div D U P s hs) →
      ¬ selectedV759Ready D f g P → selectedV757Test D f g P

theorem selectedV759ResidualIff : selectedV759Residual D ↔ selectedV757Residual D := by
  unfold selectedV759Residual selectedV757Residual selectedV759Ready
  simp only [selectedV759Down,selectedV759Up,not_or, and_imp]

theorem selectedV759Adjunction :
    (∃ G, Nonempty ((R₂) ⊣ G)) ↔ ∀ T : SelectedV721Object A B,
      Nonempty (CostructuredArrow R₂ T) ∧ selectedV743Single A B T ∧ selectedV759Residual T :=
  (selectedV757Adjunction (A := A) (B := B)).trans (forall_congr' fun T =>
    and_congr Iff.rfl (and_congr Iff.rfl (selectedV759ResidualIff T).symm))
#print axioms selectedV759Join
#print axioms selectedV759Local
#print axioms selectedV759Path
#print axioms selectedV759Test
#print axioms selectedV759First
#print axioms selectedV759Chain
#print axioms selectedV759Peak
#print axioms selectedV759Component
#print axioms selectedV759Criterion
#print axioms selectedV759Rank
#print axioms selectedV759Strict
#print axioms selectedV759Atom
#print axioms selectedV759Five
#print axioms selectedV759Transport
#print axioms selectedV759DownIso
#print axioms selectedV759Dual
#print axioms selectedV759Bound
#print axioms selectedV759UpIso
#print axioms selectedV759Upper
#print axioms selectedV759Lower
#print axioms selectedV759Down
#print axioms selectedV759Up
#print axioms selectedV759Ready
#print axioms selectedV759Face
#print axioms selectedV759Global
#print axioms selectedV759Obstruction
#print axioms selectedV759Residual
#print axioms selectedV759ResidualIff
#print axioms selectedV759Adjunction
end
end KUOS.Architecture.QiC60SharedEdgeV759
