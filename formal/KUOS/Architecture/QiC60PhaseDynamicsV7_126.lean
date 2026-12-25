import KUOS.Architecture.QiC60PhaseCompletenessV7_125

/-! Local dynamics and observation descent. Copyright Hidetoshi Itakura. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7126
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




section Factor
variable {H O B : Type} (q : H → O)

theorem selectedV7126Factor (onto : Function.Surjective q) (r : H → B) :
    (∃! f : O → B, ∀ h, f (q h) = r h) ↔
      ∀ x y, q x = q y → r x = r y := by
  constructor
  · rintro ⟨f,h,_⟩ x y e
    exact (h x).symm.trans ((congrArg f e).trans (h y))
  · intro h
    choose t ht using onto
    refine ⟨fun o => r (t o),fun x => h _ _ (ht _),?_⟩
    intro g hg
    funext o
    exact (congrArg g (ht o)).symm.trans (hg (t o))

theorem selectedV7126Policy (onto : Function.Surjective q) (policy : H → Bool) :
    (∃! f : O → Bool, ∀ h, f (q h) = policy h) ↔
      ∀ x y, q x = q y → policy x = policy y :=
  selectedV7126Factor q onto policy

theorem selectedV7126Transition (onto : Function.Surjective q) (next : H → Bool → H) :
    (∃! f : O → Bool → O, ∀ h i, f (q h) i = q (next h i)) ↔
      ∀ x y, q x = q y → ∀ i, q (next x i) = q (next y i) := by
  have e := selectedV7126Factor q onto (fun h i => q (next h i))
  simp only [funext_iff] at e
  exact e

theorem selectedV7126Equiv (onto : Function.Surjective q) (r : H → B)
    (sur : Function.Surjective r) (same : ∀ x y, q x = q y ↔ r x = r y) :
    ∃! e : O ≃ B, ∀ x, e (q x) = r x := by
  obtain ⟨f,hf,_⟩ := (selectedV7126Factor q onto r).mpr (fun x y => (same x y).mp)
  have bij : Function.Bijective f := by
    constructor
    · intro a b
      obtain ⟨x,rfl⟩ := onto a
      obtain ⟨y,rfl⟩ := onto b
      rw [hf,hf]
      exact (same x y).mpr
    · intro b
      obtain ⟨x,rfl⟩ := sur b
      exact ⟨q x,hf x⟩
  refine ⟨Equiv.ofBijective f bij,hf,?_⟩
  intro e he
  apply Equiv.ext
  intro a
  obtain ⟨x,rfl⟩ := onto a
  exact (he x).trans (hf x).symm
end Factor

section Local
variable {n : ℕ} (a b : ZMod n)

