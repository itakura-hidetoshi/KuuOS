import KUOS.Architecture.QiC60KanV7_272

/-! Normalized bar retraction and integral defects of marked descent.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7273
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
def zig273 (a : Bool) : ℕ → List Bool
  | 0 => [a]
  | j+1 => a :: zig273 (!a) j

theorem selectedV7273Length (a : Bool) (j : ℕ) : (zig273 a j).length = j+1 := by
  induction j generalizing a with
  | zero => rfl
  | succ j ih => rw [zig273,List.length_cons,ih]

theorem selectedV7273Flip (a : Bool) (j : ℕ) :
    (zig273 a j).map Bool.not = zig273 (!a) j := by
  induction j generalizing a with
  | zero => rfl
  | succ j ih => rw [zig273,List.map_cons,ih]; rfl

def repeat273 (l : List Bool) := ∃ x a y, l = x ++ a::a::y

theorem selectedV7273Clean (a : Bool) (j : ℕ) : ¬ repeat273 (zig273 a j) := by
  induction j generalizing a with
  | zero =>
    rintro ⟨x,b,y,h⟩
    have d := congrArg List.length h
    simp [zig273] at d
    omega
  | succ j ih =>
    rintro ⟨x,b,y,h⟩
    rw [zig273] at h
    cases x with
    | nil =>
      cases j <;> cases a <;> simp [zig273] at h <;> grind
    | cons c x =>
      exact ih (!a) ⟨x,b,y,(List.cons.inj h).2⟩

theorem selectedV7273Classify (a : Bool) (l : List Bool) :
    repeat273 (a::l) ∨ a::l = zig273 a l.length := by
  induction l generalizing a with
  | nil => exact Or.inr rfl
  | cons b l ih =>
    by_cases e : a = b
    · subst b
      exact Or.inl ⟨[],a,l,rfl⟩
    have k : b = !a := by cases a <;> cases b <;> simp_all
    rcases ih b with ⟨x,c,y,h⟩|h
    · exact Or.inl ⟨a::x,c,y,congrArg (List.cons a) h⟩
    right
    rw [List.length_cons,zig273,← k,← h]

def invariant273 (f : Fn248 Bool) := ∀ l, f (l.map Bool.not) = f l

open Classical in
def form273 (c : ℕ → ℤ) (l : List Bool) :=
  if repeat273 l then 0 else c (l.length-1)

theorem selectedV7273Form (c : ℕ → ℤ) (a : Bool) (j : ℕ) :
    form273 c (zig273 a j) = c j := by
  rw [form273,if_neg (selectedV7273Clean _ _),selectedV7273Length,Nat.add_sub_cancel]

theorem selectedV7273Reduced (c : ℕ → ℤ) : reduced248 (form273 c) := by
  intro x a y
  rw [form273,if_pos (show repeat273 _ from ⟨x,a,y,rfl⟩)]

theorem selectedV7273Invariant (c : ℕ → ℤ) : invariant273 (form273 c) := by
  rintro (_|⟨a,l⟩)
  · rfl
  rcases selectedV7273Classify a l with ⟨x,b,y,h⟩|h
  · rw [h,List.map_append,List.map_cons,List.map_cons,
      selectedV7273Reduced,selectedV7273Reduced]
  rw [h,selectedV7273Flip,selectedV7273Form,selectedV7273Form]

theorem selectedV7273Ends (f : Fn248 Bool) (d : reduced248 f) (a : Bool) (j : ℕ) :
    faces248 f (zig273 a (j+1)) =
      f (zig273 (!a) j) + (-1 : ℤ)^(j+1) * f (zig273 a j) := by
  induction j generalizing f a with
  | zero => simp [zig273,faces248,sub_eq_add_neg]
  | succ j ih =>
    rw [zig273,faces248,ih (fun l => f (a::l)) (fun x b y => d (a::x) b y)]
    have z : f (a::zig273 (!(!a)) j) = 0 := by
      rw [Bool.not_not]
      cases j with
      | zero => exact d [] a []
      | succ j => exact d [] a (zig273 (!a) j)
    rw [z,zero_add,← show zig273 a (j+1) = a::zig273 (!a) j from rfl,pow_succ _ (j+1)]
    ring

def next273 (c : ℕ → ℤ) : ℕ → ℤ
  | 0 => 0
  | j+1 => c j + (-1 : ℤ)^(j+1) * c j

