import KUOS.Architecture.QiC60KanV7_276

/-! Bigraded integral shuffle coordinates in the marked comparison.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7277
open KUOS.Architecture.QiC60KanV7276
open KUOS.Architecture.QiC60KanV7275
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



open KUOS.Architecture.QiC60KanV7240
local notation "B" => basis231 (X := U)
local notation "O" => base230


def raw277 (s : Sim231 U n) : Fn248 (Index249 n)
  | [] => 0
  | a::l => local249 (power242 l.length) s (a::l)

theorem selectedV7277Raw (s : Sim231 U n) (l : List (Index249 n)) (e : l.length = p+1) :
    raw277 s l = local249 (power242 p) s l := by
  cases l with
  | nil => simp at e
  | cons a l =>
    have h := Nat.succ.inj e
    change l.length = p at h
    subst p
    rfl

theorem selectedV7277Natural (s : Sim231 U n) (θ : Index249 m → Index249 n) :
    intertwine249 θ 1 (raw277 (pack242 s θ)) (raw277 s) := by
  intro l
  rw [one_mul]
  cases l with
  | nil => rfl
  | cons a l =>
    let v := read249 a (a::l)
    rw [← show trace249 (l.length+1) v = a::l from selectedV7251List a (a::l),
      selectedV7250MapTrace,selectedV7277Raw _ _ (selectedV7250Trace _ _),
      selectedV7277Raw _ _ (selectedV7250Trace _ _),selectedV7249Natural]

theorem selectedV7277Closed (s : Sim231 U n) : faces248 (raw277 s) = 0 := by
  funext l
  match l with
  | [] => rfl
  | [_] => rfl
  | a::b::l =>
    have e := selectedV7259Vertical s (a::b::l) (show (a::b::l).length = l.length+2 from rfl) (raw277 s) (power242 l.length)
      (fun z h => selectedV7277Raw s z h)
    rw [e]
    exact selectedV7242Closed _ _ _

def vertical277 (s : Sim231 U n) := norm248 (raw277 s)

theorem selectedV7277Norm (s : Sim231 U n) (θ : Index249 m → Index249 n) :
    intertwine249 θ 1 (vertical277 (pack242 s θ)) (vertical277 s) :=
  selectedV7249Norm θ 1 _ _ (selectedV7277Natural s θ)

theorem selectedV7277NormClosed (s : Sim231 U n) : faces248 (vertical277 s) = 0 := by
  have e : norm248 (0 : Fn248 (Index249 n)) = 0 := by
    have d := selectedV7248NormSub (raw277 s) (raw277 s)
    rwa [sub_self,sub_self] at d
  funext l
  match l with
  | [] => rfl
  | [_] => rfl
  | a::b::l =>
    rw [vertical277,← selectedV7248NormChain _ _ (by simp),selectedV7277Closed,e]


abbrev Field277 := ∀ n : ℕ, Sim231 U n → Fn248 (Index249 n)
def natural277 (F : Field277) := ∀ {m n : ℕ} (s : Sim231 U n) (θ : Index249 m → Index249 n),
  intertwine249 θ 1 (F m (pack242 s θ)) (F n s)

def read277 (F : Field277) (q : ℕ) : Co242 q :=
  extend231 (X := U) fun s => F q s (trace249 (q+1) (ix242 q))

theorem selectedV7277Read (F : Field277) (h : natural277 F) (s : Sim231 U n)
    (l : List (Index249 n)) (e : l.length = p+1) :
    local249 (read277 F p) s l = F n s l := by
  let θ := fun i : Index249 p => read249 0 l i.val
  have u := h s θ (trace249 (p+1) (ix242 p))
  have a : trace249 (p+1) (θ ∘ ix242 p) = l := by
    calc
      _ = trace249 (p+1) (read249 0 l) := by
        apply selectedV7251TraceEq
        intro i hi
        simp [θ,ix242,min_eq_left (by omega : i ≤ p)]
      _ = l := by rw [← e,selectedV7251List]
  rw [selectedV7250MapTrace,a,one_mul] at u
  rw [local249,win242,read277,selectedV7231Basis]
  exact u.symm

def normalized277 := read277 (fun _ s => vertical277 s)
def hom277 (p : ℕ) : Field277 := fun _ s => prism248 norm248 p (raw277 s)

theorem selectedV7277Hom (p : ℕ) : natural277 (hom277 p) := by
  intro m n s θ
  exact selectedV7249Prism θ 1 norm248 norm248 (selectedV7249Norm θ 1)
    p _ _ (selectedV7277Natural s θ)

