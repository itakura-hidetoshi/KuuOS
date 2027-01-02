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

theorem selectedV7280Differential (A : Finite275) (M : Model280 T n) :
    faces248 (word280 A M) = word280 (d275 A) M := by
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
    rw [← k,selectedV7249Alt,selectedV7280Trace]
    change _ = d275 A (l.length+1) (pack242 M.s r) (M.g.comp (map279 u)) (M.bit ∘ y)
    rw [selectedV7275Face]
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


theorem selectedV7280Closed (A : Finite275) (h : d275 A = 0) (M : Model280 T n) :
    faces248 (word280 A M) = 0 := by
  rw [selectedV7280Differential,h]
  funext l
  cases l <;> rfl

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


section Filtration

def linear280 {V W : Type} [AddCommGroup V] [AddCommGroup W]
    (f : V → W) (h : ∀ x y, f (x-y) = f x - f y) : V →+ W where
  toFun := f
  map_zero' := by have e := h 0 0; rwa [sub_self,sub_self] at e
  map_add' x y := by
    have e := h (x+y) y
    rw [show x + y - y = x by abel] at e
    exact (eq_sub_iff_add_eq.mp e).symm

theorem selectedV7280SectionSub (F G : All257 Y₉) :
    section279 (F-G) = section279 F - section279 G := by
  have p (u v : All257 Y₉) : prolong279 (u-v) = prolong279 u - prolong279 v := by
    funext j s g b
    unfold prolong279 slice275
    simp only [Pi.sub_apply,write272]
    split
    · rfl
    exact (sub_self _).symm
  have h (u v : All257 Y₉) : hom279 (u-v) = hom279 u - hom279 v := by
    funext j
    apply AddMonoidHom.ext
    intro x
    rfl
  have f : frozen279 (F-G) = frozen279 F - frozen279 G := rfl
  unfold section279
  rw [f,map_sub,h,h,p,p,selectedV7278D]
  abel

def geo280 := linear280 geom275 selectedV7278GeomSub
def sec280 := linear280 section279 selectedV7280SectionSub
def rem280 := AddMonoidHom.id Finite275 - sec280.comp geo280

def old280 (i : ℤ) : AddSubgroup Finite275 where
  carrier := {A | markedRel262 i (diag275 A)}
  zero_mem' := by intro _ _ _ _ _ _ _; rfl
  add_mem' := by
    intro A B a b j s g l p u v
    exact (congrArg₂ (· + ·) (a j s g l p u v) (b j s g l p u v)).trans (zero_add _)
  neg_mem' := by
    intro A a j s g l p u v
    exact (congrArg Neg.neg (a j s g l p u v)).trans neg_zero

theorem selectedV7280Old (i : ℤ) (A : Finite275) (h : A ∈ old280 i) :
    d275 A ∈ old280 i := by
  change markedRel262 i (diag275 (d275 A))
  rw [← selectedV7277DiagonalChain]
  intro j s g b p u v
  cases j with
  | zero => rfl
  | succ j => exact selectedV7262Filtered h s g b u v

def tower280 : Tower245 Finite275 where
  level i := ((over272 U).level i).comap geo280 ⊓ (old280 i).comap rem280
  lower := by
    intro i j e A h
    refine ⟨(over272 U).lower e h.1,?_⟩
    intro m s g b p u v
    exact h.2 m s g b p (lt_of_lt_of_le u e) v
  delta := linear280 d275 selectedV7278D
  square := selectedV7275Square
  preserves := by
    intro i A h
    change geom275 (d275 A) ∈ (over272 U).level i ∧ remove279 (d275 A) ∈ old280 i
    rw [selectedV7275Differential,(selectedV7279Remove A).2]
    exact ⟨(over272 U).preserves i _ h.1,selectedV7280Old i _ h.2⟩

def down280 : FilterMap245 tower280 (over272 U) where
  f := geo280
  levels _ _ h := h.1
  chain := selectedV7275Differential

def up280 : FilterMap245 (over272 U) tower280 where
  f := sec280
  levels := by
    intro i F h
    change geom275 (section279 F) ∈ (over272 U).level i ∧ remove279 (section279 F) ∈ old280 i
    rw [remove279,selectedV7279Section,sub_self]
    exact ⟨h,(old280 i).zero_mem⟩
  chain F := (selectedV7279Chain F).symm

