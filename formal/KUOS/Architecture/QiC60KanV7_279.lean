import KUOS.Architecture.QiC60KanV7_278

/-! Cochain sections from the lifted prism and projection of primitives.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7279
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

def pole279 := contract272 (chart272 0 empty274 (center251 0)) 1
def pin279 : C(Y₉,Y₉) := ⟨fun z => (z.1,pole279),continuous_fst.prodMk continuous_const⟩
def move279 : C(Y₉ × I,Y₉) :=
  ⟨fun z => (z.1.1,contract272 z.1.2 z.2),
    continuous_fst.fst.prodMk (selectedV7272Contract.comp
      (continuous_fst.snd.prodMk continuous_snd))⟩

theorem selectedV7279Start (x : Y₉) : move279 (x,0) = x :=
  Prod.ext rfl (selectedV7272EndsUp x.2 x.2).1

theorem selectedV7279Stop (x : Y₉) : move279 (x,1) = pin279 x :=
  Prod.ext rfl (selectedV7272EndsUp x.2 (chart272 0 empty274 (center251 0))).2

def hom279 (F : All257 Y₉) : All257 Y₉ := fun n => (F (n+1)).comp (sweep270 move279 n)
def end279 (F : All257 Y₉) : All257 Y₉ := fun n => (F n).comp (push236 pin279 n)

theorem selectedV7279Prism (F : All257 Y₉) :
    end279 F - diff257 Y₉ (hom279 F) - hom279 (diff257 Y₉ F) = F := by
  funext j
  apply AddMonoidHom.ext
  intro x
  cases j with
  | zero =>
    change F 0 (push236 pin279 0 x) - 0 - F 0 (boundary236 Y₉ 0 (sweep270 move279 0 x)) = _
    rw [selectedV7270Start move279 pin279 selectedV7279Start selectedV7279Stop,map_sub]
    abel
  | succ j =>
    change F (j+1) (push236 pin279 (j+1) x) -
      F (j+1) (sweep270 move279 j (boundary236 Y₉ j x)) -
      F (j+1) (boundary236 Y₉ (j+1) (sweep270 move279 (j+1) x)) = _
    rw [selectedV7270Prism move279 pin279 selectedV7279Start selectedV7279Stop,map_sub,map_sub]
    abel

def anchor279 (s : Sim231 U n) : Sim231 Y₉ n :=
  ⟨fun z => (s z,pole279),s.continuous.prodMk continuous_const⟩
def frozen279 (F : All257 Y₉) : Finite275 := fun j s _ _ => F j (B₉ (anchor279 s))

theorem selectedV7279Frozen (F : All257 Y₉) : geom275 (frozen279 F) = end279 F := by
  funext j
  apply selectedV7231Ext
  intro s
  rw [geom275,selectedV7272ReadBasis,end279,AddMonoidHom.comp_apply,push236,selectedV7231Basis]
  rfl

theorem selectedV7279Differential (F : All257 Y₉) :
    d275 (frozen279 F) = frozen279 (diff257 Y₉ F) := by
  funext j s g b
  cases j with
  | zero => rfl
  | succ j =>
    rw [selectedV7275Face]
    change alt242 (j+2) _ = F j (boundary236 Y₉ j (B₉ (anchor279 s)))
    rw [boundary236,selectedV7231Basis,map_sum]
    unfold alt242
    apply Finset.sum_congr rfl
    intro i _
    have p : (⇑(SimplexCategory.δ i).toOrderHom) = skip263 j i.val := by
      funext k
      apply Fin.ext
      rw [selectedV7263Skip]
      exact KUOS.Architecture.QiC60KanV7239.selectedV7239Skip i k
    have e : face231 (anchor279 s) i = anchor279 (pack242 s (skip263 j i.val)) := by
      apply ContinuousMap.ext
      intro z
      change (s (_root_.stdSimplex.map (⇑(SimplexCategory.δ i).toOrderHom) z),pole279) = _
      rw [p]
      rfl
    rw [map_zsmul,e]
    rfl

def prolong279 (F : All257 Y₉) := slice275 (write272 (fun _ => F)) empty274
def section279 (F : All257 Y₉) :=
  frozen279 F - d275 (prolong279 (hom279 F)) - prolong279 (hom279 (diff257 Y₉ F))

