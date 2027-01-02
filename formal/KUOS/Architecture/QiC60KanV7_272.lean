import KUOS.Architecture.QiC60KanV7_271

/-! Oriented bar cover, monodromy and the invisible obstruction.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7272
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
def raw272 (n : ℕ) (b : Labels252) (x : D n) :=
  weighted251 (trace249 (n+1) b) (wt269 x)

def Up272 := {l : Word251 // ∃ (n : ℕ) (b : Labels252) (x : D n), reduce263 (raw272 n b x) = l}
def chart272 (n : ℕ) (b : Labels252) (x : D n) : Up272 :=
  ⟨_,n,b,x,rfl⟩

instance top272 : TopologicalSpace Up272 where
  IsOpen s := ∀ n b, IsOpen (chart272 n b ⁻¹' s)
  isOpen_univ := by intro n b; simp
  isOpen_inter := by intro s t a b n u; exact (a n u).inter (b n u)
  isOpen_sUnion := by
    intro S h n b
    rw [Set.preimage_sUnion]
    exact isOpen_biUnion (fun s a => h s a n b)

theorem selectedV7272Down (x : Up272) : ∃ n b t, baseMap251 n b t = point251 x.val := by
  obtain ⟨n,b,t,h⟩ := x.property
  exact ⟨n,b,t,by rw [← h]; exact selectedV7263Reduce _⟩

def down272 (x : Up272) : Real252 := ⟨point251 x.val,selectedV7272Down x⟩

theorem selectedV7272Chart (n : ℕ) (b : Labels252) (x : D n) :
    down272 (chart272 n b x) = chart252 n b x :=
  Subtype.ext (selectedV7263Reduce (raw272 n b x)).symm

theorem selectedV7272Flip (n : ℕ) (b : Labels252) (x : D n) :
    (chart272 n (Bool.not ∘ b) x).val = neg263 (chart272 n b x).val := by
  change reduce263 (raw272 n (Bool.not ∘ b) x) = neg263 (reduce263 (raw272 n b x))
  unfold raw272
  rw [← selectedV7250MapTrace,selectedV7252Flip]
  exact selectedV7263Flip _

def flip272 (x : Up272) : Up272 := ⟨neg263 x.val,by
  obtain ⟨n,b,t,h⟩ := x.property
  rw [← h]
  exact ⟨n,Bool.not ∘ b,t,selectedV7272Flip n b t⟩⟩

theorem selectedV7272Involutive (x : Up272) : flip272 (flip272 x) = x :=
  Subtype.ext (selectedV7263Neg _)

theorem selectedV7272Fibers (x y : Up272) :
    down272 x = down272 y ↔ x = y ∨ x = flip272 y := by
  obtain ⟨n,b,t,h⟩ := x.property
  obtain ⟨m,c,u,k⟩ := y.property
  rw [← show chart272 n b t = x from Subtype.ext h,← show chart272 m c u = y from Subtype.ext k,
    selectedV7272Chart,selectedV7272Chart]
  have e := selectedV7263Classify (raw272 n b t) (raw272 m c u)
  constructor
  · intro a
    exact (e.mp (congrArg Subtype.val a)).imp (fun u => Subtype.ext u) (fun u => Subtype.ext u)
  intro a
  exact Subtype.ext (e.mpr (a.imp (congrArg Subtype.val) (congrArg Subtype.val)))

theorem selectedV7272Continuous (n : ℕ) (b : Labels252) : Continuous (chart272 n b) :=
  continuous_def.mpr fun _ h => h n b

theorem selectedV7272Turn : Continuous flip272 := by
  apply continuous_def.mpr
  intro s h n b
  have e : flip272 ∘ chart272 n b = chart272 n (Bool.not ∘ b) :=
    funext fun x => Subtype.ext (selectedV7272Flip n b x).symm
  rw [← Set.preimage_comp,e]
  exact h _ _

theorem selectedV7272Surj : Function.Surjective down272 := by
  intro z
  obtain ⟨n,b,t,rfl⟩ := selectedV7252Coverage z
  exact ⟨_,selectedV7272Chart _ _ _⟩

theorem selectedV7272Quotient : IsQuotientMap down272 := by
  refine ⟨⟨?_⟩,selectedV7272Surj⟩
  apply TopologicalSpace.ext
  funext s
  apply propext
  change (∀ n b, IsOpen (chart252 n b ⁻¹' s)) ↔ ∀ n b, IsOpen (chart272 n b ⁻¹' (down272 ⁻¹' s))
  have e (n b) : down272 ∘ chart272 n b = chart252 n b := funext (selectedV7272Chart n b)
  simp only [← Set.preimage_comp,e]

def pulse272 (t : ℝ) : Word251 → ℝ → ℝ
  | [],_ => 0
  | (a,x)::l,r => (if a then (-1 : ℝ) else 1) * (min t (r+x) - min t r) + pulse272 t l (r+x)

theorem selectedV7272Reduce (l : Word251) (t r : ℝ) :
    pulse272 t (reduce263 l) r = pulse272 t l r := by
  induction l generalizing r with
  | nil => rfl
  | cons z l ih =>
    obtain ⟨a,x⟩ := z
    rw [reduce263,pulse272,← ih]
    cases reduce263 l with
    | nil => rfl
    | cons z l =>
      obtain ⟨b,y⟩ := z
      by_cases h : a = b
      · subst b
        rw [attach263,if_pos rfl,pulse272,pulse272,add_assoc]
        ring
      rw [attach263,if_neg h,pulse272]

theorem selectedV7272Neg (l : Word251) (t r : ℝ) :
    pulse272 t (neg263 l) r = -pulse272 t l r := by
  induction l generalizing r with
  | nil => simp [neg263,pulse272]
  | cons z l ih =>
    obtain ⟨a,x⟩ := z
    change pulse272 t ((!a,x)::neg263 l) r = _
    rw [pulse272,pulse272,ih]
    cases a <;> simp <;> ring

theorem selectedV7272Rec (t r : ℝ) (j : ℕ) (b : Labels252) (v : ℕ → ℝ) (h : 0 ≤ v 0) :
    pulse272 t (weighted251 (trace249 (j+1) b) v) r =
      (if b 0 then (-1 : ℝ) else 1) * (min t (r+v 0) - min t r) +
        pulse272 t (weighted251 (trace249 j (tail269 b)) (tail269 v)) (r+v 0) := by
  rw [selectedV7269Cons,head269]
  split
  · rfl
  next u => simp [le_antisymm (not_lt.mp u) h]

theorem selectedV7272Pulse (t : ℝ) (j : ℕ) (b : Labels252)
    (v : ℕ → D n → ℝ) (h : ∀ i x, 0 ≤ v i x) (c : ∀ i, Continuous (v i))
    (r : D n → ℝ) (d : Continuous r) :
    Continuous (fun x => pulse272 t (weighted251 (trace249 j b) (fun i => v i x)) (r x)) := by
  induction j generalizing b v r with
  | zero => exact continuous_const
  | succ j ih =>
    have e (x : D n) := selectedV7272Rec t (r x) j b (fun i => v i x) (h 0 x)
    simp only [e]
    exact (continuous_const.mul ((continuous_const.min (d.add (c 0))).sub
      (continuous_const.min d))).add
        (ih (tail269 b) (fun i => v (i+1)) (fun i => h (i+1)) (fun i => c (i+1)) _ (d.add (c 0)))

theorem selectedV7272Observe (t : ℝ) :
    Continuous (fun x : Up272 => pulse272 t x.val 0) := by
  apply continuous_def.mpr
  intro s h n b
  have c := selectedV7272Pulse (n := n) t (n+1) b (fun i x => wt269 x i)
    (fun _ x => x.property.1 _) (fun i => (continuous_apply _).comp continuous_subtype_val)
    (fun _ => 0) continuous_const
  have e : (fun x : Up272 => pulse272 t x.val 0) ∘ chart272 n b =
      fun x => pulse272 t (raw272 n b x) 0 := funext fun x => selectedV7272Reduce _ _ _
  rw [← Set.preimage_comp,e]
  exact h.preimage c

theorem selectedV7272Past (j : ℕ) (b : Labels252) (v : ℕ → ℝ) (h : ∀ i, 0 ≤ v i)
    (t r : ℝ) (e : t ≤ r) :
    pulse272 t (weighted251 (trace249 j b) v) r = 0 := by
  induction j generalizing b v r with
  | zero => rfl
  | succ j ih =>
    have d := e.trans (le_add_of_nonneg_right (h 0))
    rw [selectedV7272Rec _ _ _ _ _ (h 0),min_eq_left d,min_eq_left e,
      ih (tail269 b) (tail269 v) (fun i => h (i+1)) _ d,sub_self,mul_zero,add_zero]

theorem selectedV7272First (j : ℕ) (b : Labels252) (v : ℕ → ℝ) (h : ∀ i, 0 ≤ v i)
    (e : total269 j v = 1) :
    ∃ t, pulse272 t (weighted251 (trace249 j b) v) 0 ≠ 0 := by
  induction j generalizing b v with
  | zero => simp [total269] at e
  | succ j ih =>
    have a : ∀ i, 0 ≤ tail269 v i := fun i => h (i+1)
    by_cases p : v 0 = 0
    · rw [selectedV7269Sum,p,zero_add] at e
      obtain ⟨t,d⟩ := ih (tail269 b) (tail269 v) a e
      exact ⟨t,by rw [selectedV7272Rec _ _ _ _ _ (h 0),p,add_zero,sub_self,mul_zero,zero_add]; exact d⟩
    refine ⟨v 0,?_⟩
    rw [selectedV7272Rec _ _ _ _ _ (h 0),zero_add,min_self,min_eq_right (h 0),sub_zero,
      selectedV7272Past _ _ _ a _ _ le_rfl,add_zero]
    split <;> simp [p]

theorem selectedV7272Separate (x : Up272) :
    ∃ t, pulse272 t x.val 0 ≠ 0 := by
  obtain ⟨n,b,u,h⟩ := x.property
  obtain ⟨t,d⟩ := selectedV7272First _ b (wt269 u) (fun _ => u.property.1 _) (selectedV7269Weight u)
  exact ⟨t,by rw [← h,selectedV7272Reduce]; exact d⟩

theorem selectedV7272Free (x : Up272) : flip272 x ≠ x := by
  obtain ⟨t,h⟩ := selectedV7272Separate x
  intro e
  have d : pulse272 t (flip272 x).val 0 = -pulse272 t x.val 0 := selectedV7272Neg _ _ _
  rw [e] at d
  exact h (by linarith)

abbrev G272 := Multiplicative (ZMod 2)
instance action272 : MulAction G272 Up272 where
  smul g x := if g = 1 then x else flip272 x
  one_smul x := if_pos rfl
  mul_smul g h x := by
    change (if g*h = 1 then x else flip272 x) =
      if g = 1 then (if h = 1 then x else flip272 x) else flip272 (if h = 1 then x else flip272 x)
    by_cases a : g = 1
    · simp [a]
    by_cases b : h = 1
    · simp [b]
    have r : ∀ u v : G272, u ≠ 1 → v ≠ 1 → u*v = 1 := by decide
    rw [if_pos (r g h a b),if_neg a,if_neg b,selectedV7272Involutive]

theorem selectedV7272Cover : IsQuotientCoveringMap down272 G272 where
  toIsQuotientMap := selectedV7272Quotient
  continuous_const_smul g := by
    change Continuous (fun x => if g = 1 then x else flip272 x)
    by_cases h : g = 1
    · simpa only [if_pos h] using (continuous_id : Continuous (id : Up272 → Up272))
    simpa only [if_neg h] using selectedV7272Turn
  apply_eq_iff_mem_orbit := by
    intro x y
    rw [selectedV7272Fibers]
    constructor
    · rintro (rfl|rfl)
      · exact ⟨1,one_smul _ _⟩
      exact ⟨Multiplicative.ofAdd (1 : ZMod 2),if_neg (by decide : Multiplicative.ofAdd (1 : ZMod 2) ≠ 1)⟩
    rintro ⟨g,rfl⟩
    change (if g = 1 then y else flip272 y) = y ∨ (if g = 1 then y else flip272 y) = flip272 y
    split <;> simp
  disjoint := by
    intro x
    obtain ⟨t,h⟩ := selectedV7272Separate x
    refine ⟨{y | 0 < pulse272 t y.val 0 * pulse272 t x.val 0},
      (isOpen_lt continuous_const ((selectedV7272Observe t).mul continuous_const)).mem_nhds
        (mul_self_pos.mpr h),?_⟩
    rintro g ⟨_,⟨y,a,rfl⟩,b⟩
    by_contra d
    change 0 < pulse272 t y.val 0 * pulse272 t x.val 0 at a
    change 0 < pulse272 t (if g = 1 then y else flip272 y).val 0 * pulse272 t x.val 0 at b
    rw [if_neg d] at b
    change 0 < pulse272 t (neg263 y.val) 0 * pulse272 t x.val 0 at b
    rw [selectedV7272Neg,neg_mul] at b
    linarith

theorem selectedV7272Double : IsCoveringMap down272 := selectedV7272Cover.isCoveringMap

open KUOS.Architecture.QiC60KanV7133

def pick272 (z : Real252) := (selectedV7272Surj z).choose
open Classical in
def bit272 (x : Up272) : Bool := decide (x ≠ pick272 (down272 x))

theorem selectedV7272Bit (x : Up272) : bit272 (flip272 x) = !(bit272 x) := by
  classical
  have d := (selectedV7272Fibers (flip272 x) x).mpr (Or.inr rfl)
  have p : down272 x = down272 (pick272 (down272 x)) := (selectedV7272Surj _).choose_spec.symm
  unfold bit272
  rw [d]
  rcases (selectedV7272Fibers _ _).mp p with h|h
  · have u : flip272 x ≠ pick272 (down272 x) := fun e => selectedV7272Free x (e.trans h.symm)
    rw [decide_eq_true u,decide_eq_false (not_not.mpr h)]
    rfl
  have u : x ≠ pick272 (down272 x) := fun e => selectedV7272Free _ (h.symm.trans e)
  have v : flip272 x = pick272 (down272 x) := (congrArg flip272 h).trans (selectedV7272Involutive _)
  rw [decide_eq_true u,decide_eq_false (not_not.mpr v)]
  rfl

theorem selectedV7272Lift (g : C(D n,Real252)) :
    ∃ L : C(D n,Up272), ∀ x, down272 (L x) = g x := by
  let o : D n := _root_.stdSimplex.vertex 0
  let H : C(I × D n,D n) := ⟨fun z => selectedV7133Line o z.2 z.1,by
    apply Continuous.subtype_mk
    change Continuous (fun z : I × D n => (1 - z.1.val) • o.val + z.1.val • z.2.val)
    fun_prop⟩
  let L := ContinuousMap.const (D n) (pick272 (g o))
  have h : ∀ s, g.comp H (0,s) = down272 (L s) := fun s =>
    (congrArg g (selectedV7133Line o s).source).trans (selectedV7272Surj _).choose_spec.symm
  let W := selectedV7272Double.liftHomotopy (g.comp H) L h
  refine ⟨⟨fun s => W (1,s),W.continuous.comp (continuous_const.prodMk continuous_id)⟩,?_⟩
  intro x
  exact (congrFun (selectedV7272Double.liftHomotopy_lifts (g.comp H) L h) (1,x)).trans
    (congrArg g (selectedV7133Line o x).target)

def end272 (i : ℕ) := face262 0 i (center251 0)
def val272 (g : C(D 1,Real252)) :=
  let L := (selectedV7272Lift g).choose
  bit272 (L (end272 1)) ^^ bit272 (L (end272 0))

theorem selectedV7272Read (g : C(D 1,Real252)) (L : C(D 1,Up272)) (d : ∀ x, down272 (L x) = g x) :
    val272 g = (bit272 (L (end272 1)) ^^ bit272 (L (end272 0))) := by
  let A := (selectedV7272Lift g).choose
  let x := end272 1
  have p (z) : down272 (A z) = down272 (L z) := ((selectedV7272Lift g).choose_spec z).trans (d z).symm
  change (bit272 (A (end272 1)) ^^ bit272 (A (end272 0))) = _
  rcases (selectedV7272Fibers _ _).mp (p x) with e|e
  · have u : ⇑A = ⇑L := selectedV7272Double.eq_of_comp_eq A.continuous L.continuous (funext p) x e
    rw [u]
  have v (z) : down272 (A z) = down272 (flip272 (L z)) :=
    (p z).trans ((selectedV7272Fibers _ _).mpr (Or.inr (selectedV7272Involutive _).symm))
  have u : ⇑A = flip272 ∘ L := selectedV7272Double.eq_of_comp_eq A.continuous
    (selectedV7272Turn.comp L.continuous) (funext v) x e
  rw [u]
  simp only [Function.comp_apply,selectedV7272Bit]
  cases bit272 (L (end272 1)) <;> cases bit272 (L (end272 0)) <;> rfl

theorem selectedV7272Law (g : C(D 2,Real252)) :
    val272 (g.comp (face262 1 1)) =
      (val272 (g.comp (face262 1 0)) ^^ val272 (g.comp (face262 1 2))) := by
  obtain ⟨L,d⟩ := selectedV7272Lift g
  have q (i : ℕ) := selectedV7272Read (g.comp (face262 1 i)) (L.comp (face262 1 i)) (fun x => d _)
  have v (i j : ℕ) (h : i ≤ j) : face262 1 (j+1) (end272 i) = face262 1 i (end272 j) :=
    DFunLike.congr_fun (selectedV7271Faces i j h) (center251 0)
  rw [q,q,q]
  simp only [ContinuousMap.comp_apply]
  rw [v 0 0 le_rfl,v 0 1 (by decide),v 1 1 le_rfl]
  generalize bit272 (L (face262 1 1 (end272 1))) = a
  generalize bit272 (L (face262 1 0 (end272 0))) = b
  generalize bit272 (L (face262 1 0 (end272 1))) = c
  cases a <;> cases b <;> cases c <;> rfl

theorem selectedV7272Ends (b : Labels252) :
    (chart272 1 b (end272 1)).val = [(b 0,1)] ∧ (chart272 1 b (end272 0)).val = [(b 1,1)] := by
  have a : wt269 (end272 1) 1 = 0 := selectedV7263Zero 1 (by decide) _
  have d : wt269 (end272 0) 0 = 0 := selectedV7263Zero 0 (by decide) _
  have k (i : ℕ) : wt269 (end272 i) 0 + wt269 (end272 i) 1 = 1 := by
    have h := selectedV7269Weight (end272 i)
    rw [total269,Fin.sum_univ_two] at h
    exact h
  have p := k 1
  have q := k 0
  rw [a,add_zero] at p
  rw [d,zero_add] at q
  change reduce263 (raw272 1 b (end272 1)) = _ ∧ reduce263 (raw272 1 b (end272 0)) = _
  norm_num [raw272,trace249,weighted251,a,d,p,q,reduce263,attach263]

theorem selectedV7272Monodromy (c : Bool) : val272 (cell271 false c) = c := by
  let b := labels264 false c false
  have h := selectedV7272Read (cell271 false c)
    ⟨chart272 1 b,selectedV7272Continuous _ _⟩ (selectedV7272Chart 1 b)
  rw [h]
  change (bit272 (chart272 1 b (end272 1)) ^^ bit272 (chart272 1 b (end272 0))) = c
  obtain ⟨p,q⟩ := selectedV7272Ends b
  cases c with
  | false =>
    have e : chart272 1 b (end272 0) = chart272 1 b (end272 1) := Subtype.ext (q.trans p.symm)
    rw [e]
    cases bit272 (chart272 1 b (end272 1)) <;> rfl
  | true =>
    have e : chart272 1 b (end272 0) = flip272 (chart272 1 b (end272 1)) := by
      apply Subtype.ext
      change _ = neg263 (chart272 1 b (end272 1)).val
      rw [q,p]
      rfl
    rw [e,selectedV7272Bit]
    cases bit272 (chart272 1 b (end272 1)) <;> rfl

def parity272 : Parity271 := ⟨val272,selectedV7272Monodromy false,
  selectedV7272Monodromy true,selectedV7272Law⟩

theorem selectedV7272Obstruction : ¬ Acyclic271 := selectedV7271NoGo parity272

theorem selectedV7272Two :
    let B := test271 parity272
    invisible268 (delta271 B) ∧ delta271 (delta271 B) = 0 ∧
      ¬ ∃ C, invisible268 C ∧ delta271 C = delta271 B :=
  ⟨selectedV7271Test _,selectedV7271Square _,selectedV7271NonExact _⟩

section Contraction

def scale272 (s : ℝ) (l : Word251) : Word251 :=
  if s = 0 then [] else l.map (fun z => (z.1,s*z.2))

theorem selectedV7272Scale (s : ℝ) (l : Word251) :
    reduce263 (scale272 s l) = scale272 s (reduce263 l) := by
  unfold scale272
  split
  · rfl
  induction l with
  | nil => rfl
  | cons z l ih =>
    obtain ⟨b,x⟩ := z
    rw [List.map_cons,reduce263,reduce263,ih]
    cases reduce263 l with
    | nil => rfl
    | cons z l =>
      obtain ⟨c,y⟩ := z
      by_cases h : b = c
      · subst c
        simp [attach263,mul_add]
      simp [attach263,h]

theorem selectedV7272Weighted (s : ℝ) (h : 0 ≤ s) (l : List Bool) (v : ℕ → ℝ) :
    weighted251 l (fun i => s*v i) = scale272 s (weighted251 l v) := by
  induction l generalizing v with
  | nil => simp [scale272,weighted251]
  | cons a l ih =>
    rw [weighted251,weighted251,ih (fun i => v (i+1))]
    rcases h.eq_or_lt with e|e
    · subst s
      simp [scale272]
    simp only [mul_pos_iff_of_pos_left e,scale272,if_neg e.ne']
    split <;> rfl

def front272 (b : Labels252) : Labels252
  | 0 => false
  | i+1 => b i
def mass272 (x : D n) (t : I) : ℕ → ℝ
  | 0 => t.val
  | j+1 => (1-t.val)*wt269 x j

theorem selectedV7272Mass (x : D n) (t : I) :
    (∀ j, 0 ≤ mass272 x t j) ∧ total269 (n+2) (mass272 x t) = 1 := by
  constructor
  · rintro (_|j)
    · exact t.property.1
    exact mul_nonneg (sub_nonneg.mpr t.property.2) (x.property.1 _)
  rw [selectedV7269Sum]
  change t.val + (∑ i : Fin (n+1), (1-t.val)*wt269 x i.val) = 1
  rw [← Finset.mul_sum]
  change t.val + (1-t.val)*total269 (n+1) (wt269 x) = 1
  rw [selectedV7269Weight]
  ring

def grow272 (x : D n) (t : I) :=
  pack269 (n+1) (mass272 x t) (selectedV7272Mass x t).1 (selectedV7272Mass x t).2

def shrink272 (l : Word251) (t : I) :=
  if 0 < t.val then attach263 false t.val (scale272 (1-t.val) l) else scale272 (1-t.val) l

theorem selectedV7272Grow (x : D n) (b : Labels252) (t : I) :
    (chart272 (n+1) (front272 b) (grow272 x t)).val =
      shrink272 (chart272 n b x).val t := by
  have e : raw272 (n+1) (front272 b) (grow272 x t) =
      weighted251 (trace249 (n+2) (front272 b)) (mass272 x t) := by
    apply selectedV7263Weights
    intro i h
    exact congrArg (mass272 x t) (min_eq_left (by omega : i ≤ n+1))
  change reduce263 (raw272 (n+1) (front272 b) (grow272 x t)) = shrink272 (reduce263 (raw272 n b x)) t
  rw [e,selectedV7269Cons]
  have k : weighted251 (trace249 (n+1) (tail269 (front272 b))) (tail269 (mass272 x t)) =
      scale272 (1-t.val) (raw272 n b x) :=
    selectedV7272Weighted _ (sub_nonneg.mpr t.property.2) _ _
  rw [k]
  change reduce263 ((if 0 < t.val then [(false,t.val)] else []) ++ _) = _
  unfold shrink272
  split <;> simp only [List.cons_append,List.nil_append,reduce263,selectedV7272Scale]

def contract272 (x : Up272) (t : I) : Up272 := ⟨shrink272 x.val t,by
  obtain ⟨n,b,z,h⟩ := x.property
  rw [← h]
  exact ⟨n+1,front272 b,grow272 z t,selectedV7272Grow z b t⟩⟩

theorem selectedV7272Local (n : ℕ) (b : Labels252) :
    Continuous (fun z : D n × I => contract272 (chart272 n b z.1) z.2) := by
  have h : Continuous (fun z : D n × I => grow272 z.1 z.2) := by
    apply Continuous.subtype_mk
    apply continuous_pi
    intro i
    change Continuous (fun z : D n × I => mass272 z.1 z.2 i.val)
    cases i.val with
    | zero => exact continuous_subtype_val.comp continuous_snd
    | succ j =>
      exact (continuous_const.sub (continuous_subtype_val.comp continuous_snd)).mul
        ((continuous_apply (ix242 n j)).comp (continuous_subtype_val.comp continuous_fst))
  exact ((selectedV7272Continuous _ (front272 b)).comp h).congr
    (fun z => Subtype.ext (selectedV7272Grow _ _ _))

theorem selectedV7272Contract :
    Continuous (fun z : Up272 × I => contract272 z.1 z.2) := by
  have d (x : Up272) : Continuous (contract272 x) := by
    obtain ⟨n,b,z,h⟩ := x.property
    rw [← show chart272 n b z = x from Subtype.ext h]
    exact (selectedV7272Local n b).comp (continuous_const.prodMk continuous_id)
  let F (x : Up272) : C(I,Up272) := ⟨_,d x⟩
  have c : Continuous F := by
    apply continuous_def.mpr
    intro s h n b
    exact h.preimage (ContinuousMap.curry (⟨_,selectedV7272Local n b⟩ :
      C(D n × I,Up272))).continuous
  exact (ContinuousMap.uncurry (⟨F,c⟩ : C(Up272,C(I,Up272)))).continuous

theorem selectedV7272EndsUp (x y : Up272) :
    contract272 x 0 = x ∧ contract272 x 1 = contract272 y 1 := by
  constructor
  · apply Subtype.ext
    change shrink272 x.val 0 = x.val
    simp [shrink272,scale272]
  apply Subtype.ext
  change shrink272 x.val 1 = shrink272 y.val 1
  simp [shrink272,scale272]

end Contraction

#print axioms selectedV7272Down
#print axioms selectedV7272Chart
#print axioms selectedV7272Flip
#print axioms selectedV7272Involutive
#print axioms selectedV7272Fibers
#print axioms selectedV7272Continuous
#print axioms selectedV7272Turn
#print axioms selectedV7272Surj
#print axioms selectedV7272Quotient
#print axioms selectedV7272Reduce
#print axioms selectedV7272Neg
#print axioms selectedV7272Rec
#print axioms selectedV7272Pulse
#print axioms selectedV7272Observe
#print axioms selectedV7272Past
#print axioms selectedV7272First
#print axioms selectedV7272Separate
#print axioms selectedV7272Free
#print axioms selectedV7272Cover
#print axioms selectedV7272Double
#print axioms selectedV7272Bit
#print axioms selectedV7272Lift
#print axioms selectedV7272Read
#print axioms selectedV7272Law
#print axioms selectedV7272Ends
#print axioms selectedV7272Monodromy
#print axioms selectedV7272Obstruction
#print axioms selectedV7272Two
#print axioms selectedV7272Scale
#print axioms selectedV7272Weighted
#print axioms selectedV7272Mass
#print axioms selectedV7272Grow
#print axioms selectedV7272Local
#print axioms selectedV7272Contract
#print axioms selectedV7272EndsUp
end
end KUOS.Architecture.QiC60KanV7272
