import KUOS.Architecture.QiC60PhaseClockV7_132

/-! Intrinsic tests, resilient storage, clock symmetries and reflection. Copyright Hidetoshi Itakura. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7133
open KUOS.Architecture.QiC60SharedEdgeV7132
open KUOS.Architecture.QiC60SharedEdgeV7131
open KUOS.Architecture.QiC60SharedEdgeV7130
open KUOS.Architecture.QiC60SharedEdgeV7129
open KUOS.Architecture.QiC60SharedEdgeV7128
open KUOS.Architecture.QiC60SharedEdgeV7127
open KUOS.Architecture.QiC60SharedEdgeV7126
open KUOS.Architecture.DependentOriginationEtaV135
open KUOS.Architecture.DependentOriginationEtaV138
open KUOS.Architecture.DependentOriginationEtaV139
open KUOS.Architecture.QiC60SharedEdgeV7125
open KUOS.Architecture.QiC60SharedEdgeV7124
open KUOS.Architecture.QiC60SharedEdgeV7123
open KUOS.Architecture.QiC60SharedEdgeV7118
open KUOS.Architecture.C60PoleExchange
open KUOS.Architecture.C60PolarDoubleCover
open KUOS.Architecture.C60PolarSemidirect
open KUOS.Architecture.WuxingCyclicPaths
open KUOS.Architecture.QiC60SharedEdgeV7117
open KUOS.Architecture.QiC60SharedEdgeV7116
open KUOS.Architecture.QiC60SharedEdgeV7115
open KUOS.Architecture.QiC60SharedEdgeV761
open KUOS.Architecture.QiC60SharedEdgeV7114
open KUOS.Architecture.QiC60SharedEdgeV7113
open KUOS.Architecture.QiC60SharedEdgeV7112
open KUOS.Architecture.QiC60SharedEdgeV7110
open KUOS.Architecture.QiC60SharedEdgeV7109
open KUOS.Architecture.QiC60SharedEdgeV764
open KUOS.Architecture.QiC60SharedEdgeV763
open KUOS.Architecture.QiC60SharedEdgeV754
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV676
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV666
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV672
open KUOS.Architecture.QiC60SharedEdgeV673
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV675
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section

local notation "P₅" => ZMod 5
local notation "H₆" => ZMod 6

local notation "M₈" => Option P₅




section Tests
variable {C : Type} [Category.{0} C] {X : C} (G : (X ⟶ X) → Prop)
abbrev SelectedV7133Fork := {p : (X ⟶ X) × (X ⟶ X) //
  G p.1 ∧ G p.2 ∧ SelectedV7125Apart p.1 p.2}

def SelectedV7133Test (w : List Bool) (i : SelectedV7133Fork G × ℕ) :=
  SelectedV7131Out i.1.val.1 i.1.val.2 (w.drop i.2)

theorem selectedV7133Tail (x y : List Bool)
    (h : ∀ n : ℕ, (x.drop n).head? = (y.drop n).head?) : x = y := by
  induction x generalizing y with
  | nil =>
    cases y with
    | nil => rfl
    | cons b y => exact False.elim (by have e := h 0; cases e)
  | cons a x ih =>
    cases y with
    | nil => exact False.elim (by have e := h 0; cases e)
    | cons b y =>
      have k : some a = some b := h 0
      rw [Option.some.inj k, ih y (fun n => h (n+1))]

theorem selectedV7133Lossless (i : SelectedV7133Fork G) :
    Function.Injective (SelectedV7133Test G) := by
  intro x y h
  apply selectedV7133Tail
  intro n
  have t := congrFun h (i,n)
  change SelectedV7131Out i.val.1 i.val.2 (x.drop n) =
    SelectedV7131Out i.val.1 i.val.2 (y.drop n) at t
  rwa [selectedV7131Detect _ _ i.property.2.2,selectedV7131Detect _ _ i.property.2.2] at t

theorem selectedV7133Universal (i : SelectedV7133Fork G) {T : Type}
    (q : List Bool → T) (onto : Function.Surjective q) :
    (∃! f : T → SelectedV7129Memory (SelectedV7133Test G),
      ∀ w, f (q w) = SelectedV7129Save (SelectedV7133Test G) w) ↔ Function.Injective q := by
  rw [selectedV7126Factor q onto]
  constructor
  · intro h x y e
    apply selectedV7133Lossless G i
    exact (selectedV7129Run _ x false).1.symm.trans
      ((congrArg (fun m : SelectedV7129Memory (SelectedV7133Test G) => m.val []) (h x y e)).trans
        (selectedV7129Run _ y false).1)
  · intro h x y e
    rw [h e]
