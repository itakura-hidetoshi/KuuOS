import KUOS.Architecture.QiC60KanV7_263

/-! Radial time intervals, relative obstruction, local cohomology and grafts.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7264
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
section Obstruction
def sign264 (b : Bool) : ℤ := if b then 1 else -1
def edge264 : sections251 (-1) :=
  ⟨fun m _ b => if m = 1 then sign264 (b 1) - sign264 (b 0) else 0,by
    constructor
    · intro m s b c e
      by_cases h : m = 1
      · subst m
        have a : b 0 = c 0 := by
          rw [← selectedV7249Read false 2 b 0 (by decide),
            ← selectedV7249Read false 2 c 0 (by decide),e]
        have d : b 1 = c 1 := by
          rw [← selectedV7249Read false 2 b 1 (by decide),
            ← selectedV7249Read false 2 c 1 (by decide),e]
        simp only [a,d]
      simp [h]
    intro m s b
    have h (v : Bool) : sign264 (!v) = -sign264 v := by cases v <;> norm_num [sign264]
    simp only [Function.comp_apply,h]
    split <;> ring⟩

theorem selectedV7264Relative : edge264 ∈ (tower252 (-1)).level 1 := by
  intro m s b p e a
  have z : p = 0 := by omega
  subst p
  by_cases h : m = 1
  · subst m
    obtain ⟨v,d⟩ := (selectedV7252Level 0 1 b).mp a
    have eq : b 0 = b 1 := by
      simp only [trace249,variation248] at d
      split_ifs at d <;> first | assumption | omega
    change sign264 (b 1) - sign264 (b 0) = 0
    rw [eq,sub_self]
  simp [edge264,h]

theorem selectedV7264Closed (s : Sim231 U 2) (b : Labels252) :
    ((tower252 (-1)).delta edge264).val 2 s b = 0 := by
  change ((singularTower251 (-1)).delta edge264).val (1+1) s b = 0
  rw [selectedV7251Boundary]
  norm_num [alt242,Fin.sum_univ_succ,edge264,skip242]

def const264 (n : ℕ) : Sim231 U n := ContinuousMap.const _ base230
def labels264 (a b c : Bool) : Labels252 := fun i => if i = 0 then a else if i = 1 then b else c

theorem selectedV7264Nonexact (F : sections251 (-1)) (h : F ∈ (tower252 (-1)).level 1) :
    (tower252 (-1)).delta F ≠ edge264 := by
  intro e
  have z (s : Sim231 U 0) (b : Labels252) : F.val 0 s b = 0 := by
    apply h 0 s b 0 (by decide)
    rintro _ ⟨x,rfl⟩
    exact selectedV7261Bound _ _ _
  let b := labels264 false true false
  have d : ((singularTower251 (-1)).delta F).val (0+1) (const264 1) b = 0 := by
    rw [selectedV7251Boundary]
    simp [alt242,z]
  change ((tower252 (-1)).delta F).val 1 (const264 1) b = 0 at d
  rw [e] at d
  change (1 : ℤ) - (-1) = 0 at d
  norm_num at d

def val264 (A : Mark262) (a b : Bool) (c : Labels252) :=
  A 1 (const264 1) (cell262 1 (labels264 a b false)) c

theorem selectedV7264Cell (b : Labels252) :
    cell262 1 b = cell262 1 (labels264 (b 0) (b 1) false) := by
  apply ContinuousMap.ext
  intro x
  apply Subtype.ext
  rfl

theorem selectedV7264Alt (f : ℕ → ℤ) : alt242 3 f = f 0 - f 1 + f 2 := by
  rw [selectedV7242Next,selectedV7242Next,selectedV7242Next]
  simp [alt242,sub_eq_add_neg,add_assoc]
  exact add_comm _ _