theorem selectedV7279Section (F : All257 Y₉) : geom275 (section279 F) = F := by
  unfold section279 prolong279
  rw [selectedV7278GeomSub,selectedV7278GeomSub,selectedV7279Frozen,selectedV7275Differential,
    selectedV7275Onto,selectedV7275Onto,selectedV7279Prism]

theorem selectedV7279Void : prolong279 (hom279 0) = 0 := by
  funext j s g b
  unfold prolong279 slice275 write272
  split <;> rfl

theorem selectedV7279Chain (F : All257 Y₉) :
    d275 (section279 F) = section279 (diff257 Y₉ F) := by
  have v : diff257 Y₉ (diff257 Y₉ F) = 0 := (over272 U).square F
  unfold section279
  rw [selectedV7278D,selectedV7278D,selectedV7275Square,selectedV7279Differential,
    v,selectedV7279Void,sub_zero,sub_zero]

theorem selectedV7279Zero : section279 0 = 0 := by
  rw [section279,map_zero,selectedV7279Void,selectedV7278Zero.2.2,sub_zero,sub_zero]
  rfl

def remove279 (A : Finite275) := A - section279 (geom275 A)
def project279 (A : Finite275) := rest278 (remove279 A)

theorem selectedV7279Remove (A : Finite275) :
    geom275 (remove279 A) = 0 ∧ remove279 (d275 A) = d275 (remove279 A) := by
  unfold remove279
  rw [selectedV7278GeomSub,selectedV7279Section,sub_self,selectedV7278D,
    selectedV7275Differential,selectedV7279Chain]
  exact ⟨rfl,rfl⟩

theorem selectedV7279Project (A : Finite275) :
    blind278 (project279 A) ∧ project279 (d275 A) = d275 (project279 A) := by
  refine ⟨(selectedV7278Trim _).2.2 ((selectedV7278Strip _).1.mpr
    (selectedV7279Remove A).1),?_⟩
  unfold project279 rest278
  rw [(selectedV7279Remove A).2,(selectedV7278Strip _).2,(selectedV7278Trim _).2.1]

theorem selectedV7279Fix (A : Finite275) (k : blind278 A) : project279 A = A := by
  have t : pure278 A = 0 := k.1.2
  have z : defect273 0 = 0 := by
    funext j s g b
    simp [defect273,inflate273,form273]
  unfold project279 rest278 strip278 remove279
  rw [(selectedV7275Invisible A).mp k.1.1,selectedV7279Zero,sub_zero,t,flat278,z,
    show slice275 0 empty274 = 0 from rfl,sub_zero,selectedV7278Fix A k.2]

theorem selectedV7279Primitive (A : Finite275) (k : blind278 A) :
    (∃ P, blind278 P ∧ d275 P = A) ↔ ∃ P, d275 P = A := by
  constructor
  · rintro ⟨P,_,e⟩
    exact ⟨P,e⟩
  rintro ⟨P,e⟩
  exact ⟨project279 P,(selectedV7279Project P).1,
    by rw [← (selectedV7279Project P).2,e,selectedV7279Fix A k]⟩


theorem selectedV7279One (A : Finite275) (h : geom275 A = 0) (d : d275 A = 0)
    (s : Sim231 U 1) (g : C(D 1,Real252)) (b : Labels252) :
    diag275 A 1 s g b = 0 := by
  apply selectedV7275One _ ((selectedV7275Invisible _).mpr h)
  rw [selectedV7277DiagonalChain,d]
  rfl

def potential279 : Finite275
  | 0,_,_,b => if b 0 then 1 else 0
  | _+1,_,_,_ => 0

def jump279 := d275 potential279
def obstruction279 := geom275 jump279

theorem selectedV7279Jump (s : Sim231 U 1) (g : C(D 1,Real252)) (b : Labels252) :
    diag275 jump279 1 s g b =
      (if b 1 then 1 else 0) - (if b 0 then 1 else 0) := by
  change d275 potential279 1 s g (head275 1 b) = _
  rw [selectedV7275Face,alt242,Fin.sum_univ_two]
  change ( (-1 : ℤ)^0 • (if b 1 then (1 : ℤ) else 0)) +
    ((-1 : ℤ)^1 • (if b 0 then (1 : ℤ) else 0)) = _
  cases b 0 <;> cases b 1 <;> norm_num