theorem selectedV7273Differential (c : ℕ → ℤ) (l : List Bool) (h : 2 ≤ l.length) :
    faces248 (form273 c) l = form273 (next273 c) l := by
  cases l with
  | nil => simp at h
  | cons a l =>
    rcases selectedV7273Classify a l with ⟨x,b,y,e⟩|e
    · have u := selectedV7248NormChain (form273 c) (a::l) h
      rw [selectedV7248Reduced _ (selectedV7273Reduced c)] at u
      rw [← u,e,selectedV7248Degenerate,selectedV7273Reduced]
    cases l with
    | nil => simp at h
    | cons b l =>
      rw [e,List.length_cons,selectedV7273Ends _ (selectedV7273Reduced c),
        selectedV7273Form,selectedV7273Form,selectedV7273Form,next273]

theorem selectedV7273Normalize (f : Fn248 Bool) (h : invariant273 f) :
    invariant273 (norm248 f) := by
  have a : intertwine249 Bool.not 1 f f := fun l => by rw [h,one_mul]
  intro l
  exact (selectedV7249Norm _ _ f f a l).trans (one_mul _)

theorem selectedV7273Even (f : Fn248 Bool) (h : invariant273 f) (j : ℕ) :
    norm248 (faces248 f) (zig273 false (2*j+2)) =
      2 * norm248 f (zig273 false (2*j+1)) := by
  rw [selectedV7248NormChain _ _ (by rw [selectedV7273Length]; omega),
    selectedV7273Ends _ (selectedV7248Degenerate f) false (2*j+1),
    ← selectedV7273Flip,selectedV7273Normalize f h]
  rw [show 2*j+1+1 = 2*(j+1) by omega,pow_mul]
  norm_num
  ring

def sample273 (A : Mark262) : Fn248 Bool
  | [] => 0
  | a::l => A l.length (const264 _) (cell262 _ (read249 false (a::l))) (fun _ => false)

theorem selectedV7273Sample (A : Mark262) (n : ℕ) (b : Labels252) :
    sample273 A (trace249 (n+1) b) = A n (const264 _) (cell262 _ b) (fun _ => false) := by
  have h : cell262 n (read249 false (trace249 (n+1) b)) = cell262 n b := by
    apply ContinuousMap.ext
    intro z
    apply Subtype.ext
    change baseMap251 n (read249 false (trace249 (n+1) b)) z = baseMap251 n b z
    unfold baseMap251
    rw [selectedV7251TraceEq _ _ b (selectedV7249Read _ _ _)]
  have d (l : List Bool) (e : l.length = n+1) :
      sample273 A l = A n (const264 _) (cell262 _ (read249 false l)) (fun _ => false) := by
    cases l with
    | nil => simp at e
    | cons c l =>
      have k : l.length = n := Nat.succ.inj e
      subst n
      rfl
  rw [d _ (selectedV7250Trace _ _),h]

theorem selectedV7273SampleInv (A : Mark262) : invariant273 (sample273 A) := by
  intro l
  cases l with
  | nil => rfl
  | cons a l =>
    let b := read249 false (a::l)
    have e : trace249 (l.length+1) b = a::l := selectedV7251List false (a::l)
    rw [← e,selectedV7250MapTrace,selectedV7273Sample,selectedV7273Sample]
    have k : cell262 l.length (Bool.not ∘ b) = cell262 l.length b :=
      ContinuousMap.ext fun x => Subtype.ext (selectedV7252Deck _ _ _)
    rw [k]

theorem selectedV7273SampleDiff (A : Mark262) (l : List Bool) :
    sample273 (delta271 A) l = faces248 (sample273 A) l := by
  match l with
  | [] => rfl
  | [_] => rfl
  | a::b::l =>
    let d := read249 false (a::b::l)
    have e : trace249 (l.length+2) d = a::b::l := selectedV7251List false (a::b::l)
    rw [← e,selectedV7273Sample,selectedV7249Alt]
    change diff262 A (const264 _) (cell262 (l.length+1) d) (fun _ => false) = _
    apply selectedV7242Eq
    intro i hi
    rw [selectedV7273Sample,selectedV7263Face d i hi]
    rfl

local notation "V₃" => _root_.stdSimplex.vertex

def code273 (L : C(D n,Up272)) (b : Labels252) (i : ℕ) :=
  bit272 (L (V₃ (ix242 n i))) ^^ b i

def inflate273 (f : Fn248 Bool) : Mark262 := fun j _ g b =>
  f (trace249 (j+1) (code273 (selectedV7272Lift g).choose b))