theorem selectedV7264Triangle (A : Mark262)
    (b c : Labels252) (e : diff262 A (const264 2) (cell262 2 b) c = 0) :
    val264 A (b 1) (b 2) (c ∘ skip242 0) - val264 A (b 0) (b 2) (c ∘ skip242 1) +
      val264 A (b 0) (b 1) (c ∘ skip242 2) = 0 := by
  let f (i : ℕ) := A 1 (pack242 (const264 2)
    (fun j : Index249 1 => ix242 2 (skip242 i j.val))) ((cell262 2 b).comp (face262 1 i))
    (c ∘ skip242 i)
  have h (i : ℕ) (hi : i < 3) :
      f i = val264 A (b (skip242 i 0)) (b (skip242 i 1)) (c ∘ skip242 i) := by
    unfold f
    rw [selectedV7263Face b i hi,selectedV7264Cell (b ∘ skip242 i)]
    rfl
  change alt242 3 f = 0 at e
  rw [selectedV7264Alt,h 0 (by decide),h 1 (by decide),h 2 (by decide)] at e
  exact e

theorem selectedV7264Diagonal (A : Mark262) (h : markedRel262 1 A) (a : Bool) (c : Labels252) :
    val264 A a a c = 0 := by
  apply h 1 _ _ _ 0 (by decide)
  apply (selectedV7252Level 0 1 _).mpr
  exact ⟨a,by simp [trace249,variation248,labels264]⟩

theorem selectedV7264Obstruction (A : Mark262) (r : markedRel262 1 A)
    (d : ∀ b c, diff262 A (const264 2) (cell262 2 b) c = 0) :
    sample262 A ≠ edge264.val := by
  intro e
  have k (c : Labels252) : val264 A (c 0) (c 1) c = sign264 (c 1) - sign264 (c 0) := by
    unfold val264
    rw [← selectedV7264Cell c]
    exact congrFun (congrFun (congrFun e 1) (const264 1)) c
  let w := labels264 true false true
  have t := selectedV7264Triangle A (labels264 false false true) w (d _ _)
  have u := selectedV7264Triangle A (labels264 false true true) w (d _ _)
  have f : cell262 1 (labels264 true false false) = cell262 1 (labels264 false true false) := by
    let b := labels264 false true false
    have q : cell262 1 (Bool.not ∘ b) = cell262 1 b :=
      ContinuousMap.ext fun x => Subtype.ext (selectedV7252Deck 1 b x)
    rw [selectedV7264Cell (Bool.not ∘ b)] at q
    exact q
  have a : val264 A false true (w ∘ skip242 0) = 1 - (-1) := k (w ∘ skip242 0)
  have v : val264 A false true (w ∘ skip242 2) = -1 - 1 := by
    unfold val264
    rw [← f]
    exact k (w ∘ skip242 2)
  change val264 A false true (w ∘ skip242 0) - val264 A false true (w ∘ skip242 1) +
    val264 A false false (w ∘ skip242 2) = 0 at t
  change val264 A true true (w ∘ skip242 0) - val264 A false true (w ∘ skip242 1) +
    val264 A false true (w ∘ skip242 2) = 0 at u
  rw [selectedV7264Diagonal A r,a] at t
  rw [selectedV7264Diagonal A r,v] at u
  linarith

theorem selectedV7264NoRepair (K : Mark262) (h : sample262 K = 0)
    (r : markedRel262 1 (lift262 edge264.val + K)) :
    ∃ b c, diff262 (lift262 edge264.val + K) (const264 2) (cell262 2 b) c ≠ 0 := by
  by_contra! e
  apply selectedV7264Obstruction _ r e
  change sample262 (lift262 edge264.val) + sample262 K = edge264.val
  rw [selectedV7262Lift,h,add_zero]
end Obstruction
section Coupled
/- A sufficient condition on a marked simplex, tested on every iterated face.
This is a comparison domain, not an identification with geometric lifts. -/
def respected264 (g : C(D n,Real252)) (b : Labels252) : Prop :=
  ∀ p, Set.range g ⊆ layer252 p → Set.range (chart252 n b) ⊆ layer252 p

def coupled264 : (j : ℕ) → C(D j,Real252) → Labels252 → Prop
  | 0,g,b => respected264 g b
  | j+1,g,b => respected264 g b ∧ ∀ i, i < j+2 →
      coupled264 j (g.comp (face262 j i)) (b ∘ skip242 i)

