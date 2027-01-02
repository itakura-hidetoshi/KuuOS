import KUOS.Architecture.QiC60KanV7_280

/-! Vertical period contraction and horizontal obstruction classes.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7281
open KUOS.Architecture.QiC60KanV7280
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


open KUOS.Architecture.QiC60KanV7235
local notation "B" => basis231 (X := U)
local notation "C₈" => Ch231 U
local notation "bd" => boundary236 U

def cycle281 : (n : ℕ) → C₈ n
  | 0 => B root235
  | 1 => 0
  | k+2 => if h : k = 2*(k/2) then h.symm ▸ period277 (k/2) else 0

theorem selectedV7281Even (k : ℕ) : cycle281 (2*k+2) = period277 k := by
  have a : (2*k)/2 = k := by omega
  have e (i : ℕ) (u : i = k) (v : 2*k = 2*i) :
      (v.symm ▸ period277 i : C₈ (2*k+2)) = period277 k := by
    subst i
    rfl
  rw [cycle281,dif_pos (by omega)]
  exact e _ a (by omega)

theorem selectedV7281Odd (k : ℕ) : cycle281 (2*k+1) = 0 := by
  cases k with
  | zero => rfl
  | succ j =>
    rw [show 2*(j+1)+1 = (2*j+1)+2 by omega,cycle281,dif_neg (by omega)]

theorem selectedV7281Parity (n : ℕ) : (∃ k, n = 2*k) ∨ ∃ k, n = 2*k+1 := by
  by_cases h : n % 2 = 0
  · exact Or.inl ⟨n/2,by omega⟩
  exact Or.inr ⟨n/2,by omega⟩

theorem selectedV7281Cycle (n : ℕ) : bd n (cycle281 (n+1)) = 0 := by
  rcases selectedV7281Parity n with ⟨k,rfl⟩|⟨k,rfl⟩
  · rw [selectedV7281Odd,map_zero]
  change bd (2*k+1) (cycle281 (2*k+2)) = 0
  rw [selectedV7281Even]
  exact (selectedV7277Cycle k).choose_spec.1

theorem selectedV7281Value (k : ℕ) : power242 (2*k) (cycle281 (2*k)) = 1 := by
  cases k with
  | zero =>
    change power242 0 (B root235) = 1
    rw [power242,form242,read242,selectedV7231Basis]
    rfl
  | succ k =>
    rw [show 2*(k+1) = 2*k+2 by omega,selectedV7281Even]
    have h := DFunLike.congr_fun (selectedV7277Period (2*k+1)) (period277 k)
    have e : bd (2*k+1) (period277 k) = 0 := (selectedV7277Cycle k).choose_spec.1
    rw [AddMonoidHom.sub_apply,del242,AddMonoidHom.comp_apply,e,map_zero] at h
    exact (sub_eq_zero.mp h).trans (selectedV7277Cycle k).choose_spec.2

theorem selectedV7281Zero (k : ℕ) (x : C₈ (2*k+1)) : power242 (2*k+1) x = 0 := by
  have e : power242 (2*k+1) = 0 := by
    apply selectedV7231Ext
    intro s
    rw [power242,form242,read242,selectedV7231Basis,selectedV7242OddRep]
    rfl
  rw [e]
  rfl

def proj281 (n : ℕ) : C₈ n →+ C₈ n := form242 n (cycle281 n)

theorem selectedV7281Project (x : C₈ n) : power242 n (proj281 n x) = power242 n x := by
  rcases selectedV7281Parity n with ⟨k,rfl⟩|⟨k,rfl⟩
  · rw [proj281,selectedV7242Scalar,map_zsmul,selectedV7281Value,zsmul_eq_mul,Int.cast_id,mul_one]
  rw [selectedV7281Zero,selectedV7281Zero]

theorem selectedV7281Boundary (x : C₈ (n+1)) :
    bd n (proj281 (n+1) x) = 0 ∧ proj281 n (bd n x) = 0 := by
  exact ⟨by rw [proj281,selectedV7242Scalar,map_zsmul,selectedV7281Cycle,smul_zero],
    selectedV7242Closed _ _ _⟩

def closed281 : (n : ℕ) → C₈ n → Prop
  | 0,_ => True
  | n+1,x => bd n x = 0

theorem selectedV7281Test {G : Type} [AddCommGroup G] (x : C₈ n) (a : closed281 n x)
    (h : power242 n x = 0) (W : C₈ n →+ G) (w : ∀ y, W (bd n y) = 0) : W x = 0 := by
  match n with
  | 0 =>
    rw [selectedV7242LowZero W w,selectedV7242Scalar,h,zero_smul]
  | 1 =>
    change bd 0 x = 0 at a
    rw [selectedV7242LowOne W w,AddMonoidHom.comp_apply,a,map_zero]
  | j+2 =>
    change bd (j+1) x = 0 at a
    obtain ⟨z,P,e⟩ := selectedV7242Universal j W w
    rw [e,h,a,zero_smul,map_zero,add_zero]

theorem selectedV7281Exact (x : C₈ n) (a : closed281 n x) (h : power242 n x = 0) :
    ∃ y, bd n y = x := by
  let W := QuotientAddGroup.mk' (bd n).range
  have w : ∀ y, W (bd n y) = 0 := fun y =>
    (QuotientAddGroup.eq_zero_iff _).mpr ⟨y,rfl⟩
  suffices W x = 0 from (QuotientAddGroup.eq_zero_iff _).mp this
  exact selectedV7281Test x a h W w

open Classical in
def fill281 (n : ℕ) (x : C₈ n) : C₈ (n+1) :=
  if h : ∃ y, bd n y = x then h.choose else 0

def lift281 (n : ℕ) (f : C₈ n →+ C₈ n) : C₈ n →+ C₈ (n+1) :=
  extend231 (X := U) fun s =>
    fill281 n (f (B s)) - proj281 (n+1) (fill281 n (f (B s)))

theorem selectedV7281Lift (f : C₈ n →+ C₈ n)
    (h : ∀ x, closed281 n (f x) ∧ power242 n (f x) = 0) :
    (bd n).comp (lift281 n f) = f ∧ (power242 (n+1)).comp (lift281 n f) = 0 := by
  constructor
  · apply selectedV7231Ext
    intro s
    have u := selectedV7281Exact _ (h (B s)).1 (h (B s)).2
    rw [AddMonoidHom.comp_apply,lift281,selectedV7231Basis,map_sub,
      (selectedV7281Boundary _).1,sub_zero,fill281,dif_pos u]
    exact u.choose_spec
  apply selectedV7231Ext
  intro s
  rw [AddMonoidHom.comp_apply,lift281,selectedV7231Basis,map_sub,selectedV7281Project,sub_self]
  rfl