theorem selectedV7277Period (p : ℕ) :
    power242 (p+1) - normalized277 (p+1) = del242 (read277 (hom277 p) p) := by
  apply selectedV7231Ext
  intro s
  let y := trace249 (p+2) (ix242 (p+1))
  have a : y.length = p+2 := selectedV7250Trace _ _
  have b := selectedV7248Normalize (p+1) (raw277 s) y a
  have z := selectedV7248PrismSub norm248 selectedV7248NormSub (p+1) (raw277 s) (raw277 s)
  rw [sub_self,sub_self] at z
  rw [selectedV7277Closed,z,Pi.zero_apply,zero_add,selectedV7277Raw s y a] at b
  have e := selectedV7259Vertical s y a (hom277 p _ s) (read277 (hom277 p) p)
    (fun l h => (selectedV7277Read _ (selectedV7277Hom p) s l h).symm)
  change faces248 (prism248 norm248 p (raw277 s)) y = _ at e
  change faces248 (prism248 norm248 p (raw277 s)) y = _ at b
  rw [e] at b
  unfold y at b
  rw [selectedV7249Eval,selectedV7249Eval,selectedV7242Id,selectedV7242Id] at b
  rw [AddMonoidHom.sub_apply,normalized277,read277,selectedV7231Basis]
  exact b.symm

theorem selectedV7277Cycle (j : ℕ) :
    ∃ z : Ch231 U (2*j+2), boundary236 U (2*j+1) z = 0 ∧ normalized277 (2*j+2) z = 1 := by
  have e : ∃ z : Ch231 U (2*j+2), boundary236 U (2*j+1) z = 0 ∧ power242 (2*j+2) z = 1 := by
    cases j with
    | zero => exact ⟨cycle276,selectedV7276Cycle,selectedV7276Value⟩
    | succ j =>
      obtain ⟨z,h,_⟩ := selectedV7242Generator j
      exact ⟨z.val,z.property,h⟩
  obtain ⟨z,d,v⟩ := e
  refine ⟨z,d,?_⟩
  have k := DFunLike.congr_fun (selectedV7277Period (2*j+1)) z
  rw [AddMonoidHom.sub_apply,del242,AddMonoidHom.comp_apply,d,map_zero] at k
  exact (sub_eq_zero.mp k).symm.trans v

def period277 (j : ℕ) := (selectedV7277Cycle j).choose

def test277 (A : Mark262) (j : ℕ) (x : List Bool) :=
  pair276 A x (2*j+2) (period277 j)

theorem selectedV7277Invariant (A : Mark262) (j : ℕ) : invariant273 (test277 A j) := by
  intro l
  have e : pair276 A (l.map Bool.not) (2*j+2) = pair276 A l (2*j+2) := by
    apply selectedV7231Ext
    intro s
    have h := selectedV7249Grid Bool.not id 1 _ _ (selectedV7276Flip A s) l
      (trace249 (2*j+3) (ix242 (2*j+2)))
    rw [List.map_id,one_mul] at h
    rw [pair276,pair276,selectedV7231Basis,selectedV7231Basis]
    exact h
  unfold test277
  rw [e]

theorem selectedV7277Boundary (A : Mark262) (j : ℕ) :
    test277 (delta271 A) j = faces248 (test277 A j) := by
  funext l
  cases l with
  | nil =>
    have e : pair276 (delta271 A) [] (2*j+2) = 0 := by
      apply selectedV7231Ext
      intro s
      rw [pair276,selectedV7231Basis]
      rfl
    rw [test277,e]
    rfl
  | cons a l =>
    unfold test277
    have h : boundary236 U (2*j+1) (period277 j) = 0 := (selectedV7277Cycle j).choose_spec.1
    rw [selectedV7276Tensor A a l (2*j+1),AddMonoidHom.add_apply,AddMonoidHom.smul_apply,
      del242,AddMonoidHom.comp_apply,h,map_zero,smul_zero,add_zero]
    rfl

def detect277 (A : Mark262) (i j : ℕ) :=
  norm248 (test277 A j) (zig273 false (2*i+2))

theorem selectedV7277Even (A : Mark262) (i j : ℕ) :
    detect277 (delta271 A) i j = 2 * norm248 (test277 A j) (zig273 false (2*i+1)) := by
  rw [detect277,selectedV7277Boundary,selectedV7273Even _ (selectedV7277Invariant A j)]

abbrev Table277 := ℕ → ℕ → ℤ
def positive277 (w : Table277) := (∀ q, w q 0 = 0) ∧ (∀ p, w 0 p = 0)
def next277 (w : Table277) : Table277 := fun q => next273 (w q)

def bi277 (w : Table277) (s : Sim231 U n) : Bi248 Bool (Index249 n) :=
  fun x y => form273 (w (y.length-1)) x * vertical277 s y

theorem selectedV7277Clean (w : Table277) (s : Sim231 U n) : clean248 (bi277 w s) := by
  constructor
  · intro l a x y
    rw [bi277,selectedV7273Reduced,zero_mul]
  intro l b x y
  rw [bi277,vertical277,selectedV7248Degenerate,mul_zero]

theorem selectedV7277Restrict (w : Table277) (s : Sim231 U n) (θ : Index249 m → Index249 n) :
    intertwine249 (Prod.map id θ) 1 (cut248 (bi277 w (pack242 s θ))) (cut248 (bi277 w s)) := by
  apply selectedV7249Cut
  intro x y
  rw [bi277,bi277,List.map_id,List.length_map,selectedV7277Norm s θ y,one_mul,one_mul]

theorem selectedV7277Flip (w : Table277) (s : Sim231 U n) :
    intertwine249 (Prod.map Bool.not id) 1 (cut248 (bi277 w s)) (cut248 (bi277 w s)) := by
  apply selectedV7249Cut
  intro x y
  rw [bi277,bi277,List.map_id,selectedV7273Invariant,one_mul]