theorem selectedV7280Pages (r : ℕ) (i : ℤ) (x : Page245 (over272 U) r i) :
    pageMap245 down280 r i (pageMap245 up280 r i x) = x := by
  apply selectedV7245Retract
  refine ⟨0,fun j _ _ => ((over272 U).level j).zero_mem,?_⟩
  intro F
  change geom275 (section279 F) - F = (over272 U).delta 0 + 0
  rw [selectedV7279Section,sub_self,map_zero,add_zero]

theorem selectedV7280KernelLevel (i : ℤ) (A : Finite275) (h : geom275 A = 0) :
    A ∈ tower280.level i ↔ markedRel262 i (diag275 A) := by
  change geom275 A ∈ (over272 U).level i ∧ remove279 A ∈ old280 i ↔ A ∈ old280 i
  rw [remove279,h,selectedV7279Zero,sub_zero,and_iff_right ((over272 U).level i).zero_mem]

theorem selectedV7280Distinct :
    ∃ A, A ∈ tower280.level 1 ∧ geom275 A = obstruction279 ∧ d275 A = 0 ∧
      ¬ markedRel262 1 (diag275 A) := by
  have e : d275 (section279 obstruction279) = 0 := by
    rw [selectedV7279Chain,selectedV7279Filtered.1,selectedV7279Zero]
  exact ⟨section279 obstruction279,up280.levels _ _ selectedV7279Relative,
    selectedV7279Section _,e,selectedV7279NoLift _ (selectedV7279Section _) e⟩

end Filtration


section Transport
attribute [local instance] group270 vertexGroup270 ring270 vertexRing270

def lift280 (u : Liftable278 → Bool) (a : Liftable278) := switch279 (u a) (choice278 a)
def factor280 (u : Liftable278 → Bool) (a b : Liftable278) :=
  ((u a ^^ u b) ^^ twist279 a b) ^^ u (mul279 a b)

theorem selectedV7280Bot (u : Liftable278 → Bool) (a : Liftable278) :
    (lift280 u a).bot = a.val := by
  unfold lift280
  cases u a <;> exact a.property.choose_spec

theorem selectedV7280Choices (F : Liftable278 → Map259) (e : ∀ a, (F a).bot = a.val) :
    ∃! u, F = lift280 u := by
  have h (a : Liftable278) : ∃ t, F a = switch279 t (choice278 a) := by
    have v : (F a).bot = (choice278 a).bot := (e a).trans a.property.choose_spec.symm
    rcases selectedV7272Choices _ _ v with k|k
    · exact ⟨false,selectedV7275Unique (F a) (choice278 a) v (DFunLike.congr_fun k base230)⟩
    exact ⟨true,selectedV7275Unique (F a) (compose259 turn274 (choice278 a)) v
      (DFunLike.congr_fun k base230)⟩
  choose u k using h
  refine ⟨u,funext k,?_⟩
  intro v w
  funext a
  exact selectedV7279Faithful (choice278 a) ((congrFun w a).symm.trans (k a))

theorem selectedV7280Factor (u : Liftable278 → Bool) (a b : Liftable278) :
    compose259 (lift280 u a) (lift280 u b) =
      switch279 (factor280 u a b) (lift280 u (mul279 a b)) := by
  unfold lift280 factor280
  rw [selectedV7279Compose,selectedV7279Twist,selectedV7279Switch,selectedV7279Switch]
  cases u (mul279 a b) <;> cases u a <;> cases u b <;> cases twist279 a b <;> rfl

theorem selectedV7280Split :
    (∃ F : Liftable278 → Map259, (∀ a, (F a).bot = a.val) ∧
      ∀ a b, compose259 (F a) (F b) = F (mul279 a b)) ↔
    ∃ u, ∀ a b, factor280 u a b = false := by
  constructor
  · rintro ⟨F,h,d⟩
    obtain ⟨u,rfl,_⟩ := selectedV7280Choices F h
    refine ⟨u,fun a b => selectedV7279Faithful (lift280 u (mul279 a b)) ?_⟩
    exact (selectedV7280Factor u a b).symm.trans (d a b)
  rintro ⟨u,h⟩
  exact ⟨lift280 u,selectedV7280Bot u,fun a b => by rw [selectedV7280Factor,h]; rfl⟩