def hom281 : (n : ℕ) → C₈ n →+ C₈ (n+1)
  | 0 => lift281 0 (AddMonoidHom.id _ - proj281 0)
  | n+1 => lift281 (n+1) (AddMonoidHom.id _ - proj281 (n+1) - (hom281 n).comp (bd n))

def back281 : (n : ℕ) → C₈ n →+ C₈ n
  | 0 => 0
  | n+1 => (hom281 n).comp (bd n)

theorem selectedV7281Hom (n : ℕ) :
    (∀ x, bd n (hom281 n x) = x - proj281 n x - back281 n x) ∧
    ∀ x, power242 (n+1) (hom281 n x) = 0 := by
  induction n with
  | zero =>
    have h := selectedV7281Lift (n := 0) (AddMonoidHom.id _ - proj281 0)
      (fun x => ⟨trivial,by rw [AddMonoidHom.sub_apply,AddMonoidHom.id_apply,map_sub,
        selectedV7281Project,sub_self]⟩)
    exact ⟨fun x => by rw [back281,AddMonoidHom.zero_apply,sub_zero]; exact DFunLike.congr_fun h.1 x,
      fun x => DFunLike.congr_fun h.2 x⟩
  | succ n ih =>
    let f := AddMonoidHom.id _ - proj281 (n+1) - (hom281 n).comp (bd n)
    have z (x : C₈ (n+1)) : back281 n (bd n x) = 0 := by
      cases n with
      | zero => rfl
      | succ j => rw [back281,AddMonoidHom.comp_apply,selectedV7236Complex,map_zero]
    have u := selectedV7281Lift f (by
      intro x
      change closed281 (n+1) (x - proj281 (n+1) x - hom281 n (bd n x)) ∧
        power242 (n+1) (x - proj281 (n+1) x - hom281 n (bd n x)) = 0
      constructor
      · rw [closed281,map_sub,map_sub,(selectedV7281Boundary _).1,ih.1,
          (selectedV7281Boundary _).2,z,sub_zero,sub_zero,sub_self]
      rw [map_sub,map_sub,selectedV7281Project,ih.2,sub_self,sub_zero])
    exact ⟨fun x => DFunLike.congr_fun u.1 x,fun x => DFunLike.congr_fun u.2 x⟩


abbrev Row281 := ∀ n : ℕ, C(D n,Real252) → List (Index249 n) → All257 U
def glue281 (F : Row281) :=
  (∀ n g, F n g [] = 0) ∧ ∀ {m n : ℕ} (g : C(D n,Real252)) (u : Index249 m → Index249 n) x,
    F n g (x.map u) = F m (g.comp (map279 u)) x

def inflate281 (a b : ℕ) (h : a ≤ b) (i : Index249 a) : Index249 b := ⟨i.val,by omega⟩
def shrink281 (a b : ℕ) (i : Index249 b) := ix242 a i.val

def model281 (g : C(D n,Real252)) (s : Sim231 U m) :
    Model280 (Index249 n × Index249 m) (n+m) :=
  ⟨pack242 s (shrink281 m (n+m)),g.comp (map279 (shrink281 n (n+m))),
    inflate281 n (n+m) (by omega) ∘ Prod.fst,inflate281 m (n+m) (by omega) ∘ Prod.snd,
    fun _ => false⟩

theorem selectedV7281Cancel (a b : ℕ) (h : a ≤ b) :
    shrink281 a b ∘ inflate281 a b h = id := by
  funext i
  exact Fin.ext (min_eq_left (show i.val ≤ a by omega))

theorem selectedV7281Eval (A : Finite275) (g : C(D n,Real252)) (s : Sim231 U m)
    (x : Index249 p → Index249 n × Index249 m) :
    eval280 A (model281 g s) x =
      A p (pack242 s (Prod.snd ∘ x)) (g.comp (map279 (Prod.fst ∘ x))) (fun _ => false) := by
  change A p ((s.comp (map279 (shrink281 m (n+m)))).comp
    (map279 ((inflate281 m (n+m) (by omega) ∘ Prod.snd) ∘ x)))
    ((g.comp (map279 (shrink281 n (n+m)))).comp
    (map279 ((inflate281 n (n+m) (by omega) ∘ Prod.fst) ∘ x))) (fun _ => false) = _
  have t {a b : ℕ} (h : a ≤ b) (v : Index249 p → Index249 a) :
      (map279 (shrink281 a b)).comp (map279 (inflate281 a b h ∘ v)) = map279 v := by
    rw [← selectedV7280Map,← Function.comp_assoc,selectedV7281Cancel]
    rfl
  rw [Function.comp_assoc (inflate281 m _ _),Function.comp_assoc (inflate281 n _ _),
    ContinuousMap.comp_assoc,ContinuousMap.comp_assoc g,t,t]
  rfl

variable {q : ℕ}
theorem selectedV7281Natural (A : Finite275) (g : C(D n,Real252)) (s : Sim231 U m)
    (u : Index249 p → Index249 n) (v : Index249 q → Index249 m) :
    intertwine249 (Prod.map u v) 1
      (word280 A (model281 (g.comp (map279 u)) (pack242 s v))) (word280 A (model281 g s)) := by
  intro l
  rw [one_mul]
  cases l with
  | nil => rfl
  | cons a l =>
    let x := read249 a (a::l)
    have h : trace249 (l.length+1) x = a::l := selectedV7251List a (a::l)
    rw [← h,selectedV7250MapTrace,selectedV7280Trace,selectedV7280Trace,
      selectedV7281Eval,selectedV7281Eval]
    let y := fun i : Index249 l.length => x i.val
    change A l.length (s.comp (map279 (v ∘ (Prod.snd ∘ y))))
      (g.comp (map279 (u ∘ (Prod.fst ∘ y)))) (fun _ => false) = _
    rw [selectedV7280Map v,selectedV7280Map u]
    rfl

theorem selectedV7281Square (A : Finite275) (g : C(D n,Real252)) (s : Sim231 U n) :
    word280 A (model281 g s) = word280 A (split280 s g (fun _ => false)) := by
  funext l
  cases l with
  | nil => rfl
  | cons a l =>
    rw [word280,selectedV7281Eval]
    rfl