theorem selectedV7277Scale {T : Type} (l : List T) (f g : Fn248 T) (a : ℤ)
    (h : ∀ x : List T, x.length+1 = l.length → f x = a * g x) :
    faces248 f l = a * faces248 g l := by
  have z : faces248 (0 : Fn248 T) = 0 := by
    have d := selectedV7248Minus f f
    rwa [sub_self,sub_self] at d
  have e := selectedV7248Faces l f 0 g a (fun x e => by rw [h x e,Pi.zero_apply,zero_add])
  rwa [z,Pi.zero_apply,zero_add] at e

theorem selectedV7277Empty (w : Table277) (h : positive277 w) (s : Sim231 U n)
    (y : List (Index249 n)) : bi277 w s [] y = 0 := by
  unfold bi277 form273
  split
  · exact zero_mul _
  exact (congrArg (· * vertical277 s y) (h.1 _)).trans (zero_mul _)

theorem selectedV7277Cut (w : Table277) (h : positive277 w) (s : Sim231 U n) :
    faces248 (cut248 (bi277 w s)) = cut248 (bi277 (next277 w) s) := by
  funext l
  cases l with
  | nil => rfl
  | cons z l =>
    have u := selectedV7248CutChain (bi277 w s) (fun x => mul_zero _) z l
    rw [selectedV7277Empty w h,add_zero] at u
    rw [← u]
    apply selectedV7248CutEq
    intro a x b y _
    have v : faces248 (bi277 w s (a::x)) (b::y) = 0 := by
      rw [selectedV7277Scale _ _ (vertical277 s) (form273 (w (y.length-1)) (a::x)) (by
        intro r e
        have d : r.length = y.length := Nat.succ.inj e
        rw [bi277,d]),selectedV7277NormClosed,Pi.zero_apply,mul_zero]
    rw [tensor248,v,mul_zero,add_zero,selectedV7277Scale _ _ (form273 (w y.length))
      (vertical277 s (b::y)) (by intro r _; rw [bi277,List.length_cons,Nat.add_sub_cancel,mul_comm])]
    cases x with
    | nil =>
      have e : form273 (w y.length) [] = 0 := by
        unfold form273
        split
        · rfl
        exact h.1 _
      rw [faces248,e,faces248,sub_zero,mul_zero,bi277]
      have t : form273 (next277 w ((b::y).length - 1)) [a] = 0 := selectedV7273Form _ a 0
      rw [t,zero_mul]
    | cons d x =>
      rw [selectedV7273Differential _ _ (by simp),mul_comm,bi277,List.length_cons,
        Nat.add_sub_cancel]
      rfl

local notation "V₃" => _root_.stdSimplex.vertex
def word277 (n : ℕ) (b : Labels252) :=
  trace249 (n+1) (fun i => (b i,ix242 n i))

def mix277 (w : Table277) : Mark262 := fun n s g b =>
  cut248 (bi277 w s) (word277 n (code273 (selectedV7272Lift g).choose b))

theorem selectedV7277Complement (w : Table277) (s : Sim231 U n) (b : Labels252) :
    cut248 (bi277 w s) (word277 n (Bool.not ∘ b)) = cut248 (bi277 w s) (word277 n b) := by
  have e := selectedV7277Flip w s (word277 n b)
  rw [word277,selectedV7250MapTrace,one_mul] at e
  exact e

theorem selectedV7277Lift (w : Table277) (s : Sim231 U n)
    (g : C(D n,Real252)) (b : Labels252) (L : C(D n,Up272))
    (p : ∀ z, down272 (L z) = g z) :
    mix277 w n s g b = cut248 (bi277 w s) (word277 n (code273 L b)) := by
  let A := (selectedV7272Lift g).choose
  have q (z) : down272 (A z) = down272 (L z) :=
    ((selectedV7272Lift g).choose_spec z).trans (p z).symm
  let o := center251 n
  change cut248 (bi277 w s) (word277 n (code273 A b)) = _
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
  rw [d,selectedV7277Complement]

theorem selectedV7277Chain (w : Table277) (h : positive277 w) :
    delta271 (mix277 w) = mix277 (next277 w) := by
  funext j s g b
  cases j with
  | zero =>
    change (0 : ℤ) = cut248 (bi277 (next277 w) s) (word277 0 _)
    rw [← selectedV7277Cut w h]
    rfl
  | succ j =>
    obtain ⟨L,p⟩ := selectedV7272Lift g
    rw [selectedV7277Lift _ _ _ _ L p,← selectedV7277Cut w h,word277,selectedV7249Alt]
    change diff262 (mix277 w) s g b = _
    apply selectedV7242Eq
    intro i _
    rw [selectedV7277Lift w _ _ _ (L.comp (face262 j i)) (fun _ => p _)]
    have u := selectedV7277Restrict w s (skip263 j i)
      (word277 j (code273 (L.comp (face262 j i)) (b ∘ skip242 i)))
    rw [one_mul] at u
    refine u.symm.trans ?_
    rw [word277,selectedV7250MapTrace]
    apply congrArg (cut248 (bi277 w s))
    apply selectedV7251TraceEq
    intro k hk
    have e : ix242 j k = ⟨k,hk⟩ := Fin.ext (min_eq_left (by omega))
    refine Prod.ext ?_ ?_
    · change (bit272 (L (M₀ (skip263 j i) (V₃ (ix242 j k)))) ^^ b (skip242 i k)) =
        (bit272 (L (V₃ (ix242 (j+1) (skip242 i k)))) ^^ b (skip242 i k))
      rw [e,_root_.stdSimplex.map_vertex]
      rfl
    change skip263 j i (ix242 j k) = _
    rw [e]
    rfl