theorem selectedV7273Lift (f : Fn248 Bool) (h : invariant273 f)
    (s : Sim231 U n) (g : C(D n,Real252)) (b : Labels252) (L : C(D n,Up272))
    (p : ∀ z, down272 (L z) = g z) :
    inflate273 f n s g b = f (trace249 (n+1) (code273 L b)) := by
  let A := (selectedV7272Lift g).choose
  have q (z) : down272 (A z) = down272 (L z) :=
    ((selectedV7272Lift g).choose_spec z).trans (p z).symm
  let o := center251 n
  change f (trace249 (n+1) (code273 A b)) = _
  rcases (selectedV7272Fibers _ _).mp (q o) with e|e
  · have r : ⇑A = ⇑L := selectedV7272Double.eq_of_comp_eq A.continuous L.continuous (funext q) o e
    rw [show A = L from DFunLike.coe_injective r]
  have v (z) : down272 (A z) = down272 (flip272 (L z)) :=
    (q z).trans ((selectedV7272Fibers _ _).mpr (Or.inr (selectedV7272Involutive _).symm))
  have r : ⇑A = flip272 ∘ L := selectedV7272Double.eq_of_comp_eq A.continuous
    (selectedV7272Turn.comp L.continuous) (funext v) o e
  have d : code273 A b = Bool.not ∘ code273 L b := by
    funext i
    unfold code273
    rw [r]
    simp only [Function.comp_apply,selectedV7272Bit]
    cases b i <;> cases bit272 (L (V₃ (ix242 n i))) <;> rfl
  rw [d,← selectedV7250MapTrace,h]

theorem selectedV7273Diff (f : Fn248 Bool) (h : invariant273 f)
    (s : Sim231 U (n+1)) (g : C(D (n+1),Real252)) (b : Labels252)
    (L : C(D (n+1),Up272)) (p : ∀ z, down272 (L z) = g z) :
    diff262 (inflate273 f) s g b = faces248 f (trace249 (n+2) (code273 L b)) := by
  rw [selectedV7249Alt]
  apply selectedV7242Eq
  intro i _
  rw [selectedV7273Lift f h _ _ _ (L.comp (face262 n i)) (fun _ => p _)]
  apply congrArg f
  apply selectedV7251TraceEq
  intro j hj
  have e : ix242 n j = ⟨j,hj⟩ := Fin.ext (min_eq_left (by omega))
  change (bit272 (L (M₀ (skip263 n i) (V₃ (ix242 n j)))) ^^ b (skip242 i j)) =
    (bit272 (L (V₃ (ix242 (n+1) (skip242 i j)))) ^^ b (skip242 i j))
  rw [e,_root_.stdSimplex.map_vertex]
  rfl

def point273 (a : Bool) := chart272 0 (fun _ => a) (center251 0)

theorem selectedV7273Point (a : Bool) : (point273 a).val = [(a,1)] := by
  have e : wt269 (center251 0) 0 = 1 := by
    have k := selectedV7269Weight (center251 0)
    simpa [total269] using k
  change reduce263 (raw272 0 _ _) = _
  norm_num [raw272,trace249,weighted251,e,reduce263,attach263]

theorem selectedV7273Vertex (j : ℕ) (b : Labels252) (i : Fin (j+1)) :
    chart272 j b (V₃ i) = point273 (b i.val) := by
  induction j generalizing b with
  | zero =>
    have e : wt269 (V₃ i) 0 = 1 := by
      have k := selectedV7269Weight (V₃ i)
      simpa [total269] using k
    apply Subtype.ext
    rw [selectedV7273Point]
    change reduce263 (raw272 0 b (V₃ i)) = _
    rw [show i.val = 0 by omega]
    norm_num [raw272,trace249,weighted251,e,reduce263,attach263]
  | succ j ih =>
    have d (r : ℕ) (hr : r < j+2) (x : D j) :
        chart272 (j+1) b (face262 j r x) = chart272 j (b ∘ skip242 r) x := by
      apply Subtype.ext
      apply congrArg reduce263
      change weighted251 (trace249 (j+2) b) (wt269 (face262 j r x)) = weighted251 (trace249 (j+1) (b ∘ skip242 r)) (wt269 x)
      unfold wt269
      rw [selectedV7263Delete r _ _ _ (by omega) (selectedV7263Zero r hr x)]
      apply selectedV7263Weights
      intro k hk
      have e : ix242 j k = (⟨k,hk⟩ : Fin (j+1)) := Fin.ext (min_eq_left (by omega))
      rw [e]
      exact selectedV7263Coordinate r x ⟨k,hk⟩
    have k (r : ℕ) (hr : r < j+2) (l : Fin (j+1)) :
        chart272 (j+1) b (V₃ (skip263 j r l)) = point273 (b (skip263 j r l).val) := by
      rw [← _root_.stdSimplex.map_vertex]
      change chart272 (j+1) b (face262 j r (V₃ l)) = _
      rw [d _ hr,ih,selectedV7263Skip]
      rfl
    refine Fin.cases ?_ (fun l => ?_) i
    · have e : (0 : Fin (j+2)) = skip263 j 1 0 := by
        apply Fin.ext
        rw [selectedV7263Skip]
        rfl
      rw [e]
      exact k 1 (by omega) 0
    have e : l.succ = skip263 j 0 l := by
      apply Fin.ext
      rw [selectedV7263Skip]
      simp [skip242]
    rw [e]
    exact k 0 (by omega) l