def grid281 (A : Finite275) (g : C(D n,Real252)) (x : List (Index249 n)) : Field277 :=
  fun _ s y => grid248 x y (word280 A (model281 g s))
def rows281 (A : Finite275) : Row281 := fun _ g x => read277 (grid281 A g x)

theorem selectedV7281Id (n : ℕ) : map279 (id : Index249 n → Index249 n) = ContinuousMap.id _ :=
  ContinuousMap.ext fun z => _root_.stdSimplex.map_id_apply z

theorem selectedV7281Glue (A : Finite275) : glue281 (rows281 A) := by
  constructor
  · intro n g
    funext j
    apply selectedV7231Ext
    intro s
    rw [rows281,read277,selectedV7231Basis]
    rfl
  intro m n g u x
  funext j
  apply selectedV7231Ext
  intro s
  have e := selectedV7249Grid u id 1 _ _ (selectedV7281Natural A g s u id) x (spine279 j)
  have h : pack242 s id = s := by
    change s.comp (map279 (id : Index249 j → Index249 j)) = _
    rw [selectedV7281Id]
    rfl
  rw [List.map_id,one_mul,h] at e
  simp only [rows281,read277,selectedV7231Basis]
  exact e

theorem selectedV7281Grid (A : Finite275) (g : C(D n,Real252)) (x : List (Index249 n)) :
    natural277 (grid281 A g x) := by
  intro j k s v y
  have e := selectedV7249Grid id v 1 _ _ (selectedV7281Natural A g s id v) x y
  rw [List.map_id,selectedV7281Id] at e
  exact e


def eps281 (x : List T) := (-1 : ℤ)^(x.length-1)
def hor281 (F : Row281) (g : C(D n,Real252)) (x : List (Index249 n)) (q : ℕ) : Co242 q where
  toFun z := faces248 (fun l => F n g l q z) x
  map_zero' := by
    have h (l : List (Index249 n)) : faces248 (fun _ : List (Index249 n) => (0:ℤ)) l = 0 := by
      induction l with
      | nil => rfl
      | cons b l ih => rw [faces248,ih,sub_zero]
    simp only [map_zero]
    exact h x
  map_add' a b := by
    simpa only [one_mul] using selectedV7248Faces x (fun t => F n g t q (a+b))
      (fun t => F n g t q a) (fun t => F n g t q b) 1 (by intro t _; simp only [map_add,one_mul])

def step281 (F : Row281) : Row281 := fun j g x r =>
  hor281 F g x r + eps281 x • diff257 U (F j g x) r

def value281 (F : Row281) (s : Sim231 U m) (g : C(D n,Real252))
    (x : List (Index249 n)) (y : List (Index249 m)) :=
  if y = [] then 0 else local249 (F n g x (y.length-1)) s y

theorem selectedV7281Val (F : Row281) (s : Sim231 U m) (g : C(D n,Real252))
    (x : List (Index249 n)) (y : List (Index249 m)) (e : y.length = p+1) :
    value281 F s g x y = local249 (F n g x p) s y := by
  have h : y ≠ [] := by intro j; simp [j] at e
  rw [value281,if_neg h,e,Nat.add_sub_cancel]

theorem selectedV7281Read (A : Finite275) (s : Sim231 U m) (g : C(D n,Real252))
    (x : List (Index249 n)) (y : List (Index249 m)) :
    value281 (rows281 A) s g x y = grid281 A g x m s y := by
  cases y with
  | nil => cases x <;> rfl
  | cons b y =>
    rw [selectedV7281Val _ _ _ _ _ (show (b::y).length = y.length+1 from rfl)]
    exact selectedV7277Read _ (selectedV7281Grid _ _ _) _ _ rfl

theorem selectedV7281Tensor (F : Row281) (s : Sim231 U m) (g : C(D n,Real252))
    (x : List (Index249 n)) (b : Index249 m) (y : List (Index249 m)) :
    tensor248 (value281 F s g) x (b::y) = value281 (step281 F) s g x (b::y) := by
  have w : faces248 (value281 F s g x) (b::y) =
      local249 (diff257 U (F n g x) y.length) s (b::y) := by
    cases y with
    | nil => rw [faces248,faces248,sub_zero]; rfl
    | cons a y =>
      exact selectedV7259Vertical s _ rfl _ (F n g x y.length)
        (fun z h => selectedV7281Val F s g x z h)
  have u : (fun l => value281 F s g l (b::y)) =
      (fun l => local249 (F n g l y.length) s (b::y)) :=
    funext fun l => selectedV7281Val F s g l _ rfl
  rw [tensor248,u,w,selectedV7281Val _ _ _ _ _ (show (b::y).length = y.length+1 from rfl)]
  unfold step281 local249 win242
  rw [AddMonoidHom.add_apply,AddMonoidHom.smul_apply,zsmul_eq_mul,Int.cast_id]
  rfl

theorem selectedV7281Chain (A : Finite275) (g : C(D n,Real252)) (a : Index249 n)
    (x : List (Index249 n)) : step281 (rows281 A) n g (a::x) = rows281 (d275 A) n g (a::x) := by
  funext j
  apply selectedV7231Ext
  intro s
  let M := model281 g s
  let y := spine279 j
  have t : value281 (step281 (rows281 A)) s g (a::x) y =
      value281 (rows281 (d275 A)) s g (a::x) y := by
    have k : y ≠ [] := by simp [y,spine279,trace249]
    have u : value281 (rows281 A) s g = fun l r => grid248 l r (word280 A M) :=
      funext fun l => funext fun r => selectedV7281Read A s g l r
    generalize y = z at k ⊢
    cases z with
    | nil => exact False.elim (k rfl)
    | cons b z =>
      rw [← selectedV7281Tensor,u,selectedV7281Read]
      unfold grid281
      rw [← selectedV7280Differential,selectedV7248Boundary _ _ _ _ _ (Or.inr rfl)]
      simp only [tensor248,List.length_cons,Nat.add_sub_cancel,M]
  have h : y.length = j+1 := selectedV7250Trace _ _
  rw [selectedV7281Val _ _ _ _ _ h,selectedV7281Val _ _ _ _ _ h] at t
  unfold y spine279 at t
  rwa [selectedV7249Eval,selectedV7249Eval,selectedV7242Id,selectedV7242Id] at t

