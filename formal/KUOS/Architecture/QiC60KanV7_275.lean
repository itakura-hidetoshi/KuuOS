import KUOS.Architecture.QiC60KanV7_274

/-! Finite vertex descent, residual cochains and integral rigidity.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7275
open KUOS.Architecture.QiC60KanV7274
open KUOS.Architecture.QiC60KanV7273
open KUOS.Architecture.QiC60KanV7272
open KUOS.Architecture.QiC60KanV7271
open KUOS.Architecture.QiC60KanV7270
open KUOS.Architecture.QiC60KanV7269
open KUOS.Architecture.QiC60KanV7268
open KUOS.Architecture.QiC60KanV7267
open KUOS.Architecture.QiC60KanV7266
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

open KUOS.Architecture.QiC60KanV7239 KUOS.Architecture.QiC60KanV7223
open Homeomorph
local notation "J" => stdSimplexHomeomorphUnitInterval
local notation "M₀" => _root_.stdSimplex.map

open Topology


abbrev Bits275 (n : ℕ) := Fin (n+1) → Bool
abbrev Finite275 := ∀ j : ℕ, Sim231 U j → C(D j,Real252) → Bits275 j → ℤ

def head275 (n : ℕ) (b : Labels252) : Bits275 n := fun i => b i.val
def cons275 (a : Bits275 n) (t : Labels252) := set274 n (a ∘ ix242 n) t

theorem selectedV7275Head (a : Bits275 n) (t : Labels252) :
    head275 n (cons275 a t) = a := by
  funext i
  rw [head275,cons275,set274,if_pos (by omega : i.val ≤ n),Function.comp_apply,
    show ix242 n i.val = i from Fin.ext (min_eq_left (by omega))]

theorem selectedV7275Cons (n : ℕ) (b t : Labels252) :
    cons275 (head275 n b) t = set274 n b t := by
  funext i
  unfold cons275 set274
  split
  · exact congrArg b (min_eq_left (by omega) : min i n = i)
  rfl

theorem selectedV7275Restore (n : ℕ) (b : Labels252) :
    cons275 (head275 n b) (tail274 n b) = b := by
  rw [selectedV7275Cons]
  funext i
  unfold set274 tail274
  split
  · rfl
  exact congrArg b (by omega)

def slice275 (A : Mark262) (t : Labels252) : Finite275 :=
  fun j s g a => A j s g (cons275 a t)

def assemble275 (F : Labels252 → Finite275) : Mark262 :=
  fun j s g b => F (tail274 j b) j s g (head275 j b)

def diag275 (A : Finite275) := assemble275 (fun _ => A)

theorem selectedV7275Slice (F : Labels252 → Finite275) :
    slice275 (assemble275 F) = F := by
  funext t j s g a
  rw [slice275,assemble275,selectedV7275Head,cons275,selectedV7274Tail]

theorem selectedV7275Assemble (A : Mark262) :
    assemble275 (slice275 A) = A := by
  funext j s g b
  rw [assemble275,slice275,selectedV7275Restore]

def split275 : Mark262 ≃+ (Labels252 → Finite275) where
  toFun := slice275
  invFun := assemble275
  left_inv := selectedV7275Assemble
  right_inv := selectedV7275Slice
  map_add' _ _ := rfl

theorem selectedV7275Reset (A : Mark262) (t : Labels252) :
    diag275 (slice275 A t) = reset274 t A := by
  funext j s g b
  change A j s g (cons275 (head275 j b) t) = _
  rw [selectedV7275Cons]
  rfl

theorem selectedV7275Diagonal (A : Finite275) (t : Labels252) :
    slice275 (diag275 A) t = A := congrFun (selectedV7275Slice (fun _ => A)) t

theorem selectedV7275Ext {A B : Mark262}
    (h : ∀ t, slice275 A t = slice275 B t) : A = B :=
  split275.injective (funext h)

def d275 (A : Finite275) := slice275 (delta271 (diag275 A)) empty274

theorem selectedV7275Chain (A : Mark262) (t : Labels252) :
    slice275 (delta271 A) t = d275 (slice275 A t) := by
  rw [d275,selectedV7275Reset,selectedV7274Reset,← selectedV7275Reset,selectedV7275Diagonal]

theorem selectedV7275Square (A : Finite275) : d275 (d275 A) = 0 := by
  have e := selectedV7275Chain (delta271 (diag275 A)) empty274
  rw [selectedV7271Square] at e
  exact e.symm

