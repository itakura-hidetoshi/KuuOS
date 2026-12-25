import KUOS.Architecture.QiC60IncidenceStringsV7_101

/-! The height obstruction and the skeletal colimit of tagged strings.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7102
open KUOS.Architecture.QiC60SharedEdgeV7101
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV691
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV707
open KUOS.Architecture.QiC60SharedEdgeV708
open KUOS.Architecture.QiC60SharedEdgeV795
open KUOS.Architecture.QiC60SharedEdgeV796
open KUOS.Architecture.QiC60SharedEdgeV7100
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

variable {n : Nat} {X Y : Type}
variable {a b : Fin 9}

theorem selectedV7102Loop (C : Cat.{0,0}) (d : Nat) (i : Fin (d+1)) (e : i.val < d)
    (x : SelectedV7101Cell C d) :
    (selectedV7101Ops C d).face i false x = (selectedV7101Ops C d).face i true x := by
  induction d with
  | zero => exact False.elim (Nat.not_lt_zero _ e)
  | succ d ih =>
    cases i using Fin.cases with
    | zero => rfl
    | succ j =>
      change List.map ((selectedV7101Ops C d).face j false) x =
        List.map ((selectedV7101Ops C d).face j true) x
      rw [funext (ih j (Nat.lt_of_succ_lt_succ e))]

theorem selectedV7102Height (A : SelectedV688Vertex a b) (d m : Nat) (h : d < m)
    (F : SelectedV7101Cell (selectedV7101Global A A) d →
      SelectedV7101Cell (selectedV7101Global A A) m)
    (p : ∀ c x, F ((selectedV7101Ops (selectedV7101Global A A) d).face (Fin.last d) c x) =
      (selectedV7101Ops (selectedV7101Global A A) m).face ⟨d,Nat.lt_succ_of_lt h⟩ c (F x)) :
    ¬ Function.Injective F := by
  intro inj
  obtain ⟨x,k⟩ := selectedV7101Directed A d
  have u := inj ((p false x).trans ((selectedV7102Loop _ m _ h (F x)).trans (p true x).symm))
  exact k ⟨x,u.symm,u.symm⟩

theorem selectedV7102Three (A : SelectedV688Vertex a b)
    (F : (selectedV795Each selectedV795Letters ⟨a⟩ ⟨b⟩).hom
      (selectedV795Single A) (selectedV795Single A) →
        SelectedV7101Skel (selectedV7101Four A A) 2)
    (p : ∀ u v, Nonempty (u ⟶ v) → ∃ x : SelectedV7101Skel (selectedV7101Four A A) 3,
      (selectedV7101Four A A).face 2 false x.val = (F u).val ∧
      (selectedV7101Four A A).face 2 true x.val = (F v).val) :
    ¬ Function.Injective F := by
  intro inj
  obtain ⟨u,v,f,k⟩ := selectedV795Directed A
  obtain ⟨x,l,r⟩ := p u v f
  have e : u = v := inj (Subtype.ext (l.symm.trans
    ((selectedV7102Loop _ 3 2 (by decide) x.val).trans r)))
  exact k ⟨eqToHom e.symm⟩

structure SelectedV7102Ops (T : Type) where
  face : Nat → Bool → T → T
  mul : Nat → T → T → T

def selectedV7102Part (D : SelectedV7102Ops X) (m : Nat) : SelectedV7100Ops m X :=
  ⟨fun i => D.face i.val,fun i => D.mul i.val⟩

structure SelectedV7102Strict (D : SelectedV7102Ops X) : Prop where
  laws : ∀ m, SelectedV7100Strict (selectedV7102Part D m)
  finite : ∀ x, ∃ m, ∀ i ≥ m, ∀ c, D.face i c x = x

def selectedV7102Pad (D : SelectedV7100Ops n X) : SelectedV7102Ops X where
  face i := if h : i < n then D.face ⟨i,h⟩ else fun _ x => x
  mul i := if h : i < n then D.mul ⟨i,h⟩ else fun x _ => x

