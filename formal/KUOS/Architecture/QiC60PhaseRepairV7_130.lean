import KUOS.Architecture.QiC60PhaseSitesV7_129

/-! Reachable memory, repair and word-valued stacks. Copyright Hidetoshi Itakura. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7130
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

section Capacity
variable {B : Type} (out : List Bool → B)

theorem selectedV7130Finite :
    Finite (SelectedV7129Memory out) ↔
      ∃ (T : Type) (_ : Finite T) (q : List Bool → T) (next : T → Bool → T) (read : T → B),
        Function.Surjective q ∧ (∀ w b, q (w ++ [b]) = next (q w) b) ∧
        ∀ w, read (q w) = out w := by
  constructor
  · intro h
    refine ⟨_,h,SelectedV7129Save out,SelectedV7129Advance out,fun x => x.val [],
      ?_,fun w b => (selectedV7129Run out w b).2.symm,fun w => (selectedV7129Run out w false).1⟩
    rintro ⟨_,w,rfl⟩
    exact ⟨w,rfl⟩
  · rintro ⟨T,fin,q,next,read,onto,run,ok⟩
    letI : Finite T := fin
    obtain ⟨f,h,_⟩ := selectedV7129Minimal out q next read onto run ok
    exact Finite.of_surjective f (selectedV7129Onto out q f h)

theorem selectedV7130Capacity [Fintype (SelectedV7129Memory out)] (k : ℕ) :
    Nonempty (SelectedV7129Memory out ↪ (Fin k → H₆)) ↔
      Fintype.card (SelectedV7129Memory out) ≤ 6^k := by
  rw [Function.Embedding.nonempty_iff_card_le]
  have h : Fintype.card H₆ = 6 := by decide
  rw [Fintype.card_fun,Fintype.card_fin,h]

theorem selectedV7130Bank [Fintype (SelectedV7129Memory out)] :
    Nonempty (SelectedV7129Memory out ↪ SelectedV7129Bank) ↔
      Fintype.card (SelectedV7129Memory out) ≤ 6^20 := by
  rw [Function.Embedding.nonempty_iff_card_le]
  have h : Fintype.card Triangle = 20 := by decide
  have e : Fintype.card H₆ = 6 := by decide
  unfold SelectedV7129Bank
  rw [Fintype.card_fun,h,e]

theorem selectedV7130Least [Fintype (SelectedV7129Memory out)] (k : ℕ) :
    (Nonempty (SelectedV7129Memory out ↪ (Fin k → H₆)) ∧
      ∀ j < k, ¬ Nonempty (SelectedV7129Memory out ↪ (Fin j → H₆))) ↔
    Fintype.card (SelectedV7129Memory out) ≤ 6^k ∧
      ∀ j < k, 6^j < Fintype.card (SelectedV7129Memory out) := by
  simp only [selectedV7130Capacity,not_le]
end Capacity

section Output
variable {C : Type} [Category.{0} C] {X : C} (u v : X ⟶ X)
    (F : C ⥤ SingleObj (Multiplicative P₅)) (p : Vertex) (o : P₅)

def SelectedV7130Dart (w : List Bool) :=
  selectedV7123Pent p (o + selectedV7126Read u v F w)

theorem selectedV7130Memory (hu : F.map u = Multiplicative.ofAdd (1 : P₅))
    (hv : F.map v = Multiplicative.ofAdd (2 : P₅)) :
    ∃! e : P₅ ≃ SelectedV7129Memory (SelectedV7130Dart u v F p o),
      ∀ w, e (selectedV7126Read u v F w) =
        SelectedV7129Save (SelectedV7130Dart u v F p o) w := by
  let d := SelectedV7130Dart u v F p o
  have c : SelectedV7125Complete (1 : P₅) 2 := selectedV7125Generator _ _ (by decide)
  have sur : Function.Surjective (selectedV7126Read u v F) :=
    (selectedV7125Histories u v 1 2 F hu hv).mp c
  apply selectedV7126Equiv _ sur (SelectedV7129Save d)
  · rintro ⟨_,w,rfl⟩
    exact ⟨w,rfl⟩
  · intro x y
    constructor
    · intro h
      apply Subtype.ext
      funext z
      change d (x ++ z) = d (y ++ z)
      unfold d SelectedV7130Dart
      rw [selectedV7126Compose,selectedV7126Compose,h]
    · intro h
      have e : d x = d y := (selectedV7129Run d x false).1.symm.trans
        ((congrArg (fun m : SelectedV7129Memory d => m.val []) h).trans
          (selectedV7129Run d y false).1)
      exact add_left_cancel (selectedV7123Distinct.1 p (o+selectedV7126Read u v F x)
        (o+selectedV7126Read u v F y) e)