def table281 (F : Row281) : Bi280 := fun _ s g => value281 F s g

theorem selectedV7281Compatible (F : Row281) (h : glue281 F) : compatible280 (table281 F) := by
  refine ⟨fun _ _ _ _ => by simp [table281,value281],?_,?_⟩
  · intro j s g y
    unfold table281 value281
    rw [h.1]
    split <;> rfl
  intro j k s g u v x y
  cases y with
  | nil => simp [table281,value281]
  | cons b y =>
    unfold table281
    rw [selectedV7281Val _ _ _ _ _ (show ((b::y).map v).length = y.length+1 by simp),
      selectedV7281Val _ _ _ _ _ (show (b::y).length = y.length+1 from rfl),h.2]
    have e : trace249 (y.length+1) (read249 b (b::y)) = b::y := selectedV7251List b (b::y)
    rw [← e,selectedV7250MapTrace,selectedV7249Natural]

theorem selectedV7281Solve (F : Row281) (h : glue281 F) (A : Finite275)
    (e : ∀ j g a x, step281 F j g (a::x) = rows281 A j g (a::x)) :
    solves280 (table281 F) A := by
  refine ⟨selectedV7281Compatible F h,?_⟩
  intro j s g a b x y
  unfold table281
  rw [selectedV7281Tensor]
  have w : value281 (step281 F) s g (a::x) (b::y) =
      value281 (rows281 A) s g (a::x) (b::y) := by unfold value281; rw [e]
  rw [w,selectedV7281Read,grid281,selectedV7281Square]
  rfl


abbrev BaseRow281 := ∀ n : ℕ, C(D n,Real252) → List (Index249 n) → ℕ → ℤ

def periods281 (F : Row281) : BaseRow281 := fun j g x r => F j g x r (cycle281 r)
def basic281 (R : BaseRow281) :=
  (∀ j g r, R j g [] r = 0) ∧ ∀ {m n : ℕ} (g : C(D n,Real252)) (u : Index249 m → Index249 n) x r,
    R n g (x.map u) r = R m (g.comp (map279 u)) x r
def primitive281 (R : BaseRow281) (F : Row281) := basic281 R ∧
  ∀ j g a x r, faces248 (fun y => R j g y r) (a::x) = periods281 F j g (a::x) r

theorem selectedV7281Basic (F : Row281) (h : glue281 F) : basic281 (periods281 F) := by
  constructor
  · intro j g r
    rw [periods281,h.1]
    rfl
  intro m j g u x r
  rw [periods281,periods281,h.2]

theorem selectedV7281Period (F : Row281) (g : C(D n,Real252)) (x : List (Index249 n))
    (r : ℕ) : periods281 (step281 F) n g x r = faces248 (fun y => periods281 F n g y r) x := by
  have z : diff257 U (F n g x) r (cycle281 r) = 0 := by
    cases r with
    | zero => rfl
    | succ j =>
      change F n g x j (bd j (cycle281 (j+1))) = _
      rw [selectedV7281Cycle,map_zero]
  rw [periods281,step281,AddMonoidHom.add_apply,AddMonoidHom.smul_apply,z,smul_zero,add_zero]
  rfl

theorem selectedV7281Sign (x : List T) : eps281 x * eps281 x = 1 := by
  rw [eps281,← mul_pow]
  norm_num

def correct281 (F : Row281) (R : BaseRow281) : Row281 := fun j g x r =>
  R j g x r • power242 r + eps281 x • (F j g x (r+1)).comp (hom281 r)

theorem selectedV7281Correct (F : Row281) (R : BaseRow281) (h : glue281 F) (k : basic281 R) :
    glue281 (correct281 F R) := by
  constructor
  · intro j g
    funext r
    rw [correct281,k.1,h.1,zero_smul,zero_add]
    change eps281 ([] : List (Index249 j)) • (0 : Co242 r) = 0
    exact smul_zero _
  intro m j g u x
  funext r
  rw [correct281,correct281,k.2,h.2,eps281,List.length_map]
  rfl

theorem selectedV7281Horizontal (F : Row281) (R : BaseRow281) (h : glue281 F)
    (k : primitive281 R F) (g : C(D n,Real252)) (a : Index249 n) (x : List (Index249 n))
    (z : C₈ p) :
    hor281 (correct281 F R) g (a::x) p z =
    F n g (a::x) p (proj281 p z) -
      eps281 (a::x) * hor281 F g (a::x) (p+1) (hom281 p z) := by
  have t := selectedV7248Faces (a::x)
    (fun l => correct281 F R n g l p z) (fun l => R n g l p * power242 p z)
    (fun l => F n g l (p+1) (hom281 p z)) (-eps281 (a::x)) (by
      intro l hl
      simp only [correct281,AddMonoidHom.add_apply,AddMonoidHom.smul_apply,
        AddMonoidHom.comp_apply,zsmul_eq_mul,Int.cast_id]
      cases l with
      | nil => rw [h.1]; simp
      | cons b l =>
        have e : eps281 (b::l) = -eps281 (a::x) := by
          simp only [eps281,List.length_cons,Nat.add_sub_cancel]
          rw [show x.length = l.length+1 by simp at hl; omega,pow_succ]
          ring
        rw [e])
  have u := selectedV7248Faces (a::x) (fun l => R n g l p * power242 p z)
    (fun _ => (0:ℤ)) (fun l => R n g l p) (power242 p z) (by intro l _; ring)
  have zero (l : List (Index249 n)) : faces248 (fun _ : List (Index249 n) => (0:ℤ)) l = 0 := by
    induction l with
    | nil => rfl
    | cons b l ih => rw [faces248,ih,sub_zero]
  rw [u,zero,zero_add,k.2,periods281,neg_mul,← sub_eq_add_neg] at t
  rw [proj281,selectedV7242Scalar,map_zsmul,zsmul_eq_mul,Int.cast_id]
  exact t

theorem selectedV7281Vertical (F : Row281) (R : BaseRow281) (g : C(D n,Real252))
    (x : List (Index249 n)) (z : C₈ p) :
    eps281 x * diff257 U (correct281 F R n g x) p z = F n g x p (back281 p z) := by
  cases p with
  | zero => rw [back281,AddMonoidHom.zero_apply,map_zero]; exact mul_zero _
  | succ j =>
    change eps281 x * correct281 F R n g x j (bd j z) = _
    rw [correct281,AddMonoidHom.add_apply,AddMonoidHom.smul_apply,
      AddMonoidHom.smul_apply,show power242 j (bd j z) = 0 from selectedV7242Closed j 1 z,
      smul_zero,zero_add,zsmul_eq_mul,Int.cast_id,← mul_assoc,selectedV7281Sign,one_mul]
    rfl