theorem selectedV7273Bit (a : Bool) :
    bit272 (point273 a) = (bit272 (point273 false) ^^ a) := by
  cases a with
  | false => rw [Bool.xor_false]
  | true =>
    have e : point273 true = flip272 (point273 false) := by
      apply Subtype.ext
      change (point273 true).val = neg263 (point273 false).val
      rw [selectedV7273Point,selectedV7273Point]
      rfl
    rw [e,selectedV7272Bit]
    cases bit272 (point273 false) <;> rfl

theorem selectedV7273Section (f : Fn248 Bool) (h : invariant273 f) (n : ℕ) (b : Labels252) :
    sample273 (inflate273 f) (trace249 (n+1) b) = f (trace249 (n+1) b) := by
  let L : C(D n,Up272) := ⟨chart272 n b,selectedV7272Continuous n b⟩
  rw [selectedV7273Sample,selectedV7273Lift f h _ _ _ L (selectedV7272Chart n b)]
  have e : trace249 (n+1) (code273 L (fun _ => false)) =
      trace249 (n+1) (fun i => bit272 (point273 false) ^^ b i) := by
    apply selectedV7251TraceEq
    intro i hi
    change (bit272 (chart272 n b (V₃ (ix242 n i))) ^^ false) = _
    rw [Bool.xor_false,selectedV7273Vertex,selectedV7273Bit,
      show (ix242 n i).val = i from min_eq_left (by omega)]
  rw [e]
  cases bit272 (point273 false) with
  | false => simp
  | true =>
    have k : (fun i => true ^^ b i) = Bool.not ∘ b := by
      funext i; cases e : b i <;> simp [e]
    rw [k,← selectedV7250MapTrace,h]

theorem selectedV7273Retract (f : Fn248 Bool) (h : invariant273 f) (z : f [] = 0) :
    sample273 (inflate273 f) = f := by
  funext l
  cases l with
  | nil => exact z.symm
  | cons a l =>
    have k := selectedV7273Section f h l.length (read249 false (a::l))
    rw [show trace249 (l.length+1) (read249 false (a::l)) = a::l from selectedV7251List false (a::l)] at k
    exact k

def defect273 (c : ℕ → ℤ) := inflate273 (form273 c)

theorem selectedV7273Hidden (c : ℕ → ℤ) (h : c 0 = 0) : hidden272 (defect273 c) := by
  rintro j s g b ⟨L,d,e⟩
  unfold defect273
  rw [selectedV7273Lift _ (selectedV7273Invariant c) _ _ _ L d]
  have a : trace249 (j+1) (code273 L b) = trace249 (j+1) (fun _ => false) := by
    apply selectedV7251TraceEq
    intro i hi
    unfold code273
    rw [e,show (ix242 j i).val = i from min_eq_left (by omega)]
    cases b i <;> rfl
  rw [a]
  cases j with
  | zero => exact (selectedV7273Form c false 0).trans h
  | succ j => exact selectedV7273Reduced c [] false _

theorem selectedV7273Chain (c : ℕ → ℤ) :
    delta271 (defect273 c) = defect273 (next273 c) := by
  funext j s g b
  cases j with
  | zero =>
    change (0 : ℤ) = form273 (next273 c) (trace249 1 _)
    unfold form273
    split <;> rfl
  | succ j =>
    obtain ⟨L,p⟩ := selectedV7272Lift g
    change diff262 (inflate273 (form273 c)) s g b =
      inflate273 (form273 (next273 c)) (j+1) s g b
    rw [selectedV7273Diff _ (selectedV7273Invariant c) _ _ _ L p,
      selectedV7273Differential _ _ (by rw [selectedV7250Trace]; omega),
      selectedV7273Lift _ (selectedV7273Invariant _) _ _ _ L p]