theorem selectedV7275Face (A : Finite275) (s : Sim231 U (n+1))
    (g : C(D (n+1),Real252)) (a : Bits275 (n+1)) :
    d275 A (n+1) s g a = alt242 (n+2) (fun i =>
      A n (pack242 s (skip263 n i)) (g.comp (face262 n i)) (a ∘ skip263 n i)) := by
  change diff262 (diag275 A) s g (cons275 a empty274) = _
  apply selectedV7242Eq
  intro i _
  have h : head275 n (cons275 a empty274 ∘ skip242 i) = a ∘ skip263 n i := by
    funext j
    change cons275 a empty274 (skip242 i j.val) = _
    rw [← selectedV7263Skip i j]
    exact congrFun (selectedV7275Head a empty274) (skip263 n i j)
  unfold diag275 assemble275
  rw [h]
  rfl

def residual275 (A : Finite275) :=
  hidden272 (diag275 A) ∧ extract273 (diag275 A) = 0

def kernel275 (A : Mark262) := hidden272 A ∧ coeff274 A = 0

theorem selectedV7275Kernel (A : Mark262) :
    kernel275 A ↔ ∀ t, residual275 (slice275 A t) := by
  constructor
  · rintro ⟨h,d⟩ t
    rw [residual275,selectedV7275Reset]
    exact ⟨selectedV7274Hidden t A h,congrFun d t⟩
  intro h
  constructor
  · intro j s g b u
    have e := (h (tail274 j b)).1 j s g b u
    change A j s g (cons275 (head275 j b) (tail274 j b)) = 0 at e
    rwa [selectedV7275Restore] at e
  funext t
  have e := (h t).2
  rwa [selectedV7275Reset] at e

theorem selectedV7275Exact (A : Mark262) :
    (∃ B, kernel275 B ∧ delta271 B = A) ↔
      ∀ t, ∃ C, residual275 C ∧ d275 C = slice275 A t := by
  constructor
  · rintro ⟨B,h,rfl⟩ t
    exact ⟨_,(selectedV7275Kernel B).mp h t,(selectedV7275Chain B t).symm⟩
  intro h
  choose C k e using h
  refine ⟨assemble275 C,?_,?_⟩
  · rwa [selectedV7275Kernel,selectedV7275Slice]
  apply selectedV7275Ext
  intro t
  rw [selectedV7275Chain,selectedV7275Slice,e]

theorem selectedV7275Acyclic :
    (∀ A, kernel275 A → delta271 A = 0 → ∃ B, kernel275 B ∧ delta271 B = A) ↔
    (∀ C, residual275 C → d275 C = 0 → ∃ B, residual275 B ∧ d275 B = C) := by
  constructor
  · intro h C k d
    have a : kernel275 (diag275 C) := by
      rw [selectedV7275Kernel]
      intro t
      rwa [selectedV7275Diagonal]
    have b : delta271 (diag275 C) = 0 := by
      apply selectedV7275Ext
      intro t
      rw [selectedV7275Chain,selectedV7275Diagonal,d]
      rfl
    have w := (selectedV7275Exact _).mp (h _ a b) empty274
    rwa [selectedV7275Diagonal] at w
  intro h A k d
  apply (selectedV7275Exact A).mpr
  intro t
  apply h _ ((selectedV7275Kernel A).mp k t)
  rw [← selectedV7275Chain,d]
  rfl

def product275 (p q : ℕ) (A B : Finite275) :=
  slice275 (cup274 p q (diag275 A) (diag275 B)) empty274

theorem selectedV7275Sub (f : Fin (m+1) → Fin (n+1)) (b t : Labels252) :
    sub274 f (set274 n b t) = set274 m (sub274 f b) t := by
  funext i
  unfold sub274
  rw [selectedV7274Tail]
  simp only [set274,if_pos (show (f (ix242 m i)).val ≤ n by omega)]
  split <;> rfl

theorem selectedV7275CupReset (p q : ℕ) (A B : Mark262) (t : Labels252) :
    reset274 t (cup274 p q A B) = cup274 p q (reset274 t A) (reset274 t B) := by
  funext j s g b
  by_cases h : j = p+q
  · subst j
    simp only [reset274,cup274,↓reduceDIte,selectedV7275Sub]
  simp [reset274,cup274,h]