theorem selectedV7130Unbounded (h : Function.Injective (selectedV7114History u v)) :
    ¬ Finite (SelectedV7129Memory (selectedV7114History u v)) := by
  intro fin
  letI : Finite (SelectedV7129Memory (selectedV7114History u v)) := fin
  letI := Fintype.ofFinite (SelectedV7129Memory (selectedV7114History u v))
  exact selectedV7127Infinite u v (SelectedV7129Save _) h
    ⟨fun m => m.val [],fun w => (selectedV7129Run _ w false).1⟩
end Output

-- Walk from the initial to the terminal dart and then to the next edge.
def SelectedV7130End (p : Vertex) (x : P₅ × Bool) :=
  let e := edgeEndpoints (.around ⟨p,ringSlot x.1⟩)
  if x.2 then e.2 else e.1

abbrev SelectedV7130Walk (p : Vertex) (x y : P₅ × Bool) :=
  y.2 = !x.2 ∧ (if x.2 then SelectedV7130End p x = SelectedV7130End p y
    else ringSlot x.1 = ringSlot y.1)

theorem selectedV7130StemLocal : ∀ p x y, SelectedV7130Walk p x y ↔
    y = SelectedV7128Stem x := by decide

theorem selectedV7130Stem (p : Vertex) (f : P₅ × Bool → P₅ × Bool) :
    (∀ x, SelectedV7130Walk p x (f x)) ↔
      (∀ x, (f x).2 = !x.2) ∧ (∀ i, (f (i,false)).1 = i) ∧
      (∀ x, (f (f x)).1 = x.1+1) := by
  rw [← selectedV7129Stem,funext_iff]
  exact forall_congr' (fun x => selectedV7130StemLocal p x (f x))

-- Migrate only dirty slots. A clean slot keeps its previous value.
def SelectedV7130Refresh (old goal : SelectedV7129Bank) (t : Triangle) :=
  if SelectedV7129Load old t = SelectedV7129Load goal t then old t
  else SelectedV7128Slot (SelectedV7129Load goal t)

theorem selectedV7130RefreshLaw (old goal : SelectedV7129Bank) :
    SelectedV7130Refresh old goal = goal := by
  funext t
  unfold SelectedV7130Refresh
  split
  · rename_i h
    exact (selectedV7129Restore old t).symm.trans
      ((congrArg SelectedV7128Slot h).trans (selectedV7129Restore goal t))
  · exact selectedV7129Restore goal t

def SelectedV7130Route (r : Equiv.Perm Triangle) (x : SelectedV7129Bank) :
    SelectedV7129Bank := fun t => x (r.symm t)

theorem selectedV7130Reread (r : Equiv.Perm Triangle) (x : SelectedV7129Bank)
    (t : Triangle) :
    SelectedV7129Load (SelectedV7130Route r x) (r t) = SelectedV7129Load x t := by
  simp only [SelectedV7129Load,SelectedV7130Route,Equiv.symm_apply_apply]

def SelectedV7130Cycle (x : SelectedV7129Bank) (l : List (Triangle × Bool)) :=
  l.foldl SelectedV7129Event x

theorem selectedV7130Autoclear (x y : SelectedV7129Bank)
    (h : ∀ t, x t = y t ∨ (x t = 0 ∧ y t = 3) ∨ (x t = 3 ∧ y t = 0))
    (l : List (Triangle × Bool)) :
    SelectedV7130Cycle x l = SelectedV7130Cycle y l ↔
      ∀ t, x t ≠ y t → ∃ a ∈ l, t = a.1 := by
  rw [funext_iff]
  apply forall_congr'
  intro t
  exact (selectedV7129Forget x y l (fun i => (selectedV7128Erase _ _).mpr (h i)) t).trans
    (by tauto)