def detect273 (A : Mark262) (j : ℕ) :=
  norm248 (sample273 A) (zig273 false (2*j+2))

theorem selectedV7273Detect (c : ℕ → ℤ) (h : c 0 = 0) (j : ℕ) :
    detect273 (defect273 c) j = c (2*j+2) := by
  have e : form273 c [] = 0 := by unfold form273; split <;> first | rfl | exact h
  rw [detect273,defect273,selectedV7273Retract _ (selectedV7273Invariant c) e,
    selectedV7248Reduced _ (selectedV7273Reduced c),selectedV7273Form]

theorem selectedV7273Necessary (A : Mark262) (j : ℕ) :
    detect273 (delta271 A) j = 2 * norm248 (sample273 A) (zig273 false (2*j+1)) := by
  rw [detect273,show sample273 (delta271 A) = faces248 (sample273 A) from
    funext (selectedV7273SampleDiff _),selectedV7273Even _ (selectedV7273SampleInv A)]

def spike273 (m : ℕ) (a : ℤ) (j : ℕ) := if j = m then a else 0

theorem selectedV7273Spike (m : ℕ) (a : ℤ) :
    next273 (spike273 m a) = spike273 (m+1) (a + (-1 : ℤ)^(m+1)*a) := by
  funext j
  cases j with
  | zero => rfl
  | succ j =>
    by_cases e : j = m
    · subst j; simp [next273,spike273]
    simp [next273,spike273,e]

theorem selectedV7273Zero (m : ℕ) : defect273 (spike273 m 0) = 0 := by
  funext j s g b
  simp [defect273,inflate273,form273,spike273]

theorem selectedV7273Closed (j : ℕ) (a : ℤ) :
    delta271 (defect273 (spike273 (2*j+2) a)) = 0 := by
  rw [selectedV7273Chain,selectedV7273Spike,show 2*j+2+1 = 2*(j+1)+1 by omega,
    pow_succ,pow_mul]
  norm_num
  exact selectedV7273Zero _

theorem selectedV7273Order (j : ℕ) (a : ℤ) :
    (∃ A, hidden272 A ∧ delta271 A = defect273 (spike273 (2*j+2) a)) ↔ 2 ∣ a := by
  constructor
  · rintro ⟨A,_,e⟩
    have h := selectedV7273Necessary A j
    rw [e,selectedV7273Detect _ (by simp [spike273])] at h
    exact ⟨norm248 (sample273 A) (zig273 false (2*j+1)),by simpa [spike273] using h⟩
  rintro ⟨b,rfl⟩
  refine ⟨defect273 (spike273 (2*j+1) b),selectedV7273Hidden _ (by simp [spike273]),?_⟩
  have u : (-1 : ℤ)^(2*j+1+1) = 1 := by
    rw [show 2*j+1+1 = 2*(j+1) by omega,pow_mul]
    norm_num
  rw [selectedV7273Chain,selectedV7273Spike,u,one_mul,show 2*b = b+b by ring]

theorem selectedV7273NoGo (j : ℕ) :
    ∃ A, hidden272 A ∧ delta271 A = 0 ∧ (∀ n s g b, n ≠ 2*j+2 → A n s g b = 0) ∧
      ¬ ∃ B, delta271 B = A := by
  refine ⟨defect273 (spike273 (2*j+2) 1),selectedV7273Hidden _ (by simp [spike273]),
    selectedV7273Closed _ _,?_,?_⟩
  · intro n s g b e
    simp [defect273,inflate273,form273,spike273,selectedV7250Trace,e]
  rintro ⟨B,h⟩
  have u := selectedV7273Necessary B j
  rw [h,selectedV7273Detect _ (by simp [spike273])] at u
  simp only [spike273,if_true] at u
  omega

section Product
variable (E : TopCat.{0})

def aw273 {X : TopCat.{0}} (p q : ℕ) (F G : All257 X) : All257 X := fun j =>
  if e : j = p+q then e.symm ▸
    (extend231 (fun s : Sim231 X (p+q) =>
      F p (basis231 (s.comp (front269 p q))) * G q (basis231 (s.comp (back269 p q))))
      : Ch231 X (p+q) →+ ℤ)
  else 0

theorem selectedV7273Product {X : TopCat.{0}} (F G : All257 X) (s : Sim231 X (p+q)) :
    aw273 p q F G (p+q) (basis231 s) =
      F p (basis231 (s.comp (front269 p q))) * G q (basis231 (s.comp (back269 p q))) := by
  rw [aw273,dif_pos rfl]
  exact selectedV7231Basis (fun u : Sim231 X (p+q) =>
    F p (basis231 (u.comp (front269 p q))) * G q (basis231 (u.comp (back269 p q)))) s

