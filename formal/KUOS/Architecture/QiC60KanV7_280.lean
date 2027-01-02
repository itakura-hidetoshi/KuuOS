import KUOS.Architecture.QiC60KanV7_279

/-! Label prisms and the shuffle reduction in the full marked complex.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7280
open KUOS.Architecture.QiC60KanV7279
open KUOS.Architecture.QiC60KanV7278
open KUOS.Architecture.QiC60KanV7277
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


open unitInterval
open KUOS.Architecture.QiC60KanV7240


local notation "Y₉" => Above272 U
local notation "B₉" => basis231 (X := Y₉)


variable {m p : ℕ} {T S : Type}

structure Model280 (T : Type) (n : ℕ) where
  s : Sim231 U n
  g : C(D n,Real252)
  left : T → Index249 n
  right : T → Index249 n
  bit : T → Bool

def eval280 (A : Finite275) (M : Model280 T n) (x : Index249 m → T) :=
  A m (pack242 M.s (M.right ∘ x)) (M.g.comp (map279 (M.left ∘ x))) (M.bit ∘ x)

def word280 (A : Finite275) (M : Model280 T n) : Fn248 T
  | [] => 0
  | a::l => eval280 A M (fun i : Index249 l.length => read249 a (a::l) i.val)

theorem selectedV7280Trace (A : Finite275) (M : Model280 T n) (p : ℕ) (x : ℕ → T) :
    word280 A M (trace249 (p+1) x) = eval280 A M (fun i : Index249 p => x i.val) := by
  generalize h : trace249 (p+1) x = l
  have k := selectedV7250Trace (p+1) x
  rw [h] at k
  cases l with
  | nil => simp at k
  | cons a l =>
    have u : l.length = p := Nat.succ.inj k
    subst p
    have e : (fun i : Index249 l.length => read249 a (a::l) i.val) =
        (fun i => x i.val) := by
      funext i
      rw [← h]
      exact selectedV7249Read _ _ _ _ i.isLt
    rw [word280,e]

theorem selectedV7280Map (u : Index249 m → Index249 n) (v : Index249 p → Index249 m) :
    map279 (u ∘ v) = (map279 u).comp (map279 v) := by
  apply ContinuousMap.ext
  intro z
  change _root_.stdSimplex.map (u ∘ v) z = _root_.stdSimplex.map u (_root_.stdSimplex.map v z)
  rw [_root_.stdSimplex.map_comp_apply]

theorem selectedV7280Natural (A : Finite275) (M : Model280 T n) (N : Model280 S m)
    (f : S → T) (u v : Index249 m → Index249 n)
    (a : N.s = pack242 M.s v) (b : N.g = M.g.comp (map279 u))
    (c : M.left ∘ f = u ∘ N.left) (d : M.right ∘ f = v ∘ N.right)
    (e : M.bit ∘ f = N.bit) :
    intertwine249 f 1 (word280 A N) (word280 A M) := by
  intro l
  rw [one_mul]
  cases l with
  | nil => rfl
  | cons i l =>
    let x := read249 i (i::l)
    let y := fun j : Index249 l.length => x j.val
    have h : trace249 (l.length+1) x = i::l := selectedV7251List i (i::l)
    rw [← h,selectedV7250MapTrace,selectedV7280Trace,selectedV7280Trace]
    change A l.length (M.s.comp (map279 ((M.right ∘ f) ∘ y)))
      (M.g.comp (map279 ((M.left ∘ f) ∘ y))) ((M.bit ∘ f) ∘ y) = eval280 A N y
    rw [c,d,e,Function.comp_assoc u,Function.comp_assoc v,selectedV7280Map v,
      selectedV7280Map u,eval280,a,b]
    rfl