theorem selectedV7277Cell (w : Table277) (s : Sim231 U n) (b : Labels252) :
    mix277 w n s (cell262 _ b) (fun _ => false) = cut248 (bi277 w s) (word277 n b) := by
  let L : C(D n,Up272) := ⟨chart272 n b,selectedV7272Continuous n b⟩
  rw [selectedV7277Lift w _ _ _ L (selectedV7272Chart n b)]
  have e : word277 n (code273 L (fun _ => false)) =
      word277 n (fun i => bit272 (point273 false) ^^ b i) := by
    unfold word277
    apply selectedV7251TraceEq
    intro i hi
    refine Prod.ext ?_ rfl
    change (bit272 (chart272 n b (V₃ (ix242 n i))) ^^ false) = _
    rw [Bool.xor_false,selectedV7273Vertex,selectedV7273Bit,
      show (ix242 n i).val = i from min_eq_left (by omega)]
  rw [e]
  cases bit272 (point273 false) with
  | false => simp
  | true =>
    have k : (fun i => true ^^ b i) = Bool.not ∘ b := by
      funext i; cases e : b i <;> simp [e]
    rw [k,selectedV7277Complement]


theorem selectedV7277Probe (w : Table277) (s : Sim231 U n) :
    probe276 (mix277 w) s = cut248 (bi277 w s) := by
  funext l
  cases l with
  | nil => rfl
  | cons a l =>
    let v := read249 a (a::l)
    let θ := fun i : Index249 l.length => (v i.val).2
    have e := selectedV7277Restrict w s θ (word277 l.length (fun i => (v i).1))
    have u : (word277 l.length (fun i => (v i).1)).map (Prod.map id θ) = a::l := by
      rw [word277,selectedV7250MapTrace]
      refine Eq.trans ?_ (selectedV7251List a (a::l))
      apply selectedV7251TraceEq
      intro i hi
      change ((v i).1,(v (min i l.length)).2) = v i
      rw [min_eq_left (by simp at hi; omega)]
    rw [u,one_mul] at e
    rw [probe276,selectedV7277Cell]
    exact e.symm

theorem selectedV7277Pair (w : Table277) (hw : positive277 w) (x : List Bool) (q : ℕ) :
    pair276 (mix277 w) x q = form273 (w q) x • normalized277 q := by
  apply selectedV7231Ext
  intro s
  rw [pair276,selectedV7231Basis,selectedV7277Probe,AddMonoidHom.smul_apply,
    zsmul_eq_mul,Int.cast_id,normalized277,read277,selectedV7231Basis]
  cases x with
  | nil =>
    change (0 : ℤ) = _
    have h : form273 (w q) [] = 0 := by
      unfold form273
      split
      · rfl
      exact hw.1 _
    rw [h,zero_mul]
  | cons a x =>
    have e : bi277 w s (a::x) (trace249 (q+1) (ix242 q)) =
        form273 (w q) (a::x) * vertical277 s (trace249 (q+1) (ix242 q)) := by
      rw [bi277,selectedV7250Trace,Nat.add_sub_cancel]
    rw [← e,trace249,selectedV7248Reverse _ (selectedV7277Clean w s)]

theorem selectedV7277Test (w : Table277) (h : positive277 w) (j : ℕ) :
    test277 (mix277 w) j = form273 (w (2*j+2)) := by
  funext x
  have e : normalized277 (2*j+2) (period277 j) = 1 := (selectedV7277Cycle j).choose_spec.2
  rw [test277,selectedV7277Pair w h,AddMonoidHom.smul_apply,zsmul_eq_mul,Int.cast_id,e,mul_one]

theorem selectedV7277Detect (w : Table277) (h : positive277 w) (i j : ℕ) :
    detect277 (mix277 w) i j = w (2*j+2) (2*i+2) := by
  rw [detect277,selectedV7277Test w h,selectedV7248Reduced _ (selectedV7273Reduced _),
    selectedV7273Form]