theorem selectedV7279Aligned (s : Sim231 U 1) (g : C(D 1,Real252)) (b : Labels252)
    (a : aligned272 g b) (k : Set.range g ⊆ layer252 0) :
    diag275 jump279 1 s g b = 0 := by
  let u := chart272 0 empty274 (center251 0)
  have h : val272 g = (bit272 u ^^ bit272 u) := by
    apply selectedV7272Read g (ContinuousMap.const _ u)
    intro x
    exact (selectedV7272Chart _ _ _).trans (selectedV7269Base (g x) (k ⟨x,rfl⟩) _ _).symm
  rw [selectedV7272Aligned a] at h
  rw [selectedV7279Jump]
  cases e : b 0 <;> cases f : b 1 <;> cases v : bit272 u <;> simp_all

theorem selectedV7279Relative : obstruction279 ∈ (over272 U).level 1 := by
  intro j
  apply (AddSubgroup.closure_le _).mpr
  rintro _ ⟨s,a,rfl⟩
  apply AddMonoidHom.mem_ker.mpr
  rw [obstruction279,geom275,selectedV7272ReadBasis]
  match j with
  | 0 => rfl
  | 1 =>
    apply selectedV7279Aligned _ _ _ ((alignedIso272 1) (s,empty274)).property
    rintro _ ⟨z,rfl⟩
    exact (a ⟨z,rfl⟩).2
  | j+2 =>
    change d275 potential279 (j+2) _ _ _ = 0
    rw [selectedV7275Face]
    apply Finset.sum_eq_zero
    intro i _
    simp [potential279]

theorem selectedV7279NoLift (A : Finite275) (h : geom275 A = obstruction279)
    (d : d275 A = 0) : ¬ markedRel262 1 (diag275 A) := by
  intro m
  let z := chart252 0 empty274 (center251 0)
  let g : C(D 1,Real252) := ContinuousMap.const _ z
  let b := two271 false true empty274
  have e := selectedV7279One (A-jump279)
    (by rw [selectedV7278GeomSub,h]; exact sub_self _)
    (by rw [selectedV7278D,d,jump279,selectedV7275Square,sub_self]) (const264 1) g b
  have w : diag275 A 1 (const264 1) g b = 0 := by
    apply m _ _ _ _ 0 (by decide)
    rintro _ ⟨_,rfl⟩
    exact selectedV7261Bound _ _ _
  change diag275 A 1 (const264 1) g b - diag275 jump279 1 (const264 1) g b = 0 at e
  rw [w,selectedV7279Jump] at e
  norm_num [b,two271] at e

theorem selectedV7279Filtered :
    diff257 Y₉ obstruction279 = 0 ∧
    (∃ A, markedRel262 1 (diag275 A) ∧ geom275 A = obstruction279) ∧
    ¬ ∃ A, markedRel262 1 (diag275 A) ∧ geom275 A = obstruction279 ∧ d275 A = 0 := by
  refine ⟨?_,(selectedV7275Strict _ _).mp selectedV7279Relative,?_⟩
  · rw [obstruction279,← selectedV7275Differential,jump279,selectedV7275Square]
    have e := selectedV7278GeomSub 0 0
    rwa [sub_self,sub_self] at e
  rintro ⟨A,m,h,d⟩
  exact selectedV7279NoLift A h d m


theorem selectedV7279Failure :
    ∃ K, geom275 K = 0 ∧ d275 K = 0 ∧
      (∃ A, markedRel262 1 (diag275 A) ∧ d275 A = K) ∧
      (∃ P, geom275 P = 0 ∧ d275 P = K) ∧
      ¬ ∃ P, markedRel262 1 (diag275 P) ∧ geom275 P = 0 ∧ d275 P = K := by
  obtain ⟨A,m,h⟩ := selectedV7279Filtered.2.1
  refine ⟨d275 A,by rw [selectedV7275Differential,h,selectedV7279Filtered.1],
    selectedV7275Square _,⟨A,m,rfl⟩,⟨A-jump279,?_,?_⟩,?_⟩
  · rw [selectedV7278GeomSub,h]
    exact sub_self _
  · rw [selectedV7278D,jump279,selectedV7275Square,sub_zero]
  rintro ⟨P,w,g,e⟩
  apply selectedV7279NoLift (A-P) (by rw [selectedV7278GeomSub,g,sub_zero,h])
    (by rw [selectedV7278D,e,sub_self])
  intro j s t b p u v
  exact (congrArg₂ (· - ·) (m j s t b p u v) (w j s t b p u v)).trans (sub_self _)