theorem selectedV7275Product (p q : ℕ) (A B : Mark262) (t : Labels252) :
    slice275 (cup274 p q A B) t = product275 p q (slice275 A t) (slice275 B t) := by
  rw [product275,selectedV7275Reset,selectedV7275Reset,← selectedV7275CupReset,
    ← selectedV7275Reset,selectedV7275Diagonal]

theorem selectedV7275Filter (i : ℤ) (A : Mark262) :
    markedRel262 i A ↔ ∀ t, markedRel262 i (diag275 (slice275 A t)) := by
  constructor
  · intro h t j s g b k u v
    exact h j s g _ k u v
  intro h j s g b k u v
  have e := h (tail274 j b) j s g b k u v
  change A j s g (cons275 (head275 j b) (tail274 j b)) = 0 at e
  rwa [selectedV7275Restore] at e

def wrap275 (K : Mark262) (s : Sim231 U 1) (g : C(D 1,Real252)) (i j : Fin 2) (a b : Bool) (t : Labels252) :=
  cost270 K (edge270 (pack242 s (m := 1) ![i,j],
    g.comp ⟨M₀ ![i,j],_root_.stdSimplex.continuous_map _⟩,two271 a b t))

theorem selectedV7275Prism (K : Mark262) (d : delta271 K = 0) (s : Sim231 U 1) (g : C(D 1,Real252)) (i j l : Fin 2)
    (a b c : Bool) (t : Labels252) :
    wrap275 K s g j l b c t - wrap275 K s g i l a c t + wrap275 K s g i j a b t = 0 := by
  let T : Mark270 2 := (pack242 s (m := 2) ![i,j,l],
    g.comp ⟨M₀ ![i,j,l],_root_.stdSimplex.continuous_map _⟩,three271 a b c t)
  have h : cost270 K (triangle270 T) = 0 := by
    rw [triangle270,map_add,map_sub,selectedV7270Cost,selectedV7270Cost,selectedV7270Cost]
    have e : diff262 K T.1 T.2.1 T.2.2 = 0 := congrFun (congrFun (congrFun (congrFun d 2) T.1) T.2.1) T.2.2
    unfold diff262 at e
    rw [selectedV7264Alt] at e
    exact e
  have face (r : ℕ) :
      side270 r T =
      (pack242 s (m := 1) (![i,j,l] ∘ skip263 1 r),
       g.comp ⟨M₀ (![i,j,l] ∘ skip263 1 r),_root_.stdSimplex.continuous_map _⟩,
       three271 a b c t ∘ skip242 r) := by
    refine Prod.ext ?_ (Prod.ext ?_ rfl)
    · apply ContinuousMap.ext
      intro x
      change s (M₀ ![i,j,l] (M₀ (skip263 1 r) x)) = _
      rw [_root_.stdSimplex.map_comp_apply]
      rfl
    apply ContinuousMap.ext
    intro x
    change g (M₀ ![i,j,l] (M₀ (skip263 1 r) x)) = _
    rw [_root_.stdSimplex.map_comp_apply]
    rfl
  have p0 : (![i,j,l] ∘ skip263 1 0) = ![j,l] := by funext u; fin_cases u <;> rfl
  have p1 : (![i,j,l] ∘ skip263 1 1) = ![i,l] := by funext u; fin_cases u <;> rfl
  have p2 : (![i,j,l] ∘ skip263 1 2) = ![i,j] := by funext u; fin_cases u <;> rfl
  have q0 : three271 a b c t ∘ skip242 0 = two271 b c t := by
    funext u; match u with | 0 | 1 | _+2 => rfl
  have q1 : three271 a b c t ∘ skip242 1 = two271 a c t := by
    funext u; match u with | 0 | 1 | _+2 => rfl
  have q2 : three271 a b c t ∘ skip242 2 = two271 a b t := by
    funext u; match u with | 0 | 1 | _+2 => rfl
  rw [triangle270,face 0,face 1,face 2,p0,p1,p2,q0,q1,q2,map_add,map_sub] at h
  exact h

theorem selectedV7275Straight (K : Mark262) (s : Sim231 U 1) (g : C(D 1,Real252)) (a b : Bool) (t : Labels252) :
    wrap275 K s g 0 1 a b t = K 1 s g (two271 a b t) := by
  have e : (⟨M₀ (![0,1] : Fin 2 → Fin 2),_root_.stdSimplex.continuous_map _⟩ : C(D 1,D 1)) =
      ContinuousMap.id _ := by
    apply ContinuousMap.ext
    intro z
    change M₀ (![0,1] : Fin 2 → Fin 2) z = z
    rw [show (![0,1] : Fin 2 → Fin 2) = id by funext k; fin_cases k <;> rfl,
      _root_.stdSimplex.map_id_apply]
  unfold wrap275 pack242
  rw [e,selectedV7270Cost]
  rfl