theorem selectedV7264Chart (n : ℕ) (b : Labels252) :
    coupled264 n (cell262 n b) b := by
  induction n generalizing b with
  | zero => exact fun _ h => h
  | succ n ih =>
    refine ⟨fun _ h => h,?_⟩
    intro i a
    rw [selectedV7263Face b i a]
    exact ih _

theorem selectedV7264Respects {g : C(D n,Real252)} {b : Labels252}
    (h : coupled264 n g b) : respected264 g b := by
  cases n with
  | zero => exact h
  | succ n => exact h.1

theorem selectedV7264Faces {g : C(D (n+1),Real252)} {b : Labels252}
    (h : coupled264 (n+1) g b) (i : ℕ) (a : i < n+2) :
    coupled264 n (g.comp (face262 n i)) (b ∘ skip242 i) := h.2 i a

def coupledRel264 (i : ℤ) (A : Mark262) : Prop :=
  ∀ j s (g : C(D j,Real252)) b, coupled264 j g b →
    ∀ p : ℕ, (p : ℤ) < i → Set.range g ⊆ layer252 p → A j s g b = 0

def prolong264 (F : sections251 k) : Mark262 := fun j s _ b => F.val j s b

theorem selectedV7264Section (F : sections251 k) :
    sample262 (prolong264 F) = F.val := rfl

theorem selectedV7264Levels (F : sections251 k) (i : ℤ) :
    coupledRel264 i (prolong264 F) ↔ F ∈ (tower252 k).level i := by
  constructor
  · intro h j s b p e a
    exact h j s (cell262 j b) b (selectedV7264Chart j b) p e a
  intro h j s g b u p e a
  exact h j s b p e (selectedV7264Respects u p a)

theorem selectedV7264Chain (F : sections251 k) (s : Sim231 U (n+1))
    (g : C(D (n+1),Real252)) (b : Labels252) :
    diff262 (prolong264 F) s g b =
      prolong264 ((tower252 k).delta F) (n+1) s g b :=
  (selectedV7263Differential (prolong264 F) F rfl s b).symm

theorem selectedV7264Filtered {i : ℤ} {A : Mark262} (h : coupledRel264 i A)
    (s : Sim231 U (n+1)) (g : C(D (n+1),Real252)) (b : Labels252)
    (u : coupled264 (n+1) g b) (e : (p : ℤ) < i) (a : Set.range g ⊆ layer252 p) :
    diff262 A s g b = 0 := by
  unfold diff262
  refine Eq.trans (selectedV7242Eq (n+2) (g := fun _ => (0 : ℤ)) ?_) ?_
  · intro j d
    exact h n _ _ _ (selectedV7264Faces u j d) p e (selectedV7262Pre g _ a)
  simp [alt242]

theorem selectedV7264Recovered : coupledRel264 1 (prolong264 edge264) ∧
    sample262 (prolong264 edge264) = edge264.val ∧
    ∀ (s : Sim231 U 2) (g : C(D 2,Real252)) b,
      diff262 (prolong264 edge264) s g b = 0 := by
  refine ⟨(selectedV7264Levels _ _).mpr selectedV7264Relative,rfl,?_⟩
  intro s g b
  rw [selectedV7264Chain]
  exact selectedV7264Closed s b
end Coupled

section Radial
def move264 (x : Collar262 n) (t : I) : Collar262 n :=
  ⟨deform262 (x,t),selectedV7262Preserve x t⟩
def slope264 (x : Collar262 n) (t : I) := (1-t.val) + t.val / mass262 x.val

theorem selectedV7264Slope (x : Collar262 n) (t : I) : 0 < slope264 x t := by
  unfold slope264
  rcases t.property.1.eq_or_lt with h|h
  · rw [← h]; norm_num
  exact add_pos_of_nonneg_of_pos (sub_nonneg.mpr t.property.2) (div_pos h x.property)