theorem selectedV7130One :
    Nonempty (P₅ ↪ (Fin 1 → H₆)) ∧ ¬ Nonempty (P₅ ↪ (Fin 0 → H₆)) := by
  rw [Function.Embedding.nonempty_iff_card_le,Function.Embedding.nonempty_iff_card_le]
  decide

-- Probe local candidates in the supplied order. No global order of faces is assumed.
def SelectedV7130Pick (ready : Triangle → Bool) : List Triangle → Option Triangle
  | [] => none
  | i :: l => if ready i then some i else SelectedV7130Pick ready l

theorem selectedV7130PickLaw (ready : Triangle → Bool) (l : List Triangle) :
    (∀ i, SelectedV7130Pick ready l = some i → i ∈ l ∧ ready i = true) ∧
    (SelectedV7130Pick ready l = none ↔ ∀ i ∈ l, ready i = false) := by
  induction l with
  | nil => simp [SelectedV7130Pick]
  | cons j l ih =>
    cases e : ready j with
    | true => simp [SelectedV7130Pick,e]
    | false =>
      refine ⟨?_,?_⟩
      · intro i h
        simp only [SelectedV7130Pick,e,Bool.false_eq_true,↓reduceIte] at h
        exact ⟨List.mem_cons_of_mem _ (ih.1 i h).1,(ih.1 i h).2⟩
      · simp [SelectedV7130Pick,e,ih.2]

def SelectedV7130Move (ready : Triangle → Bool) (l : List Triangle)
    (src : Triangle) (x : SelectedV7129Bank) :=
  match SelectedV7130Pick ready l with
  | none => x
  | some dst => SelectedV7130Route (Equiv.swap src dst) x

theorem selectedV7130MoveLaw (ready : Triangle → Bool) (l : List Triangle)
    (src : Triangle) (x : SelectedV7129Bank) (h : ∃ i ∈ l, ready i = true) :
    ∃ dst ∈ l, ready dst = true ∧
      SelectedV7129Load (SelectedV7130Move ready l src x) dst = SelectedV7129Load x src := by
  obtain ⟨i,hi,ok⟩ := h
  unfold SelectedV7130Move
  cases e : SelectedV7130Pick ready l with
  | none =>
    have bad := (selectedV7130PickLaw ready l).2.mp e i hi
    rw [ok] at bad
    contradiction
  | some j =>
    obtain ⟨hj,hj'⟩ := (selectedV7130PickLaw ready l).1 j e
    refine ⟨j,hj,hj',?_⟩
    simpa only [Equiv.swap_apply_left] using selectedV7130Reread (Equiv.swap src j) x src

section Repair
def SelectedV7130Vote (a b c : H₆) := if a = b then a else c

abbrev SelectedV7130Good (a b c d : H₆) :=
  (a = d ∧ b = d) ∨ (a = d ∧ c = d) ∨ (b = d ∧ c = d)

theorem selectedV7130Majority : ∀ a b c d, SelectedV7130Good a b c d →
    SelectedV7130Vote a b c = d := by decide

variable (stamp live : ℕ → Triangle → ℕ) (a b c : ℕ → SelectedV7129Bank)

def SelectedV7130Commit (n : ℕ) (old : SelectedV7129Bank) : SelectedV7129Bank :=
  fun i => if stamp n i = live n i then SelectedV7130Vote (a n i) (b n i) (c n i)
    else old i

theorem selectedV7130Converge (s : ℕ → SelectedV7129Bank) (target : SelectedV7129Bank)
    (N : ℕ) (step : ∀ n, s (n+1) = SelectedV7130Commit stamp live a b c n (s n))
    (safe : ∀ n ≥ N, ∀ i, stamp n i = live n i →
      SelectedV7130Good (a n i) (b n i) (c n i) (target i))
    (fair : ∀ i, ∃ n ≥ N, stamp n i = live n i) :
    ∃ M, ∀ n ≥ M, s n = target ∧ SelectedV7129Load (s n) = SelectedV7129Load target := by
  choose t bound hit using fair
  refine ⟨Finset.univ.sup (fun i => t i + 1),?_⟩
  intro n hn
  suffices e : s n = target by exact ⟨e,congrArg SelectedV7129Load e⟩
  funext i
  have ht : t i + 1 ≤ n :=
    le_trans (Finset.le_sup (f := fun j => t j + 1) (Finset.mem_univ i)) hn
  clear hn
  induction n, ht using Nat.le_induction with
  | base =>
    rw [step]
    unfold SelectedV7130Commit
    rw [if_pos (hit i)]
    exact selectedV7130Majority _ _ _ _ (safe _ (bound i) i (hit i))
  | succ n h ih =>
    rw [step]
    unfold SelectedV7130Commit
    split
    · rename_i eq
      exact selectedV7130Majority _ _ _ _ (safe n ((bound i).trans (Nat.le_of_succ_le h)) i eq)
    · exact ih