section Twists
open KUOS.Architecture.QiC60KanV7212 KUOS.Architecture.QiC60KanV7209
attribute [local instance] group270 vertexGroup270 ring270 vertexRing270

def switch279 (a : Bool) (f : Map259) := if a then compose259 turn274 f else f

theorem selectedV7279Free (f : Map259) : compose259 turn274 f ≠ f := by
  intro e
  let t : Sim231 U 0 := ContinuousMap.const _ (f.top base230)
  have u : deck233.hom.comp t = t :=
    ContinuousMap.ext fun _ => congrArg (fun g : Map259 => g.top base230) e
  have k : (code230 (deck233.hom.comp t)).2 = !(code230 t).2 :=
    selectedV7212Flip (over209 (f.top base230))
  rw [u] at k
  revert k
  cases (code230 t).2 <;> decide

theorem selectedV7279Faithful (f : Map259) :
    Function.Injective (fun a => switch279 a f) := by
  intro a b h
  cases a <;> cases b
  · rfl
  · exact False.elim (selectedV7279Free f h.symm)
  · exact False.elim (selectedV7279Free f h)
  rfl

theorem selectedV7279Switch (a b : Bool) (f : Map259) :
    switch279 a (switch279 b f) = switch279 (a ^^ b) f := by
  cases a <;> cases b <;> try rfl
  apply selectedV7275Unique
  · rfl
  exact ConcreteCategory.congr_hom selectedV7233Deck (f.top base230)

theorem selectedV7279Compose (a b : Bool) (f g : Map259) :
    compose259 (switch279 a f) (switch279 b g) = switch279 (a ^^ b) (compose259 f g) := by
  cases a <;> cases b
  · rfl
  · apply selectedV7275Unique
    · rfl
    exact f.equiv _
  · rfl
  apply selectedV7275Unique
  · rfl
  change deck233.hom (f.top (deck233.hom (g.top base230))) = _
  rw [f.equiv]
  exact ConcreteCategory.congr_hom selectedV7233Deck _

def mul279 (a b : Liftable278) : Liftable278 :=
  ⟨a.val.comp b.val,compose259 (choice278 a) (choice278 b),
    congrArg₂ (fun f g => ContinuousMap.comp f g) a.property.choose_spec b.property.choose_spec⟩

theorem selectedV7279Factor (a b : Liftable278) :
    ∃! t, compose259 (choice278 a) (choice278 b) = switch279 t (choice278 (mul279 a b)) := by
  let f := compose259 (choice278 a) (choice278 b)
  let g := choice278 (mul279 a b)
  have e : f.bot = g.bot := (congrArg₂ (fun v w => ContinuousMap.comp v w)
    a.property.choose_spec b.property.choose_spec).trans (mul279 a b).property.choose_spec.symm
  have u : ∃ t, f = switch279 t g := by
    rcases selectedV7272Choices f g e with h|h
    · exact ⟨false,selectedV7275Unique f g e (DFunLike.congr_fun h base230)⟩
    exact ⟨true,selectedV7275Unique f (compose259 turn274 g) e (DFunLike.congr_fun h base230)⟩
  obtain ⟨t,h⟩ := u
  exact ⟨t,h,fun _ k => selectedV7279Faithful g (k.symm.trans h)⟩

def twist279 (a b : Liftable278) := (selectedV7279Factor a b).exists.choose

theorem selectedV7279Twist (a b : Liftable278) :
    compose259 (choice278 a) (choice278 b) = switch279 (twist279 a b) (choice278 (mul279 a b)) :=
  (selectedV7279Factor a b).exists.choose_spec

theorem selectedV7279Cocycle (a b c : Liftable278) :
    (twist279 a b ^^ twist279 (mul279 a b) c) = (twist279 b c ^^ twist279 a (mul279 b c)) := by
  have h : compose259 (compose259 (choice278 a) (choice278 b)) (choice278 c) =
      compose259 (choice278 a) (compose259 (choice278 b) (choice278 c)) := rfl
  rw [selectedV7279Twist a b,selectedV7279Twist b c] at h
  have v (t : Bool) (f g : Map259) : compose259 (switch279 t f) g =
      switch279 t (compose259 f g) := by cases t <;> rfl
  have w (t : Bool) (f g : Map259) : compose259 f (switch279 t g) =
      switch279 t (compose259 f g) := by
    cases t
    · rfl
    exact selectedV7279Compose false true f g
  rw [v,w,selectedV7279Twist,selectedV7279Twist,selectedV7279Switch,selectedV7279Switch] at h
  exact selectedV7279Faithful (choice278 (mul279 (mul279 a b) c)) h

