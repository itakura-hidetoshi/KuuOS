import KUOS.Architecture.QiC60KanV7_265

/-! Skeletal windows, two-sided markings, all-degree descent and higher fillers.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7266
open KUOS.Architecture.QiC60KanV7265
open KUOS.Architecture.QiC60KanV7264
open KUOS.Architecture.QiC60KanV7263
open KUOS.Architecture.QiC60KanV7262
open KUOS.Architecture.QiC60KanV7261
open KUOS.Architecture.QiC60KanV7260
open KUOS.Architecture.QiC60KanV7259
open KUOS.Architecture.QiC60KanV7258
open KUOS.Architecture.QiC60KanV7257
open KUOS.Architecture.QiC60KanV7256
open KUOS.Architecture.QiC60KanV7255
open KUOS.Architecture.QiC60KanV7254
open KUOS.Architecture.QiC60KanV7253
open KUOS.Architecture.QiC60KanV7252
open KUOS.Architecture.QiC60KanV7251
open KUOS.Architecture.QiC60KanV7250
open KUOS.Architecture.QiC60KanV7249
open KUOS.Architecture.QiC60KanV7248
open KUOS.Architecture.QiC60KanV7247
open KUOS.Architecture.QiC60KanV7246
open KUOS.Architecture.QiC60KanV7245
open KUOS.Architecture.QiC60KanV7244
open KUOS.Architecture.QiC60KanV7242
open KUOS.Architecture.QiC60KanV7236
open KUOS.Architecture.QiC60KanV7231
open KUOS.Architecture.QiC60KanV7227
open CategoryTheory
set_option autoImplicit false
set_option maxHeartbeats 3200000
noncomputable section

open KUOS.Architecture.QiC60KanV7243 KUOS.Architecture.QiC60KanV7233
open KUOS.Architecture.QiC60KanV7238 KUOS.Architecture.QiC60KanV7230
local notation "U" => target231
local notation "D" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
variable {n : ℕ}


variable {m p q : ℕ} {k : ℤ}

open unitInterval

section Windows
def window266 (S : Set Real252) (p j : ℕ) := S ∩ layer252 (p+j)

theorem selectedV7266Windows (S : Set Real252) (p : ℕ) :
    (⋃ j, window266 S p j) = S := by
  ext z
  constructor
  · intro h
    obtain ⟨_,a⟩ := Set.mem_iUnion.mp h
    exact a.1
  intro h
  obtain ⟨m,e,t,rfl⟩ := selectedV7252Coverage z
  exact Set.mem_iUnion.mpr ⟨m,h,selectedV7261Mono (Nat.le_add_left m p)
    (selectedV7261Bound _ _ _)⟩