theorem selectedV7281Total (F : Row281) (R : BaseRow281) (h : glue281 F)
    (k : primitive281 R F) (g : C(D n,Real252)) (a : Index249 n) (x : List (Index249 n))
    (d : step281 F n g (a::x) = 0) :
    step281 (correct281 F R) n g (a::x) = F n g (a::x) := by
  funext r
  apply AddMonoidHom.ext
  intro z
  have t := DFunLike.congr_fun (congrFun d (r+1)) (hom281 r z)
  rw [step281,AddMonoidHom.add_apply,AddMonoidHom.smul_apply,zsmul_eq_mul,Int.cast_id] at t
  change hor281 F g (a::x) (r+1) (hom281 r z) +
    eps281 (a::x) * F n g (a::x) r (bd r (hom281 r z)) = 0 at t
  rw [step281,AddMonoidHom.add_apply,AddMonoidHom.smul_apply,zsmul_eq_mul,Int.cast_id,
    selectedV7281Vertical,selectedV7281Horizontal F R h k,eq_neg_of_add_eq_zero_left t,
    mul_neg,← mul_assoc,selectedV7281Sign,one_mul,(selectedV7281Hom r).1,map_sub,map_sub]
  abel

theorem selectedV7281Reduction (A : Finite275) (k : blind278 A) (d : d275 A = 0) :
    (∃ P, blind278 P ∧ d275 P = A) ↔ ∃ R, primitive281 R (rows281 (normal279 A)) := by
  constructor
  · intro h
    obtain ⟨Q,u⟩ := (selectedV7279Reduction A k d).mp h
    refine ⟨periods281 (rows281 Q),selectedV7281Basic _ (selectedV7281Glue Q),?_⟩
    intro j g a x r
    rw [← selectedV7281Period]
    unfold periods281
    rw [selectedV7281Chain,u]
  rintro ⟨R,t⟩
  apply (selectedV7280Exact A k d).mpr
  let F := rows281 (normal279 A)
  have h : glue281 F := selectedV7281Glue _
  refine ⟨_,selectedV7281Solve (correct281 F R) (selectedV7281Correct _ _ h t.1) _ ?_⟩
  intro j g a x
  apply selectedV7281Total F R h t
  unfold F
  rw [selectedV7281Chain,selectedV7280Normalize A d]
  funext p
  apply selectedV7231Ext
  intro s
  rw [rows281,read277,selectedV7231Basis]
  have e : word280 0 (model281 g s) = 0 := by funext l; cases l <;> rfl
  rw [grid281,e,trace249,grid248]
  exact selectedV7247Support _ _ _ (fun _ _ _ => rfl)


section Transfer

def turn281 (F : All257 Y₉) : All257 Y₉ := fun j => (F j).comp (push236 (deck272 U) j)
def downstairs281 (F : All257 (Space271 U)) : Finite275 := fun j s g _ =>
  F j (basis231 (X := Space271 U) ⟨fun z => (s z,g z),s.continuous.prodMk g.continuous⟩)

theorem selectedV7281Down (F : All257 (Space271 U)) :
    geom275 (downstairs281 F) = (up272 U).f F := by
  funext j
  apply selectedV7231Ext
  intro s
  rw [geom275,selectedV7272ReadBasis,selectedV7272Eval]
  rfl

theorem selectedV7281Faithful (A E : Finite275) (a : fixed280 A = A) (b : fixed280 E = E)
    (h : geom275 A = geom275 E) : A = E := by
  have k := (selectedV7275Invisible (A-E)).mpr (by rw [selectedV7278GeomSub,h,sub_self])
  have t : fixed280 (A-E) = A-E := by
    change fixed280 A - fixed280 E = _
    rw [a,b]
  apply sub_eq_zero.mp
  rw [← t]
  funext j s g l
  obtain ⟨w,d⟩ := selectedV7272Labels g
  have v := k j s g w d
  rw [← t] at v
  exact v

theorem selectedV7281Invariant (A : Finite275) :
    turn281 (geom275 (fixed280 A)) = geom275 (fixed280 A) := by
  funext j
  apply selectedV7231Ext
  intro s
  rw [turn281,AddMonoidHom.comp_apply,push236,selectedV7231Basis,geom275,
    selectedV7272ReadBasis,selectedV7272ReadBasis]
  have e : (record272 ((deck272 U).comp s) empty274).2.1 = (record272 s empty274).2.1 :=
    ContinuousMap.ext fun _ => (selectedV7272Fibers _ _).mpr (Or.inr rfl)
  rw [e]
  rfl

theorem selectedV7281Pin (A : Finite275) (h : geom275 A = 0) :
    end279 (geom275 (fixed280 A)) = 0 := by
  funext j
  apply selectedV7231Ext
  intro s
  rw [end279,AddMonoidHom.comp_apply,push236,selectedV7231Basis,geom275,selectedV7272ReadBasis]
  obtain ⟨y,p,q⟩ := selectedV7275Fiber (down272 pole279) false
  exact (selectedV7275Invisible A).mpr h j (record272 (pin279.comp s) empty274).1
    (ContinuousMap.const _ (down272 pole279)) (fun _ => false)
    ⟨ContinuousMap.const _ y,fun _ => p,fun _ => q⟩

theorem selectedV7281Turn (F : All257 Y₉) :
    diff257 Y₉ (turn281 F) = turn281 (diff257 Y₉ F) := by
  funext j
  cases j with
  | zero => rfl
  | succ j =>
    apply AddMonoidHom.ext
    intro x
    exact congrArg (F j) (selectedV7270Push (deck272 U) x).symm