theorem selectedV7264Affine (x : Collar262 n) (t : I) (j : Fin (n+1)) :
    (move264 x t).val.val j - (1-t.val)*low262 x.val =
      slope264 x t * (x.val.val j - low262 x.val) := by
  simp only [move264,deform262,mix252,radial262,slope264]
  ring

theorem selectedV7264Minimum (x : Collar262 n) (t : I) :
    low262 (move264 x t).val = (1-t.val)*low262 x.val := by
  obtain ⟨i,e⟩ := selectedV7262Min x.val
  obtain ⟨j,f⟩ := selectedV7262Min (move264 x t).val
  apply le_antisymm
  · apply (selectedV7262Low _ i).trans
    apply le_of_sub_nonpos
    rw [selectedV7264Affine,e,sub_self,mul_zero]
  rw [f]
  apply sub_nonneg.mp
  rw [selectedV7264Affine]
  exact mul_nonneg (selectedV7264Slope x t).le (sub_nonneg.mpr (selectedV7262Low _ j))

theorem selectedV7264Mass (x : Collar262 n) (t : I) :
    mass262 (move264 x t).val = slope264 x t * mass262 x.val := by
  unfold mass262
  simp only [selectedV7264Minimum,selectedV7264Affine,Finset.mul_sum]

theorem selectedV7264Ray (x : Collar262 n) (t : I) :
    radial262 (move264 x t) = radial262 x := by
  apply Subtype.ext
  funext j
  simp only [radial262,selectedV7264Mass,selectedV7264Minimum,selectedV7264Affine]
  exact mul_div_mul_left _ _ (selectedV7264Slope x t).ne'

def tube264 (B : Set (D n)) := radial262 ⁻¹' B

theorem selectedV7264Open {B : Set (D n)} (o : IsOpen B) :
    IsOpen (Subtype.val '' tube264 B : Set (D n)) :=
  (selectedV7262Open n).isOpenMap_subtype_val _ (o.preimage (selectedV7262Radial n))

theorem selectedV7264Stable {B : Set (D n)} {x : Collar262 n}
    (a : x ∈ tube264 B) (t : I) : move264 x t ∈ tube264 B := by
  change radial262 (move264 x t) ∈ B
  rw [selectedV7264Ray]
  exact a

def clock264 (d : ℕ) (t : I) : I :=
  ⟨max 0 (min 1 ((2:ℝ)^(d+1)*t.val - 1)),le_max_left _ _,
    max_le zero_le_one (min_le_left _ _)⟩

theorem selectedV7264Early (d : ℕ) (t : I) (e : (2:ℝ)^(d+1)*t.val ≤ 1) :
    clock264 d t = 0 := by
  apply Subtype.ext
  exact max_eq_left ((min_le_right _ _).trans (sub_nonpos.mpr e))

theorem selectedV7264Late (d : ℕ) (t : I) (e : 1 ≤ (2:ℝ)^d*t.val) :
    clock264 d t = 1 := by
  apply Subtype.ext
  change max 0 (min 1 ((2:ℝ)^(d+1)*t.val-1)) = 1
  rw [min_eq_left (by rw [pow_succ]; linarith : (1:ℝ) ≤ 2^(d+1)*t.val-1),max_eq_right zero_le_one]

variable {Y : Type} [TopologicalSpace Y]
def stage264 (d : ℕ) (f : C(D n,Y)) (P : C(Collar262 n × I,Y)) (z : Collar262 n × I) :=
  if (2:ℝ)^d*z.2.val ≤ 1 then f (deform262 (z.1,clock264 d z.2)) else P z

theorem selectedV7264Continuous (d : ℕ) (f : C(D n,Y)) (P : C(Collar262 n × I,Y))
    (waits : ∀ x (t : I), (2:ℝ)^d*t.val ≤ 1 → P (x,t) = f (radial262 x)) :
    Continuous (stage264 d f P) := by
  have c : Continuous (clock264 d) := by unfold clock264; fun_prop
  unfold stage264
  apply Continuous.if_le (f.continuous.comp ((selectedV7262Deform n).comp
    (continuous_fst.prodMk (c.comp continuous_snd)))) P.continuous
    (continuous_const.mul (continuous_subtype_val.comp continuous_snd)) continuous_const
  rintro ⟨x,t⟩ e
  change (2:ℝ)^d*t.val = 1 at e
  change f (deform262 (x,clock264 d t)) = P (x,t)
  rw [waits x t e.le,selectedV7264Late d t e.ge]
  exact congrArg f (selectedV7252End _ _)