theorem selectedV7277Hidden (w : Table277) (h : positive277 w) : hidden272 (mix277 w) := by
  rintro j s g b ⟨L,d,e⟩
  rw [selectedV7277Lift _ _ _ _ L d]
  let P := fun x : List Bool => ∀ a ∈ x, a = false
  have k : lower248 P := by
    intro x y a
    induction a with
    | same => exact id
    | drop => intro t i hi; exact t i (List.mem_cons_of_mem _ hi)
    | repeatHead => simp [P]
    | keep _ _ ih =>
      simp only [P,List.forall_mem_cons] at ih ⊢
      exact fun t => ⟨t.1,ih t.2⟩
    | trans _ _ a b => exact fun t => a (b t)
  apply selectedV7248Cut P k
  · intro x y p
    match x with
    | [] => exact selectedV7277Empty w h s _
    | [a] =>
      rw [bi277]
      have v : form273 (w (y.length-1)) [a] = 0 :=
        (selectedV7273Form _ a 0).trans (h.1 _)
      rw [v,zero_mul]
    | a::c::l =>
      have u : a = c := (p a (by simp)).trans (p c (by simp)).symm
      subst c
      exact (congrArg (· * vertical277 s y) (selectedV7273Reduced (w (y.length-1)) [] a l)).trans
        (zero_mul _)
  have z : (word277 j (code273 L b)).map Prod.fst = trace249 (j+1) (fun _ => false) := by
    rw [word277,selectedV7250MapTrace]
    apply selectedV7251TraceEq
    intro i hi
    change (bit272 (L (V₃ (ix242 j i))) ^^ b i) = false
    rw [e,show (ix242 j i).val = i from min_eq_left (by omega)]
    cases b i <;> rfl
  rw [z]
  have u (r : ℕ) : P (trace249 r (fun _ => false)) := by
    induction r with
    | zero => simp [P,trace249]
    | succ r ih => simpa [P,trace249] using ih
  exact u _

theorem selectedV7277Constant (w : Table277) (h : positive277 w) (n : ℕ)
    (g : C(D n,Real252)) (b : Labels252) : mix277 w n (const264 n) g b = 0 := by
  unfold mix277
  apply selectedV7248CutZero
  intro x y
  match y with
  | [] => exact mul_zero _
  | [a] =>
    change form273 (w 0) x * _ = 0
    simp [form273,h.2]
  | a::d::l =>
    let θ : Index249 n → Index249 0 := fun _ => 0
    have e := selectedV7277Norm (const264 0) θ (a::d::l)
    rw [List.map_cons,List.map_cons,one_mul] at e
    have v : vertical277 (const264 n) (a::d::l) = 0 :=
      e.symm.trans (selectedV7248Degenerate (raw277 (const264 0)) [] 0 (l.map θ))
    rw [bi277,v,mul_zero]

theorem selectedV7277Residual (w : Table277) (h : positive277 w) : kernel275 (mix277 w) := by
  refine ⟨selectedV7277Hidden w h,?_⟩
  funext t
  have e : sample273 (reset274 t (mix277 w)) = sample273 0 := by
    funext l
    cases l with
    | nil => rfl
    | cons a l =>
      rw [sample273,reset274,selectedV7277Constant w h]
      rfl
  have z : extract273 (0 : Mark262) = 0 := by
    have k := selectedV7273Subtract 0 0
    rwa [sub_self,sub_self] at k
  change extract273 (reset274 t (mix277 w)) = 0
  rw [← z]
  funext i
  cases i with
  | zero => rfl
  | succ j => rw [extract273,extract273,e]


theorem selectedV7277Reset (w : Table277) (t : Labels252) : reset274 t (mix277 w) = mix277 w := by
  funext n s g b
  unfold reset274 mix277 word277
  apply congrArg (cut248 (bi277 w s))
  apply selectedV7251TraceEq
  intro i hi
  rw [code273,code273,set274,if_pos (by omega : i ≤ n)]

theorem selectedV7277Sub (a b : Table277) :
    mix277 (a-b) = mix277 a - mix277 b := by
  funext n s g l
  unfold mix277
  apply selectedV7248Cuts
  intro x r y t
  simp only [bi277,form273,Pi.sub_apply]
  split <;> ring

def row277 (f : ℕ → ℤ) (p : ℕ) : ℤ :=
  if 2 ≤ p ∧ p % 2 = 0 then f (p/2-1) else 0

def rows277 (a : Table277) (q p : ℕ) :=
  row277 (fun j => row277 (fun i => a i j) p) q

def prior277 (a : Table277) (q p : ℕ) := rows277 a q (p+1)

theorem selectedV7277Rows (a : Table277) : positive277 (rows277 a) ∧ positive277 (prior277 a) := by
  simp [positive277,prior277,rows277,row277]

theorem selectedV7277Index (a : Table277) (i j : ℕ) :
    rows277 a (2*j+2) (2*i+2) = a i j := by
  have e (f : ℕ → ℤ) (p : ℕ) : row277 f (2*p+2) = f p := by
    rw [row277,if_pos (by omega),show (2*p+2)/2-1=p by omega]
  rw [rows277,e,e]

theorem selectedV7277Step (a : Table277) : next277 (rows277 a) = 0 := by
  funext q p
  cases p with
  | zero => rfl
  | succ p =>
    rw [next277,next273]
    by_cases h : p % 2 = 0
    · have k : (-1 : ℤ)^(p+1) = -1 := by
        rw [pow_succ,show p = 2*(p/2) by omega,pow_mul]
        norm_num
      rw [k,neg_one_mul,add_neg_cancel]
      rfl
    simp [rows277,row277,h]