theorem selectedV7280Closed (A : Finite275) (h : d275 A = 0) (M : Model280 T n) :
    faces248 (word280 A M) = 0 := by
  funext l
  match l with
  | [] => rfl
  | [_] => rfl
  | a::b::l =>
    let x := read249 a (a::b::l)
    let y := fun i : Index249 (l.length+1) => x i.val
    let r := M.right ∘ y
    let u := M.left ∘ y
    have k : trace249 (l.length+2) x = a::b::l := selectedV7251List a (a::b::l)
    have t : d275 A (l.length+1) (pack242 M.s r) (M.g.comp (map279 u)) (M.bit ∘ y) = 0 := by
      rw [h]; rfl
    rw [selectedV7275Face] at t
    rw [← k,selectedV7249Alt]
    refine Eq.trans ?_ t
    apply selectedV7242Eq
    intro i _
    have w : (fun j : Index249 l.length => (x ∘ skip242 i) j.val) = y ∘ skip263 l.length i := by
      funext j
      change x (skip242 i j.val) = x (skip263 l.length i j).val
      rw [selectedV7263Skip]
    rw [selectedV7280Trace,w]
    change A l.length (M.s.comp (map279 (r ∘ skip263 l.length i)))
      (M.g.comp (map279 (u ∘ skip263 l.length i))) _ = _
    rw [selectedV7280Map r,selectedV7280Map u]
    rfl

def split280 (s : Sim231 U n) (g : C(D n,Real252)) (b : Bits275 n) :
    Model280 (Index249 n × Index249 n) n := ⟨s,g,Prod.fst,Prod.snd,b ∘ Prod.fst⟩

def path280 (s : Sim231 U n) (g : C(D n,Real252)) (b : Bits275 n) :
    Model280 (Bool × Index249 n) n :=
  ⟨s,g,Prod.snd,Prod.snd,fun z => if z.1 then b z.2 else false⟩

def diagonal280 (n : ℕ) := trace249 (n+1) (fun i => (ix242 n i,ix242 n i))

theorem selectedV7280Unit (A : Finite275) (M : Model280 T n) (f : Index249 n → T)
    (a : M.left ∘ f = id) (b : M.right ∘ f = id) :
    word280 A M (trace249 (n+1) (f ∘ ix242 n)) = A n M.s M.g (M.bit ∘ f) := by
  have e : (fun i : Index249 n => (f ∘ ix242 n) i.val) = f := by
    funext i
    exact congrArg f (show ix242 n i.val = i from Fin.ext (min_eq_left (by omega)))
  have u : map279 (id : Index249 n → Index249 n) = ContinuousMap.id _ :=
    ContinuousMap.ext fun z => _root_.stdSimplex.map_id_apply z
  rw [selectedV7280Trace,e,eval280,a,b,u]
  change A n (M.s.comp (map279 (id : Index249 n → Index249 n))) _ _ = _
  rw [u]
  rfl

theorem selectedV7280Diagonal (A : Finite275) (s : Sim231 U n) (g : C(D n,Real252))
    (b : Bits275 n) : word280 A (split280 s g b) (diagonal280 n) = A n s g b :=
  selectedV7280Unit A (split280 s g b) (fun i => (i,i)) rfl rfl

theorem selectedV7280Face (i : ℕ) :
    (spine279 n).map (skip263 n i) = trace249 (n+1) (ix242 (n+1) ∘ skip242 i) := by
  rw [spine279,selectedV7250MapTrace]
  apply selectedV7251TraceEq
  intro r hr
  change skip263 n i (ix242 n r) = ix242 (n+1) (skip242 i r)
  unfold skip263
  rw [show (ix242 n r).val = r from min_eq_left (by omega)]

def shuffled280 (A : Finite275) : Finite275 :=
  fun n s g b => round248 (word280 A (split280 s g b)) (diagonal280 n)
def prism280 (A : Finite275) : Finite275 :=
  fun n s g b => prism248 round248 n (word280 A (split280 s g b)) (diagonal280 n)