theorem selectedV7264Seam (d : ℕ) (f : C(D n,Y)) (P : C(Collar262 n × I,Y))
    (waits : ∀ x (t : I), (2:ℝ)^d*t.val ≤ 1 → P (x,t) = f (radial262 x))
    (x : Collar262 n) (h : ∃ i, x.val.val i = 0) (t : I) :
    stage264 d f P (x,t) = P (x,t) := by
  unfold stage264
  split
  · rename_i e
    rw [waits x t e,selectedV7262Fixed x h]
    exact congrArg f ((selectedV7262Fixed x h 1).symm.trans (selectedV7252End _ _))
  rfl

theorem selectedV7264Start (d : ℕ) (f : C(D n,Y)) (P : C(Collar262 n × I,Y))
    (x : Collar262 n) (t : I) (e : (2:ℝ)^(d+1)*t.val ≤ 1) :
    stage264 d f P (x,t) = f x.val := by
  have a : (2:ℝ)^d*t.val ≤ 1 := by rw [pow_succ] at e; linarith
  unfold stage264
  rw [if_pos a,selectedV7264Early d t e]
  exact congrArg f (selectedV7252Start _ _)

theorem selectedV7264End (d : ℕ) (f : C(D n,Y)) (P : C(Collar262 n × I,Y))
    (waits : ∀ x (t : I), (2:ℝ)^d*t.val ≤ 1 → P (x,t) = f (radial262 x))
    (x : Collar262 n) : stage264 d f P (x,1) = P (x,1) := by
  unfold stage264
  split
  · rename_i e
    have a : (1:ℝ) ≤ 2^d*(1:I).val := by
      change (1:ℝ) ≤ 2^d * 1
      rw [mul_one]
      exact one_le_pow₀ (by norm_num)
    rw [waits x 1 e,selectedV7264Late d 1 a]
    exact congrArg f (selectedV7252End _ _)
  rfl
end Radial

section Cohomology
open KUOS.Architecture.QiC60SharedEdgeV7120
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
abbrev Local264 (b : Bool) (n : ℕ) := ∀ s : Sim231 X₀ n, Fibre263 b s
variable {b : Bool}

def dr264 (F : Raw263 b n) (u : Sim231 U (n+1)) :=
  alt242 (n+2) (fun i => F.val (u.comp (face262 n i)))
def dl264 (F : Local264 b n) (s : Sim231 X₀ (n+1)) (u : Sheet263 s) :=
  alt242 (n+2) (fun i =>
    (along263 b s (face262 n i) (F (s.comp (face262 n i)))).val u)