theorem selectedV7280Ring (u : Liftable278 → Bool) (a b : Liftable278) (x : Total270) :
    vertexAction270 (lift280 u b) (vertexAction270 (lift280 u a) (comparison270 x)) =
      comparison270 (action270 (switch279 (factor280 u a b) (lift280 u (mul279 a b))) x) := by
  rw [← selectedV7280Factor,selectedV7271Compose,RingHom.comp_apply,
    selectedV7274Transport,selectedV7274Transport]
end Transport

section Filling
variable {Z ι κ : Type} [TopologicalSpace Z]
def target280 (F G : κ → C(Z,Metric248 n)) (f : ι → Blend274 Z κ) (b : Blend274 Z ι) :=
  join272 (blend274 F (subst275 f b)) (blend274 G (subst275 f b))

def fill280 (F G : κ → C(Z,Metric248 n)) (f : ι → Blend274 Z κ) (b : Blend274 Z ι) :=
  join272 (cube278 F G f b) ((target280 F G f b).comp first276)

theorem selectedV7280Faces (F G : κ → C(Z,Metric248 n)) (f : ι → Blend274 Z κ)
    (b : Blend274 Z ι) (z : Z) (r t : I) :
    fill280 F G f b (((z,r),t),0) = cube278 F G f b ((z,r),t) ∧
    fill280 F G f b (((z,r),t),1) = target280 F G f b (z,r) ∧
    fill280 F G f b (((z,r),0),t) = square276 F G (subst275 f b) ((z,r),t) ∧
    fill280 F G f b (((z,r),1),t) =
      square276 (fun i => blend274 F (f i)) (fun i => blend274 G (f i)) b ((z,r),t) := by
  unfold fill280 square276
  refine ⟨(selectedV7272Join _ _ _).1,(selectedV7272Join _ _ _).2.1,
    selectedV7273Pointwise _ _ _ _ _ _ _ (selectedV7278Cube F G f b z r).1 rfl,
    selectedV7273Pointwise _ _ _ _ _ _ _ (selectedV7278Cube F G f b z r).2 ?_⟩
  change target280 F G f b (z,r) = _
  rw [target280,selectedV7275Eval,selectedV7275Eval]

theorem selectedV7280Rim (F G : κ → C(Z,Metric248 n)) (f : ι → Blend274 Z κ)
    (b : Blend274 Z ι) (z : Z) (r t u : I) (e : r = 0 ∨ r = 1 ∨ ∀ i, F i z = G i z) :
    fill280 F G f b (((z,r),t),u) = through276 F G (subst275 f b) (z,r) := by
  have a := selectedV7279Rim F G f b z r t e
  have h : target280 F G f b (z,r) = through276 F G (subst275 f b) (z,r) :=
    (selectedV7276Ends F G (subst275 f b) z r).2.symm.trans
      (selectedV7276Relative F G (subst275 f b) z r 1 e)
  exact ((selectedV7272Join (cube278 F G f b) ((target280 F G f b).comp first276)
    ((z,r),t)).2.2 (a.trans h.symm) u).trans a
end Filling

abbrev Bi280 := ∀ j : ℕ, Sim231 U j → C(D j,Real252) → Bi248 (Index249 j) (Index249 j)
def pair280 (A : Finite275) : Bi280 := fun _ s g x y =>
  grid248 x y (word280 A (split280 s g (fun _ => false)))

def compatible280 (B : Bi280) :=
  (∀ j s g x, B j s g x [] = 0) ∧ (∀ j s g y, B j s g [] y = 0) ∧
  ∀ {j k : ℕ} (s : Sim231 U j) (g : C(D j,Real252)) (u v : Index249 k → Index249 j) x y,
    B j s g (x.map u) (y.map v) = B k (pack242 s v) (g.comp (map279 u)) x y

theorem selectedV7280Compatible (A : Finite275) : compatible280 (pair280 A) := by
  refine ⟨fun _ _ _ x => ?_,fun _ _ _ _ => rfl,?_⟩
  · cases x <;> rfl
  intro j k s g u v x y
  let M := split280 s g (fun _ => false)
  let N := split280 (pack242 s v) (g.comp (map279 u)) (fun _ => false)
  have t := selectedV7249Grid u v 1 _ _ (selectedV7280Natural A M N (Prod.map u v)
    u v rfl rfl rfl rfl rfl) x y
  rw [one_mul] at t
  exact t