theorem selectedV7102PadStrict (D : SelectedV7100Ops n X) (h : SelectedV7100Strict D) :
    SelectedV7102Strict (selectedV7102Pad D) := by
  refine ⟨fun m => ?_,fun x => ⟨n,fun i e c => by simp [selectedV7102Pad, Nat.not_lt.mpr e]⟩⟩
  constructor
  · intro i a b x
    by_cases p : i.val < n
    · simpa only [selectedV7102Part, selectedV7102Pad, dif_pos p] using
        (h.parallel ⟨i.val,p⟩ a b x)
    · simp [selectedV7102Part, selectedV7102Pad, p]
  · intro i j e a b x
    by_cases p : j.val < n
    · have q : i.val < n := Nat.lt_trans e p
      simpa only [selectedV7102Part, selectedV7102Pad, dif_pos p, dif_pos q] using
        (h.lower ⟨i.val,q⟩ ⟨j.val,p⟩ e a b x)
    · simp [selectedV7102Part, selectedV7102Pad, p]
  · intro i j e a b x
    by_cases p : j.val < n
    · have q : i.val < n := Nat.lt_trans e p
      simpa only [selectedV7102Part, selectedV7102Pad, dif_pos p, dif_pos q] using
        (h.upper ⟨i.val,q⟩ ⟨j.val,p⟩ e a b x)
    · simp [selectedV7102Part, selectedV7102Pad, p]
  · intro i x y
    by_cases p : i.val < n
    · simpa only [SelectedV7100Match, selectedV7102Part, selectedV7102Pad, dif_pos p] using
        (h.off ⟨i.val,p⟩ x y)
    · simp [SelectedV7100Match, selectedV7102Part, selectedV7102Pad, p]
  · intro i x y
    by_cases p : i.val < n
    · simpa only [SelectedV7100Match, selectedV7102Part, selectedV7102Pad, dif_pos p] using
        (h.src ⟨i.val,p⟩ x y)
    · simp [SelectedV7100Match, selectedV7102Part, selectedV7102Pad, p]
  · intro i x y
    by_cases p : i.val < n
    · simpa only [SelectedV7100Match, selectedV7102Part, selectedV7102Pad, dif_pos p] using
        (h.tgt ⟨i.val,p⟩ x y)
    · simp [SelectedV7100Match, selectedV7102Part, selectedV7102Pad, p]
  · intro i x
    by_cases p : i.val < n
    · simpa only [selectedV7102Part, selectedV7102Pad, dif_pos p] using
        (h.left ⟨i.val,p⟩ x)
    · simp [selectedV7102Part, selectedV7102Pad, p]
  · intro i x
    by_cases p : i.val < n
    · simpa only [selectedV7102Part, selectedV7102Pad, dif_pos p] using
        (h.right ⟨i.val,p⟩ x)
    · simp [selectedV7102Part, selectedV7102Pad, p]
  · intro i x y z
    by_cases p : i.val < n
    · simpa only [SelectedV7100Match, selectedV7102Part, selectedV7102Pad, dif_pos p] using
        (h.assoc ⟨i.val,p⟩ x y z)
    · simp [SelectedV7100Match, selectedV7102Part, selectedV7102Pad, p]
  · intro i j e a x y
    by_cases p : j.val < n
    · have q : i.val < n := Nat.lt_trans e p
      simpa only [SelectedV7100Match, selectedV7102Part, selectedV7102Pad, dif_pos p, dif_pos q] using
        (h.boundary ⟨i.val,q⟩ ⟨j.val,p⟩ e a x y)
    · simp [selectedV7102Part, selectedV7102Pad, p]
  · intro i j e x y z w
    by_cases p : j.val < n
    · have q : i.val < n := Nat.lt_trans e p
      simpa only [SelectedV7100Match, selectedV7102Part, selectedV7102Pad, dif_pos p, dif_pos q] using
        (h.exchange ⟨i.val,q⟩ ⟨j.val,p⟩ e x y z w)
    · simp [selectedV7102Part, selectedV7102Pad, p]

section Sum
variable {R : Type} {Z : R → Type} (D : ∀ r, SelectedV7102Ops (Z r))

def selectedV7102Sum : SelectedV7102Ops (Σ r, Z r) := by
  classical
  exact ⟨fun i c x => ⟨x.1,(D x.1).face i c x.2⟩,
    fun i x y => if e : x.1 = y.1 then ⟨x.1,(D x.1).mul i x.2 (e.symm ▸ y.2)⟩ else x⟩

theorem selectedV7102Same (r : R) (i : Nat) (x y : Z r) :
    (selectedV7102Sum D).mul i ⟨r,x⟩ ⟨r,y⟩ = ⟨r,(D r).mul i x y⟩ := by
  simp [selectedV7102Sum]

theorem selectedV7102Inj (r : R) {x y : Z r} (k : (Sigma.mk r x : Σ t, Z t) = ⟨r,y⟩) :
    x = y := eq_of_heq (Sigma.mk.inj k).2