abbrev ZR264 (b : Bool) (n : ℕ) := {F : Raw263 b n // ∀ u, dr264 F u = 0}
abbrev ZL264 (b : Bool) (n : ℕ) := {F : Local264 b n // ∀ s u, dl264 F s u = 0}

theorem selectedV7264Cycle (F : Raw263 b n) :
    (∀ u, dr264 F u = 0) ↔ ∀ s u, dl264 (local263 b n F) s u = 0 := by
  constructor
  · intro e s u
    exact (selectedV7263Coboundary F s u).trans (e u.val)
  intro e u
  exact (selectedV7263Coboundary F (down230.comp u) ⟨u,rfl⟩).symm.trans (e _ _)

def cycle264 (b : Bool) (n : ℕ) : ZR264 b n ≃ ZL264 b n where
  toFun F := ⟨local263 b n F.val,(selectedV7264Cycle F.val).mp F.property⟩
  invFun F := ⟨(local263 b n).symm F.val,by
    rw [selectedV7264Cycle,Equiv.apply_symm_apply]
    exact F.property⟩
  left_inv F := Subtype.ext ((local263 b n).symm_apply_apply F.val)
  right_inv F := Subtype.ext ((local263 b n).apply_symm_apply F.val)

def exactR264 (F G : ZR264 b (n+1)) :=
  ∃ H : Raw263 b n, ∀ u, F.val.val u - G.val.val u = dr264 H u
def exactL264 (F G : ZL264 b (n+1)) :=
  ∃ H : Local264 b n, ∀ s u, (F.val s).val u - (G.val s).val u = dl264 H s u

theorem selectedV7264Exact (F G : ZR264 b (n+1)) :
    exactR264 F G ↔ exactL264 (cycle264 b _ F) (cycle264 b _ G) := by
  constructor
  · rintro ⟨H,e⟩
    exact ⟨local263 b n H,fun s u => (e u.val).trans
      (selectedV7263Coboundary H s u).symm⟩
  rintro ⟨H,e⟩
  obtain ⟨K,rfl⟩ := (local263 b n).surjective H
  exact ⟨K,fun u => (e (down230.comp u) ⟨u,rfl⟩).trans
    (selectedV7263Coboundary K (down230.comp u) ⟨u,rfl⟩)⟩

abbrev HR264 (b : Bool) (n : ℕ) := Quot (exactR264 (b := b) (n := n))
abbrev HL264 (b : Bool) (n : ℕ) := Quot (exactL264 (b := b) (n := n))

def cohom264 (b : Bool) (n : ℕ) : HR264 b n ≃ HL264 b n where
  toFun := Quot.map (cycle264 b (n+1)) (fun _ _ h => (selectedV7264Exact _ _).mp h)
  invFun := Quot.map (cycle264 b (n+1)).symm (by
    intro F G h
    rw [selectedV7264Exact,Equiv.apply_symm_apply,Equiv.apply_symm_apply]
    exact h)
  left_inv x := by
    refine Quot.inductionOn x ?_
    intro F
    exact congrArg (Quot.mk _) ((cycle264 b (n+1)).symm_apply_apply F)
  right_inv x := by
    refine Quot.inductionOn x ?_
    intro F
    exact congrArg (Quot.mk _) ((cycle264 b (n+1)).apply_symm_apply F)

theorem selectedV7264Class (F : ZR264 b (n+1)) :
    cohom264 b n (Quot.mk _ F) = Quot.mk _ (cycle264 b (n+1) F) := rfl
def rawPull264 (f : Map259) (F : Raw263 b n) : Raw263 b n :=
  ⟨fun u => F.val (f.top.comp u),fun u => by
    have e : f.top.comp (deck233.hom.comp u) = deck233.hom.comp (f.top.comp u) :=
      ContinuousMap.ext fun z => f.equiv (u z)
    exact (congrArg F.val e).trans (F.property _)⟩

def locPull264 (f : Map259) (F : Local264 b n) : Local264 b n :=
  fun s => pull263 (s := s) f (F (f.bot.comp s))

theorem selectedV7264Raw (f : Map259) (F : Raw263 b n) (u : Sim231 U (n+1)) :
    dr264 (rawPull264 f F) u = dr264 F (f.top.comp u) := rfl

theorem selectedV7264Local (f : Map259) (F : Local264 b n) (s : Sim231 X₀ (n+1))
    (u : Sheet263 s) :
    dl264 (locPull264 f F) s u = dl264 F (f.bot.comp s) (map263 f u) := by
  obtain ⟨G,rfl⟩ := (local263 b n).surjective F
  exact (selectedV7263Coboundary (rawPull264 f G) s u).trans
    (selectedV7263Coboundary G (f.bot.comp s) (map263 f u)).symm

def rz264 (f : Map259) (F : ZR264 b n) : ZR264 b n :=
  ⟨rawPull264 f F.val,fun u => F.property (f.top.comp u)⟩

def lz264 (f : Map259) (F : ZL264 b n) : ZL264 b n :=
  ⟨locPull264 f F.val,fun s u => (selectedV7264Local f F.val s u).trans
    (F.property _ _)⟩

theorem selectedV7264RawExact (f : Map259) (F G : ZR264 b (n+1)) (a : exactR264 F G) :
    exactR264 (rz264 f F) (rz264 f G) := by
  obtain ⟨H,e⟩ := a
  exact ⟨rawPull264 f H,fun u => e (f.top.comp u)⟩

theorem selectedV7264LocalExact (f : Map259) (F G : ZL264 b (n+1)) (a : exactL264 F G) :
    exactL264 (lz264 f F) (lz264 f G) := by
  obtain ⟨H,e⟩ := a
  exact ⟨locPull264 f H,fun s u => (e (f.bot.comp s) (map263 f u)).trans
    (selectedV7264Local f H s u).symm⟩

def hrPull264 (f : Map259) : HR264 b n → HR264 b n :=
  Quot.map (rz264 f) (fun _ _ e => selectedV7264RawExact f _ _ e)
def hlPull264 (f : Map259) : HL264 b n → HL264 b n :=
  Quot.map (lz264 f) (fun _ _ e => selectedV7264LocalExact f _ _ e)

theorem selectedV7264Natural (f : Map259) (x : HR264 b n) :
    cohom264 b n (hrPull264 f x) = hlPull264 f (cohom264 b n x) := by
  refine Quot.inductionOn x ?_
  intro F
  rfl
end Cohomology

section Grafts
def extendTree264 (h : 2 ≤ m) : {j : ℕ} → Tree254 (Rim248 m) j → Tree254 (Metric248 m) j
  | _, .node f => .node (selectedV7263Fill h f).choose
  | _, .insertAt i x y => .insertAt i (extendTree264 h x) (extendTree264 h y)

theorem selectedV7264Tree (h : 2 ≤ m) (u : Tree254 (Rim248 m) n) (x : Rim248 m) :
    eval254 (extendTree264 h u) x.val = eval254 u x := by
  induction u with
  | node f => exact (selectedV7263Fill h f).choose_spec x
  | insertAt i a b l r =>
    simp only [extendTree264,eval254,l,r]

theorem selectedV7264Nested (h : 2 ≤ m) (u v : Tree254 (Rim248 m) n)
    (a : Relation.ReflTransGen Sub262 u v) (x : Rim248 m) :
    eval254 (extendTree264 h u) x.val = eval254 (extendTree264 h v) x.val := by
  rw [selectedV7264Tree,selectedV7264Tree,selectedV7262Sub a]
end Grafts

#print axioms selectedV7264Relative
#print axioms selectedV7264Closed
#print axioms selectedV7264Nonexact
#print axioms selectedV7264Cell
#print axioms selectedV7264Alt
#print axioms selectedV7264Triangle
#print axioms selectedV7264Diagonal
#print axioms selectedV7264Obstruction
#print axioms selectedV7264NoRepair
#print axioms selectedV7264Chart
#print axioms selectedV7264Respects
#print axioms selectedV7264Faces
#print axioms selectedV7264Section
#print axioms selectedV7264Levels
#print axioms selectedV7264Chain
#print axioms selectedV7264Filtered
#print axioms selectedV7264Recovered
#print axioms selectedV7264Slope
#print axioms selectedV7264Affine
#print axioms selectedV7264Minimum
#print axioms selectedV7264Mass
#print axioms selectedV7264Ray
#print axioms selectedV7264Open
#print axioms selectedV7264Stable
#print axioms selectedV7264Early
#print axioms selectedV7264Late
#print axioms selectedV7264Continuous
#print axioms selectedV7264Seam
#print axioms selectedV7264Start
#print axioms selectedV7264End
#print axioms selectedV7264Cycle
#print axioms selectedV7264Exact
#print axioms selectedV7264Class
#print axioms selectedV7264Raw
#print axioms selectedV7264Local
#print axioms selectedV7264RawExact
#print axioms selectedV7264LocalExact
#print axioms selectedV7264Natural
#print axioms selectedV7264Tree
#print axioms selectedV7264Nested
end
end KUOS.Architecture.QiC60KanV7264