theorem selectedV7280Tensor (A : Finite275) (s : Sim231 U n) (g : C(D n,Real252))
    (a b : Index249 n) (x y : List (Index249 n)) :
    pair280 (d275 A) n s g (a::x) (b::y) =
      tensor248 (pair280 A n s g) (a::x) (b::y) := by
  unfold pair280
  rw [← selectedV7280Differential,selectedV7248Boundary _ _ _ _ _ (Or.inr rfl)]
  simp only [tensor248,List.length_cons,Nat.add_sub_cancel]

def cut280 (B : Bi280) : Finite275 := fun j s g _ => cut248 (B j s g) (diagonal280 j)
def solves280 (B : Bi280) (A : Finite275) := compatible280 B ∧
  ∀ j s g a b x y, tensor248 (B j s g) (a::x) (b::y) = pair280 A j s g (a::x) (b::y)

theorem selectedV7280Cut (B : Bi280) (A : Finite275) (h : solves280 B A) :
    d275 (cut280 B) = cut280 (pair280 A) := by
  funext j s g b
  have u : cut248 (pair280 A j s g) (diagonal280 j) =
      faces248 (cut248 (B j s g)) (diagonal280 j) := by
    have e := selectedV7248CutEq (pair280 A j s g) (tensor248 (B j s g))
      (diagonal280 j) (fun a x c y _ => (h.2 j s g a c x y).symm)
    rw [e,diagonal280,trace249,selectedV7248CutChain _ (h.1.1 j s g),h.1.2.1,add_zero]
  refine Eq.trans ?_ u.symm
  cases j with
  | zero => rfl
  | succ j =>
    rw [selectedV7275Face,diagonal280,selectedV7249Alt]
    apply selectedV7242Eq
    intro i _
    let v := skip263 j i
    have e := selectedV7249Cut v v 1 (B j (pack242 s v) (g.comp (map279 v))) (B (j+1) s g)
      (fun x y => by rw [h.1.2.2 s g v v,one_mul]) (diagonal280 j)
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



theorem selectedV7280Rebuild (A : Finite275) :
    cut280 (pair280 A) = shuffled280 (fixed280 A) := by
  funext j s g b
  have e : word280 (fixed280 A) (split280 s g b) =
      word280 A (split280 s g (fun _ => false)) := by
    funext l
    cases l <;> rfl
  change _ = round248 (word280 (fixed280 A) (split280 s g b)) (diagonal280 j)
  rw [e]
  rfl

theorem selectedV7280Exact (A : Finite275) (k : blind278 A) (d : d275 A = 0) :
    (∃ P, blind278 P ∧ d275 P = A) ↔ ∃ B, solves280 B (normal279 A) := by
  constructor
  · intro h
    obtain ⟨Q,u⟩ := (selectedV7279Reduction A k d).mp h
    refine ⟨pair280 Q,selectedV7280Compatible Q,?_⟩
    intro j s g a b x y
    rw [← selectedV7280Tensor,u]
  rintro ⟨B,h⟩
  exact (selectedV7280Reduce A k d).mpr ⟨cut280 B,rfl,
    (selectedV7280Cut _ _ h).trans (selectedV7280Rebuild _)⟩

#print axioms selectedV7280Trace
#print axioms selectedV7280Map
#print axioms selectedV7280Natural
#print axioms selectedV7280Differential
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
#print axioms selectedV7280SectionSub
#print axioms selectedV7280Old
#print axioms selectedV7280Pages
#print axioms selectedV7280KernelLevel
#print axioms selectedV7280Distinct
#print axioms selectedV7280Bot
#print axioms selectedV7280Choices
#print axioms selectedV7280Factor
#print axioms selectedV7280Split
#print axioms selectedV7280Ring
#print axioms selectedV7280Faces
#print axioms selectedV7280Rim
#print axioms selectedV7280Compatible
#print axioms selectedV7280Tensor
#print axioms selectedV7280Cut
#print axioms selectedV7280Rebuild
#print axioms selectedV7280Exact
end
end KUOS.Architecture.QiC60KanV7280