theorem selectedV7102SumLaws (h : ∀ r, SelectedV7102Strict (D r)) (m : Nat) :
    SelectedV7101Laws (selectedV7102Part (selectedV7102Sum D) m) := by
  have face (i : Nat) (c : Bool) (r : R) (x : Z r) :
      (selectedV7102Sum D).face i c ⟨r,x⟩ = ⟨r,(D r).face i c x⟩ := rfl
  constructor
  · rintro i a b ⟨r,x⟩
    simp only [selectedV7102Part, face]
    exact congrArg (fun z => (⟨r,z⟩ : Σ t, Z t)) (((h r).laws m).parallel i a b x)
  · rintro i j e a b ⟨r,x⟩
    simp only [selectedV7102Part, face]
    exact congrArg (fun z => (⟨r,z⟩ : Σ t, Z t)) (((h r).laws m).lower i j e a b x)
  · rintro i j e a b ⟨r,x⟩
    simp only [selectedV7102Part, face]
    exact congrArg (fun z => (⟨r,z⟩ : Σ t, Z t)) (((h r).laws m).upper i j e a b x)
  · rintro i ⟨r,x⟩ ⟨s,y⟩ k
    have es : r = s := congrArg Sigma.fst k
    subst s
    simp only [selectedV7102Part, face, selectedV7102Same]
    exact congrArg (fun z => (⟨r,z⟩ : Σ t, Z t)) (((h r).laws m).src i x y (selectedV7102Inj r k))
  · rintro i ⟨r,x⟩ ⟨s,y⟩ k
    have es : r = s := congrArg Sigma.fst k
    subst s
    simp only [selectedV7102Part, face, selectedV7102Same]
    exact congrArg (fun z => (⟨r,z⟩ : Σ t, Z t)) (((h r).laws m).tgt i x y (selectedV7102Inj r k))
  · rintro i ⟨r,x⟩
    simp only [selectedV7102Part, face, selectedV7102Same]
    exact congrArg (fun z => (⟨r,z⟩ : Σ t, Z t)) (((h r).laws m).left i x)
  · rintro i ⟨r,x⟩
    simp only [selectedV7102Part, face, selectedV7102Same]
    exact congrArg (fun z => (⟨r,z⟩ : Σ t, Z t)) (((h r).laws m).right i x)
  · rintro i ⟨r,x⟩ ⟨s,y⟩ ⟨t,z⟩ k l
    have es : r = s := congrArg Sigma.fst k
    subst s
    have et : r = t := congrArg Sigma.fst l
    subst t
    simp only [selectedV7102Part, selectedV7102Same]
    exact congrArg (fun z => (⟨r,z⟩ : Σ t, Z t)) (((h r).laws m).assoc i x y z (selectedV7102Inj r k) (selectedV7102Inj r l))
  · rintro i j e a ⟨r,x⟩ ⟨s,y⟩ k
    have es : r = s := congrArg Sigma.fst k
    subst s
    simp only [selectedV7102Part, face, selectedV7102Same]
    exact congrArg (fun z => (⟨r,z⟩ : Σ t, Z t)) (((h r).laws m).boundary i j e a x y (selectedV7102Inj r k))
  · rintro i j e ⟨r,x⟩ ⟨s,y⟩ ⟨t,z⟩ ⟨v₀,w⟩ k l u v
    have es : r = s := congrArg Sigma.fst k
    subst s
    have et : r = t := congrArg Sigma.fst u
    subst t
    have ev : r = v₀ := congrArg Sigma.fst v
    subst v₀
    simp only [selectedV7102Part, selectedV7102Same]
    exact congrArg (fun z => (⟨r,z⟩ : Σ t, Z t)) (((h r).laws m).exchange i j e x y z w (selectedV7102Inj r k) (selectedV7102Inj r l) (selectedV7102Inj r u) (selectedV7102Inj r v))

def selectedV7102Face : Nat → Bool → List (Σ r, Z r) → List (Σ r, Z r)
  | 0 => fun _ _ => []
  | i+1 => fun c => List.map ((selectedV7102Sum D).face i c)

def selectedV7102Mul : Nat → List (Σ r, Z r) → List (Σ r, Z r) → List (Σ r, Z r)
  | 0 => fun x y => x ++ y
  | i+1 => List.zipWith ((selectedV7102Sum D).mul i)

def selectedV7102Horizontal : SelectedV7102Ops (List (Σ r, Z r)) := by
  classical
  exact ⟨selectedV7102Face D,fun i x y =>
    if selectedV7102Face D i true x = selectedV7102Face D i false y then selectedV7102Mul D i x y else x⟩

theorem selectedV7102Append (x y : List (Σ r, Z r)) :
    (selectedV7102Horizontal D).mul 0 x y = x ++ y := by
  simp [selectedV7102Horizontal, selectedV7102Face, selectedV7102Mul]

theorem selectedV7102PartEq (m : Nat) :
    selectedV7102Part (selectedV7102Horizontal D) (m+1) =
      selectedV7101Norm (selectedV7101List (selectedV7102Part (selectedV7102Sum D) m)) := by
  unfold selectedV7102Part selectedV7102Horizontal selectedV7101Norm
  congr 1
  · funext i
    cases i using Fin.cases <;> rfl
  · have same (p : Prop) (d e : Decidable p) (x y : List (Σ r, Z r)) :
        @ite _ p d x y = @ite _ p e x y := by
      rw [Subsingleton.elim d e]
    funext i x y
    cases i using Fin.cases with
    | zero =>
      exact (selectedV7102Append D x y).trans
        (selectedV7101On (selectedV7101List (selectedV7102Part (selectedV7102Sum D) m))
          0 x y rfl).symm
    | succ j => exact same _ _ _ _ _