local notation "V₅" => _root_.stdSimplex.vertex

def vert275 (K : Mark262) (x : U) (z : Real252) (a b : Bool) (t : Labels252) :=
  K 1 (ContinuousMap.const _ x) (ContinuousMap.const _ z) (two271 a b t)

theorem selectedV7275Vertical (K : Mark262) (s : Sim231 U 1) (g : C(D 1,Real252))
    (i : Fin 2) (a b : Bool) (t : Labels252) :
    wrap275 K s g i i a b t = vert275 K (s (V₅ i)) (g (V₅ i)) a b t := by
  have e : (⟨M₀ (![i,i] : Fin 2 → Fin 2),_root_.stdSimplex.continuous_map _⟩ : C(D 1,D 1)) =
      ContinuousMap.const _ (V₅ i) := by
    apply ContinuousMap.ext
    intro z
    change M₀ (![i,i] : Fin 2 → Fin 2) z = V₅ i
    rw [show (![i,i] : Fin 2 → Fin 2) = ⇑(OrderHom.const (Fin 2) i) by
      funext k; fin_cases k <;> rfl]
    exact selectedV7223Const i z
  unfold wrap275 pack242
  rw [e,selectedV7270Cost]
  rfl

theorem selectedV7275Aligned (K : Mark262) (h : hidden272 K) (s : Sim231 U 1)
    (g : C(D 1,Real252)) (L : C(D 1,Up272)) (p : ∀ z, down272 (L z) = g z)
    (t : Labels252) :
    K 1 s g (two271 (bit272 (L (V₅ 0))) (bit272 (L (V₅ 1))) t) = 0 ∧
    K 1 s g (two271 (!(bit272 (L (V₅ 0)))) (!(bit272 (L (V₅ 1)))) t) = 0 := by
  constructor
  · exact h _ _ _ _ ⟨L,p,fun i => by fin_cases i <;> rfl⟩
  let R : C(D 1,Up272) := ⟨flip272 ∘ L,selectedV7272Turn.comp L.continuous⟩
  have q (z) : down272 (R z) = g z :=
    ((selectedV7272Fibers _ _).mpr (Or.inr rfl)).trans (p z)
  refine h _ _ _ _ ⟨R,q,?_⟩
  intro i
  change bit272 (flip272 (L (V₅ i))) = _
  rw [selectedV7272Bit]
  fin_cases i <;> rfl

def charge275 (K : Mark262) (x : U) (y : Up272) (t : Labels252) :=
  vert275 K x (down272 y) (bit272 y) (!(bit272 y)) t

theorem selectedV7275Path (K : Mark262) (h : hidden272 K) (d : delta271 K = 0)
    (x : U) (L : C(D 1,Up272)) (t : Labels252) :
    charge275 K x (L (V₅ 0)) t = charge275 K x (L (V₅ 1)) t := by
  let s : Sim231 U 1 := ContinuousMap.const _ x
  let g : C(D 1,Real252) := ⟨down272 ∘ L,selectedV7272Double.continuous.comp L.continuous⟩
  let a := bit272 (L (V₅ 0))
  let b := bit272 (L (V₅ 1))
  obtain ⟨u,v⟩ := selectedV7275Aligned K h s g L (fun _ => rfl) t
  have l := selectedV7275Prism K d s g 0 0 1 a (!a) (!b) t
  have r := selectedV7275Prism K d s g 0 1 1 a b (!b) t
  rw [selectedV7275Straight,selectedV7275Vertical,v] at l
  rw [selectedV7275Vertical,selectedV7275Straight K s g a b t,u] at r
  change vert275 K (s (V₅ 0)) (g (V₅ 0)) a (!a) t =
    vert275 K (s (V₅ 1)) (g (V₅ 1)) b (!b) t
  omega

theorem selectedV7275Collapse (K : Mark262) (h : hidden272 K) (d : delta271 K = 0)
    (x : U) (y : Up272) (t : Labels252) :
    charge275 K x y t = charge275 K x (contract272 y 1) t := by
  let L : C(D 1,Up272) := ⟨fun z => contract272 y (J z),
    selectedV7272Contract.comp (continuous_const.prodMk stdSimplexHomeomorphUnitInterval.continuous)⟩
  have e := selectedV7275Path K h d x L t
  change charge275 K x (contract272 y (J (V₅ 0))) t =
    charge275 K x (contract272 y (J (V₅ 1))) t at e
  rwa [stdSimplexHomeomorphUnitInterval_zero,stdSimplexHomeomorphUnitInterval_one,
    (selectedV7272EndsUp y y).1] at e