theorem selectedV7266Open {S : Set Real252} (o : IsOpen S) (p j : ℕ) (b : Labels252) :
    IsOpen (chart252 j b ⁻¹' window266 S p j) := by
  have e : chart252 j b ⁻¹' window266 S p j = chart252 j b ⁻¹' S := by
    ext t
    exact ⟨fun h => h.1,fun h => ⟨h,selectedV7261Mono (Nat.le_add_left j p)
      (selectedV7261Bound j b t)⟩⟩
  rw [e]
  exact o.preimage (selectedV7252Continuous _ _)

theorem selectedV7266Global {S : Set Real252} (o : IsOpen S) (a : layer252 p ⊆ S)
    (H : ∀ j, C(↥(window266 S p (j+1)) × I,↥(window266 S p (j+1))))
    (start : ∀ j x, H j (x,0) = x)
    (stop : ∀ j x, (H j (x,1)).val ∈ layer252 (p+j))
    (fix : ∀ j (x : window266 S p (j+1)), x.val ∈ layer252 (p+j) → ∀ t, H j (x,t) = x) :
    ∃ K : C(↥S × I,↥S), (∀ z, K (z,0) = z ∧ (K (z,1)).val ∈ layer252 p) ∧
      ∀ z : S, z.val ∈ layer252 p → ∀ t, K (z,t) = z := by
  let A : Stages265 p := {
    W := window266 S p
    base := Set.inter_eq_self_of_subset_right a
    grow := fun i j h _ e => ⟨e.1,selectedV7261Mono (Nat.add_le_add_left h p) e.2⟩
    lower := fun _ _ h e => ⟨h.1,e⟩
    chartOpen := selectedV7266Open o p
    H := H
    start := start
    stop := fun j x => ⟨(H j (x,1)).property.1,stop j x⟩
    fix := fun j x h => fix j x h.2 }
  have c := (selectedV7265Global A).2.2
  rw [show union265 A = S from selectedV7266Windows S p] at c
  exact c
end Windows

section Marking
def reverse266 : (j : ℕ) → C(D j,Real252) → Labels252 → Prop
  | 0,g,b => ∀ p, Set.range (chart252 0 b) ⊆ layer252 p → Set.range g ⊆ layer252 p
  | j+1,g,b => (∀ p, Set.range (chart252 (j+1) b) ⊆ layer252 p → Set.range g ⊆ layer252 p) ∧
      ∀ i, i < j+2 → reverse266 j (g.comp (face262 j i)) (b ∘ skip242 i)

theorem selectedV7266Reverse (n : ℕ) (b : Labels252) : reverse266 n (cell262 n b) b := by
  induction n generalizing b with
  | zero => exact fun _ h => h
  | succ n ih =>
    refine ⟨fun _ h => h,?_⟩
    intro i a
    rw [selectedV7263Face b i a]
    exact ih _

theorem selectedV7266Transfer {g : C(D n,Real252)} {b c : Labels252}
    (h : reverse266 n g b) (a : coupled264 n g c) : coupled264 n (cell262 n b) c := by
  induction n generalizing b c with
  | zero => exact fun p e => selectedV7264Respects a p (h p e)
  | succ n ih =>
    refine ⟨fun p e => selectedV7264Respects a p (h.1 p e),?_⟩
    intro i u
    rw [selectedV7263Face b i u]
    exact ih (h.2 i u) (selectedV7264Faces a i u)

def tight266 (g : C(D n,Real252)) (b : Labels252) := coupled264 n g b ∧ reverse266 n g b

theorem selectedV7266Orbit {g : C(D n,Real252)} {b c : Labels252}
    (h : tight266 g b) (a : tight266 g c) : orbit265 n b c :=
  (selectedV7265Mutual n b c).mp
    ⟨selectedV7266Transfer h.2 a.1,selectedV7266Transfer a.2 h.1⟩

theorem selectedV7266Lift {g : C(D n,Real252)} {b c : Labels252}
    (h : tight266 g b) (a : tight266 g c) (e : b 0 = c 0) : ∀ i, i ≤ n → b i = c i :=
  selectedV7265Unique b c (selectedV7265Same b c (selectedV7266Orbit h a)) e

theorem selectedV7266Split (A : Mark262) (F : sections251 k) (a : sample262 A = F.val) :
    ∃! K : Mark262, sample262 K = 0 ∧ A = prolong264 F + K := by
  refine ⟨A - prolong264 F,⟨?_,by abel⟩,?_⟩
  · change sample262 A - sample262 (prolong264 F) = 0
    rw [a,selectedV7264Section,sub_self]
  intro K h
  rw [h.2]
  abel

theorem selectedV7266Residual (A : Mark262) (F : sections251 k) (a : sample262 A = F.val)
    (s : Sim231 U (n+1)) (b : Labels252) :
    diff262 (A - prolong264 F) s (cell262 (n+1) b) b = 0 := by
  apply selectedV7263Kernel
  change sample262 A - sample262 (prolong264 F) = 0
  rw [a,selectedV7264Section,sub_self]
end Marking

theorem selectedV7266Square {Z : Type} [TopologicalSpace Z] (S : Set Z)
    (f g : C(Z × I,Metric248 n)) (a : ∀ z, f (z,0) = g (z,0))
    (b : ∀ z, f (z,1) = g (z,1)) (e : ∀ z ∈ S, ∀ t, f (z,t) = g (z,t)) :
    ∃ H : C((Z × I) × I,Metric248 n),
      (∀ x, H (x,0) = f x ∧ H (x,1) = g x) ∧
      (∀ z t, H ((z,0),t) = f (z,0) ∧ H ((z,1),t) = f (z,1)) ∧
      ∀ z ∈ S, ∀ s t, H ((z,s),t) = f (z,s) := by
  obtain ⟨H,u,v⟩ := selectedV7265Bridge f g
  exact ⟨H,u,fun z t => ⟨v _ (a z) t,v _ (b z) t⟩,fun z h s => v _ (e z h s)⟩

section Local
open KUOS.Architecture.QiC60SharedEdgeV7120
variable {b c : Bool}

def rel266 (b : Bool) : (j : ℕ) → ZR264 b j → ZR264 b j → Prop
  | 0 => Eq
  | _+1 => exactR264

def locRel266 (b : Bool) : (j : ℕ) → ZL264 b j → ZL264 b j → Prop
  | 0 => Eq
  | _+1 => exactL264

abbrev R266 (b : Bool) (j : ℕ) := Quot (rel266 b j)
abbrev L266 (b : Bool) (j : ℕ) := Quot (locRel266 b j)

theorem selectedV7266Exact (F G : ZR264 b n) :
    rel266 b n F G ↔ locRel266 b n (cycle264 b n F) (cycle264 b n G) := by
  cases n with
  | zero => exact (cycle264 b 0).injective.eq_iff.symm
  | succ n => exact selectedV7264Exact F G

def iso266 (b : Bool) (n : ℕ) : R266 b n ≃ L266 b n where
  toFun := Quot.map (cycle264 b n) (fun _ _ h => (selectedV7266Exact _ _).mp h)
  invFun := Quot.map (cycle264 b n).symm (by
    intro F G h
    rw [selectedV7266Exact,Equiv.apply_symm_apply,Equiv.apply_symm_apply]
    exact h)
  left_inv x := by
    refine Quot.inductionOn x ?_
    intro F
    exact congrArg (Quot.mk _) ((cycle264 b n).symm_apply_apply F)
  right_inv x := by
    refine Quot.inductionOn x ?_
    intro F
    exact congrArg (Quot.mk _) ((cycle264 b n).apply_symm_apply F)

theorem selectedV7266LeftZero (A F : ZR264 b (p+1)) (G : ZR264 c (0)) (e : exactR264 A F) :
    exactR264 (n := p) (cupZ265 (p := p+1) (q := 0) A G) (cupZ265 (p := p+1) (q := 0) F G) := by
  obtain ⟨P,h⟩ := e
  have aux (j : ℕ) (a : j = p+(0)) (V W : ZR264 (b ^^ c) (j+1))
      (t : ∀ u : Sim231 U (j+1), V.val.val u - W.val.val u =
        win242 (del242 (co265 (product265 P G.val))) u (ix242 (j+1))) : exactR264 V W := by
    subst j
    refine ⟨product265 P G.val,fun u => ?_⟩
    rw [t,selectedV7242Id,selectedV7265Linear]
  apply aux p rfl
  intro u
  have v (B : ZR264 b (p+1)) :
      (cupZ265 (p := p+1) (q := 0) B G).val.val u = win242 (aw242 (co265 B.val) (co265 G.val)) u (ix242 (p+1)) := by
    rw [← selectedV7265Product]
    exact selectedV7265At (product265 B.val G.val) u
  rw [v,v,selectedV7242AW,selectedV7242AW,selectedV7265Leibniz,
    selectedV7265Diff (F := A) (G := F) P h,selectedV7265Closed G]
  simp [win242,sub_mul]

theorem selectedV7266RightZero (F : ZR264 b (0)) (A G : ZR264 c (q+1)) (e : exactR264 A G) :
    exactR264 (n := 0+q) (cupZ265 (p := 0) (q := q+1) F A) (cupZ265 (p := 0) (q := q+1) F G) := by
  obtain ⟨P,h⟩ := e
  refine ⟨scale265 ((-1:ℤ)^(0)) (product265 F.val P),fun u => ?_⟩
  have v (B : ZR264 c (q+1)) :
      (cupZ265 (p := 0) (q := q+1) F B).val.val u = win242 (aw242 (co265 F.val) (co265 B.val)) u (ix242 (0+q+1)) := by
    rw [← selectedV7265Product]
    exact selectedV7265At (product265 F.val B.val) u
  rw [v,v,selectedV7242AW,selectedV7242AW,selectedV7265Scale,← selectedV7265Linear,
    ← selectedV7242Id,selectedV7265Leibniz,selectedV7265Diff (F := A) (G := G) P h,
    selectedV7265Closed F]
  simp [win242,mul_sub]

theorem selectedV7266Left (A F : ZR264 b p) (G : ZR264 c q) (e : rel266 b p A F) :
    rel266 (b ^^ c) (p+q) (cupZ265 A G) (cupZ265 F G) := by
  cases p with
  | zero =>
    change A = F at e
    subst A
    cases q with
    | zero => rfl
    | succ q => exact selectedV7265Refl _
  | succ p =>
    cases q with
    | zero => exact selectedV7266LeftZero A F G e
    | succ q => exact selectedV7265Left A F G e

theorem selectedV7266Right (F : ZR264 b p) (A G : ZR264 c q) (e : rel266 c q A G) :
    rel266 (b ^^ c) (p+q) (cupZ265 F A) (cupZ265 F G) := by
  cases q with
  | zero =>
    change A = G at e
    subst A
    cases p with
    | zero => rfl
    | succ p => exact selectedV7265Refl _
  | succ q =>
    cases p with
    | zero => exact selectedV7266RightZero F A G e
    | succ p => exact selectedV7265Right F A G e

def times266 (x : R266 b p) (y : R266 c q) : R266 (b ^^ c) (p+q) :=
  Quot.lift (fun F : ZR264 b p => Quot.map (cupZ265 (p := p) (q := q) F)
    (fun A G e => selectedV7266Right F A G e))
    (by
      intro F G e
      funext z
      refine Quot.inductionOn z ?_
      intro T
      exact Quot.sound (selectedV7266Left F G T e)) x y

def localTimes266 (x : L266 b p) (y : L266 c q) : L266 (b ^^ c) (p+q) :=
  iso266 _ _ (times266 ((iso266 b p).symm x) ((iso266 c q).symm y))

theorem selectedV7266Cup (F : ZL264 b p) (G : ZL264 c q) :
    ∃ H : ZL264 (b ^^ c) (p+q), H.val = cup263 F.val G.val ∧
      localTimes266 (Quot.mk _ F) (Quot.mk _ G) = Quot.mk _ H := by
  obtain ⟨A,rfl⟩ := (cycle264 b _).surjective F
  obtain ⟨B,rfl⟩ := (cycle264 c _).surjective G
  refine ⟨cycle264 _ _ (cupZ265 A B),?_,?_⟩
  · exact (local263 _ _).apply_symm_apply _
  change localTimes266 (iso266 b p (Quot.mk _ A)) (iso266 c q (Quot.mk _ B)) = _
  rw [localTimes266,Equiv.symm_apply_apply,Equiv.symm_apply_apply]
  rfl

def pull266 (f : Map259) : L266 b n → L266 b n :=
  Quot.map (lz264 f) (by
    intro F G h
    cases n with
    | zero => exact congrArg (lz264 f) (show F = G from h)
    | succ n => exact selectedV7264LocalExact f F G h)

theorem selectedV7266Natural (f : Map259) (x : L266 b p) (y : L266 c q) :
    pull266 f (localTimes266 x y) = localTimes266 (pull266 f x) (pull266 f y) := by
  refine Quot.inductionOn x ?_
  intro F
  refine Quot.inductionOn y ?_
  intro G
  obtain ⟨H,h,e⟩ := selectedV7266Cup F G
  rw [e]
  change Quot.mk _ (lz264 f H) = localTimes266 (Quot.mk _ (lz264 f F)) (Quot.mk _ (lz264 f G))
  obtain ⟨J,j,d⟩ := selectedV7266Cup (lz264 f F) (lz264 f G)
  rw [d]
  apply congrArg (Quot.mk _)
  apply Subtype.ext
  change locPull264 f H.val = J.val
  rw [h,j]
  funext s
  exact selectedV7263PullCup f F.val G.val s
end Local

#print axioms selectedV7266Windows
#print axioms selectedV7266Open
#print axioms selectedV7266Global
#print axioms selectedV7266Reverse
#print axioms selectedV7266Transfer
#print axioms selectedV7266Orbit
#print axioms selectedV7266Lift
#print axioms selectedV7266Split
#print axioms selectedV7266Residual
#print axioms selectedV7266Square
#print axioms selectedV7266Exact
#print axioms selectedV7266LeftZero
#print axioms selectedV7266RightZero
#print axioms selectedV7266Left
#print axioms selectedV7266Right
#print axioms selectedV7266Cup
#print axioms selectedV7266Natural
end
end KUOS.Architecture.QiC60KanV7266