abbrev SelectedV7126State := {d : ZMod n // SelectedV7125Seen a b d}

def SelectedV7126Delta (i : Bool) := if i then b else a

theorem selectedV7126Autonomous :
    (∃! f : SelectedV7126State a b → Bool → SelectedV7126State a b,
      ∀ x i, (f x i).val = x.val + SelectedV7126Delta a b i) ↔
    SelectedV7125Stable a b := by
  constructor
  · rintro ⟨f,h,_⟩ d hd
    let x : SelectedV7126State a b := ⟨d,hd⟩
    have k (i : Bool) : SelectedV7125Seen a b (x.val + SelectedV7126Delta a b i) := by
      rw [← h x i]
      exact (f x i).property
    exact ⟨k false,k true⟩
  · intro s
    have k (x : SelectedV7126State a b) (i : Bool) :
        SelectedV7125Seen a b (x.val + SelectedV7126Delta a b i) := by
      cases i
      · exact (s _ x.property).1
      · exact (s _ x.property).2
    refine ⟨fun x i => ⟨_,k x i⟩,fun _ _ => rfl,?_⟩
    intro g hg
    funext x i
    exact Subtype.ext (hg x i)

theorem selectedV7126Viable :
    (∃ f : SelectedV7126State a b → Bool,
      ∀ x : SelectedV7126State a b, SelectedV7125Seen a b (x.val + SelectedV7126Delta a b (f x))) ↔
    ∀ d, SelectedV7125Seen a b d →
      SelectedV7125Seen a b (d+a) ∨ SelectedV7125Seen a b (d+b) := by
  constructor
  · rintro ⟨f,h⟩ d hd
    have e := h ⟨d,hd⟩
    cases he : f ⟨d,hd⟩ with
    | false => rw [he] at e; exact Or.inl e
    | true => rw [he] at e; exact Or.inr e
  · intro h
    classical
    refine ⟨fun x => if SelectedV7125Seen a b (x.val+a) then false else true,?_⟩
    intro x
    by_cases e : SelectedV7125Seen a b (x.val+a)
    · change SelectedV7125Seen a b (x.val + SelectedV7126Delta a b
        (if SelectedV7125Seen a b (x.val+a) then false else true))
      rw [if_pos e]
      exact e
    · change SelectedV7125Seen a b (x.val + SelectedV7126Delta a b
        (if SelectedV7125Seen a b (x.val+a) then false else true))
      rw [if_neg e]
      exact (h _ x.property).resolve_left e
end Local

theorem selectedV7126Pent : ∀ a b : P₅, SelectedV7125Stable a b ↔
    (a = 0 ∧ b = 0) ∨ SelectedV7124Cover a b := by decide

theorem selectedV7126Hex : ∀ a b : H₆, SelectedV7125Stable a b ↔
    (2*a = 0 ∧ 2*b = 0) ∨ (3*a = 0 ∧ 3*b = 0) := by decide

theorem selectedV7126Boundary : ∀ d : H₆,
    (SelectedV7125Seen 1 2 d ↔ d ≠ 3) ∧
    (SelectedV7125Seen 1 2 (d+1) ↔ d ≠ 2) ∧
    (SelectedV7125Seen 1 2 (d+2) ↔ d ≠ 1) := by decide

theorem selectedV7126Safe :
    (∃ f : SelectedV7126State (1 : H₆) 2 → Bool,
      ∀ x : SelectedV7126State (1 : H₆) 2, SelectedV7125Seen 1 2 (x.val + SelectedV7126Delta 1 2 (f x))) ∧
    ¬ SelectedV7125Stable (1 : H₆) 2 :=
  ⟨(selectedV7126Viable (1 : H₆) 2).mpr (by decide),selectedV7125Six.2.2.1⟩

theorem selectedV7126Repair (P : H₆ → Prop)
    (inc : ∀ d, SelectedV7125Seen 1 2 d → P d) :
    (∀ d, P d → P (d+1) ∧ P (d+2)) ↔ P 3 := by
  constructor
  · intro h
    exact (h 1 (inc 1 (by decide))).2
  · intro h
    have all (d : H₆) : P d := by
      by_cases e : d = 3
      · exact e.symm ▸ h
      · exact inc d ((selectedV7126Boundary d).1.mpr e)
    exact fun _ _ => ⟨all _,all _⟩

theorem selectedV7126Opposite (t : Triangle) (i : H₆) :
    selectedV7123Hex t (i+3) ≠ selectedV7123Hex t i ∧
    selectedV7123Hex t (i+3+3) = selectedV7123Hex t i ∧
    selectedV7123Hex t (i+1+2) = selectedV7123Hex t (i+2+1) := by
  refine ⟨fun e => (show ∀ x : H₆, x+3 ≠ x by decide) i
    (selectedV7123Distinct.2 t _ _ e),?_,?_⟩
  · rw [(show ∀ x : H₆, x+3+3 = x by decide) i]
  · rw [add_right_comm]


theorem selectedV7126FiveIff (a b : P₅) :
    ((∃! f : SelectedV7126State a b → Bool → SelectedV7126State a b,
      ∀ x i, (f x i).val = x.val + SelectedV7126Delta a b i) ∧
      SelectedV7125Complete a b ∧ b-a = a) ↔ a ≠ 0 ∧ b = 2*a := by
  rw [selectedV7126Autonomous,← and_assoc,← selectedV7125Test]
  exact (show ∀ i j : P₅, (SelectedV7124Cover i j ∧ j-i = i) ↔
    i ≠ 0 ∧ j = 2*i by decide) a b

section Actions
variable {C : Type} [Category.{0} C] {X : C} (u v : X ⟶ X)
variable {n : ℕ} (F : C ⥤ SingleObj (Multiplicative (ZMod n)))

def selectedV7126Read (w : List Bool) : ZMod n :=
  (show Multiplicative (ZMod n) from F.map (selectedV7114History u v w)).toAdd

theorem selectedV7126Append (l r : List Bool) :
    selectedV7114History u v (l ++ r) =
      selectedV7114History u v l ≫ selectedV7114History u v r := by
  induction l with
  | nil => simp only [List.nil_append,selectedV7114History,Category.id_comp]
  | cons i l ih => rw [List.cons_append,selectedV7114History,ih,selectedV7114History,Category.assoc]

theorem selectedV7126Compose (l r : List Bool) :
    selectedV7126Read u v F (l ++ r) =
      selectedV7126Read u v F r + selectedV7126Read u v F l := by
  unfold selectedV7126Read
  rw [selectedV7126Append,F.map_comp]
  rfl

variable (a b : ZMod n)
    (hu : F.map u = Multiplicative.ofAdd a) (hv : F.map v = Multiplicative.ofAdd b)
include hu hv

theorem selectedV7126Cons (i : Bool) (w : List Bool) :
    selectedV7126Read u v F (i :: w) =
      selectedV7126Read u v F w + SelectedV7126Delta a b i := by
  unfold selectedV7126Read
  rw [selectedV7114History,F.map_comp]
  cases i
  · change ((show Multiplicative (ZMod n) from F.map (selectedV7114History u v w)) *
      (show Multiplicative (ZMod n) from F.map u)).toAdd = _
    rw [hu]
    rfl
  · change ((show Multiplicative (ZMod n) from F.map (selectedV7114History u v w)) *
      (show Multiplicative (ZMod n) from F.map v)).toAdd = _
    rw [hv]
    rfl

theorem selectedV7126Closure :
    SelectedV7125Stable a b ↔ ∀ d, SelectedV7125Seen a b d →
      ∀ w, SelectedV7125Seen a b (d + selectedV7126Read u v F w) := by
  have z : selectedV7126Read u v F [] = 0 := by
    unfold selectedV7126Read
    rw [selectedV7114History,F.map_id]
    rfl
  constructor
  · intro h d hd w
    induction w with
    | nil => rw [z,add_zero]; exact hd
    | cons i w ih =>
      rw [selectedV7126Cons u v F a b hu hv,← add_assoc]
      cases i
      · exact (h _ ih).1
      · exact (h _ ih).2
  · intro h d hd
    have k (i : Bool) := h d hd [i]
    simp only [selectedV7126Cons u v F a b hu hv,z,zero_add] at k
    exact ⟨k false,k true⟩

theorem selectedV7126Universal (c : SelectedV7125Complete a b)
    {B : Type} (r : List Bool → B) :
    (∃! f : ZMod n → B, ∀ w, f (selectedV7126Read u v F w) = r w) ↔
      ∀ x y, selectedV7126Read u v F x = selectedV7126Read u v F y → r x = r y := by
  have onto : Function.Surjective (selectedV7126Read u v F) :=
    (selectedV7125Histories u v a b F hu hv).mp c
  exact selectedV7126Factor _ onto r

theorem selectedV7126Conjugate (c : SelectedV7125Complete a b)
    {O : Type} (q : List Bool → O) (onto : Function.Surjective q)
    (same : ∀ x y, q x = q y ↔ selectedV7126Read u v F x = selectedV7126Read u v F y)
    (step : O → Bool → O) (run : ∀ w i, step (q w) i = q (i :: w)) :
    ∃! e : O ≃ ZMod n, (∀ w, e (q w) = selectedV7126Read u v F w) ∧
      ∀ x i, e (step x i) = e x + SelectedV7126Delta a b i := by
  have sur : Function.Surjective (selectedV7126Read u v F) :=
    (selectedV7125Histories u v a b F hu hv).mp c
  obtain ⟨e,he,uniq⟩ := selectedV7126Equiv q onto _ sur same
  refine ⟨e,⟨he,?_⟩,fun t ht => uniq t ht.1⟩
  intro x i
  obtain ⟨w,rfl⟩ := onto x
  rw [run,he,he,selectedV7126Cons u v F a b hu hv]

end Actions

theorem selectedV7126Forbidden {C : Type} [Category.{0} C] {X : C} (u v : X ⟶ X)
    (ne : u ≫ v ≠ v ≫ u) {n : ℕ} (F : C ⥤ SingleObj (Multiplicative (ZMod n))) :
    ¬ ∃ f : ZMod n → (X ⟶ X), ∀ w, f (selectedV7126Read u v F w) =
      selectedV7114History u v w := by
  rintro ⟨f,h⟩
  have e := (selectedV7126Compose u v F [false] [true]).trans
    ((add_comm _ _).trans (selectedV7126Compose u v F [true] [false]).symm)
  have k := (h _).symm.trans ((congrArg f e).trans (h _))
  apply ne
  change u ≫ (v ≫ 𝟙 X) = v ≫ (u ≫ 𝟙 X) at k
  rw [Category.comp_id,Category.comp_id] at k
  exact k

theorem selectedV7126Reflection (a b : P₅) (s : SelectedV7125Stable a b)
    (h : SelectedV7125Complete a b) :
    SelectedV7125Stable (-a) (-b) ∧ SelectedV7125Complete (-a) (-b) ∧
      (-a,-b) ≠ (a,b) := by
  obtain ⟨e,ne⟩ := selectedV7124NoChoice a b ((selectedV7125Test a b).mpr ⟨s,h⟩)
  exact ⟨((selectedV7125Test _ _).mp e).1,((selectedV7125Test _ _).mp e).2,ne⟩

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





theorem selectedV7126Native {r s : Rte} (f : Tri r s) :
    ∃ (X : S f f) (u v : X ⟶ X),
      selectedV763Genuine f f u ∧ selectedV763Genuine f f v ∧
      SelectedV7125Apart u v ∧ u ≫ v ≠ v ≫ u ∧ SelectedV7123Boundary u v p ∧
      (SelectedV7124Full u v p ↔ SelectedV7123Both p) ∧
      ∀ i j : P₅, ∃ F : S f f ⥤ SingleObj (Multiplicative P₅),
        F.map u = Multiplicative.ofAdd i ∧ F.map v = Multiplicative.ofAdd j ∧
        (SelectedV7125Stable i j ↔ ∀ d, SelectedV7125Seen i j d →
          ∀ w, SelectedV7125Seen i j (d + selectedV7126Read u v F w)) ∧
        ¬ ∃ g : P₅ → (X ⟶ X), ∀ w, g (selectedV7126Read u v F w) =
          selectedV7114History u v w := by
  obtain ⟨X,u,v,A,ha,hb,bad,ne,mx,boundary,pair,crit⟩ := selectedV7125Native f
  refine ⟨X,u,v,mx.1.1 u ha,mx.1.1 v hb,bad,ne,boundary,crit,?_⟩
  intro i j
  obtain ⟨F,hi,hj⟩ := pair 5 i j
  exact ⟨F,hi,hj,selectedV7126Closure u v F i j hi hj,selectedV7126Forbidden u v ne F⟩
end Native

#print axioms selectedV7126Factor
#print axioms selectedV7126Policy
#print axioms selectedV7126Transition
#print axioms selectedV7126Equiv
#print axioms SelectedV7126State
#print axioms SelectedV7126Delta
#print axioms selectedV7126Autonomous
#print axioms selectedV7126Viable
#print axioms selectedV7126Pent
#print axioms selectedV7126Hex
#print axioms selectedV7126Boundary
#print axioms selectedV7126Safe
#print axioms selectedV7126Repair
#print axioms selectedV7126Opposite
#print axioms selectedV7126FiveIff
#print axioms selectedV7126Read
#print axioms selectedV7126Append
#print axioms selectedV7126Compose
#print axioms selectedV7126Cons
#print axioms selectedV7126Closure
#print axioms selectedV7126Universal
#print axioms selectedV7126Conjugate
#print axioms selectedV7126Forbidden
#print axioms selectedV7126Reflection
#print axioms selectedV7126Native

end
end KUOS.Architecture.QiC60SharedEdgeV7126