theorem selectedV7279Ring (a b : Liftable278) (x : Total270) :
    vertexAction270 (choice278 b) (vertexAction270 (choice278 a) (comparison270 x)) =
      comparison270 (action270 (switch279 (twist279 a b) (choice278 (mul279 a b))) x) := by
  rw [← selectedV7279Twist,selectedV7271Compose,RingHom.comp_apply,
    selectedV7274Transport,selectedV7274Transport]
end Twists

section Trees
variable {Y Z ι κ : Type} [TopologicalSpace Y] [TopologicalSpace Z]

theorem selectedV7279Rim (F G : κ → C(Z,Metric248 n)) (f : ι → Blend274 Z κ)
    (b : Blend274 Z ι) (z : Z) (r t : I) (e : r = 0 ∨ r = 1 ∨ ∀ i, F i z = G i z) :
    cube278 F G f b ((z,r),t) = through276 F G (subst275 f b) (z,r) := by
  rw [← (selectedV7278Cube F G f b z r).1]
  unfold cube278
  generalize reparam275 first276 b = u
  induction u with
  | leaf i =>
    exact (selectedV7276Relative F G (f i) z r t e).trans
      (selectedV7276Relative F G (f i) z r 0 e).symm
  | node p u v a d =>
    rw [reparam275,blend274]
    exact selectedV7273Pointwise _ _ _ _ _ _ (p (z,r)) a d

theorem selectedV7279BaseChange (ρ : C(Y,Z)) (F G : κ → C(Z,Metric248 n))
    (f : ι → Blend274 Z κ) (b : Blend274 Z ι) :
    (cube278 F G f b).comp (cross277 (cross277 ρ)) =
      cube278 (fun i => (F i).comp ρ) (fun i => (G i).comp ρ)
        (fun i => reparam275 ρ (f i)) (reparam275 ρ b) := by
  unfold cube278
  rw [selectedV7275Cube,selectedV7277Reparam,selectedV7277Reparam,selectedV7277Reparam,
    selectedV7277Reparam]
  have h (i : ι) : (square276 F G (f i)).comp (cross277 (cross277 ρ)) =
      square276 (fun j => (F j).comp ρ) (fun j => (G j).comp ρ) (reparam275 ρ (f i)) := by
    apply ContinuousMap.ext
    rintro ⟨⟨y,r⟩,t⟩
    exact selectedV7277Square ρ F G (f i) y r t
  simp only [h]
  rfl
end Trees


section Normalize
variable {m : ℕ}
local notation "M₉" => _root_.stdSimplex.map
def map279 (f : Index249 m → Index249 n) : C(D m,D n) :=
  ⟨M₉ f,_root_.stdSimplex.continuous_map _⟩

def raw279 (A : Finite275) (s : Sim231 U n) (g : C(D n,Real252)) (b : Bits275 n) :
    Fn248 (Index249 n)
  | [] => 0
  | a::l =>
    let f := fun i : Index249 l.length => read249 a (a::l) i.val
    A l.length (pack242 s f) (g.comp (map279 f)) (b ∘ f)

theorem selectedV7279Trace (A : Finite275) (s : Sim231 U n) (g : C(D n,Real252))
    (b : Bits275 n) (p : ℕ) (x : ℕ → Index249 n) :
    raw279 A s g b (trace249 (p+1) x) =
      A p (pack242 s (fun i => x i.val)) (g.comp (map279 (fun i => x i.val)))
        (fun i => b (x i.val)) := by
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
    simp only [raw279,e]
    rfl