theorem selectedV7280Shuffle (A : Finite275) (d : d275 A = 0) :
    d275 (prism280 A) = A - shuffled280 A := by
  funext j s g b
  let M := split280 s g b
  let f := word280 A M
  have h := selectedV7248DiagonalHomotopy j f (diagonal280 j) (selectedV7250Trace _ _)
  have z := selectedV7248PrismSub round248 selectedV7248Linear j f f
  rw [sub_self,sub_self] at z
  rw [show faces248 f = 0 from selectedV7280Closed A d M,z,Pi.zero_apply,zero_add,
    show f (diagonal280 j) = A j s g b from selectedV7280Diagonal _ _ _ _] at h
  refine Eq.trans ?_ h
  cases j with
  | zero => rfl
  | succ j =>
    rw [selectedV7275Face,diagonal280,selectedV7249Alt]
    apply selectedV7242Eq
    intro i _
    let v := skip263 j i
    let N := split280 (pack242 s v) (g.comp (map279 v)) (b ∘ v)
    have e := selectedV7249Prism (Prod.map v v) 1 round248 round248
      (selectedV7249Round v v 1) j _ _ (selectedV7280Natural A M N (Prod.map v v) v v
        rfl rfl rfl rfl rfl) (diagonal280 j)
    rw [one_mul,diagonal280,selectedV7250MapTrace] at e
    have k : trace249 (j+1) (Prod.map v v ∘ (fun r => (ix242 j r,ix242 j r))) =
        trace249 (j+1) ((fun r => (ix242 (j+1) r,ix242 (j+1) r)) ∘ skip242 i) := by
      apply selectedV7251TraceEq
      intro r hr
      have a : v (ix242 j r) = ix242 (j+1) (skip242 i r) := by
        unfold v skip263
        rw [show (ix242 j r).val = r from min_eq_left (by omega)]
      exact Prod.ext a a
    rw [k] at e
    exact e.symm


def fixed280 (A : Finite275) : Finite275 := fun j s g _ => A j s g (fun _ => false)
def bridge280 (A : Finite275) : Finite275 :=
  fun j s g b => grid248 [false,true] (spine279 j) (word280 A (path280 s g b))

theorem selectedV7280Grid (A : Finite275) (d : d275 A = 0) (M : Model280 (Bool × T) n)
    (a : T) (l : List T) :
    faces248 (fun y => grid248 [false,true] y (word280 A M)) (a::l) =
      word280 A M ((a::l).map fun j => (true,j)) -
      word280 A M ((a::l).map fun j => (false,j)) := by
  let f := word280 A M
  have h := selectedV7248Boundary false [true] a l f (Or.inl (by simp))
  have z : grid248 [false,true] (a::l) (faces248 f) = 0 := by
    rw [show faces248 f = 0 from selectedV7280Closed A d M,grid248]
    exact selectedV7247Support _ _ _ (fun _ _ _ => rfl)
  rw [z,selectedV7248Cons,selectedV7248Cons,selectedV7248Row,selectedV7248Row] at h
  change 0 = f ((a::l).map fun j => (true,j)) - (f ((a::l).map fun j => (false,j)) - 0) +
    (-1 : ℤ)^1 * faces248 (fun y => grid248 [false,true] y f) (a::l) at h
  rw [sub_zero,pow_one,neg_one_mul,← sub_eq_add_neg] at h
  exact (sub_eq_zero.mp h.symm).symm

theorem selectedV7280Labels (A : Finite275) (d : d275 A = 0) :
    d275 (bridge280 A) = A - fixed280 A := by
  funext j s g b
  let M := path280 s g b
  have e (y : List (Index249 j)) (h : y ≠ []) :
      faces248 (fun l => grid248 [false,true] l (word280 A M)) y =
        word280 A M (y.map fun i => (true,i)) - word280 A M (y.map fun i => (false,i)) := by
    cases y with
    | nil => exact False.elim (h rfl)
    | cons => exact selectedV7280Grid A d M _ _
  have h := e (spine279 j) (by simp [spine279,trace249])
  rw [spine279,selectedV7250MapTrace,selectedV7250MapTrace,
    selectedV7280Unit A M (fun i => (true,i)) rfl rfl,
    selectedV7280Unit A M (fun i => (false,i)) rfl rfl] at h
  refine Eq.trans ?_ h
  cases j with
  | zero => rfl
  | succ j =>
    rw [selectedV7275Face,selectedV7249Alt]
    apply selectedV7242Eq
    intro i _
    let v := skip263 j i
    let N := path280 (pack242 s v) (g.comp (map279 v)) (b ∘ v)
    have u := selectedV7249Grid id v 1 _ _ (selectedV7280Natural A M N
      (Prod.map id v) v v rfl rfl rfl rfl rfl) [false,true] (spine279 j)
    unfold v at u
    rw [one_mul,selectedV7280Face] at u
    exact u.symm