theorem selectedV7277Prior (a : Table277) :
    next277 (prior277 a) = rows277 (fun i j => 2 * a i j) := by
  funext q p
  cases p with
  | zero => simp [next277,next273,rows277,row277]
  | succ p =>
    rw [next277,next273,prior277]
    by_cases h : (p+1) % 2 = 0
    · have k : (-1 : ℤ)^(p+1) = 1 := by
        rw [show p+1 = 2*((p+1)/2) by omega,pow_mul]
        norm_num
      rw [k,one_mul]
      simp only [rows277,row277]
      split_ifs <;> ring
    simp [rows277,row277,h]

def family277 (a : Table277) := mix277 (rows277 a)

theorem selectedV7277Family (a : Table277) :
    kernel275 (family277 a) ∧ delta271 (family277 a) = 0 ∧
    ∀ i j, detect277 (family277 a) i j = a i j := by
  have h := (selectedV7277Rows a).1
  refine ⟨selectedV7277Residual _ h,?_,fun i j =>
    (selectedV7277Detect _ h i j).trans (selectedV7277Index _ _ _)⟩
  rw [family277,selectedV7277Chain _ h,selectedV7277Step]
  funext n s g b
  unfold mix277
  apply selectedV7248CutZero
  intro x y
  simp [bi277,form273]

theorem selectedV7277Exact (a : Table277) :
    (∃ P, kernel275 P ∧ delta271 P = family277 a) ↔ ∀ i j, 2 ∣ a i j := by
  constructor
  · rintro ⟨P,_,e⟩ i j
    have h := selectedV7277Even P i j
    rw [e,(selectedV7277Family a).2.2] at h
    exact ⟨norm248 (test277 P j) (zig273 false (2*i+1)),h⟩
  intro d
  choose b e using d
  refine ⟨mix277 (prior277 b),selectedV7277Residual _ (selectedV7277Rows b).2,?_⟩
  rw [selectedV7277Chain _ (selectedV7277Rows b).2,selectedV7277Prior,
    show (fun i j => 2 * b i j) = a from funext fun i => funext fun j => (e i j).symm]
  rfl

def finite277 (a : Table277) := slice275 (family277 a) empty274

theorem selectedV7277Diagonal (a : Table277) :
    diag275 (finite277 a) = family277 a := by
  rw [finite277,selectedV7275Reset,family277,selectedV7277Reset]

theorem selectedV7277Finite (a : Table277) :
    residual275 (finite277 a) ∧ geom275 (finite277 a) = 0 ∧ d275 (finite277 a) = 0 := by
  obtain ⟨h,d,_⟩ := selectedV7277Family a
  have k := (selectedV7275Kernel _).mp h empty274
  refine ⟨k,(selectedV7275Invisible _).mp k.1,?_⟩
  rw [finite277,← selectedV7275Chain,d]
  rfl

theorem selectedV7277DiagonalChain (A : Finite275) :
    delta271 (diag275 A) = diag275 (d275 A) := by
  apply selectedV7275Ext
  intro t
  rw [selectedV7275Chain,selectedV7275Diagonal,selectedV7275Diagonal]

theorem selectedV7277Diff (a b : Table277) :
    finite277 a - finite277 b = finite277 (a-b) := by
  have h : rows277 (a-b) = rows277 a - rows277 b := by
    funext q p
    simp only [rows277,row277,Pi.sub_apply]
    split_ifs <;> simp
  unfold finite277 family277
  rw [h,selectedV7277Sub]
  rfl

theorem selectedV7277Parity (a b : Table277) :
    (∃ P, d275 P = finite277 a - finite277 b) ↔ ∀ i j, 2 ∣ a i j - b i j := by
  rw [selectedV7277Diff]
  constructor
  · rintro ⟨P,e⟩ i j
    have h := selectedV7277Even (diag275 P) i j
    rw [selectedV7277DiagonalChain,e,selectedV7277Diagonal,(selectedV7277Family _).2.2] at h
    exact ⟨norm248 (test277 (diag275 P) j) (zig273 false (2*i+1)),h⟩
  intro h
  obtain ⟨P,_,e⟩ := (selectedV7277Exact (a-b)).mpr h
  exact ⟨slice275 P empty274,by rw [← selectedV7275Chain,e]; rfl⟩

theorem selectedV7277Independent (a b : ℕ → ℕ → Bool) :
    (∃ P, d275 P = finite277 (fun i j => if a i j then 1 else 0) -
      finite277 (fun i j => if b i j then 1 else 0)) ↔ a = b := by
  rw [selectedV7277Parity]
  constructor
  · intro h
    funext i j
    specialize h i j
    cases u : a i j <;> cases v : b i j <;> first | rfl | norm_num [u,v] at h
  rintro rfl i j
  simp

def coord277 (A : Mark262) (j : ℕ) : ℕ → ℤ
  | 0 => 0
  | p+1 => norm248 (test277 A j) (zig273 false (p+1))

theorem selectedV7277Coord (A : Mark262) (j : ℕ) :
    coord277 (delta271 A) j = next273 (coord277 A j) := by
  funext n
  cases n with
  | zero => rfl
  | succ p =>
    rw [coord277,selectedV7277Boundary,
      selectedV7248NormChain _ _ (by rw [selectedV7273Length]; omega),
      selectedV7273Ends _ (selectedV7248Degenerate _),← selectedV7273Flip,
      selectedV7273Normalize _ (selectedV7277Invariant A j),next273]
    cases p with
    | zero => simp [coord277]
    | succ i => rfl