theorem selectedV7281Transfer (F : All257 Y₉) (h : end279 F = 0)
    (d : diff257 Y₉ F = 0) (v : turn281 F = F) :
    ∃ G : All257 (Space271 U), diff257 Y₉ ((up272 U).f G) = F + F := by
  let P := -hom279 F
  have e : diff257 Y₉ P = F := by
    have k := selectedV7279Prism F
    rw [h,d,show hom279 0 = 0 from rfl,sub_zero,zero_sub] at k
    exact (map_neg _ _).trans k
  have a : invariant272 U (P + turn281 P) := by
    intro j s
    have t : (deck272 U).comp ((deck272 U).comp s) = s :=
      ContinuousMap.ext fun z => Prod.ext rfl (selectedV7272Involutive (s z).2)
    simp only [Pi.add_apply,AddMonoidHom.add_apply,turn281,AddMonoidHom.comp_apply,
      push236,selectedV7231Basis,t]
    exact add_comm _ _
  obtain ⟨G,u⟩ := (selectedV7272Descent U _).mpr a
  exact ⟨G,by rw [u,map_add,selectedV7281Turn,e,v]⟩

theorem selectedV7281Double (A : Finite275) (h : geom275 A = 0) (d : d275 A = 0) :
    ∃ P, d275 P = A+A := by
  have z : diff257 Y₉ (geom275 (fixed280 A)) = 0 := by
    rw [← selectedV7275Differential,selectedV7280Fixed,d]
    exact map_zero geo280
  obtain ⟨G,u⟩ := selectedV7281Transfer _ (selectedV7281Pin A h) z (selectedV7281Invariant A)
  have e : d275 (downstairs281 G) = fixed280 A + fixed280 A := by
    apply selectedV7281Faithful
    · rw [← selectedV7280Fixed]
      rfl
    · rfl
    rw [selectedV7275Differential,selectedV7281Down,u]
    exact (map_add geo280 _ _).symm
  refine ⟨bridge280 A + bridge280 A + downstairs281 G,?_⟩
  rw [selectedV7280Add,selectedV7280Add,selectedV7280Labels A d,e]
  abel

theorem selectedV7281ModTwo (A : Finite275) (k : blind278 A) (d : d275 A = 0) :
    (∃ P, blind278 P ∧ d275 P = A) ↔ ∃ P Q, A = d275 P + (Q+Q) := by
  rw [selectedV7279Primitive A k]
  constructor
  · rintro ⟨P,e⟩
    exact ⟨P,0,by rw [e,add_zero,add_zero]⟩
  rintro ⟨P,Q,e⟩
  have z : d275 Q = 0 := by
    have t := d
    rw [e,selectedV7280Add,selectedV7275Square,zero_add,selectedV7280Add] at t
    funext j s g b
    have v := congrFun (congrFun (congrFun (congrFun t j) s) g) b
    change d275 Q j s g b + d275 Q j s g b = (0:ℤ) at v
    change d275 Q j s g b = 0
    omega
  have a : rem280 A = A := by
    change remove279 A = _
    rw [remove279,(selectedV7275Invisible _).mp k.1.1,selectedV7279Zero,sub_zero]
  have t : d275 (remove279 Q) = 0 := by
    rw [← (selectedV7279Remove Q).2,z]
    exact map_zero rem280
  obtain ⟨L,l⟩ := selectedV7281Double _ (selectedV7279Remove Q).1 t
  refine ⟨remove279 P + L,?_⟩
  rw [selectedV7280Add,l,← (selectedV7279Remove P).2]
  exact (congrArg rem280 e |>.trans ((map_add rem280 _ _).trans
    (congrArg (rem280 (d275 P) + ·) (map_add rem280 Q Q)))).symm.trans a
end Transfer


section Page
open KUOS.Architecture.QiC60KanV7239 KUOS.Architecture.QiC60KanV7223
local notation "M₀" => _root_.stdSimplex.map
local notation "V₅" => _root_.stdSimplex.vertex

theorem selectedV7281Prism (K : Mark262) (d : markedRel262 2 (delta271 K)) (s : Sim231 U 1) (g : C(D 1,Real252)) (w : Set.range g ⊆ layer252 1) (i j l : Fin 2)
    (a b c : Bool) (t : Labels252) :
    wrap275 K s g j l b c t - wrap275 K s g i l a c t + wrap275 K s g i j a b t = 0 := by
  let T : Mark270 2 := (pack242 s (m := 2) ![i,j,l],
    g.comp ⟨M₀ ![i,j,l],_root_.stdSimplex.continuous_map _⟩,three271 a b c t)
  have h : cost270 K (triangle270 T) = 0 := by
    rw [triangle270,map_add,map_sub,selectedV7270Cost,selectedV7270Cost,selectedV7270Cost]
    have e : diff262 K T.1 T.2.1 T.2.2 = 0 := by
      apply d 2 T.1 T.2.1 T.2.2 1 (by decide)
      rintro _ ⟨z,rfl⟩
      exact w ⟨M₀ (![i,j,l] : Fin 3 → Fin 2) z,rfl⟩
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


theorem selectedV7281Obstruction (A : Finite275) (m : A ∈ old280 1)
    (h : geom275 A = obstruction279) (d : d275 A ∈ old280 2) : False := by
  let g := cell271 false true
  let s := const264 1
  have w : Set.range g ⊆ layer252 1 := by
    rintro _ ⟨z,rfl⟩
    exact selectedV7261Bound 1 ft271 z
  have j (i : ℕ) (u : i < 2) : g (end272 i) ∈ layer252 0 := by
    change ((cell262 1 ft271).comp (face262 0 i)) (center251 0) ∈ _
    rw [selectedV7263Face _ i u]
    exact selectedV7261Bound _ _ _
  have r (i : ℕ) : end272 i = V₅ (skip263 0 i 0) := by
    change M₀ (skip263 0 i) (center251 0) = _
    rw [selectedV7269Point (center251 0) (V₅ 0),_root_.stdSimplex.map_vertex]
  have v (i : Fin 2) (a b : Bool) :
      wrap275 (diag275 A) s g i i a b empty274 = 0 := by
    rw [selectedV7275Vertical]
    apply m _ _ _ _ 0 (by decide)
    rintro _ ⟨_,rfl⟩
    fin_cases i
    · have k := j 1 (by decide)
      rw [r] at k
      exact k
    have k := j 0 (by decide)
    rw [r] at k
    exact k
  have u : markedRel262 2 (delta271 (diag275 A)) := by
    rw [selectedV7277DiagonalChain]
    exact d
  have same (a b : Bool) :
      diag275 A 1 s g (two271 a b empty274) = diag275 A 1 s g (two271 (!a) (!b) empty274) := by
    have l := selectedV7281Prism _ u s g w 0 0 1 a (!a) b empty274
    have t := selectedV7281Prism _ u s g w 0 1 1 (!a) b (!b) empty274
    rw [v] at l t
    rw [← selectedV7275Straight (diag275 A) s g a b empty274,
      ← selectedV7275Straight (diag275 A) s g (!a) (!b) empty274]
    omega
  obtain ⟨L,p⟩ := selectedV7272Lift g
  have z := selectedV7272Monodromy true
  change val272 g = true at z
  rw [selectedV7272Read _ L p,r,r] at z
  let a := bit272 (L (V₅ 0))
  let b := bit272 (L (V₅ 1))
  change (a ^^ b) = true at z
  have k := (selectedV7275Invisible (A-jump279)).mpr
    (by rw [selectedV7278GeomSub,h]; exact sub_self _)
  obtain ⟨q,t⟩ := selectedV7275Aligned _ k s g L p empty274
  change diag275 A 1 s g (two271 a b empty274) - diag275 jump279 1 s g (two271 a b empty274) = 0 at q
  change diag275 A 1 s g (two271 (!a) (!b) empty274) -
    diag275 jump279 1 s g (two271 (!a) (!b) empty274) = 0 at t
  rw [selectedV7279Jump,same] at q
  rw [selectedV7279Jump] at t
  have y := (sub_eq_zero.mp q).symm.trans (sub_eq_zero.mp t)
  change (if b then (1:ℤ) else 0) - (if a then 1 else 0) =
    (if !b then 1 else 0) - (if !a then 1 else 0) at y
  revert y z
  cases a <;> cases b <;> norm_num