theorem selectedV7280Fixed (A : Finite275) : d275 (fixed280 A) = fixed280 (d275 A) := by
  funext j s g b
  cases j with
  | zero => rfl
  | succ j =>
    unfold fixed280
    rw [selectedV7275Face,selectedV7275Face]
    rfl

theorem selectedV7280Add (A B : Finite275) : d275 (A+B) = d275 A + d275 B := by
  rw [show A+B = A-(0-B) by abel,selectedV7278D,selectedV7278D,selectedV7278Zero.2.2]
  abel

def residual280 (A : Finite275) := shuffled280 (fixed280 (normal279 A))
def hom280 (A : Finite275) :=
  prism279 A + bridge280 (normal279 A) + prism280 (fixed280 (normal279 A))

theorem selectedV7280Normalize (A : Finite275) (d : d275 A = 0) :
    d275 (normal279 A) = 0 := by
  have e := selectedV7275Square (prism279 A)
  rw [selectedV7279Normalize A d,selectedV7278D,d,zero_sub,neg_eq_zero] at e
  exact e

theorem selectedV7280Hom (A : Finite275) (d : d275 A = 0) :
    d275 (hom280 A) = A - residual280 A := by
  have h := selectedV7280Normalize A d
  have t : d275 (fixed280 (normal279 A)) = 0 := by rw [selectedV7280Fixed,h]; rfl
  unfold hom280 residual280
  rw [selectedV7280Add,selectedV7280Add,selectedV7279Normalize A d,selectedV7280Labels _ h,
    selectedV7280Shuffle _ t]
  abel

theorem selectedV7280Independent (A : Finite275) : fixed280 (residual280 A) = residual280 A := by
  funext n s g b
  have e : word280 (fixed280 (normal279 A)) (split280 s g (fun _ => false)) =
      word280 (fixed280 (normal279 A)) (split280 s g b) := by
    funext l
    cases l <;> rfl
  unfold fixed280 residual280 shuffled280
  exact congrArg (fun f => round248 f (diagonal280 n)) e

theorem selectedV7280Reduce (A : Finite275) (k : blind278 A) (d : d275 A = 0) :
    (∃ P, blind278 P ∧ d275 P = A) ↔ ∃ Q, fixed280 Q = Q ∧ d275 Q = residual280 A := by
  rw [selectedV7279Primitive A k]
  constructor
  · rintro ⟨P,e⟩
    refine ⟨fixed280 (P-hom280 A),rfl,?_⟩
    rw [selectedV7280Fixed,selectedV7278D,e,selectedV7280Hom A d,sub_sub_cancel]
    exact selectedV7280Independent A
  rintro ⟨Q,_,e⟩
  exact ⟨hom280 A + Q,by rw [selectedV7280Add,selectedV7280Hom A d,e,sub_add_cancel]⟩

theorem selectedV7280Contract (A : Finite275) (k : blind278 A) (d : d275 A = 0)
    (z : residual280 A = 0) :
    blind278 (project279 (hom280 A)) ∧ d275 (project279 (hom280 A)) = A := by
  refine ⟨(selectedV7279Project _).1,?_⟩
  rw [← (selectedV7279Project _).2,selectedV7280Hom A d,z,sub_zero,selectedV7279Fix A k]

#print axioms selectedV7280Trace
#print axioms selectedV7280Map
#print axioms selectedV7280Natural
#print axioms selectedV7280Closed
#print axioms selectedV7280Unit
#print axioms selectedV7280Diagonal
#print axioms selectedV7280Face
#print axioms selectedV7280Shuffle
#print axioms selectedV7280Grid
#print axioms selectedV7280Labels
#print axioms selectedV7280Fixed
#print axioms selectedV7280Add
#print axioms selectedV7280Normalize
#print axioms selectedV7280Hom
#print axioms selectedV7280Independent
#print axioms selectedV7280Reduce
#print axioms selectedV7280Contract
end
end KUOS.Architecture.QiC60KanV7280