theorem selectedV7279Natural (A : Finite275) (s : Sim231 U n) (g : C(D n,Real252))
    (b : Bits275 n) (f : Index249 m → Index249 n) :
    intertwine249 f 1 (raw279 A (pack242 s f) (g.comp (map279 f)) (b ∘ f))
      (raw279 A s g b) := by
  intro l
  rw [one_mul]
  cases l with
  | nil => rfl
  | cons a l =>
    let x := read249 a (a::l)
    have e : trace249 (l.length+1) x = a::l := selectedV7251List a (a::l)
    rw [← e,selectedV7250MapTrace,selectedV7279Trace,selectedV7279Trace]
    let v := fun i : Index249 l.length => x i.val
    have h : map279 (f ∘ v) = (map279 f).comp (map279 v) := by
      apply ContinuousMap.ext
      intro z
      change M₉ (f ∘ v) z = M₉ f (M₉ v z)
      rw [_root_.stdSimplex.map_comp_apply]
    change A l.length (s.comp (map279 (f ∘ v))) (g.comp (map279 (f ∘ v))) _ = _
    rw [h]
    rfl

theorem selectedV7279Closed (A : Finite275) (d : d275 A = 0) (s : Sim231 U n)
    (g : C(D n,Real252)) (b : Bits275 n) : faces248 (raw279 A s g b) = 0 := by
  funext l
  match l with
  | [] => rfl
  | [_] => rfl
  | a::c::l =>
    let x := read249 a (a::c::l)
    let v := fun i : Index249 (l.length+1) => x i.val
    have e : trace249 (l.length+2) x = a::c::l := selectedV7251List a (a::c::l)
    have t : d275 A (l.length+1) (pack242 s v) (g.comp (map279 v)) (b ∘ v) = 0 := by
      rw [d]; rfl
    rw [selectedV7275Face] at t
    rw [← e,selectedV7249Alt]
    refine Eq.trans ?_ t
    apply selectedV7242Eq
    intro i _
    have u := selectedV7279Natural A s g b v
      (trace249 (l.length+1) (fun j => skip263 l.length i (ix242 l.length j)))
    rw [selectedV7250MapTrace,one_mul,selectedV7279Trace _ (pack242 s v)] at u
    have w : (fun j : Index249 l.length => skip263 l.length i (ix242 l.length j.val)) =
        skip263 l.length i := by
      funext j
      rw [show ix242 l.length j.val = j from Fin.ext (min_eq_left (by omega))]
    have k : trace249 (l.length+1) (x ∘ skip242 i) =
        trace249 (l.length+1) (v ∘ (fun j => skip263 l.length i (ix242 l.length j))) := by
      apply selectedV7251TraceEq
      intro j hj
      change x (skip242 i j) = x (skip263 l.length i (ix242 l.length j)).val
      rw [selectedV7263Skip,show (ix242 l.length j).val = j from min_eq_left (by omega)]
    rw [k,u]
    simp only [w]
    apply congrArg (A l.length (pack242 (pack242 s v) (skip263 l.length i))
      ((g.comp (map279 v)).comp (map279 (skip263 l.length i))))
    exact congrArg (fun f : Index249 l.length → Index249 (l.length+1) => (b ∘ v) ∘ f) w

def spine279 (n : ℕ) := trace249 (n+1) (ix242 n)
def normal279 (A : Finite275) : Finite275 :=
  fun n s g b => norm248 (raw279 A s g b) (spine279 n)
def prism279 (A : Finite275) : Finite275 :=
  fun n s g b => prism248 norm248 n (raw279 A s g b) (spine279 n)

theorem selectedV7279Spine (A : Finite275) (s : Sim231 U n) (g : C(D n,Real252))
    (b : Bits275 n) : raw279 A s g b (spine279 n) = A n s g b := by
  have e : (fun i : Index249 n => ix242 n i.val) = id := by
    funext i
    exact Fin.ext (min_eq_left (by omega))
  have u : map279 (id : Index249 n → Index249 n) = ContinuousMap.id _ :=
    ContinuousMap.ext fun z => _root_.stdSimplex.map_id_apply z
  rw [spine279,selectedV7279Trace]
  change A n (s.comp (map279 (fun i => ix242 n i.val))) (g.comp (map279 (fun i => ix242 n i.val)))
    (b ∘ (fun i => ix242 n i.val)) = _
  rw [e,u]
  rfl