theorem selectedV7102HorizontalStrict (h : ∀ r, SelectedV7102Strict (D r)) :
    SelectedV7102Strict (selectedV7102Horizontal D) := by
  constructor
  · intro m
    have e : SelectedV7100Strict (selectedV7102Part (selectedV7102Horizontal D) (m+1)) := by
      rw [selectedV7102PartEq]
      exact selectedV7101Normalize _ (selectedV7101ListLaws _ (selectedV7102SumLaws D h m))
    exact selectedV7101BelowLaws _ e (Fin.last m)
  · intro xs
    induction xs with
    | nil =>
      refine ⟨1,?_⟩
      rintro (_|i) e c
      · omega
      · rfl
    | cons x xs ih =>
      obtain ⟨r,u⟩ := x
      obtain ⟨k,hk⟩ := (h r).finite u
      obtain ⟨l,hl⟩ := ih
      refine ⟨max (k+1) l,?_⟩
      rintro (_|i) e c
      · omega
      · change (⟨r,(D r).face i c u⟩ : Σ t, Z t) ::
          (selectedV7102Horizontal D).face (i+1) c xs = _
        rw [hk i (by omega),hl (i+1) (by omega)]
end Sum

section Stages
variable (D : SelectedV7102Ops X) (h : SelectedV7102Strict D)
abbrev SelectedV7102Stage (m : Nat) := {x : X // D.face m false x = x}

def selectedV7102Embed {i j : Nat} (e : i ≤ j) (x : SelectedV7102Stage D i) :
    SelectedV7102Stage D j :=
  ⟨x.val,by
    rcases e.eq_or_lt with rfl | l
    · exact x.property
    · exact (selectedV7101Incl (selectedV7102Part D (j+1)) (h.laws (j+1))
        (i := ⟨i,Nat.lt_succ_of_lt l⟩) (j := Fin.last j) l x).property⟩

theorem selectedV7102Injective {i j : Nat} (e : i ≤ j) :
    Function.Injective (selectedV7102Embed D h e) :=
  fun _ _ p => Subtype.ext (congrArg (fun z : SelectedV7102Stage D j => z.val) p)

theorem selectedV7102Adjacent {i j k : Nat} (p : i ≤ j) (q : j ≤ k)
    (x : SelectedV7102Stage D i) :
    selectedV7102Embed D h q (selectedV7102Embed D h p x) =
      selectedV7102Embed D h (p.trans q) x := rfl

def selectedV7102Cut (i : Nat) (c : Bool) (x : X) : SelectedV7102Stage D i :=
  selectedV7101Cut _ (h.laws (i+1)) (Fin.last i) c x

theorem selectedV7102Restore {i j : Nat} (p : i ≤ j) (c : Bool) (x : SelectedV7102Stage D i) :
    selectedV7102Cut D h i c (selectedV7102Embed D h p x).val = x :=
  selectedV7101Retract _ (h.laws (i+1)) (Fin.last i) c x

theorem selectedV7102Cuts {i j : Nat} (p : i < j) (c d : Bool) (x : X) :
    selectedV7102Cut D h i c (selectedV7102Cut D h j d x).val = selectedV7102Cut D h i c x :=
  Subtype.ext ((h.laws (j+1)).lower ⟨i,Nat.lt_succ_of_lt p⟩ (Fin.last j) p c d x)

include h in
theorem selectedV7102Stages (m : Nat) :
    ∃! P : SelectedV7100Ops m (SelectedV7102Stage D m), SelectedV7100Strict P ∧
      SelectedV7100Preserves (fun (_ : Unit) (x : SelectedV7102Stage D m) => x.val)
        (fun _ => selectedV7102Part D m) P :=
  selectedV7101Skeleton _ (h.laws (m+1)) (Fin.last m)

theorem selectedV7102Functor {i j : Nat} (p : i ≤ j)
    (P : SelectedV7100Ops i (SelectedV7102Stage D i))
    (Q : SelectedV7100Ops j (SelectedV7102Stage D j))
    (u : SelectedV7100Preserves (fun (_ : Unit) (x : SelectedV7102Stage D i) => x.val)
      (fun _ => selectedV7102Part D i) P)
    (v : SelectedV7100Preserves (fun (_ : Unit) (x : SelectedV7102Stage D j) => x.val)
      (fun _ => selectedV7102Part D j) Q) (k : Fin i) (x y : SelectedV7102Stage D i) :
    let F := selectedV7102Embed D h p
    let l : Fin j := ⟨k.val,lt_of_lt_of_le k.isLt p⟩
    (∀ c, F (P.face k c x) = Q.face l c (F x)) ∧
      (SelectedV7100Match P k x y → F (P.mul k x y) = Q.mul l (F x) (F y)) := by
  intro F l
  have e (c : Bool) (z : SelectedV7102Stage D i) : F (P.face k c z) = Q.face l c (F z) :=
    Subtype.ext ((u.face () k c z).trans (v.face () l c (F z)).symm)
  refine ⟨fun c => e c x,fun w => ?_⟩
  have t : SelectedV7100Match Q l (F x) (F y) :=
    (e true x).symm.trans ((congrArg F w).trans (e false y))
  exact Subtype.ext ((u.mul () k x y w).trans (v.mul () l (F x) (F y) t).symm)

structure SelectedV7102Map (E : SelectedV7102Ops Y) (f : X → Y) : Prop where
  face : ∀ i c x, f (D.face i c x) = E.face i c (f x)
  mul : ∀ i x y, D.face i true x = D.face i false y → f (D.mul i x y) = E.mul i (f x) (f y)

include h in
theorem selectedV7102Colimit (E : SelectedV7102Ops Y)
    (g : ∀ m, SelectedV7102Stage D m → Y)
    (compat : ∀ i j (p : i ≤ j) x, g j (selectedV7102Embed D h p x) = g i x)
    (fg : ∀ m i, i < m → ∀ c (x z : SelectedV7102Stage D m),
      z.val = D.face i c x.val → g m z = E.face i c (g m x))
    (mg : ∀ m i, i < m → ∀ (x y z : SelectedV7102Stage D m),
      D.face i true x.val = D.face i false y.val → z.val = D.mul i x.val y.val →
      g m z = E.mul i (g m x) (g m y)) :
    ∃! f : X → Y, SelectedV7102Map D E f ∧ ∀ m (x : SelectedV7102Stage D m), f x.val = g m x := by
  choose r hr using h.finite
  let f := fun x => g (r x) ⟨x,hr x (r x) le_rfl false⟩
  have extn (m : Nat) (x : SelectedV7102Stage D m) : f x.val = g m x := by
    let n := max m (r x.val)
    exact (compat (r x.val) n (le_max_right _ _) ⟨x.val,hr x.val _ le_rfl false⟩).symm.trans
      (compat m n (le_max_left _ _) x)
  refine ⟨f,⟨⟨?_,?_⟩,extn⟩,?_⟩
  · intro i c x
    let z := D.face i c x
    let m := max (i+1) (max (r x) (r z))
    let u : SelectedV7102Stage D m := ⟨x,hr x m (by unfold m; omega) false⟩
    let v : SelectedV7102Stage D m := ⟨z,hr z m (by unfold m; omega) false⟩
    exact (extn m v).trans ((fg m i (by unfold m; omega) c u v rfl).trans
      (congrArg (E.face i c) (extn m u).symm))
  · intro i x y k
    let z := D.mul i x y
    let m := max (i+1) (max (r x) (max (r y) (r z)))
    let u : SelectedV7102Stage D m := ⟨x,hr x m (by unfold m; omega) false⟩
    let v : SelectedV7102Stage D m := ⟨y,hr y m (by unfold m; omega) false⟩
    let w : SelectedV7102Stage D m := ⟨z,hr z m (by unfold m; omega) false⟩
    exact (extn m w).trans ((mg m i (by unfold m; omega) u v w k rfl).trans
      (congrArg₂ (E.mul i) (extn m u).symm (extn m v).symm))
  · intro f' k
    funext x
    exact k.2 (r x) ⟨x,hr x _ le_rfl false⟩
end Stages

structure SelectedV7102Root where
  start : Fin 9
  stop : Fin 9
  left : SelectedV688Vertex start stop
  right : SelectedV688Vertex start stop
  depth : Nat

abbrev SelectedV7102Fiber (r : SelectedV7102Root) :=
  SelectedV7101Cell (selectedV7101Global r.left r.right) r.depth
abbrev SelectedV7102Word := List (Σ r, SelectedV7102Fiber r)
def selectedV7102Local (r : SelectedV7102Root) : SelectedV7102Ops (SelectedV7102Fiber r) :=
  selectedV7102Pad (selectedV7101Ops (selectedV7101Global r.left r.right) r.depth)
def selectedV7102Omega : SelectedV7102Ops SelectedV7102Word :=
  selectedV7102Horizontal selectedV7102Local

theorem selectedV7102Global : SelectedV7102Strict selectedV7102Omega :=
  selectedV7102HorizontalStrict selectedV7102Local
    (fun _ => selectedV7102PadStrict _ (selectedV7101Finite _ _))



def selectedV7102Chain (i j : Fin 9) (x : SelectedV7102Word) :=
  selectedV795Chain i j (x.map (fun z => (⟨(z.1.start,z.1.stop),z.1.left⟩ : SelectedV795Letter)))

theorem selectedV7102Across {i j k : Fin 9} {x y : SelectedV7102Word}
    (u : selectedV7102Chain i j x) (v : selectedV7102Chain j k y) :
    selectedV7102Chain i k (selectedV7102Omega.mul 0 x y) := by
  change selectedV7102Chain i k ((selectedV7102Horizontal selectedV7102Local).mul 0 x y)
  rw [selectedV7102Append]
  unfold selectedV7102Chain
  rw [List.map_append]
  exact selectedV795Append u v

theorem selectedV7102Roots (i : Nat) (c : Bool) (x : SelectedV7102Word) :
    (selectedV7102Omega.face (i+1) c x).map Sigma.fst = x.map Sigma.fst := by
  change (x.map ((selectedV7102Sum selectedV7102Local).face i c)).map Sigma.fst = _
  rw [List.map_map]
  rfl

theorem selectedV7102Aligned (i : Nat) (x y : SelectedV7102Word)
    (k : selectedV7102Omega.face (i+1) true x = selectedV7102Omega.face (i+1) false y) :
    (selectedV7102Omega.mul (i+1) x y).map Sigma.fst = x.map Sigma.fst ∧ x.map Sigma.fst = y.map Sigma.fst := by
  have e := (selectedV7102Global.laws (i+2)).src (Fin.last (i+1)) x y k
  exact ⟨(selectedV7102Roots i false _).symm.trans
    ((congrArg (List.map Sigma.fst) e).trans (selectedV7102Roots i false x)),
    (selectedV7102Roots i true x).symm.trans
    ((congrArg (List.map Sigma.fst) k).trans (selectedV7102Roots i false y))⟩

theorem selectedV7102Interchange (i : Nat) (x y z w : SelectedV7102Word)
    (p : selectedV7102Omega.face (i+1) true x = selectedV7102Omega.face (i+1) false z)
    (q : selectedV7102Omega.face (i+1) true y = selectedV7102Omega.face (i+1) false w) :
    selectedV7102Omega.mul (i+1) (x ++ y) (z ++ w) = selectedV7102Omega.mul (i+1) x z ++ selectedV7102Omega.mul (i+1) y w := by
  have e := (selectedV7102Global.laws (i+2)).exchange 0 (Fin.last (i+1))
    (show 0 < i+1 from Nat.zero_lt_succ i) x y z w rfl rfl p q
  change selectedV7102Omega.mul (i+1) (selectedV7102Omega.mul 0 x y) (selectedV7102Omega.mul 0 z w) =
    selectedV7102Omega.mul 0 (selectedV7102Omega.mul (i+1) x z) (selectedV7102Omega.mul (i+1) y w) at e
  unfold selectedV7102Omega at e ⊢
  simp only [selectedV7102Append] at e
  exact e

def selectedV7102One (r : SelectedV7102Root) (x : SelectedV7102Fiber r) :
    SelectedV7102Word := [⟨r,x⟩]

theorem selectedV7102OneFace (r : SelectedV7102Root) (x : SelectedV7102Fiber r) (c : Bool) :
    selectedV7102Omega.face (r.depth+1) c (selectedV7102One r x) =
      selectedV7102One r ((selectedV7101Ops (selectedV7101Global r.left r.right) r.depth).face
        (Fin.last r.depth) c x) := by
  change selectedV7102One r ((selectedV7102Local r).face r.depth c x) = _
  simp [selectedV7102Local, selectedV7102Pad, Fin.last]

theorem selectedV7102Pull (r : SelectedV7102Root) (x y : SelectedV7102Fiber r)
    (w : SelectedV7102Word) (p : selectedV7102Omega.face (r.depth+1) false w = selectedV7102One r x)
    (q : selectedV7102Omega.face (r.depth+1) true w = selectedV7102One r y) :
    ∃ z : SelectedV7102Fiber r, w = selectedV7102One r z ∧
      (selectedV7101Ops (selectedV7101Global r.left r.right) r.depth).face
        (Fin.last r.depth) false z = x ∧
      (selectedV7101Ops (selectedV7101Global r.left r.right) r.depth).face
        (Fin.last r.depth) true z = y := by
  have e := (selectedV7102Roots r.depth false w).symm.trans (congrArg (List.map Sigma.fst) p)
  change w.map Sigma.fst = [r] at e
  rcases w with _ | ⟨⟨s,z⟩,t⟩
  · contradiction
  simp at e
  obtain ⟨rfl,rfl⟩ := e
  change selectedV7102Omega.face (s.depth+1) false (selectedV7102One s z) = _ at p
  change selectedV7102Omega.face (s.depth+1) true (selectedV7102One s z) = _ at q
  rw [selectedV7102OneFace] at p q
  exact ⟨z,rfl,selectedV7102Inj s (List.cons.inj p).1,selectedV7102Inj s (List.cons.inj q).1⟩

def SelectedV7102Hom (i : Nat) (x y : SelectedV7102Word) :=
  {w : SelectedV7102Word // selectedV7102Omega.face i false w = x ∧ selectedV7102Omega.face i true w = y}

theorem selectedV7102Directed (A : SelectedV688Vertex a b) (d : Nat) :
    ∃ x y, Nonempty (SelectedV7102Hom (d+1) x y) ∧ ¬ Nonempty (SelectedV7102Hom (d+1) y x) := by
  let r : SelectedV7102Root := ⟨a,b,A,A,d⟩
  obtain ⟨z,h⟩ := selectedV7101Directed A d
  let P := selectedV7101Ops (selectedV7101Global A A) d
  refine ⟨selectedV7102One r (P.face (Fin.last d) false z),
    selectedV7102One r (P.face (Fin.last d) true z),
    ⟨⟨selectedV7102One r z,selectedV7102OneFace r z false,selectedV7102OneFace r z true⟩⟩,?_⟩
  rintro ⟨⟨w,p,q⟩⟩
  obtain ⟨u,_,l,k⟩ := selectedV7102Pull r _ _ w p q
  exact h ⟨u,l.symm,k⟩

section Evidence
variable (A B : SelectedV688Vertex a b)
local notation "G₂" => selectedV7101Global A B
local notation "r₂" => (SelectedV7102Root.mk a b A B 0)

def selectedV7102Point (u : G₂) := selectedV7102One r₂ (selectedV7101Id G₂ u)

def selectedV7102Witness (u v : G₂) (f : u ⟶ v) :
    SelectedV7102Hom 1 (selectedV7102Point A B u) (selectedV7102Point A B v) :=
  ⟨selectedV7102One r₂ (⟨u,v,f⟩ : SelectedV7101Arrow G₂),
    selectedV7102OneFace r₂ (⟨u,v,f⟩ : SelectedV7101Arrow G₂) false,selectedV7102OneFace r₂ (⟨u,v,f⟩ : SelectedV7101Arrow G₂) true⟩

theorem selectedV7102Full (u v : G₂) : Function.Bijective (selectedV7102Witness A B u v) := by
  constructor
  · intro f g e
    have k : (⟨u,v,f⟩ : SelectedV7101Arrow G₂) = ⟨u,v,g⟩ :=
      selectedV7102Inj (Z := SelectedV7102Fiber) r₂ (List.cons.inj (congrArg Subtype.val e)).1
    injection k
  · rintro ⟨w,p,q⟩
    obtain ⟨z,e,l,k⟩ := selectedV7102Pull r₂ (selectedV7101Id G₂ u) (selectedV7101Id G₂ v) w p q
    change SelectedV7101Arrow G₂ at z
    obtain ⟨s,t,f⟩ := z
    have es : s = u := congrArg (SelectedV7101Arrow.src (C := G₂)) l
    have et : t = v := congrArg (SelectedV7101Arrow.src (C := G₂)) k
    subst u
    subst v
    exact ⟨f,Subtype.ext e.symm⟩

theorem selectedV7102Five (U V : SelectedV685Global A.steps B.steps) :
    ∃ x y, Nonempty ((U ⟶ V) ≃ SelectedV7102Hom 1 x y) := by
  obtain ⟨e⟩ := selectedV691GlobalRecovery (A := A) (B := B) U V
  let F := selectedV688GlobalSingle A B
  exact ⟨selectedV7102Point A B (F.obj U),selectedV7102Point A B (F.obj V),
    ⟨e.trans (Equiv.ofBijective _ (selectedV7102Full A B (F.obj U) (F.obj V)))⟩⟩

include A in
theorem selectedV7102Obstruction :
    ∃ x y, (¬ Nonempty (SelectedV7102Hom 1 x y)) ∧ (¬ Nonempty (SelectedV7102Hom 1 y x)) := by
  have h := selectedV795NoFill A
  rw [selectedV795Recover] at h
  obtain ⟨u,v,l,k⟩ := h
  have e : u.2 = v.2 := Subsingleton.elim _ _
  refine ⟨selectedV7102Point A A u.1,selectedV7102Point A A v.1,?_,?_⟩
  · rintro ⟨w⟩
    obtain ⟨f,_⟩ := (selectedV7102Full A A u.1 v.1).2 w
    exact l ⟨(f,eqToHom e)⟩
  · rintro ⟨w⟩
    obtain ⟨f,_⟩ := (selectedV7102Full A A v.1 u.1).2 w
    exact k ⟨(f,eqToHom e.symm)⟩
end Evidence

theorem selectedV7102Incidence (r : SelectedV7102Root) (x y : SelectedV7102Fiber r)
    (h : ∀ s, selectedV7101Observe r.left r.right r.depth s x =
      selectedV7101Observe r.left r.right r.depth s y) :
    selectedV7102One r x = selectedV7102One r y :=
  congrArg (selectedV7102One r) (selectedV7101Joint _ _ _ x y h)

abbrev SelectedV7102Site (s : Site) (r : SelectedV7102Root) :=
  SelectedV7101Cell (selectedV7101Site r.left r.right s) r.depth

def selectedV7102Observe (s : Site) (x : SelectedV7102Word) :
    List (Σ r, SelectedV7102Site s r) :=
  x.map fun z => ⟨z.1,selectedV7101Observe z.1.left z.1.right z.1.depth s z.2⟩

theorem selectedV7102Joint (x y : SelectedV7102Word)
    (h : ∀ s, selectedV7102Observe s x = selectedV7102Observe s y) : x = y := by
  induction x generalizing y with
  | nil =>
    cases y with
    | nil => rfl
    | cons => have k := h (.face (.pentagon .north)); simp [selectedV7102Observe] at k
  | cons a x ih =>
    cases y with
    | nil => have k := h (.face (.pentagon .north)); simp [selectedV7102Observe] at k
    | cons b y =>
      obtain ⟨r,u⟩ := a
      obtain ⟨t,v⟩ := b
      have e : r = t := congrArg Sigma.fst (List.cons.inj (h (.face (.pentagon .north)))).1
      subst t
      have p : u = v := selectedV7101Joint r.left r.right r.depth u v
        (fun s => selectedV7102Inj (Z := SelectedV7102Site s) r (List.cons.inj (h s)).1)
      subst v
      exact congrArg (List.cons _) (ih y (fun s => (List.cons.inj (h s)).2))

theorem selectedV7102MatchIff (i : Nat) (x y : SelectedV7102Word) :
    selectedV7102Omega.face i true x = selectedV7102Omega.face i false y ↔
      ∀ s, selectedV7102Observe s (selectedV7102Omega.face i true x) =
        selectedV7102Observe s (selectedV7102Omega.face i false y) :=
  ⟨fun e s => congrArg (selectedV7102Observe s) e,selectedV7102Joint _ _⟩

-- Directed target mapping data. No nerve or localization is assumed.
section Transfer
variable (T : Nat → Y → Y → Type) (F : SelectedV7102Word → Y)
  (push : ∀ i x y, SelectedV7102Hom i x y → T i (F x) (F y))

theorem selectedV7102Reflect (i : Nat) (x y : SelectedV7102Word)
    (full : Function.Surjective (push i x y)) :
    Nonempty (T i (F x) (F y)) ↔ Nonempty (SelectedV7102Hom i x y) :=
  ⟨fun ⟨t⟩ => (full t).elim fun u _ => ⟨u⟩,Nonempty.map (push i x y)⟩

theorem selectedV7102Transfer (A B : SelectedV688Vertex a b)
    (U V : SelectedV685Global A.steps B.steps)
    (exact₁ : ∀ x y, Function.Bijective (push 1 x y)) :
    ∃ x y, Nonempty ((U ⟶ V) ≃ T 1 (F x) (F y)) := by
  obtain ⟨x,y,⟨e⟩⟩ := selectedV7102Five A B U V
  exact ⟨x,y,⟨e.trans (Equiv.ofBijective _ (exact₁ x y))⟩⟩

include push in
theorem selectedV7102ReverseBarrier (A : SelectedV688Vertex a b) (d : Nat)
    (rev : ∀ x y, Nonempty (T (d+1) (F x) (F y)) → Nonempty (T (d+1) (F y) (F x))) :
    ¬ ∀ x y, Nonempty (T (d+1) (F x) (F y)) → Nonempty (SelectedV7102Hom (d+1) x y) := by
  intro reflect
  obtain ⟨x,y,u,v⟩ := selectedV7102Directed A d
  exact v (reflect y x (rev x y (u.map (push _ x y))))
end Transfer

#print axioms selectedV7102Loop
#print axioms selectedV7102Height
#print axioms selectedV7102Three
#print axioms SelectedV7102Ops
#print axioms selectedV7102Part
#print axioms SelectedV7102Strict
#print axioms selectedV7102Pad
#print axioms selectedV7102PadStrict
#print axioms selectedV7102Sum
#print axioms selectedV7102Same
#print axioms selectedV7102Inj
#print axioms selectedV7102SumLaws
#print axioms selectedV7102Face
#print axioms selectedV7102Mul
#print axioms selectedV7102Horizontal
#print axioms selectedV7102Append
#print axioms selectedV7102PartEq
#print axioms selectedV7102HorizontalStrict
#print axioms SelectedV7102Stage
#print axioms selectedV7102Embed
#print axioms selectedV7102Injective
#print axioms selectedV7102Adjacent
#print axioms selectedV7102Cut
#print axioms selectedV7102Restore
#print axioms selectedV7102Cuts
#print axioms selectedV7102Stages
#print axioms selectedV7102Functor
#print axioms SelectedV7102Map
#print axioms selectedV7102Colimit
#print axioms SelectedV7102Root
#print axioms SelectedV7102Fiber
#print axioms SelectedV7102Word
#print axioms selectedV7102Local
#print axioms selectedV7102Omega
#print axioms selectedV7102Global
#print axioms selectedV7102Chain
#print axioms selectedV7102Across
#print axioms selectedV7102Roots
#print axioms selectedV7102Aligned
#print axioms selectedV7102Interchange
#print axioms selectedV7102One
#print axioms selectedV7102OneFace
#print axioms selectedV7102Pull
#print axioms SelectedV7102Hom
#print axioms selectedV7102Directed
#print axioms selectedV7102Point
#print axioms selectedV7102Witness
#print axioms selectedV7102Full
#print axioms selectedV7102Five
#print axioms selectedV7102Obstruction
#print axioms selectedV7102Incidence
#print axioms SelectedV7102Site
#print axioms selectedV7102Observe
#print axioms selectedV7102Joint
#print axioms selectedV7102MatchIff
#print axioms selectedV7102Reflect
#print axioms selectedV7102Transfer
#print axioms selectedV7102ReverseBarrier
end
end KUOS.Architecture.QiC60SharedEdgeV7102