end Repair

section Stack
open Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV116 (StackObjects)
open KUOS.Architecture.DependentOriginationEtaV125 (universalHom constructed)
open KUOS.Architecture.DependentOriginationEtaV126 (observe localAgreement observedKernel)
local notation "W₀" => (FreeMonoid Bool)ᵐᵒᵖ
set_option backward.isDefEq.respectTransparency false

def SelectedV7130Sections (A : Type) : (Set A)ᵒᵖ ⥤ Cat.{0,0} where
  obj U := Cat.of (SingleObj (U.unop → W₀))
  map {U V} f := (SingleObj.mapHom (U.unop → W₀) (V.unop → W₀) {
    toFun := fun p x => p ⟨x.val,leOfHom f.unop x.property⟩
    map_one' := rfl
    map_mul' := fun _ _ => rfl }).toCatHom
  map_id _ := by rfl
  map_comp _ _ := by rfl

def SelectedV7130System (A : Type) := (SelectedV7130Sections A).toPseudofunctor'

def SelectedV7130Stack (A : Type) : StackObjects (SelectedV7129Site A) :=
  (constructed (SelectedV7129Site A)).out (SelectedV7130System A)

variable {A : Type}
abbrev SelectedV7130Star (U : Set A) := SingleObj.star (U → W₀)
def SelectedV7130Word (U : Set A) (w : List Bool) :
    SelectedV7130Star U ⟶ SelectedV7130Star U :=
  (fun _ : U => (SelectedV7128Arrow w : W₀))

def SelectedV7130Eta (U : Set A) :=
  observe (SelectedV7129Site A) (SelectedV7130System A) U

theorem selectedV7130Empty (l r : List Bool) :
    SelectedV7130Word (∅ : Set A) l = SelectedV7130Word (∅ : Set A) r := by
  change (fun _ : (∅ : Set A) => (SelectedV7128Arrow l : W₀)) =
    (fun _ => (SelectedV7128Arrow r : W₀))
  exact funext fun x => False.elim x.property

theorem selectedV7130Cover (w : A) (Q : Sieve (Over.mk (𝟙 ({w} : Set A))))
    (h : Q ∈ (SelectedV7129Site A).over {w} _) : Q (𝟙 _) := by
  let Y := Over.mk (𝟙 ({w} : Set A))
  have e : (Sieve.overEquiv Y Q) (𝟙 ({w} : Set A)) := h w (𝟙 _)
  have t : ((Sieve.overEquiv Y).symm (Sieve.overEquiv Y Q)) (𝟙 Y) := e
  rw [Equiv.symm_apply_apply] at t
  exact t

theorem selectedV7130AtId {D : Type} [Category.{0} D] {P : Dᵒᵖ ⥤ Type}
    {Y : D} {x y : P.obj (op Y)} (h : Presheaf.equalizerSieve (F := P) x y (𝟙 Y)) :
    x = y := by
  change P.map (𝟙 Y).op x = P.map (𝟙 Y).op y at h
  rw [op_id,Functor.map_id] at h
  exact h

theorem selectedV7130Faithful (w : A) (l r : List Bool) :
    (SelectedV7130Eta ({w} : Set A)).map (SelectedV7130Word {w} l) =
      (SelectedV7130Eta ({w} : Set A)).map (SelectedV7130Word {w} r) ↔ l = r := by
  constructor
  · intro h
    have eq := (observedKernel (SelectedV7129Site A) (SelectedV7130System A)
      {w} (SelectedV7130Word {w} l) (SelectedV7130Word {w} r)).mp h
    unfold localAgreement at eq
    have k := selectedV7130AtId (selectedV7130Cover w _ eq)
    change (fun _ : ({w} : Set A) => (SelectedV7128Arrow l : W₀)) =
      (fun _ => (SelectedV7128Arrow r : W₀)) at k
    exact congrArg (fun a : W₀ => FreeMonoid.toList (MulOpposite.unop a))
      (congrFun k ⟨w,rfl⟩)
  · rintro rfl
    rfl

theorem selectedV7130Order (w : A) :
    let F := SelectedV7130Eta ({w} : Set A)
    let a := SelectedV7130Word ({w} : Set A) [false]
    let b := SelectedV7130Word ({w} : Set A) [true]
    F.map a ≫ F.map b ≠ F.map b ≫ F.map a := by
  intro F a b
  rw [← Functor.map_comp,← Functor.map_comp]
  exact fun h => Bool.false_ne_true (List.cons.inj
    ((selectedV7130Faithful w [false,true] [true,false]).mp h)).1

variable {C : Type} [Category.{0} C] {X : C} (u v : X ⟶ X)
def SelectedV7130Universal (Z : StackObjects (SelectedV7129Site (SelectedV7129Trace u v))) :=
  universalHom (SelectedV7129Site (SelectedV7129Trace u v))
    (SelectedV7130System (SelectedV7129Trace u v)) Z
end Stack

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

theorem selectedV7130Native {r s : Rte} (f : Tri r s) :
    ∃ (X : S f f) (u v : X ⟶ X), selectedV763Genuine f f u ∧
      selectedV763Genuine f f v ∧ SelectedV7125Apart u v ∧
      (¬ Finite (SelectedV7129Memory (selectedV7114History u v))) ∧
      ∃ F : S f f ⥤ SingleObj (Multiplicative P₅),
        F.map u = Multiplicative.ofAdd (1 : P₅) ∧ F.map v = Multiplicative.ofAdd (2 : P₅) ∧
        ∀ (i : Vertex) (o : P₅), Nonempty (P₅ ≃
          SelectedV7129Memory (SelectedV7130Dart u v F i o)) := by
  obtain ⟨X,u,v,hu,hv,bad,inj,pair⟩ := selectedV7127Native f
  obtain ⟨F,hi,hj,_⟩ := pair 1 2
  refine ⟨X,u,v,hu,hv,bad,selectedV7130Unbounded u v inj,F,hi,hj,?_⟩
  intro i o
  obtain ⟨e,_,_⟩ := selectedV7130Memory u v F i o hi hj
  exact ⟨e⟩
end Native

#print axioms selectedV7130Finite
#print axioms selectedV7130Capacity
#print axioms selectedV7130Bank
#print axioms selectedV7130Least
#print axioms SelectedV7130Dart
#print axioms selectedV7130Memory
#print axioms selectedV7130Unbounded
#print axioms SelectedV7130End
#print axioms SelectedV7130Walk
#print axioms selectedV7130StemLocal
#print axioms selectedV7130Stem
#print axioms SelectedV7130Refresh
#print axioms selectedV7130RefreshLaw
#print axioms SelectedV7130Route
#print axioms selectedV7130Reread
#print axioms SelectedV7130Cycle
#print axioms selectedV7130Autoclear
#print axioms selectedV7130One
#print axioms SelectedV7130Pick
#print axioms selectedV7130PickLaw
#print axioms SelectedV7130Move
#print axioms selectedV7130MoveLaw
#print axioms SelectedV7130Vote
#print axioms SelectedV7130Good
#print axioms selectedV7130Majority
#print axioms SelectedV7130Commit
#print axioms selectedV7130Converge
#print axioms SelectedV7130Sections
#print axioms SelectedV7130System
#print axioms SelectedV7130Stack
#print axioms SelectedV7130Star
#print axioms SelectedV7130Word
#print axioms SelectedV7130Eta
#print axioms selectedV7130Empty
#print axioms selectedV7130Cover
#print axioms selectedV7130AtId
#print axioms selectedV7130Faithful
#print axioms selectedV7130Order
#print axioms SelectedV7130Universal
#print axioms selectedV7130Native

end
end KUOS.Architecture.QiC60SharedEdgeV7130