theorem selectedV7281Page :
    ¬ Function.Injective (pageMap245 down280 0 1) := by
  obtain ⟨A,m,h⟩ := selectedV7279Filtered.2.1
  let K := d275 A
  have z : geom275 K = 0 := by
    unfold K
    rw [selectedV7275Differential,h,selectedV7279Filtered.1]
  have c : K ∈ cycle245 tower280 0 1 := by
    refine ⟨(selectedV7280KernelLevel 1 K z).mpr (selectedV7280Old 1 A m),?_⟩
    change d275 (d275 A) ∈ tower280.level _
    rw [selectedV7275Square]
    exact AddSubgroup.zero_mem _
  let x : cycle245 tower280 0 1 := ⟨K,c⟩
  intro inj
  have t : pageClass245 tower280 0 1 x = 0 := by
    apply inj
    rw [map_zero]
    change pageClass245 (over272 U) 0 1 (onCycle245 down280 0 1 x) = 0
    rw [show onCycle245 down280 0 1 x = 0 from Subtype.ext z,map_zero]
  obtain ⟨P,l,e⟩ := (selectedV7245Boundary _ _ _ _).mp t
  have w : remove279 P ∈ old280 1 := l.2
  have a : remove279 (K - d275 P) ∈ old280 2 := e.2
  have u : remove279 K = K := by rw [remove279,z,selectedV7279Zero,sub_zero]
  have b : d275 (A-remove279 P) ∈ old280 2 := by
    change rem280 (K - d275 P) ∈ old280 2 at a
    rw [map_sub] at a
    change remove279 K - remove279 (d275 P) ∈ old280 2 at a
    rw [u] at a
    rw [selectedV7278D,← (selectedV7279Remove P).2]
    exact a
  exact selectedV7281Obstruction _ ((old280 1).sub_mem m w)
    (by rw [selectedV7278GeomSub,(selectedV7279Remove P).1,sub_zero,h]) b
end Page


section Descent
attribute [local instance] group270 vertexGroup270 ring270 vertexRing270
variable (u : Liftable278 → Bool) (h : ∀ a b, factor280 u a b = false)
include h

theorem selectedV7281Compose (a b : Liftable278) :
    compose259 (lift280 u a) (lift280 u b) = lift280 u (mul279 a b) := by
  rw [selectedV7280Factor,h]
  rfl

theorem selectedV7281Identity :
    lift280 u ⟨id259.bot,id259,rfl⟩ = id259 := by
  let a : Liftable278 := ⟨id259.bot,id259,rfl⟩
  have e : (lift280 u a).bot = id259.bot := selectedV7280Bot u a
  rcases selectedV7272Choices _ _ e with k|k
  · exact selectedV7275Unique _ _ e (DFunLike.congr_fun k base230)
  have d := selectedV7275Unique (lift280 u a) turn274 e (DFunLike.congr_fun k base230)
  have v : compose259 (lift280 u a) (lift280 u a) = lift280 u a := selectedV7281Compose u h a a
  rw [d] at v
  exact False.elim (selectedV7279Free turn274 v)

def liftFunctor281 (h : ∀ a b, factor280 u a b = false) : Base278 ⥤ LiftOp271 where
  obj _ := .space
  map a := lift280 u a
  map_id _ := selectedV7281Identity u h
  map_comp a b := (selectedV7281Compose u h a b).symm

def ring281 (h : ∀ a b, factor280 u a b = false) : liftFunctor281 u h ⋙ localFunctor271 ≅ liftFunctor281 u h ⋙ vertexFunctor271 :=
  NatIso.ofComponents (fun _ => ringIso271) (by
    intro X Y a
    apply ConcreteCategory.hom_ext
    intro x
    exact (selectedV7270Natural (lift280 u a) x).symm)

theorem selectedV7281Ring (x : Total270) : (ring281 u h).hom.app Base278.space x = comparison270 x :=
  rfl
end Descent

section Trees
variable {Y Z ι κ τ : Type} [TopologicalSpace Y] [TopologicalSpace Z]

theorem selectedV7281Fill (ρ : C(Y,Z)) (F G : κ → C(Z,Metric248 n))
    (f : ι → Blend274 Z κ) (b : Blend274 Z ι) (y : Y) (r t v : I) :
    fill280 F G f b (((ρ y,r),t),v) =
      fill280 (fun i => (F i).comp ρ) (fun i => (G i).comp ρ)
        (fun i => reparam275 ρ (f i)) (reparam275 ρ b) (((y,r),t),v) := by
  unfold fill280
  apply selectedV7273Pointwise
  · exact DFunLike.congr_fun (selectedV7279BaseChange ρ F G f b) ((y,r),t)
  change target280 F G f b (ρ y,r) = target280 _ _ _ _ (y,r)
  unfold target280
  apply selectedV7272Cubical _ _ _ _ ρ
  · rw [selectedV7275Cube,selectedV7275BaseChange]
  rw [selectedV7275Cube,selectedV7275BaseChange]