theorem selectedV7273Multiplicative (p q : ℕ) (F G : All257 (Space271 E)) :
    (up272 E).f (aw273 p q F G) = aw273 p q ((up272 E).f F) ((up272 E).f G) := by
  funext j
  apply selectedV7231Ext
  intro s
  rw [selectedV7272Eval]
  by_cases e : j = p+q
  · subst j
    rw [selectedV7273Product,selectedV7273Product,selectedV7272Eval,selectedV7272Eval]
    rfl
  simp [aw273,e]

theorem selectedV7273Fixed (p q : ℕ) (F G : All257 (Above272 E))
    (a : invariant272 E F) (b : invariant272 E G) :
    invariant272 E (aw273 p q F G) := by
  obtain ⟨A,rfl⟩ := (selectedV7272Descent E F).mpr a
  obtain ⟨B,rfl⟩ := (selectedV7272Descent E G).mpr b
  exact (selectedV7272Descent E _).mp ⟨_,selectedV7273Multiplicative E p q A B⟩
end Product

attribute [local instance] group270 vertexGroup270 ring270 vertexRing270

def twice273 (g : Map259) := ∀ j (x : L266 true j),
  put270 (true,j) (pull266 g x) + put270 (true,j) (pull266 g x) = 0

theorem selectedV7273Descent (f g : Map259) (e : f.bot = g.bot) :
    action270 f = action270 g ↔ f.top = g.top ∨ twice273 g := by
  rcases selectedV7272Choices f g e with h|h
  · have a : f = g := by cases f; cases g; simp only [Map259.mk.injEq]; exact ⟨e,h⟩
    exact ⟨fun _ => Or.inl h,fun _ => congrArg action270 a⟩
  constructor
  · intro a
    right
    intro j x
    have u := DFunLike.congr_fun a (put270 (true,j) x)
    change pullTotal270 f (put270 (true,j) x) = pullTotal270 g (put270 (true,j) x) at u
    rw [selectedV7270Pull,selectedV7270Pull] at u
    have w : put270 (true,j) (-pull266 g x) = put270 (true,j) (pull266 g x) :=
      (congrArg (put270 (true,j)) (selectedV7272Signed f g h x).symm).trans u
    rw [map_neg] at w
    exact (neg_eq_iff_add_eq_zero.mp w)
  rintro (a|a)
  · have r : f = g := by cases f; cases g; simp only [Map259.mk.injEq]; exact ⟨e,a⟩
    rw [r]
  apply RingHom.ext
  intro x
  change pullTotal270 f x = pullTotal270 g x
  induction x using DirectSum.induction_on with
  | zero => simp
  | add x y u v => rw [map_add,map_add,u,v]
  | of i x =>
    change pullTotal270 f (put270 i x) = pullTotal270 g (put270 i x)
    rw [selectedV7270Pull,selectedV7270Pull]
    rcases i with ⟨_|_,j⟩
    · exact congrArg (put270 (false,j)) (selectedV7272Ordinary f g e x)
    exact (congrArg (put270 (true,j)) (selectedV7272Signed f g h x)).trans
      ((map_neg (put270 (true,j)) _).trans (neg_eq_iff_add_eq_zero.mpr (a j x)))

theorem selectedV7273VertexDescent (f g : Map259) (e : f.bot = g.bot) :
    vertexAction270 f = vertexAction270 g ↔ f.top = g.top ∨ twice273 g := by
  rw [← selectedV7273Descent f g e]
  constructor
  · intro d
    apply RingHom.ext
    intro x
    apply comparison270.injective
    change comparison270 (pullTotal270 f x) = comparison270 (pullTotal270 g x)
    rw [← selectedV7270Natural,← selectedV7270Natural]
    exact DFunLike.congr_fun d (comparison270 x)
  intro d
  unfold vertexAction270
  rw [d]

theorem selectedV7273Graft {Z : Type} [TopologicalSpace Z]
    (i : Fin (m+1)) {u v : Tree254 Z n} {s t : Tree254 Z m}
    (a : Relation.ReflTransGen Sub262 u v) (b : Relation.ReflTransGen Sub262 s t) :
    Relation.ReflTransGen Sub262 (.insertAt i u s) (.insertAt i v t) :=
  .single (.both i (selectedV7262Sub a) (selectedV7262Sub b))