def compare277 (A : Finite275) := (geom275 A,coord277 (diag275 A))

theorem selectedV7277Comparison (A : Finite275) :
    compare277 (d275 A) =
      (diff257 (Above272 U) (compare277 A).1,fun j => next273 ((compare277 A).2 j)) := by
  unfold compare277
  rw [selectedV7275Differential,← selectedV7277DiagonalChain]
  exact Prod.ext rfl (funext (selectedV7277Coord _))

theorem selectedV7277Recover (a : Table277) (i j : ℕ) :
    (compare277 (finite277 a)).2 j (2*i+2) = a i j := by
  unfold compare277
  rw [selectedV7277Diagonal]
  exact (selectedV7277Family a).2.2 i j

def embed277 (r : Table277) : Table277 :=
  fun q p => row277 (fun j => r j p) q

theorem selectedV7277Embed (r : Table277) (h : ∀ j, r j 0 = 0) : positive277 (embed277 r) := by
  simp [positive277,embed277,row277,h]

theorem selectedV7277Split (r : Table277) (h : ∀ j, r j 0 = 0) :
    compare277 (slice275 (mix277 (embed277 r)) empty274) = (0,r) := by
  have k := selectedV7277Embed r h
  apply Prod.ext
  · change geom275 (slice275 (mix277 (embed277 r)) empty274) = 0
    rw [selectedV7275Geometry]
    exact (selectedV7272Kernel _).mp (selectedV7277Hidden _ k) _
  change coord277 (diag275 (slice275 (mix277 (embed277 r)) empty274)) = r
  rw [selectedV7275Reset,selectedV7277Reset]
  funext j p
  cases p with
  | zero => exact (h j).symm
  | succ p =>
    rw [coord277,selectedV7277Test _ k,selectedV7248Reduced _ (selectedV7273Reduced _),
      selectedV7273Form,embed277,row277,if_pos (by omega),show (2*j+2)/2-1=j by omega]

theorem selectedV7277Degree (a : Table277) (r : ℕ)
    (h : ∀ i j, 2*i+2+(2*j+2) ≠ r → a i j = 0) (n : ℕ) (s : Sim231 U n)
    (g : C(D n,Real252)) (b : Bits275 n) (e : n ≠ r) :
    finite277 a n s g b = 0 := by
  unfold finite277 slice275 family277 mix277
  refine (selectedV7248CutEq _ (fun _ _ => 0) _ ?_).trans
    (selectedV7248CutZero _ (fun _ _ => rfl) _)
  intro u x v y k
  rw [word277,selectedV7250Trace] at k
  have d : rows277 a y.length x.length = 0 := by
    unfold rows277 row277
    split_ifs
    · apply h
      omega
    all_goals rfl
  simp [bi277,form273,d]

def section277 (r : Table277) := slice275 (mix277 (embed277 r)) empty274

theorem selectedV7277Section (r : Table277) (h : ∀ j, r j 0 = 0) :
    d275 (section277 r) = section277 (fun j => next273 (r j)) := by
  have e : next277 (embed277 r) = embed277 (fun j => next273 (r j)) := by
    funext q p
    cases p <;> simp only [next277,embed277,row277,next273] <;> split_ifs <;> simp
  unfold section277
  rw [← selectedV7275Chain,selectedV7277Chain _ (selectedV7277Embed r h),e]

section Moving
attribute [local instance] group270 vertexGroup270 ring270 vertexRing270

def flip277 (b : Marked276) := mark276 (compose259 turn274 (recover276 b))

theorem selectedV7277Choices (a b : Marked276) (h : a.val.1 = b.val.1) :
    a = b ∨ a = flip277 b := by
  have e : (recover276 a).bot = (recover276 b).bot := by
    change (mark276 (recover276 a)).val.1 = (mark276 (recover276 b)).val.1
    rw [selectedV7276Mark,selectedV7276Mark,h]
  rcases selectedV7272Choices _ _ e with k|k
  · have u := selectedV7275Unique _ _ e (DFunLike.congr_fun k base230)
    exact Or.inl ((selectedV7276Mark a).symm.trans
      ((congrArg mark276 u).trans (selectedV7276Mark b)))
  have u := selectedV7275Unique (recover276 a) (compose259 turn274 (recover276 b)) e
    (DFunLike.congr_fun k base230)
  exact Or.inr ((selectedV7276Mark a).symm.trans (congrArg mark276 u))

theorem selectedV7277Signed (a : Marked276) (x : L266 true n) :
    pull266 (recover276 (flip277 a)) x = -pull266 (recover276 a) x := by
  rw [flip277,selectedV7276Recover]
  exact selectedV7272Signed _ _ rfl x

theorem selectedV7277Cancel (a b : Marked276) :
    compose259 (recover276 (flip277 a)) (recover276 (flip277 b)) =
      compose259 (recover276 a) (recover276 b) := by
  unfold flip277
  rw [selectedV7276Recover,selectedV7276Recover]
  apply selectedV7275Unique
  · rfl
  change deck233.hom ((recover276 a).top (deck233.hom ((recover276 b).top base230))) = _
  rw [(recover276 a).equiv]
  exact ConcreteCategory.congr_hom selectedV7233Deck _