theorem selectedV7275Charge (K : Mark262) (h : hidden272 K) (d : delta271 K = 0)
    (x : U) (y : Up272) (t : Labels252) : charge275 K x y t = 0 := by
  have e := selectedV7275Collapse K h d x y t
  rw [(selectedV7272EndsUp y (flip272 y)).2,← selectedV7275Collapse K h d x (flip272 y)] at e
  unfold charge275 at e ⊢
  rw [selectedV7272Bit,Bool.not_not,
    show down272 (flip272 y) = down272 y from (selectedV7272Fibers _ _).mpr (Or.inr rfl)] at e
  let s : Sim231 U 1 := ContinuousMap.const _ x
  let g : C(D 1,Real252) := ContinuousMap.const _ (down272 y)
  have u := (selectedV7275Aligned K h s g (ContinuousMap.const _ y) (fun _ => rfl) t).1
  have r := selectedV7275Prism K d s g 0 0 0 (bit272 y) (!(bit272 y)) (bit272 y) t
  rw [selectedV7275Vertical,selectedV7275Vertical,selectedV7275Vertical] at r
  change vert275 K x (down272 y) (bit272 y) (bit272 y) t = 0 at u
  change vert275 K x (down272 y) (!(bit272 y)) (bit272 y) t -
    vert275 K x (down272 y) (bit272 y) (bit272 y) t +
    vert275 K x (down272 y) (bit272 y) (!(bit272 y)) t = 0 at r
  omega

theorem selectedV7275Fiber (z : Real252) (a : Bool) :
    ∃ y, down272 y = z ∧ bit272 y = a := by
  obtain ⟨y,rfl⟩ := selectedV7272Surj z
  by_cases e : bit272 y = a
  · exact ⟨y,rfl,e⟩
  refine ⟨flip272 y,(selectedV7272Fibers _ _).mpr (Or.inr rfl),?_⟩
  rw [selectedV7272Bit]
  cases k : bit272 y <;> cases a <;> simp_all

theorem selectedV7275Zero (K : Mark262) (h : hidden272 K) (s : Sim231 U 0)
    (g : C(D 0,Real252)) (b : Labels252) : K 0 s g b = 0 := by
  obtain ⟨y,p,q⟩ := selectedV7275Fiber (g (center251 0)) (b 0)
  refine h _ _ _ _ ⟨ContinuousMap.const _ y,fun z => p.trans (congrArg g
    (selectedV7269Point _ z)),?_⟩
  intro i
  fin_cases i
  exact q

theorem selectedV7275Vanish (K : Mark262) (h : hidden272 K) (d : delta271 K = 0)
    (x : U) (z : Real252) (a b : Bool) (t : Labels252) : vert275 K x z a b t = 0 := by
  obtain ⟨y,rfl,rfl⟩ := selectedV7275Fiber z a
  by_cases e : b = bit272 y
  · subst b
    exact (selectedV7275Aligned K h (ContinuousMap.const _ x)
      (ContinuousMap.const _ (down272 y)) (ContinuousMap.const _ y) (fun _ => rfl) t).1
  have w : b = !(bit272 y) := by cases k : bit272 y <;> cases b <;> simp_all
  rw [w]
  exact selectedV7275Charge K h d x y t

theorem selectedV7275One (K : Mark262) (h : hidden272 K) (d : delta271 K = 0)
    (s : Sim231 U 1) (g : C(D 1,Real252)) (b : Labels252) : K 1 s g b = 0 := by
  obtain ⟨L,p⟩ := selectedV7272Lift g
  let a := bit272 (L (V₅ 0))
  let c := bit272 (L (V₅ 1))
  let t := tail274 1 b
  have u := (selectedV7275Aligned K h s g L p t).1
  have l := selectedV7275Prism K d s g 0 0 1 (b 0) a c t
  have r := selectedV7275Prism K d s g 0 1 1 (b 0) (b 1) c t
  have e : two271 (b 0) (b 1) t = b := by funext i; match i with | 0 | 1 | _+2 => rfl
  rw [selectedV7275Straight,selectedV7275Vertical,selectedV7275Vanish K h d,u] at l
  rw [selectedV7275Vertical,selectedV7275Vanish K h d,selectedV7275Straight K s g (b 0) (b 1) t,e] at r
  omega