theorem selectedV7279Normalize (A : Finite275) (d : d275 A = 0) :
    d275 (prism279 A) = A - normal279 A := by
  funext j s g b
  cases j with
  | zero =>
    change (0 : ℤ) = A 0 s g b - normal279 A 0 s g b
    exact (sub_eq_zero.mpr (selectedV7279Spine A s g b).symm).symm
  | succ j =>
    let f := raw279 A s g b
    have h := selectedV7248Normalize (j+1) f (spine279 (j+1)) (selectedV7250Trace _ _)
    have z := selectedV7248PrismSub norm248 selectedV7248NormSub (j+1) f f
    rw [sub_self,sub_self] at z
    have u : faces248 f = 0 := selectedV7279Closed A d s g b
    rw [u,z,Pi.zero_apply,zero_add] at h
    unfold f at h
    rw [selectedV7279Spine] at h
    refine Eq.trans ?_ h
    rw [selectedV7275Face,spine279,selectedV7249Alt]
    apply selectedV7242Eq
    intro i _
    have e := selectedV7249Prism (skip263 j i) 1 norm248 norm248
      (selectedV7249Norm _ _) j _ _ (selectedV7279Natural A s g b (skip263 j i)) (spine279 j)
    rw [one_mul,spine279,selectedV7250MapTrace] at e
    have k : trace249 (j+1) (skip263 j i ∘ ix242 j) =
        trace249 (j+1) (ix242 (j+1) ∘ skip242 i) := by
      apply selectedV7251TraceEq
      intro r hr
      change skip263 j i (ix242 j r) = ix242 (j+1) (skip242 i r)
      unfold skip263
      rw [show (ix242 j r).val = r from min_eq_left (by omega)]
    rw [k] at e
    exact e.symm

theorem selectedV7279Contract (A : Finite275) (k : blind278 A) (d : d275 A = 0)
    (h : normal279 A = 0) :
    blind278 (project279 (prism279 A)) ∧ d275 (project279 (prism279 A)) = A := by
  refine ⟨(selectedV7279Project _).1,?_⟩
  rw [← (selectedV7279Project _).2,selectedV7279Normalize A d,h,sub_zero,selectedV7279Fix A k]

end Normalize


theorem selectedV7279Reduction (A : Finite275) (k : blind278 A) (d : d275 A = 0) :
    (∃ P, blind278 P ∧ d275 P = A) ↔ ∃ Q, d275 Q = normal279 A := by
  rw [selectedV7279Primitive A k]
  constructor
  · rintro ⟨P,h⟩
    exact ⟨P - prism279 A,by rw [selectedV7278D,h,selectedV7279Normalize A d,sub_sub_cancel]⟩
  rintro ⟨Q,h⟩
  refine ⟨prism279 A - (0-Q),?_⟩
  rw [selectedV7278D,selectedV7278D,selectedV7278Zero.2.2,h,selectedV7279Normalize A d]
  abel

theorem selectedV7279Criterion : acyclic278 ↔
    ∀ A, blind278 A → d275 A = 0 → ∃ Q, d275 Q = normal279 A := by
  exact ⟨fun h A k d => (selectedV7279Reduction A k d).mp (h A k d),
    fun h A k d => (selectedV7279Reduction A k d).mpr (h A k d)⟩

#print axioms selectedV7279Start
#print axioms selectedV7279Stop
#print axioms selectedV7279Prism
#print axioms selectedV7279Frozen
#print axioms selectedV7279Differential
#print axioms selectedV7279Section
#print axioms selectedV7279Void
#print axioms selectedV7279Chain
#print axioms selectedV7279Zero
#print axioms selectedV7279Remove
#print axioms selectedV7279Project
#print axioms selectedV7279Fix
#print axioms selectedV7279Primitive
#print axioms selectedV7279One
#print axioms selectedV7279Jump
#print axioms selectedV7279Aligned
#print axioms selectedV7279Relative
#print axioms selectedV7279NoLift
#print axioms selectedV7279Filtered
#print axioms selectedV7279Failure
#print axioms selectedV7279Free
#print axioms selectedV7279Faithful
#print axioms selectedV7279Switch
#print axioms selectedV7279Compose
#print axioms selectedV7279Factor
#print axioms selectedV7279Twist
#print axioms selectedV7279Cocycle
#print axioms selectedV7279Ring
#print axioms selectedV7279Rim
#print axioms selectedV7279BaseChange
#print axioms selectedV7279Trace
#print axioms selectedV7279Natural
#print axioms selectedV7279Closed
#print axioms selectedV7279Spine
#print axioms selectedV7279Normalize
#print axioms selectedV7279Contract
#print axioms selectedV7279Reduction
#print axioms selectedV7279Criterion
end
end KUOS.Architecture.QiC60KanV7279