section Square
variable {Z : Type} [TopologicalSpace Z]

def swap273 : C((Z × I) × I,(Z × I) × I) :=
  ⟨fun z => ((z.1.1,z.2),z.1.2),by fun_prop⟩

theorem selectedV7273Pointwise {Y : Type} [TopologicalSpace Y] (a b : C(Z,Metric248 n))
    (c d : C(Y,Metric248 n)) (z : Z) (y : Y) (r : I) (u : a z = c y) (v : b z = d y) :
    join272 a b (z,r) = join272 c d (y,r) := by
  change (selectedV7265Bridge
    (⟨Prod.fst,continuous_fst⟩ : C(Metric248 n × Metric248 n,Metric248 n))
    ⟨Prod.snd,continuous_snd⟩).choose ((a z,b z),r) = _
  rw [u,v]
  rfl

def interchange273 (a b c d : C(Z,Metric248 n)) :=
  join272 (join272 (join272 a b) (join272 c d))
    ((join272 (join272 a c) (join272 b d)).comp swap273)

theorem selectedV7273Interchange (a b c d : C(Z,Metric248 n)) (z : Z) (s t : I)
    (h : s = 0 ∨ s = 1 ∨ t = 0 ∨ t = 1 ∨ (a z = b z ∧ a z = c z ∧ a z = d z)) (r : I) :
    interchange273 a b c d (((z,s),t),r) =
      join272 (join272 a b) (join272 c d) ((z,s),t) := by
  unfold interchange273
  refine (selectedV7272Join _ _ ((z,s),t)).2.2 ?_ r
  change join272 (join272 a b) (join272 c d) ((z,s),t) =
    join272 (join272 a c) (join272 b d) ((z,t),s)
  rcases h with h|h|h|h|⟨u,v,w⟩
  · subst s
    rw [(selectedV7272Join _ _ _).1]
    exact selectedV7273Pointwise _ _ _ _ _ _ _ (selectedV7272Join a b z).1 (selectedV7272Join c d z).1
  · subst s
    rw [(selectedV7272Join _ _ _).2.1]
    exact selectedV7273Pointwise _ _ _ _ _ _ _ (selectedV7272Join a b z).2.1 (selectedV7272Join c d z).2.1
  · subst t
    rw [(selectedV7272Join _ _ _).1]
    symm
    exact selectedV7273Pointwise _ _ _ _ _ _ _ (selectedV7272Join a c z).1 (selectedV7272Join b d z).1
  · subst t
    rw [(selectedV7272Join _ _ _).2.1]
    symm
    exact selectedV7273Pointwise _ _ _ _ _ _ _ (selectedV7272Join a c z).2.1 (selectedV7272Join b d z).2.1
  have l := (selectedV7272Join a b z).2.2 u s
  have m' := (selectedV7272Join c d z).2.2 (v.symm.trans w) s
  have j := (selectedV7272Join a c z).2.2 v t
  have k' := (selectedV7272Join b d z).2.2 (u.symm.trans w) t
  rw [(selectedV7272Join _ _ _).2.2 (l.trans (v.trans m'.symm)),
      (selectedV7272Join _ _ _).2.2 (j.trans (u.trans k'.symm)),l,j]
end Square

def extract273 (A : Mark262) : ℕ → ℤ
  | 0 => 0
  | j+1 => norm248 (sample273 A) (zig273 false (j+1))

theorem selectedV7273Extract (A : Mark262) :
    extract273 (delta271 A) = next273 (extract273 A) := by
  funext n
  cases n with
  | zero => rfl
  | succ j =>
    rw [extract273,show sample273 (delta271 A) = faces248 (sample273 A) from
      funext (selectedV7273SampleDiff _),
      selectedV7248NormChain _ _ (by rw [selectedV7273Length]; omega),
      selectedV7273Ends _ (selectedV7248Degenerate _),← selectedV7273Flip,
      selectedV7273Normalize _ (selectedV7273SampleInv A),next273]
    cases j with
    | zero => simp [extract273]
    | succ i => rfl

theorem selectedV7273Left (c : ℕ → ℤ) (h : c 0 = 0) :
    extract273 (defect273 c) = c := by
  have e : form273 c [] = 0 := by unfold form273; split <;> first | rfl | exact h
  funext j
  cases j with
  | zero => exact h.symm
  | succ i =>
    rw [extract273,defect273,selectedV7273Retract _ (selectedV7273Invariant c) e,
      selectedV7248Reduced _ (selectedV7273Reduced c),selectedV7273Form]

def project273 (A : Mark262) := defect273 (extract273 A)

theorem selectedV7273Project (A : Mark262) :
    hidden272 (project273 A) ∧ project273 (project273 A) = project273 A ∧
    project273 (delta271 A) = delta271 (project273 A) := by
  refine ⟨selectedV7273Hidden _ rfl,?_,?_⟩
  · unfold project273
    rw [selectedV7273Left (extract273 A) rfl]
  unfold project273
  rw [selectedV7273Extract,selectedV7273Chain]

theorem selectedV7273Subtract (A B : Mark262) :
    extract273 (A-B) = extract273 A - extract273 B := by
  have e : sample273 (A-B) = sample273 A - sample273 B := by
    funext l
    cases l with
    | nil => exact (sub_self (0 : ℤ)).symm
    | cons => rfl
  funext j
  cases j with
  | zero => exact (sub_self (0 : ℤ)).symm
  | succ j => rw [extract273,e,selectedV7248NormSub]; rfl

theorem selectedV7273Residual (A : Mark262) :
    extract273 (A - project273 A) = 0 ∧
    delta271 (A - project273 A) = delta271 A - project273 (delta271 A) ∧
    (hidden272 (A - project273 A) ↔ hidden272 A) := by
  obtain ⟨h,_,e⟩ := selectedV7273Project A
  refine ⟨?_,by rw [selectedV7271Sub,e],?_⟩
  · rw [selectedV7273Subtract,project273,selectedV7273Left (extract273 A) rfl,sub_self]
  constructor
  · intro d j s g b a
    have v : A j s g b - project273 A j s g b = 0 := d j s g b a
    rwa [h j s g b a,sub_zero] at v
  intro d j s g b a
  change A j s g b - project273 A j s g b = 0
  rw [h j s g b a,d j s g b a,sub_zero]

theorem selectedV7273Double (j : ℕ) :
    let A := defect273 (spike273 (2*j+2) 1)
    (¬ ∃ B, hidden272 B ∧ delta271 B = A) ∧
      ∃ B, hidden272 B ∧ delta271 B = A + A := by
  have e : defect273 (spike273 (2*j+2) 2) =
      defect273 (spike273 (2*j+2) 1) + defect273 (spike273 (2*j+2) 1) := by
    funext n s g b
    simp only [defect273,inflate273,form273,spike273,Pi.add_apply]
    split_ifs <;> norm_num
  change (¬ ∃ B, hidden272 B ∧ delta271 B = defect273 (spike273 (2*j+2) 1)) ∧
    ∃ B, hidden272 B ∧ delta271 B = defect273 (spike273 (2*j+2) 1) + defect273 (spike273 (2*j+2) 1)
  rw [← e,selectedV7273Order,selectedV7273Order]
  norm_num
#print axioms selectedV7273Length
#print axioms selectedV7273Flip
#print axioms selectedV7273Clean
#print axioms selectedV7273Classify
#print axioms selectedV7273Form
#print axioms selectedV7273Reduced
#print axioms selectedV7273Invariant
#print axioms selectedV7273Ends
#print axioms selectedV7273Differential
#print axioms selectedV7273Normalize
#print axioms selectedV7273Even
#print axioms selectedV7273Sample
#print axioms selectedV7273SampleInv
#print axioms selectedV7273SampleDiff
#print axioms selectedV7273Lift
#print axioms selectedV7273Diff
#print axioms selectedV7273Point
#print axioms selectedV7273Vertex
#print axioms selectedV7273Bit
#print axioms selectedV7273Section
#print axioms selectedV7273Retract
#print axioms selectedV7273Hidden
#print axioms selectedV7273Chain
#print axioms selectedV7273Detect
#print axioms selectedV7273Necessary
#print axioms selectedV7273Spike
#print axioms selectedV7273Zero
#print axioms selectedV7273Closed
#print axioms selectedV7273Order
#print axioms selectedV7273NoGo
#print axioms selectedV7273Product
#print axioms selectedV7273Multiplicative
#print axioms selectedV7273Fixed
#print axioms selectedV7273Descent
#print axioms selectedV7273VertexDescent
#print axioms selectedV7273Graft
#print axioms selectedV7273Pointwise
#print axioms selectedV7273Interchange
#print axioms selectedV7273Extract
#print axioms selectedV7273Left
#print axioms selectedV7273Project
#print axioms selectedV7273Subtract
#print axioms selectedV7273Residual
#print axioms selectedV7273Double
end
end KUOS.Architecture.QiC60KanV7273