section Based
local instance simple275 : SimplyConnectedSpace U := selectedV7230Simply
open KUOS.Architecture.QiC60SharedEdgeV7120 KUOS.Architecture.QiC60KanV7240
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
attribute [local instance] group270 vertexGroup270 ring270 vertexRing270

abbrev Base275 := {b : C(X₀,X₀) // b (down230 base230) = down230 base230 ∧
  ∃ f : Map259, f.bot = b}

theorem selectedV7275Unique (f g : Map259) (e : f.bot = g.bot)
    (d : f.top base230 = g.top base230) : f = g := by
  have a (x) : down230 (f.top x) = down230 (g.top x) := by rw [f.down,g.down,e]
  have h : f.top = g.top := DFunLike.coe_injective (selectedV7230Universal.1.eq_of_comp_eq
    f.top.continuous g.top.continuous (funext a) base230 d)
  cases f; cases g
  rw [Map259.mk.injEq]
  exact ⟨e,h⟩

theorem selectedV7275Lift (b : Base275) :
    ∃! f : Map259, f.bot = b.val ∧ f.top base230 = base230 := by
  obtain ⟨g,r⟩ := b.property.2
  have k : down230 (g.top base230) = down230 base230 := by rw [g.down,r,b.property.1]
  have e : down230.comp (ContinuousMap.const (D 0) (g.top base230)) =
      down230.comp (ContinuousMap.const (D 0) base230) := ContinuousMap.ext fun _ => k
  rcases selectedV7238Sheet _ _ e with a|a
  · have d : g.top base230 = base230 := DFunLike.congr_fun a (center251 0)
    exact ⟨g,⟨r,d⟩,fun f h => selectedV7275Unique f g (h.1.trans r.symm) (h.2.trans d.symm)⟩
  have d : g.top base230 = deck233.hom base230 := DFunLike.congr_fun a (center251 0)
  have w : (compose259 turn274 g).top base230 = base230 := by
    change deck233.hom (g.top base230) = _
    rw [d]
    exact ConcreteCategory.congr_hom selectedV7233Deck base230
  exact ⟨compose259 turn274 g,⟨r,w⟩,fun f h =>
    selectedV7275Unique f _ (h.1.trans r.symm) (h.2.trans w.symm)⟩

def lift275 (b : Base275) := (selectedV7275Lift b).exists.choose

theorem selectedV7275Spec (b : Base275) :
    (lift275 b).bot = b.val ∧ (lift275 b).top base230 = base230 :=
  (selectedV7275Lift b).exists.choose_spec

def id275 : Base275 := ⟨id259.bot,rfl,id259,rfl⟩

def comp275 (b c : Base275) : Base275 :=
  ⟨b.val.comp c.val,by rw [ContinuousMap.comp_apply,c.property.1,b.property.1],
    compose259 (lift275 b) (lift275 c),by
      change (lift275 b).bot.comp (lift275 c).bot = _
      rw [(selectedV7275Spec b).1,(selectedV7275Spec c).1]⟩

theorem selectedV7275Composition (b c : Base275) :
    lift275 (comp275 b c) = compose259 (lift275 b) (lift275 c) := by
  apply (selectedV7275Lift _).unique (selectedV7275Spec _)
  change (lift275 b).bot.comp (lift275 c).bot = b.val.comp c.val ∧
    (lift275 b).top ((lift275 c).top base230) = base230
  rw [(selectedV7275Spec b).1,(selectedV7275Spec c).1,(selectedV7275Spec c).2,(selectedV7275Spec b).2]
  exact ⟨rfl,rfl⟩

inductive BasedOp275 : Type where
  | space

instance basedCategory275 : Category.{0} BasedOp275 where
  Hom _ _ := Base275
  id _ := id275
  comp b c := comp275 b c
  id_comp _ := Subtype.ext rfl
  comp_id _ := Subtype.ext rfl
  assoc _ _ _ := Subtype.ext rfl

def based275 : BasedOp275 ⥤ LiftOp271 where
  obj _ := .space
  map b := lift275 b
  map_id _ := (selectedV7275Lift id275).unique (selectedV7275Spec id275) (show id259.bot = id275.val ∧ id259.top base230 = base230 from ⟨rfl,rfl⟩)
  map_comp b c := selectedV7275Composition b c