def nested281 (F G : τ → C(Z,Metric248 n)) (f : ι → Blend274 Z κ)
    (g : κ → Blend274 Z τ) (b : Blend274 Z ι) :=
  join272 (fill280 F G g (subst275 f b)) (fill280 F G (fun i => subst275 g (f i)) b)

theorem selectedV7281Rim (F G : τ → C(Z,Metric248 n)) (f : ι → Blend274 Z κ)
    (g : κ → Blend274 Z τ) (b : Blend274 Z ι) (z : Z) (r t v w : I)
    (e : r = 0 ∨ r = 1 ∨ ∀ i, F i z = G i z) :
    nested281 F G f g b ((((z,r),t),v),w) =
      through276 F G (subst275 g (subst275 f b)) (z,r) := by
  have a := selectedV7280Rim F G g (subst275 f b) z r t v e
  have c := selectedV7280Rim F G (fun i => subst275 g (f i)) b z r t v e
  rw [← selectedV7275Assoc] at c
  exact ((selectedV7272Join _ _ _).2.2 (a.trans c.symm) w).trans a

theorem selectedV7281Shared (F G : τ → C(Z,Metric248 n)) (f : ι → Blend274 Z κ)
    (g : κ → Blend274 Z τ) (b : Blend274 Z ι) (z : Z) (r t w : I) :
    nested281 F G f g b ((((z,r),0),t),w) =
      square276 F G (subst275 g (subst275 f b)) ((z,r),t) := by
  have a := (selectedV7280Faces F G g (subst275 f b) z r t).2.2.1
  have c := (selectedV7280Faces F G (fun i => subst275 g (f i)) b z r t).2.2.1
  rw [← selectedV7275Assoc] at c
  exact ((selectedV7272Join _ _ _).2.2 (a.trans c.symm) w).trans a
end Trees


theorem selectedV7281OddRow (F : Row281) (g : C(D n,Real252)) (x : List (Index249 n))
    (j : ℕ) : periods281 F n g x (2*j+1) = 0 := by
  rw [periods281,selectedV7281Odd,map_zero]

theorem selectedV7281EvenRows (A : Finite275) (k : blind278 A) (d : d275 A = 0) :
    (∃ P, blind278 P ∧ d275 P = A) ↔
    ∃ R : BaseRow281, basic281 R ∧ ∀ j g a x i,
      faces248 (fun y => R j g y i) (a::x) =
        periods281 (rows281 (normal279 A)) j g (a::x) (2*i) := by
  rw [selectedV7281Reduction A k d]
  constructor
  · rintro ⟨R,h,t⟩
    exact ⟨fun j g x i => R j g x (2*i),⟨fun j g _ => h.1 j g _,fun g u x _ => h.2 g u x _⟩,
      fun j g a x i => t j g a x (2*i)⟩
  rintro ⟨R,h,t⟩
  refine ⟨fun j g x i => if i % 2 = 0 then R j g x (i/2) else 0,⟨?_,?_⟩,?_⟩
  · intro j g r
    simp [h.1]
  · intro m n g u x r
    simp only [h.2]
  intro j g a x r
  rcases selectedV7281Parity r with ⟨i,rfl⟩|⟨i,rfl⟩
  · simp only [if_pos (show 2*i % 2 = 0 by omega),show 2*i/2 = i by omega]
    exact t _ _ _ _ _
  simp only [if_neg (show ¬ (2*i+1) % 2 = 0 by omega),selectedV7281OddRow]
  have z (l : List (Index249 j)) : faces248 (fun _ : List (Index249 j) => (0:ℤ)) l = 0 := by
    induction l with
    | nil => rfl
    | cons b l ih => rw [faces248,ih,sub_zero]
  exact z _

theorem selectedV7281BlindDouble (A : Finite275) (k : blind278 A) (d : d275 A = 0) :
    ∃ P, blind278 P ∧ d275 P = A+A := by
  have z : blind278 (A+A) := by
    rw [← selectedV7278Kernel]
    let L := linear280 compare278 selectedV7278CompareSub
    change L (A+A) = 0
    have e : L A = 0 := (selectedV7278Kernel A).mpr k
    rw [map_add,e,zero_add]
  exact (selectedV7279Primitive _ z).mpr
    (selectedV7281Double A ((selectedV7275Invisible _).mp k.1.1) d)

#print axioms selectedV7281Even
#print axioms selectedV7281Odd
#print axioms selectedV7281Parity
#print axioms selectedV7281Cycle
#print axioms selectedV7281Value
#print axioms selectedV7281Zero
#print axioms selectedV7281Project
#print axioms selectedV7281Boundary
#print axioms selectedV7281Test
#print axioms selectedV7281Exact
#print axioms selectedV7281Lift
#print axioms selectedV7281Hom
#print axioms selectedV7281Cancel
#print axioms selectedV7281Eval
#print axioms selectedV7281Natural
#print axioms selectedV7281Square
#print axioms selectedV7281Id
#print axioms selectedV7281Glue
#print axioms selectedV7281Grid
#print axioms selectedV7281Val
#print axioms selectedV7281Read
#print axioms selectedV7281Tensor
#print axioms selectedV7281Chain
#print axioms selectedV7281Compatible
#print axioms selectedV7281Solve
#print axioms selectedV7281Basic
#print axioms selectedV7281Period
#print axioms selectedV7281Sign
#print axioms selectedV7281Correct
#print axioms selectedV7281Horizontal
#print axioms selectedV7281Vertical
#print axioms selectedV7281Total
#print axioms selectedV7281Reduction
#print axioms selectedV7281Down
#print axioms selectedV7281Faithful
#print axioms selectedV7281Invariant
#print axioms selectedV7281Pin
#print axioms selectedV7281Turn
#print axioms selectedV7281Transfer
#print axioms selectedV7281Double
#print axioms selectedV7281ModTwo
#print axioms selectedV7281Prism
#print axioms selectedV7281Obstruction
#print axioms selectedV7281Page
#print axioms selectedV7281Compose
#print axioms selectedV7281Identity
#print axioms selectedV7281Ring
#print axioms selectedV7281Fill
#print axioms selectedV7281Rim
#print axioms selectedV7281Shared
#print axioms selectedV7281OddRow
#print axioms selectedV7281EvenRows
#print axioms selectedV7281BlindDouble
end
end KUOS.Architecture.QiC60KanV7281