end Tests
section Native



variable {D : Type} [Category.{0} D]
variable {E : Type} [Category.{0} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "S" => SelectedV675Space

open scoped Classical


theorem selectedV7133Native {r s : Rte} (f : Tri r s) :
    ∃ X : S f f, let G := fun u : X ⟶ X => selectedV763Genuine f f u
                 Nonempty (SelectedV7133Fork G) ∧ Function.Injective (SelectedV7133Test G) := by
  obtain ⟨X,u,v,hu,hv,bad,_⟩ := selectedV7131Native f
  let i : SelectedV7133Fork (fun a : X ⟶ X => selectedV763Genuine f f a) :=
    ⟨(u,v),hu,hv,bad⟩
  exact ⟨X,⟨i⟩,selectedV7133Lossless _ i⟩
end Native

local notation "Q₀" => SelectedV7132State
local notation "Pair₀" => H₆ × H₆

def SelectedV7133Encode : Q₀ → Pair₀
  | none => (0,0)
  | some (b,x) => (if b then 2 else 1,SelectedV7128Slot x)

def SelectedV7133Decode (p : Pair₀) : Q₀ :=
  if p.1 = 0 then none else some (decide (p.1 = 2),SelectedV7128Read p.2)

theorem selectedV7133Codec : ∀ x, SelectedV7133Decode (SelectedV7133Encode x) = x := by decide

def SelectedV7133Next (b : Bool) : Q₀ → Q₀
  | none => some (b,SelectedV7127Split (some 0) b)
  | some (a,x) => some (a,SelectedV7127Split x b)

def SelectedV7133Step (p : Pair₀) (b : Bool) :=
  SelectedV7133Encode (SelectedV7133Next b (SelectedV7133Decode p))

theorem selectedV7133Update (w : List Bool) (b : Bool) :
    SelectedV7133Step (SelectedV7133Encode (SelectedV7132Code w)) b =
      SelectedV7133Encode (SelectedV7132Code (w ++ [b])) := by
  unfold SelectedV7133Step
  rw [selectedV7133Codec]
  cases w with
  | nil => rfl
  | cons a l =>
    have e : SelectedV7132Six ((a :: l) ++ [b]) =
        SelectedV7127Split (SelectedV7132Six (a :: l)) b := by
      unfold SelectedV7132Six
      rw [List.foldl_append]
      rfl
    unfold SelectedV7132Code
    rw [e]
    rfl

def SelectedV7133Store (t : Triangle) (i : Fin 3) (x : Q₀) : SelectedV7129Bank :=
  fun s => if s = t then (SelectedV7133Encode x).1 else
    if s = SelectedV7132Peer t i then (SelectedV7133Encode x).2 else 0

theorem selectedV7133Physical (t : Triangle) (i : Fin 3) (x : Q₀) :
    let s := SelectedV7132Peer t i
    let m := SelectedV7133Store t i x
    tailFace (SelectedV7132Port t i) = .hexagon t ∧
    headFace (SelectedV7132Port t i) = .hexagon s ∧
    SelectedV7133Decode (m t,m s) = x := by
  obtain ⟨a,b,c⟩ := selectedV7132Ports.1 t i
  refine ⟨a,b,?_⟩
  simp only [SelectedV7133Store,↓reduceIte,if_neg c]
  exact selectedV7133Codec x

theorem selectedV7133Loss (f : Q₀ → H₆) : ¬ Function.Injective f := by
  intro h
  have k := Fintype.card_le_of_injective f h
  rw [selectedV7132Size.1,show Fintype.card H₆ = 6 by decide] at k
  omega

-- The third symbol is the sum of the first two. The erased position is known.
def SelectedV7133Strip (x : Q₀) (i : Fin 3) : H₆ :=
  let p := SelectedV7133Encode x
  if i = 0 then p.1 else if i = 1 then p.2 else p.1 + p.2

def SelectedV7133Patch (r : Fin 3 → H₆) (e : Fin 3) : Q₀ :=
  SelectedV7133Decode (if e = 0 then (r 2 - r 1,r 1)
    else if e = 1 then (r 0,r 2 - r 0) else (r 0,r 1))

theorem selectedV7133Restore : ∀ x e (d : H₆),
    SelectedV7133Patch (fun j => if j = e then d else SelectedV7133Strip x j) e = x := by
  decide

section Copies
-- Whole two-face replicas. Unknown errors may occur at any set of at most f replicas.
def SelectedV7133Possible {n : ℕ} (r : Fin n → Q₀) (f : ℕ) (x : Q₀) :=
  ∃ B : Finset (Fin n), B.card ≤ f ∧ ∀ i, i ∉ B → r i = x

theorem selectedV7133Threshold (n f : ℕ) :
    (∀ (r : Fin n → Q₀) x y, SelectedV7133Possible r f x →
      SelectedV7133Possible r f y → x = y) ↔ 2*f < n := by
  constructor
  · intro h
    by_contra bad
    let B := Finset.univ.filter (fun i : Fin n => i.val < f)
    let D := Finset.univ.filter (fun i : Fin n => f ≤ i.val)
    have small (S : Finset (Fin n)) (g : Fin n → ℕ) (inj : Function.Injective g)
        (bound : ∀ i ∈ S, g i < f) : S.card ≤ f := by
      rw [← Finset.card_image_of_injective S inj]
      apply le_trans (Finset.card_le_card (show S.image g ⊆ Finset.range f from ?_))
      · exact (Finset.card_range f).le
      · intro j hj
        obtain ⟨i,hi,rfl⟩ := Finset.mem_image.mp hj
        exact Finset.mem_range.mpr (bound i hi)
    have b : B.card ≤ f := small B Fin.val Fin.val_injective
      (fun i hi => (Finset.mem_filter.mp hi).2)
    have d : D.card ≤ f := by
      apply small D (fun i => n - 1 - i.val)
      · intro i j e
        apply Fin.ext
        dsimp at e
        omega
      · intro i hi
        have k := (Finset.mem_filter.mp hi).2
        omega
    let r : Fin n → Q₀ := fun i => if i.val < f then none else some (true,none)
    have a : SelectedV7133Possible r f none := by
      refine ⟨D,d,?_⟩
      intro i hi
      simp [D] at hi
      exact if_pos hi
    have z : SelectedV7133Possible r f (some (true,none)) := by
      refine ⟨B,b,?_⟩
      intro i hi
      exact if_neg (fun e => hi (Finset.mem_filter.mpr ⟨Finset.mem_univ _,e⟩))
    cases h r _ _ a z
  · rintro k r x y ⟨B,b,p⟩ ⟨D,d,q⟩
    by_contra ne
    have sub : Finset.univ ⊆ B ∪ D := by
      intro i _
      by_cases e : i ∈ B
      · exact Finset.mem_union_left _ e
      · exact Finset.mem_union_right _ (by
          by_contra t
          exact ne ((p i e).symm.trans (q i t)))
    have j := (Finset.card_le_card sub).trans (Finset.card_union_le B D)
    rw [Finset.card_univ,Fintype.card_fin] at j
    omega
end Copies

section Route
variable (live goal : Triangle → Bool)

def SelectedV7133Near (t : Triangle) :=
  [SelectedV7132Peer t 0,SelectedV7132Peer t 1,SelectedV7132Peer t 2]

def SelectedV7133Route : ℕ → Triangle → Option (List Triangle)
  | 0,t => if live t && goal t then some [t] else none
  | n+1,t =>
    if live t then
      if goal t then some [t] else
        let next := SelectedV7133Route n
        match SelectedV7130Pick (fun s => (next s).isSome) (SelectedV7133Near t) with
        | none => none
        | some s => (next s).map (t :: ·)
    else none

def SelectedV7133Path : ℕ → Triangle → List Triangle → Prop
  | 0,t,l => live t = true ∧ goal t = true ∧ l = [t]
  | n+1,t,l => live t = true ∧ ((goal t = true ∧ l = [t]) ∨
    ∃ i : Fin 3, ∃ r, l = t :: r ∧ SelectedV7133Path n (SelectedV7132Peer t i) r)

theorem selectedV7133Near (t s : Triangle) :
    s ∈ SelectedV7133Near t ↔ ∃ i, SelectedV7132Peer t i = s := by
  revert t s
  decide

theorem selectedV7133Route (n : ℕ) (t : Triangle) :
    (∀ l, SelectedV7133Route live goal n t = some l → SelectedV7133Path live goal n t l) ∧
    (SelectedV7133Route live goal n t = none → ∀ l, ¬ SelectedV7133Path live goal n t l) := by
  induction n generalizing t with
  | zero =>
    cases h : live t <;> cases e : goal t <;>
      simp [SelectedV7133Route,SelectedV7133Path,h,e,eq_comm]
  | succ n ih =>
    cases h : live t with
    | false => simp [SelectedV7133Route,SelectedV7133Path,h]
    | true =>
      cases g : goal t with
      | true => simp [SelectedV7133Route,SelectedV7133Path,h,g,eq_comm]
      | false =>
        let next := SelectedV7133Route live goal n
        let ok := fun s => (next s).isSome
        have rule := selectedV7130PickLaw ok (SelectedV7133Near t)
        rw [SelectedV7133Route,if_pos h,if_neg (by simp [g])]
        dsimp only
        cases k : SelectedV7130Pick ok (SelectedV7133Near t) with
        | none =>
          refine ⟨?_,?_⟩
          · intro l e
            cases e
          rintro _ l hl
          rw [SelectedV7133Path] at hl
          rcases hl.2 with ⟨a,_⟩|⟨i,r,_,p⟩
          · rw [g] at a
            contradiction
          · have b := rule.2.mp k _ ((selectedV7133Near t _).mpr ⟨i,rfl⟩)
            have a : next (SelectedV7132Peer t i) = none := by
              unfold ok at b
              cases v : next (SelectedV7132Peer t i) with
              | none => rfl
              | some l => rw [v] at b; cases b
            exact (ih _).2 a r p
        | some s =>
          obtain ⟨mem,b⟩ := rule.1 s k
          obtain ⟨i,ei⟩ := (selectedV7133Near t s).mp mem
          obtain ⟨r,er⟩ : ∃ r, next s = some r := Option.isSome_iff_exists.mp b
          change (∀ l, (next s).map (t :: ·) = some l → _) ∧
            ((next s).map (t :: ·) = none → _)
          rw [er]
          refine ⟨?_,fun e => by cases e⟩
          intro l e
          have el : t :: r = l := Option.some.inj e
          rw [SelectedV7133Path]
          refine ⟨h,Or.inr ⟨i,r,el.symm,?_⟩⟩
          rw [ei]
          exact (ih s).1 r er
end Route

section Orbits
-- Relabelling criterion for a full traversal of either incidence graph.
theorem selectedV7133Orbit {I A : Type} (R : A → A → Prop) (x y : I ≃ A)
    (σ : Equiv.Perm I) :
    (∃ g : Equiv.Perm A, (∀ a b, R (g a) (g b) ↔ R a b) ∧
      ∀ i, g (x i) = y (σ i)) ↔ ∀ i j, R (y (σ i)) (y (σ j)) ↔ R (x i) (x j) := by
  constructor
  · rintro ⟨g,auto,e⟩ i j
    rw [← e,← e,auto]
  · intro h
    refine ⟨x.symm.trans (σ.trans y),?_,fun i => by simp⟩
    intro a b
    simpa only [Equiv.trans_apply,Equiv.apply_symm_apply] using h (x.symm a) (x.symm b)

abbrev SelectedV7133Adj (a b : Dart) := ∃ e : Edge,
  edgeEndpoints e = (a,b) ∨ edgeEndpoints e = (b,a)

abbrev SelectedV7133Hit (i : Fin 60) := i = 0 ∨ i = 11 ∨ i = 25

theorem selectedV7133Clock : ∀ i, SelectedV7133Adj (SelectedV7132Dart i)
    (SelectedV7132Dart (i+1)) ↔ SelectedV7133Hit i := by decide

def SelectedV7133Index (s : Fin 60) (rev : Bool) (i : Fin 60) :=
  if rev then s-i else s+i

theorem selectedV7133Rigid (s : Fin 60) (rev : Bool)
    (g : Equiv.Perm Dart) (pres : ∀ a b, SelectedV7133Adj a b → SelectedV7133Adj (g a) (g b))
    (eq : ∀ i, g (SelectedV7132Dart i) = SelectedV7132Dart (SelectedV7133Index s rev i)) :
    s = 0 ∧ rev = false ∧ ∀ a, g a = a := by
  have aux (i : Fin 60) (hi : SelectedV7133Hit i) :
      SelectedV7133Hit (if rev then s-(i+1) else s+i) := by
    have h := pres _ _ ((selectedV7133Clock i).mpr hi)
    rw [eq,eq] at h
    apply (selectedV7133Clock _).mp
    cases rev with
    | false =>
      simpa only [SelectedV7133Index,Bool.false_eq_true,↓reduceIte,add_assoc] using h
    | true =>
      have k : s - (i+1) + 1 = s-i := by rw [← sub_sub,sub_add_cancel]
      simp only [SelectedV7133Index,↓reduceIte,k] at h ⊢
      obtain ⟨e,h|h⟩ := h
      · exact ⟨e,Or.inr h⟩
      · exact ⟨e,Or.inl h⟩
  have test : ∀ a : Fin 60, ∀ b : Bool,
      SelectedV7133Hit (if b then a-(0+1) else a+0) →
      SelectedV7133Hit (if b then a-(11+1) else a+11) →
      SelectedV7133Hit (if b then a-(25+1) else a+25) → a = 0 ∧ b = false := by decide
  obtain ⟨rfl,rfl⟩ := test s rev (aux 0 (by decide)) (aux 11 (by decide)) (aux 25 (by decide))
  refine ⟨rfl,rfl,?_⟩
  intro a
  obtain ⟨i,rfl⟩ := selectedV7132Sixty.2 a
  simpa [SelectedV7133Index] using eq i
end Orbits

section Reflection
universe a b c d
variable {A : Type a} [Category.{b} A] {B : Type c} [Category.{d} B]
  (F : A ⥤ B) {X : A} (p q : X ⟶ X)

def SelectedV7133Fill {K : Type*} [Category K] {Y : K} (u v : Y ⟶ Y) :=
  ∃ (Z : K) (i j : Y ⟶ Z), u ≫ i = v ≫ j

def SelectedV7133Keep :=
  (p ≠ q → F.map p ≠ F.map q) ∧
  (¬ SelectedV7133Fill p q → ¬ SelectedV7133Fill (F.map p) (F.map q)) ∧
  (¬ IsIso p → ¬ IsIso (F.map p))

theorem selectedV7133Criterion : SelectedV7133Keep F p q ↔
    (F.map p = F.map q → p = q) ∧
    (∀ (Z : B) (i j : F.obj X ⟶ Z), F.map p ≫ i = F.map q ≫ j →
      ∃ (Y : A) (k l : X ⟶ Y), p ≫ k = q ≫ l) ∧
    (∀ r : F.obj X ⟶ F.obj X, F.map p ≫ r = 𝟙 _ → r ≫ F.map p = 𝟙 _ →
      ∃ s : X ⟶ X, F.map s = r ∧ p ≫ s = 𝟙 _ ∧ s ≫ p = 𝟙 _) := by
  classical
  constructor
  · rintro ⟨eq,fill,iso⟩
    refine ⟨fun h => Classical.byContradiction fun k => eq k h,?_,?_⟩
    · intro Z i j h
      by_contra k
      exact fill k ⟨Z,i,j,h⟩
    · intro r hr hr₂
      have a : IsIso p := by
        by_contra k
        exact iso k ⟨⟨r,hr,hr₂⟩⟩
      refine ⟨inv p,?_,IsIso.hom_inv_id _,IsIso.inv_hom_id _⟩
      apply (cancel_epi (F.map p)).mp
      rw [← F.map_comp,IsIso.hom_inv_id,F.map_id,hr]
  · rintro ⟨eq,fill,iso⟩
    refine ⟨fun h k => h (eq k),?_,?_⟩
    · rintro h ⟨Z,i,j,k⟩
      exact h (fill Z i j k)
    · intro h k
      obtain ⟨s,_,a,b⟩ := iso (inv (F.map p)) (IsIso.hom_inv_id _) (IsIso.inv_hom_id _)
      exact h ⟨⟨s,a,b⟩⟩

theorem selectedV7133Equivalence [F.IsEquivalence] : SelectedV7133Keep F p q := by
  apply (selectedV7133Criterion F p q).mpr
  refine ⟨fun h => F.map_injective h,?_,?_⟩
  · intro Z i j e
    let t := (F.objObjPreimageIso Z).inv
    refine ⟨F.objPreimage Z,F.preimage (i ≫ t),F.preimage (j ≫ t),?_⟩
    apply F.map_injective
    rw [F.map_comp,F.map_comp,F.map_preimage,F.map_preimage,← Category.assoc,e,Category.assoc]
  · intro r a b
    refine ⟨F.preimage r,F.map_preimage _,?_,?_⟩
    · apply F.map_injective
      rw [F.map_comp,F.map_preimage,F.map_id,a]
    · apply F.map_injective
      rw [F.map_comp,F.map_preimage,F.map_id,b]
end Reflection

theorem selectedV7133Apart {C : Type} [Category.{0} C] {X : C} (u v : X ⟶ X) :
    SelectedV7125Apart u v ↔ ¬ SelectedV7133Fill u v := by
  constructor
  · rintro h ⟨Y,i,j,e⟩
    exact h ⟨Y,_,⟨i,rfl⟩,⟨j,e.symm⟩⟩
  · rintro h ⟨Y,_,⟨i,rfl⟩,⟨j,e⟩⟩
    exact h ⟨Y,i,j,e.symm⟩

section Stack

open CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV22 (LocalAndEssential)
open KUOS.Architecture.DependentOriginationEtaV49 (NativeCocont)
open KUOS.Architecture.DependentOriginationEtaV116 (StackObjects)
open KUOS.Architecture.DependentOriginationEtaV118 (stackGen stackDReverse directedObject)
open KUOS.Architecture.DependentOriginationEtaV125 (constructed arbitrarySite)
set_option backward.isDefEq.respectTransparency false
universe w
variable {C : Type} [Category.{0} C] {X : C} (u v : X ⟶ X)
local notation "Tr₀" => SelectedV7129Trace u v
local notation "J₀" => SelectedV7129Site Tr₀
variable (E : Type w) [Bicategory.{0,0} E]


local notation "T₀" => SelectedV7130Stack Tr₀

theorem selectedV7133Stack (R : Pseudofunctor (StackObjects J₀) E) (h : NativeCocont R)
    (X' : T₀ ⟶ T₀) (p q : X' ⟶ X') :
    (directedObject J₀ (constructed J₀) E ⟨R,h⟩).val.obj (SelectedV7130System Tr₀) =
      R.obj T₀ ∧
    (let F := R.mapFunctor T₀ T₀
     SelectedV7133Keep F p q ↔
      (F.map p = F.map q → p = q) ∧
      (∀ Z (i j : F.obj X' ⟶ Z), F.map p ≫ i = F.map q ≫ j → SelectedV7133Fill p q) ∧
      (∀ r : F.obj X' ⟶ F.obj X', F.map p ≫ r = 𝟙 _ → r ≫ F.map p = 𝟙 _ →
        ∃ s : X' ⟶ X', F.map s = r ∧ p ≫ s = 𝟙 _ ∧ s ≫ p = 𝟙 _)) :=
  ⟨selectedV7132Evaluate u v E R h,selectedV7133Criterion _ p q⟩
end Stack

#print axioms SelectedV7133Fork
#print axioms SelectedV7133Test
#print axioms selectedV7133Tail
#print axioms selectedV7133Lossless
#print axioms selectedV7133Universal
#print axioms selectedV7133Native
#print axioms SelectedV7133Encode
#print axioms SelectedV7133Decode
#print axioms selectedV7133Codec
#print axioms SelectedV7133Next
#print axioms SelectedV7133Step
#print axioms selectedV7133Update
#print axioms SelectedV7133Store
#print axioms selectedV7133Physical
#print axioms selectedV7133Loss
#print axioms SelectedV7133Strip
#print axioms SelectedV7133Patch
#print axioms selectedV7133Restore
#print axioms SelectedV7133Possible
#print axioms selectedV7133Threshold
#print axioms SelectedV7133Near
#print axioms SelectedV7133Route
#print axioms SelectedV7133Path
#print axioms selectedV7133Near
#print axioms selectedV7133Route
#print axioms selectedV7133Orbit
#print axioms SelectedV7133Adj
#print axioms SelectedV7133Hit
#print axioms selectedV7133Clock
#print axioms SelectedV7133Index
#print axioms selectedV7133Rigid
#print axioms SelectedV7133Fill
#print axioms SelectedV7133Keep
#print axioms selectedV7133Criterion
#print axioms selectedV7133Equivalence
#print axioms selectedV7133Apart
#print axioms selectedV7133Stack

end
end KUOS.Architecture.QiC60SharedEdgeV7133