def natural275 : based275 ⋙ localFunctor271 ≅ based275 ⋙ vertexFunctor271 :=
  NatIso.ofComponents (fun _ => ringIso271) (by
    intro X Y f
    apply ConcreteCategory.hom_ext
    intro x
    exact (selectedV7270Natural (lift275 f) x).symm)

theorem selectedV7275Natural (x : Total270) :
    natural275.hom.app BasedOp275.space x = comparison270 x := rfl
end Based

section Trees
variable {Z Y ι κ τ : Type} [TopologicalSpace Z] [TopologicalSpace Y]

def subst275 (f : ι → Blend274 Z κ) : Blend274 Z ι → Blend274 Z κ
  | .leaf i => f i
  | .node t l r => .node t (subst275 f l) (subst275 f r)

theorem selectedV7275Assoc (f : ι → Blend274 Z κ) (g : κ → Blend274 Z τ)
    (b : Blend274 Z ι) :
    subst275 g (subst275 f b) = subst275 (fun i => subst275 g (f i)) b := by
  induction b with
  | leaf => rfl
  | node t u v a d => rw [subst275,subst275,a,d,subst275]

theorem selectedV7275Unit (b : Blend274 Z ι) :
    subst275 Blend274.leaf b = b := by
  induction b with
  | leaf => rfl
  | node t u v a d => rw [subst275,a,d]

theorem selectedV7275Eval (F : κ → C(Z,Metric248 n)) (f : ι → Blend274 Z κ)
    (b : Blend274 Z ι) :
    blend274 F (subst275 f b) = blend274 (fun i => blend274 F (f i)) b := by
  induction b with
  | leaf => rfl
  | node t u v a d => rw [subst275,blend274,a,d,blend274]

def reparam275 (ρ : C(Y,Z)) : Blend274 Z ι → Blend274 Y ι
  | .leaf i => .leaf i
  | .node t u v => .node (t.comp ρ) (reparam275 ρ u) (reparam275 ρ v)

theorem selectedV7275BaseChange (ρ : C(Y,Z)) (f : ι → Blend274 Z κ) (b : Blend274 Z ι) :
    reparam275 ρ (subst275 f b) = subst275 (fun i => reparam275 ρ (f i)) (reparam275 ρ b) := by
  induction b with
  | leaf => rfl
  | node t u v a d => rw [subst275,reparam275,a,d,reparam275,subst275]

theorem selectedV7275Cube (ρ : C(Y,Z)) (F : ι → C(Z,Metric248 n)) (b : Blend274 Z ι) :
    (blend274 F b).comp ρ = blend274 (fun i => (F i).comp ρ) (reparam275 ρ b) := by
  induction b with
  | leaf => rfl
  | node t u v a d =>
    apply ContinuousMap.ext
    intro y
    exact selectedV7272Cubical _ _ _ _ ρ a d y (t (ρ y))
end Trees

local notation "Y₅" => Above272 U

def geom275 (A : Finite275) := read272 empty274 (diag275 A)

theorem selectedV7275Geometry (A : Mark262) (t : Labels252) :
    geom275 (slice275 A t) = read272 t A := by
  funext j
  apply selectedV7231Ext
  intro s
  rw [geom275,selectedV7275Reset,selectedV7272ReadBasis,selectedV7272ReadBasis]
  have e : set274 j (labels272 s empty274) t = labels272 s t := by
    funext i
    by_cases d : i ≤ j <;> simp [set274,labels272,d]
  change A j _ _ (set274 j (labels272 s empty274) t) = _
  rw [e]
  rfl

theorem selectedV7275Onto (F : All257 Y₅) :
    geom275 (slice275 (write272 (fun _ => F)) empty274) = F := by
  rw [selectedV7275Geometry,selectedV7272Split]

theorem selectedV7275Invisible (A : Finite275) :
    hidden272 (diag275 A) ↔ geom275 A = 0 := by
  rw [selectedV7272Kernel]
  refine ⟨fun h => h empty274,?_⟩
  intro h t
  rw [← selectedV7275Geometry,selectedV7275Diagonal,h]

theorem selectedV7275Differential (A : Finite275) :
    geom275 (d275 A) = diff257 Y₅ (geom275 A) := by
  rw [d275,selectedV7275Geometry,selectedV7272Chain]
  rfl