theorem selectedV7277Transport (a b : Marked276) (x : Total270) :
    vertexAction270 (compose259 (recover276 (flip277 a)) (recover276 (flip277 b)))
      (comparison270 x) =
    comparison270 (action270 (recover276 b) (action270 (recover276 a) x)) := by
  rw [selectedV7277Cancel,selectedV7274Transport,selectedV7271Compose]
  rfl
end Moving

section Trees
variable {Z Y W ι κ : Type} [TopologicalSpace Z] [TopologicalSpace Y] [TopologicalSpace W]

theorem selectedV7277Reparam (ρ : C(Y,Z)) (tau277 : C(W,Y)) (b : Blend274 Z ι) :
    reparam275 tau277 (reparam275 ρ b) = reparam275 (ρ.comp tau277) b := by
  induction b with
  | leaf => rfl
  | node t u v a d => rw [reparam275,reparam275,a,d,reparam275] <;> rfl

def cross277 (ρ : C(Y,Z)) : C(Y × I,Z × I) :=
  ⟨fun z => (ρ z.1,z.2),(ρ.continuous.comp continuous_fst).prodMk continuous_snd⟩

theorem selectedV7277Through (ρ : C(Y,Z)) (F G : ι → C(Z,Metric248 n)) (b : Blend274 Z ι) :
    (through276 F G b).comp (cross277 ρ) =
      through276 (fun i => (F i).comp ρ) (fun i => (G i).comp ρ) (reparam275 ρ b) := by
  unfold through276
  rw [selectedV7275Cube,selectedV7277Reparam,selectedV7277Reparam]
  rfl

theorem selectedV7277Square (ρ : C(Y,Z)) (F G : ι → C(Z,Metric248 n)) (b : Blend274 Z ι)
    (y : Y) (r t : I) :
    square276 F G b ((ρ y,r),t) =
      square276 (fun i => (F i).comp ρ) (fun i => (G i).comp ρ) (reparam275 ρ b) ((y,r),t) := by
  unfold square276
  exact selectedV7273Pointwise _ _ _ _ _ _ t
    (DFunLike.congr_fun (selectedV7277Through ρ F G b) (y,r))
    (selectedV7272Cubical _ _ _ _ ρ (selectedV7275Cube ρ F b) (selectedV7275Cube ρ G b) y r)

theorem selectedV7277Nested (F G : κ → C(Z,Metric248 n)) (f : ι → Blend274 Z κ)
    (b : Blend274 Z ι) :
    square276 F G (subst275 f b) =
      join272 (blend274 (fun i => through276 F G (f i)) (reparam275 first276 b))
        (join272 (blend274 (fun i => blend274 F (f i)) b)
          (blend274 (fun i => blend274 G (f i)) b)) := by
  unfold square276 through276
  rw [selectedV7275BaseChange,selectedV7275Eval,selectedV7275Eval,selectedV7275Eval]
end Trees

#print axioms selectedV7277Raw
#print axioms selectedV7277Natural
#print axioms selectedV7277Closed
#print axioms selectedV7277Norm
#print axioms selectedV7277NormClosed
#print axioms selectedV7277Read
#print axioms selectedV7277Hom
#print axioms selectedV7277Period
#print axioms selectedV7277Cycle
#print axioms selectedV7277Invariant
#print axioms selectedV7277Boundary
#print axioms selectedV7277Even
#print axioms selectedV7277Clean
#print axioms selectedV7277Restrict
#print axioms selectedV7277Flip
#print axioms selectedV7277Scale
#print axioms selectedV7277Empty
#print axioms selectedV7277Cut
#print axioms selectedV7277Complement
#print axioms selectedV7277Lift
#print axioms selectedV7277Chain
#print axioms selectedV7277Cell
#print axioms selectedV7277Probe
#print axioms selectedV7277Pair
#print axioms selectedV7277Test
#print axioms selectedV7277Detect
#print axioms selectedV7277Hidden
#print axioms selectedV7277Constant
#print axioms selectedV7277Residual
#print axioms selectedV7277Reset
#print axioms selectedV7277Sub
#print axioms selectedV7277Rows
#print axioms selectedV7277Index
#print axioms selectedV7277Step
#print axioms selectedV7277Prior
#print axioms selectedV7277Family
#print axioms selectedV7277Exact
#print axioms selectedV7277Diagonal
#print axioms selectedV7277Finite
#print axioms selectedV7277DiagonalChain
#print axioms selectedV7277Diff
#print axioms selectedV7277Parity
#print axioms selectedV7277Independent
#print axioms selectedV7277Coord
#print axioms selectedV7277Comparison
#print axioms selectedV7277Recover
#print axioms selectedV7277Embed
#print axioms selectedV7277Split
#print axioms selectedV7277Degree
#print axioms selectedV7277Section
#print axioms selectedV7277Choices
#print axioms selectedV7277Signed
#print axioms selectedV7277Cancel
#print axioms selectedV7277Transport
#print axioms selectedV7277Reparam
#print axioms selectedV7277Through
#print axioms selectedV7277Square
#print axioms selectedV7277Nested
end
end KUOS.Architecture.QiC60KanV7277