theorem selectedV7275Multiply (p q : ℕ) (A B : Finite275) :
    geom275 (product275 p q A B) = aw273 p q (geom275 A) (geom275 B) := by
  rw [product275,selectedV7275Geometry,selectedV7274Cup]
  rfl

theorem selectedV7275Preserve (i : ℤ) (A : Finite275) (h : markedRel262 i (diag275 A)) :
    geom275 A ∈ (over272 U).level i := by
  intro j
  apply (AddSubgroup.closure_le _).mpr
  rintro _ ⟨s,a,rfl⟩
  apply AddMonoidHom.mem_ker.mpr
  rw [geom275,selectedV7272ReadBasis]
  have d : 0 < i := (a ⟨center251 j,rfl⟩).1
  apply h _ _ _ _ (i-1).toNat (by omega)
  rintro _ ⟨z,rfl⟩
  exact (a ⟨z,rfl⟩).2

theorem selectedV7275Section (i : ℤ) (F : All257 Y₅) (h : F ∈ (over272 U).level i) :
    markedRel262 i (write272 (fun _ => F)) := by
  classical
  intro j s g b k u a
  rw [write272]
  split
  · rename_i d
    let w : Allowed272 j := ⟨(s,g,b),d⟩
    let v := (alignedIso272 j).symm w
    have e : (record272 v.1 v.2).2.1 = g :=
      congrArg (fun x : Allowed272 j => x.val.2.1) ((alignedIso272 j).apply_symm_apply w)
    have p : basis231 v.1 ∈ support256 _ (filter272 U i) j := by
      apply AddSubgroup.subset_closure
      refine ⟨v.1,?_,rfl⟩
      rintro _ ⟨z,rfl⟩
      apply selectedV7257Skeletal (proj271 U ∘ forget272 U) (show (k : ℤ)+1 ≤ i by omega)
      refine ⟨by omega,?_⟩
      rw [show ((k : ℤ)+1-1).toNat = k by omega]
      change (record272 v.1 v.2).2.1 z ∈ layer252 k
      rw [e]
      exact a ⟨z,rfl⟩
    exact AddMonoidHom.mem_ker.mp (h j p)
  rfl

theorem selectedV7275Strict (i : ℤ) (F : All257 Y₅) :
    F ∈ (over272 U).level i ↔ ∃ A, markedRel262 i (diag275 A) ∧ geom275 A = F := by
  constructor
  · intro h
    exact ⟨_,(selectedV7275Filter i _).mp (selectedV7275Section i F h) empty274,
      selectedV7275Onto F⟩
  rintro ⟨A,h,rfl⟩
  exact selectedV7275Preserve i A h
#print axioms selectedV7275Head
#print axioms selectedV7275Cons
#print axioms selectedV7275Restore
#print axioms selectedV7275Slice
#print axioms selectedV7275Assemble
#print axioms selectedV7275Reset
#print axioms selectedV7275Diagonal
#print axioms selectedV7275Ext
#print axioms selectedV7275Chain
#print axioms selectedV7275Square
#print axioms selectedV7275Face
#print axioms selectedV7275Kernel
#print axioms selectedV7275Exact
#print axioms selectedV7275Acyclic
#print axioms selectedV7275Sub
#print axioms selectedV7275CupReset
#print axioms selectedV7275Product
#print axioms selectedV7275Filter
#print axioms selectedV7275Prism
#print axioms selectedV7275Straight
#print axioms selectedV7275Vertical
#print axioms selectedV7275Aligned
#print axioms selectedV7275Path
#print axioms selectedV7275Collapse
#print axioms selectedV7275Charge
#print axioms selectedV7275Fiber
#print axioms selectedV7275Zero
#print axioms selectedV7275Vanish
#print axioms selectedV7275One
#print axioms selectedV7275Unique
#print axioms selectedV7275Lift
#print axioms selectedV7275Spec
#print axioms selectedV7275Composition
#print axioms selectedV7275Natural
#print axioms selectedV7275Assoc
#print axioms selectedV7275Unit
#print axioms selectedV7275Eval
#print axioms selectedV7275BaseChange
#print axioms selectedV7275Cube
#print axioms selectedV7275Geometry
#print axioms selectedV7275Onto
#print axioms selectedV7275Invisible
#print axioms selectedV7275Differential
#print axioms selectedV7275Multiply
#print axioms selectedV7275Preserve
#print axioms selectedV7275Section
#print axioms selectedV7275Strict
end
end KUOS.Architecture.QiC60KanV7275
