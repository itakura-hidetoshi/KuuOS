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

section Cycles
open KUOS.Architecture.QiC60KanV7228
local notation "XS" => Space271 U
local notation "V" => _root_.stdSimplex.vertex
local notation "δ" => SimplexCategory.δ
local instance simple272 : SimplyConnectedSpace U := selectedV7230Simply

def cost272 (t : Labels252) : Ch231 XS 1 →+ Q271 :=
  extend231 fun s : Sim231 XS 1 => res271 (edge270
    (⟨fun z => (s z).1,s.continuous.fst⟩,⟨fun z => (s z).2,s.continuous.snd⟩,two271 false false t))

def triple272 (s : Sim231 XS 2) (t : Labels252) : Mark270 2 :=
  (⟨fun z => (s z).1,s.continuous.fst⟩,⟨fun z => (s z).2,s.continuous.snd⟩,three271 false false false t)

theorem selectedV7272Side (s : Sim231 XS 2) (t : Labels252) (i : Fin 3) :
    cost272 t (basis231 (face231 s i)) = res271 (edge270 (side270 i.val (triple272 s t))) := by
  have p : (⇑(δ i).toOrderHom) = skip263 1 i.val := by
    funext j; fin_cases i <;> fin_cases j <;> rfl
  have q : three271 false false false t ∘ skip242 i.val = two271 false false t := by
    funext j; fin_cases i <;> match j with | 0 | 1 | _+2 => rfl
  rw [cost272,selectedV7231Basis]
  unfold side270 triple272
  dsimp only
  rw [q]
  apply congrArg res271
  apply congrArg edge270
  refine Prod.ext ?_ (Prod.ext ?_ rfl)
  · apply ContinuousMap.ext
    intro z
    change (s (M₀ (⇑(δ i).toOrderHom) z)).1 = _
    rw [p]
    rfl
  apply ContinuousMap.ext
  intro z
  change (s (M₀ (⇑(δ i).toOrderHom) z)).2 = _
  rw [p]
  rfl

theorem selectedV7272Closed (t : Labels252) (c : Ch231 XS 2) :
    cost272 t (boundary236 XS 1 c) = 0 := by
  have k : (cost272 t).comp (boundary236 XS 1) = 0 := by
    apply selectedV7231Ext
    intro s
    have h : res271 (triangle270 (triple272 s t)) = 0 :=
      (selectedV7271Zero _).mpr (AddSubgroup.subset_closure (Or.inl ⟨_,rfl⟩))
    rw [triangle270,map_add,map_sub] at h
    change cost272 t (boundary236 XS 1 (basis231 s)) = 0
    rw [boundary236,selectedV7231Basis,map_sum]
    simp only [map_zsmul,selectedV7272Side]
    norm_num [Fin.sum_univ_succ,sub_eq_add_neg,add_assoc] at h ⊢
    exact h
  exact DFunLike.congr_fun k c

theorem selectedV7272Constant (t : Labels252) (z : XS) :
    cost272 t (basis231 (ContinuousMap.const (D 1) z)) = 0 := by
  have e := selectedV7272Closed t (basis231 (ContinuousMap.const (D 2) z))
  have h (i : Fin 3) : face231 (ContinuousMap.const (D 2) z) i = ContinuousMap.const (D 1) z := rfl
  rw [boundary236,selectedV7231Basis] at e
  norm_num [Fin.sum_univ_succ,h,← sub_eq_add_neg] at e
  exact e

def spoke272 (x : U) (y : Up272) : C(Cylinder231 0,XS) :=
  ⟨fun z => (route231 (X := U) base230 x (last231 z.1),down272 (contract272 y z.1)),by
    have h : Continuous last231 := by
      apply Continuous.subtype_mk
      change Continuous (fun t : I => max (2*t.val-1) 0)
      fun_prop
    exact ((route231 (X := U) base230 x).continuous.comp (h.comp continuous_fst)).prodMk
      (selectedV7272Double.continuous.comp (selectedV7272Contract.comp
        (continuous_const.prodMk continuous_fst)))⟩

def value272 (t : Labels252) (x : U) (y : Up272) :=
  cost272 t (prism239 (spoke272 x y))

theorem selectedV7272Single (t : Labels252) (s : Sim231 U 1) (g : C(D 1,Real252))
    (L : C(D 1,Up272)) (e : ∀ z, down272 (L z) = g z) :
    res271 (edge270 (s,g,two271 false false t)) =
      value272 t (s (end272 1)) (L (end272 1)) - value272 t (s (end272 0)) (L (end272 0)) := by
  obtain ⟨F,⟨a,b,d⟩,_⟩ := selectedV7231Edge (X := U) base230 s
  let H : C(Cylinder231 1,XS) :=
    ⟨fun z => (F z,down272 (contract272 (L z.2) z.1)),F.continuous.prodMk
      (selectedV7272Double.continuous.comp (selectedV7272Contract.comp
        ((L.continuous.comp continuous_snd).prodMk continuous_fst)))⟩
  let u : Sim231 XS 1 := ⟨fun z => (s z,g z),s.continuous.prodMk g.continuous⟩
  let y := L (end272 0)
  let o : XS := (base230,down272 (contract272 y 1))
  have start (z) : H (0,z) = u z :=
    Prod.ext (a z) ((congrArg down272 (selectedV7272EndsUp (L z) y).1).trans (e z))
  have stop (z) : H (1,z) = o :=
    Prod.ext (b z) (congrArg down272 (selectedV7272EndsUp (L z) y).2)
  have side (i : Fin 2) :
      wall239 H i = spoke272 (s (end272 i.val)) (L (end272 i.val)) := by
    have p : (⇑(δ i).toOrderHom) = skip263 0 i.val := by
      funext j; fin_cases i <;> fin_cases j <;> rfl
    have k (z : D 0) : face228 i z = end272 i.val := by
      change M₀ (⇑(δ i).toOrderHom) z = _
      rw [p,selectedV7269Point z (center251 0)]
      rfl
    apply ContinuousMap.ext
    rintro ⟨r,z⟩
    change (F (r,face228 i z),down272 (contract272 (L (face228 i z)) r)) = _
    rw [← k z]
    have w : face228 i z = V ((δ i) 0) := by
      rw [selectedV7269Point z (V 0)]
      exact _root_.stdSimplex.map_vertex _ _
    rw [w]
    exact Prod.ext (d r _) rfl
  have h := selectedV7272Closed t (prism239 H)
  rw [selectedV7239Prism H u (ContinuousMap.const _ o) start stop,map_sub,map_sub,
    selectedV7272Constant,Fin.sum_univ_two,side,side] at h
  have c : cost272 t (basis231 u) = res271 (edge270 (s,g,two271 false false t)) := by
    rw [cost272,selectedV7231Basis]
    rfl
  rw [c] at h
  norm_num [sub_eq_add_neg] at h
  unfold value272
  change _ = cost272 t (prism239 (spoke272 (s (end272 (1 : Fin 2).val)) (L (end272 (1 : Fin 2).val)))) -
    cost272 t (prism239 (spoke272 (s (end272 (0 : Fin 2).val)) (L (end272 (0 : Fin 2).val))))
  exact sub_eq_zero.mp (by rw [← neg_eq_zero]; convert h using 1; abel)

end Cycles

section Doubling

def balance272 (t : Labels252) (x : U) (z : Real252) :=
  value272 t x (pick272 z) + value272 t x (flip272 (pick272 z))

theorem selectedV7272Balance (t : Labels252) (x : U) (z : Real252) (y : Up272)
    (e : down272 y = z) :
    balance272 t x z = value272 t x y + value272 t x (flip272 y) := by
  have p : down272 (pick272 z) = down272 y := (selectedV7272Surj _).choose_spec.trans e.symm
  unfold balance272
  rcases (selectedV7272Fibers _ _).mp p with h|h
  · rw [h]
  rw [h,selectedV7272Involutive,add_comm]

def pot272 (a : Mark270 0) := balance272 (fun k => a.2.2 (k+1))
  (a.1 (center251 0)) (a.2.1 (center251 0))

theorem selectedV7272Pair (a : Mark270 1) :
    (2 : ℤ) • res271 (reset271 (edge270 a)) =
      pot272 (side270 1 a) - pot272 (side270 0 a) := by
  rcases a with ⟨s,g,b⟩
  let t := fun k => b (k+2)
  obtain ⟨L,h⟩ := selectedV7272Lift g
  let R : C(D 1,Up272) := ⟨flip272 ∘ L,selectedV7272Turn.comp L.continuous⟩
  have d (x) : down272 (R x) = g x :=
    ((selectedV7272Fibers _ _).mpr (Or.inr rfl)).trans (h x)
  have k : reset271 (edge270 (s,g,b)) = edge270 (s,g,two271 false false t) := by
    simp [reset271,edge270,t]
  have p : (fun j : ℕ => b (skip242 1 (j+1))) = t := by
    funext j
    rw [skip242,if_neg (by omega : ¬ j+1 < 1)]
  have q : (fun j : ℕ => b (skip242 0 (j+1))) = t := by
    funext j
    rw [skip242,if_neg (by omega : ¬ j+1 < 0)]
  rw [k]
  change _ = balance272 (fun j => b (skip242 1 (j+1))) (s (end272 1)) (g (end272 1)) -
    balance272 (fun j => b (skip242 0 (j+1))) (s (end272 0)) (g (end272 0))
  rw [p,q,selectedV7272Balance _ _ _ _ (h _),selectedV7272Balance _ _ _ _ (h _),
    add_sub_add_comm,← selectedV7272Single t s g L h]
  have r := selectedV7272Single t s g R d
  change _ = _ + (value272 t (s (end272 1)) (R (end272 1)) -
    value272 t (s (end272 0)) (R (end272 0)))
  rw [← r,show (2 : ℤ) = 1+1 by decide,add_smul,one_smul]

theorem selectedV7272Walk {x y w} (e : Walk270 x y w) :
    (2 : ℤ) • res271 (reset271 w) = pot272 x - pot272 y := by
  induction e with
  | nil => simp
  | edge a => exact selectedV7272Pair a
  | rev _ h => rw [map_neg,map_neg,smul_neg,h,neg_sub]
  | join _ _ h k => rw [map_add,map_add,smul_add,h,k,sub_add_sub_cancel]

theorem selectedV7272Torsion {x w} (e : Walk270 x x w) : (2 : ℤ) • w ∈ null270 := by
  rw [selectedV7271Loop e,← selectedV7271Zero,map_zsmul,selectedV7272Walk e,sub_self]

theorem selectedV7272One (K : Mark262) (h : invisible268 K)
    (d : ∀ (s : Sim231 U 2) g b, diff262 K s g b = 0) :
    ∃ A, invisible268 A ∧ exactOne269 A K :=
  selectedV7270HOne K h d (fun _ _ e => ⟨2,by decide,selectedV7272Torsion e⟩)

end Doubling

section Descent
variable (E : TopCat.{0})
abbrev Above272 := TopCat.of (E × Up272)
def forget272 : C(Above272 E,Space271 E) :=
  ⟨fun x => (x.1,down272 x.2),continuous_fst.prodMk (selectedV7272Double.continuous.comp continuous_snd)⟩
def deck272 : C(Above272 E,Above272 E) :=
  ⟨fun x => (x.1,flip272 x.2),continuous_fst.prodMk (selectedV7272Turn.comp continuous_snd)⟩
def filter272 := skeletal257 (X := Above272 E) (proj271 E ∘ forget272 E)
def over272 := tower257 (filter272 E) (selectedV7257Skeletal _)
def up272 : FilterMap245 (global271 E) (over272 E) :=
  pull270 (selectedV7257Skeletal _) (selectedV7257Skeletal _) (forget272 E) (fun _ _ h => h)

def section272 (s : Sim231 (Space271 E) n) : Sim231 (Above272 E) n :=
  let g : C(D n,Real252) := ⟨fun z => (s z).2,s.continuous.snd⟩
  let L := (selectedV7272Lift g).choose
  ⟨fun z => ((s z).1,L z),s.continuous.fst.prodMk L.continuous⟩

theorem selectedV7272Section (s : Sim231 (Space271 E) n) :
    (forget272 E).comp (section272 E s) = s := by
  apply ContinuousMap.ext
  intro z
  exact Prod.ext rfl ((selectedV7272Lift (⟨fun x => (s x).2,s.continuous.snd⟩ :
    C(D n,Real252))).choose_spec z)

theorem selectedV7272Orbit (s u : Sim231 (Above272 E) n)
    (h : (forget272 E).comp s = (forget272 E).comp u) :
    s = u ∨ s = (deck272 E).comp u := by
  have a (z) : (s z).1 = (u z).1 ∧ down272 (s z).2 = down272 (u z).2 :=
    Prod.mk.inj (DFunLike.congr_fun h z)
  let o := center251 n
  rcases (selectedV7272Fibers _ _).mp (a o).2 with k|k
  · have d : (fun z => (s z).2) = fun z => (u z).2 :=
      selectedV7272Double.eq_of_comp_eq s.continuous.snd u.continuous.snd
        (funext fun z => (a z).2) o k
    exact Or.inl (ContinuousMap.ext fun z => Prod.ext (a z).1 (congrFun d z))
  have d : (fun z => (s z).2) = fun z => flip272 (u z).2 :=
    selectedV7272Double.eq_of_comp_eq s.continuous.snd (selectedV7272Turn.comp u.continuous.snd)
      (funext fun z => (a z).2.trans ((selectedV7272Fibers _ _).mpr
        (Or.inr (selectedV7272Involutive _).symm))) o k
  exact Or.inr (ContinuousMap.ext fun z => Prod.ext (a z).1 (congrFun d z))

def invariant272 (F : All257 (Above272 E)) :=
  ∀ n (s : Sim231 (Above272 E) n), F n (basis231 ((deck272 E).comp s)) = F n (basis231 s)

theorem selectedV7272Eval (F : All257 (Space271 E)) (s : Sim231 (Above272 E) n) :
    (up272 E).f F n (basis231 s) = F n (basis231 ((forget272 E).comp s)) := by
  change F n (push236 (forget272 E) n (basis231 s)) = _
  rw [push236,selectedV7231Basis]

theorem selectedV7272Descent (F : All257 (Above272 E)) :
    F ∈ (up272 E).f.range ↔ invariant272 E F := by
  constructor
  · rintro ⟨G,rfl⟩ n s
    rw [selectedV7272Eval,selectedV7272Eval]
    have e : (forget272 E).comp ((deck272 E).comp s) = (forget272 E).comp s :=
      ContinuousMap.ext fun z => Prod.ext rfl ((selectedV7272Fibers _ _).mpr (Or.inr rfl))
    rw [e]
  intro h
  refine ⟨fun j => extend231 (fun s => F j (basis231 (section272 E s))),?_⟩
  funext j
  apply selectedV7231Ext
  intro s
  rw [selectedV7272Eval,selectedV7231Basis]
  rcases selectedV7272Orbit E _ s (selectedV7272Section E _) with e|e
  · rw [e]
  rw [e,h]

theorem selectedV7272Reflect (i : ℤ) (F : All257 (Space271 E))
    (h : (up272 E).f F ∈ (over272 E).level i) : F ∈ (global271 E).level i := by
  intro j
  apply (AddSubgroup.closure_le _).mpr
  rintro _ ⟨s,a,rfl⟩
  have v : basis231 (section272 E s) ∈ support256 _ (filter272 E i) j := by
    apply AddSubgroup.subset_closure
    refine ⟨_,?_,rfl⟩
    rintro _ ⟨z,rfl⟩
    change (forget272 E).comp (section272 E s) z ∈ skeletal257 (proj271 E) i
    rw [selectedV7272Section]
    exact a ⟨z,rfl⟩
  have d := AddMonoidHom.mem_ker.mp (h j v)
  rw [selectedV7272Eval,selectedV7272Section] at d
  exact d

abbrev Fixed272 := (up272 E).f.range

def fixedDelta272 : Fixed272 E →+ Fixed272 E :=
  ((over272 E).delta.comp (Fixed272 E).subtype).codRestrict _ (by
    rintro ⟨_,F,rfl⟩
    exact ⟨_,(up272 E).chain F⟩)

def fixedTower272 : Tower245 (Fixed272 E) where
  level i := ((over272 E).level i).comap (Fixed272 E).subtype
  lower := fun _ _ h _ a => (over272 E).lower h a
  delta := fixedDelta272 E
  square x := Subtype.ext ((over272 E).square x.val)
  preserves := fun i x a => (over272 E).preserves i x.val a

def compare272 : FilterMap245 (global271 E) (fixedTower272 E) where
  f := (up272 E).f.rangeRestrict
  levels := (up272 E).levels
  chain x := Subtype.ext ((up272 E).chain x)

theorem selectedV7272Pages (r : ℕ) :
    ∃ e : ∀ i, Page245 (global271 E) r i ≃+ Page245 (fixedTower272 E) r i,
      (∀ i x, e i x = pageMap245 (compare272 E) r i x) ∧
      ∀ i x, pageD245 _ r i (e i x) = e (i+r+1) (pageD245 _ r i x) := by
  have onto : Function.Surjective (compare272 E).f := by
    rintro ⟨_,F,rfl⟩
    exact ⟨F,rfl⟩
  have b (i : ℤ) : Function.Bijective (pageMap245 (compare272 E) r i) :=
    selectedV7271Window _ onto (i+r).toNat (fun j _ F h => selectedV7272Reflect E j F h)
      r i (by omega)
  exact ⟨fun i => AddEquiv.ofBijective _ (b i),fun _ _ => rfl,selectedV7245PageNatural _ r⟩
end Descent

section Alignment
local notation "W" => _root_.stdSimplex.vertex

def aligned272 (g : C(D n,Real252)) (b : Labels252) :=
  ∃ L : C(D n,Up272), (∀ z, down272 (L z) = g z) ∧
    ∀ i : Fin (n+1), bit272 (L (W i)) = b i.val

theorem selectedV7272Labels (g : C(D n,Real252)) :
    ∃ b, aligned272 g b := by
  obtain ⟨L,h⟩ := selectedV7272Lift g
  refine ⟨fun i => bit272 (L (W (ix242 n i))),L,h,?_⟩
  intro i
  change bit272 (L (W i)) = bit272 (L (W (ix242 n i.val)))
  rw [show ix242 n i.val = i from Fin.ext (min_eq_left (by omega))]

theorem selectedV7272Reindex {g : C(D n,Real252)} {b : Labels252}
    (a : aligned272 g b) (f : Fin (m+1) → Fin (n+1)) (c : Labels252)
    (h : ∀ i : Fin (m+1), c i.val = b (f i).val) :
    aligned272 (g.comp ⟨M₀ f,_root_.stdSimplex.continuous_map _⟩) c := by
  obtain ⟨L,e,k⟩ := a
  refine ⟨L.comp ⟨M₀ f,_root_.stdSimplex.continuous_map _⟩,fun z => e _,?_⟩
  intro i
  change bit272 (L (M₀ f (W i))) = _
  rw [_root_.stdSimplex.map_vertex,k,h]

theorem selectedV7272Face {g : C(D (n+1),Real252)} {b : Labels252}
    (a : aligned272 g b) (i : ℕ) :
    aligned272 (g.comp (face262 n i)) (b ∘ skip242 i) :=
  selectedV7272Reindex a (skip263 n i) _ (fun j => congrArg b (selectedV7263Skip i j).symm)

theorem selectedV7272Aligned {g : C(D 1,Real252)} {b : Labels252}
    (a : aligned272 g b) : val272 g = (b 0 ^^ b 1) := by
  obtain ⟨L,e,k⟩ := a
  have d (i : ℕ) : end272 i = W (skip263 0 i 0) := by
    change M₀ (skip263 0 i) (center251 0) = _
    rw [selectedV7269Point (center251 0) (W 0),_root_.stdSimplex.map_vertex]
  rw [selectedV7272Read g L e,d,d,k,k]
  rfl

def hidden272 (A : Mark262) := ∀ n s g b, aligned272 (n := n) g b → A n s g b = 0

theorem selectedV7272Repair : hidden272 (test271 parity272) := by
  intro n s g b h
  match n with
  | 0 => rfl
  | 1 =>
    change weight271 (b 0) (b 1) (val272 g) = 0
    rw [selectedV7272Aligned h]
    cases b 0 <;> cases b 1 <;> decide
  | _+2 => rfl

theorem selectedV7272Contrast :
    let K := delta271 (test271 parity272)
    (¬ ∃ C, invisible268 C ∧ delta271 C = K) ∧ ∃ C, hidden272 C ∧ delta271 C = K :=
  ⟨selectedV7271NonExact _,_,selectedV7272Repair,rfl⟩
end Alignment

section Lifts
attribute [local instance] group270 vertexGroup270 ring270 vertexRing270
local instance simpleLift272 : SimplyConnectedSpace U := selectedV7230Simply

theorem selectedV7272Choices (f g : Map259) (e : f.bot = g.bot) :
    f.top = g.top ∨ f.top = deck233.hom.comp g.top := by
  have a (x) : down230 (f.top x) = down230 (g.top x) := by rw [f.down,g.down,e]
  have c : down230.comp (ContinuousMap.const (D 0) (f.top base230)) =
      down230.comp (ContinuousMap.const (D 0) (g.top base230)) :=
    ContinuousMap.ext fun _ => a _
  rcases selectedV7238Sheet _ _ c with h|h
  · exact Or.inl (DFunLike.coe_injective (selectedV7230Universal.1.eq_of_comp_eq
      f.top.continuous g.top.continuous (funext a) base230 (DFunLike.congr_fun h (center251 0))))
  exact Or.inr (DFunLike.coe_injective (selectedV7230Universal.1.eq_of_comp_eq
    f.top.continuous (deck233.hom.comp g.top).continuous (funext a) base230
      (DFunLike.congr_fun h (center251 0))))

theorem selectedV7272Class {b : Bool} (f : Map259) (F : ZR264 b n) :
    pull266 f (cls268 F) = cls268 (rz264 f F) := by
  change Quot.mk _ (lz264 f (cycle264 b n F)) = Quot.mk _ (cycle264 b n (rz264 f F))
  apply congrArg (Quot.mk _)
  apply Subtype.ext
  funext s
  apply Subtype.ext
  funext u
  rfl

theorem selectedV7272Ordinary (f g : Map259) (e : f.bot = g.bot) (x : L266 false n) :
    pull266 f x = pull266 g x := by
  obtain ⟨F,rfl⟩ := selectedV7268Rep x
  rw [selectedV7272Class,selectedV7272Class]
  apply congrArg cls268
  apply Subtype.ext
  apply Subtype.ext
  funext u
  change F.val.val (f.top.comp u) = F.val.val (g.top.comp u)
  rcases selectedV7272Choices f g e with h|h
  · rw [h]
  rw [h]
  exact F.val.property (g.top.comp u)

theorem selectedV7272Signed (f g : Map259) (e : f.top = deck233.hom.comp g.top)
    (x : L266 true n) : pull266 f x = -pull266 g x := by
  obtain ⟨F,rfl⟩ := selectedV7268Rep x
  apply eq_neg_of_add_eq_zero_left
  rw [selectedV7272Class,selectedV7272Class]
  change localSum267 (cls268 (rz264 f F)) (cls268 (rz264 g F)) = cls268 (zero270 true n)
  rw [selectedV7270Add]
  apply congrArg cls268
  apply Subtype.ext
  apply Subtype.ext
  funext u
  change F.val.val (f.top.comp u) + F.val.val (g.top.comp u) = 0
  rw [e]
  have h : F.val.val ((deck233.hom.comp g.top).comp u) = -F.val.val (g.top.comp u) :=
    F.val.property (g.top.comp u)
  rw [h,neg_add_cancel]

theorem selectedV7272SignSquare (f g : Map259) (e : f.top = deck233.hom.comp g.top)
    (x : L266 true n) :
    vertexAction270 f (comparison270 (put270 (true,n) x)) =
      -vertexAction270 g (comparison270 (put270 (true,n) x)) := by
  change vertexPull270 f (comparison270 (put270 (true,n) x)) =
    -vertexPull270 g (comparison270 (put270 (true,n) x))
  rw [selectedV7270Natural,selectedV7270Natural,selectedV7270Pull,selectedV7270Pull,
    selectedV7272Signed f g e,map_neg,map_neg]
end Lifts

section Higher
variable {Z Y : Type} [TopologicalSpace Z] [TopologicalSpace Y]

def join272 (f g : C(Z,Metric248 n)) : C(Z × I,Metric248 n) :=
  let B := (selectedV7265Bridge
    (⟨Prod.fst,continuous_fst⟩ : C(Metric248 n × Metric248 n,Metric248 n))
    ⟨Prod.snd,continuous_snd⟩).choose
  ⟨fun z => B ((f z.1,g z.1),z.2), B.continuous.comp
    (((f.continuous.comp continuous_fst).prodMk (g.continuous.comp continuous_fst)).prodMk continuous_snd)⟩

theorem selectedV7272Join (f g : C(Z,Metric248 n)) (z : Z) :
    join272 f g (z,0) = f z ∧ join272 f g (z,1) = g z ∧
    (f z = g z → ∀ t, join272 f g (z,t) = f z) := by
  have h := (selectedV7265Bridge
    (⟨Prod.fst,continuous_fst⟩ : C(Metric248 n × Metric248 n,Metric248 n))
    ⟨Prod.snd,continuous_snd⟩).choose_spec
  exact ⟨(h.1 (f z,g z)).1,(h.1 (f z,g z)).2,h.2 (f z,g z)⟩

theorem selectedV7272Cubical (f g : C(Z,Metric248 n)) (u v : C(Y,Metric248 n))
    (ρ : C(Y,Z)) (a : f.comp ρ = u) (b : g.comp ρ = v) (y : Y) (t : I) :
    join272 f g (ρ y,t) = join272 u v (y,t) := by
  subst u
  subst v
  rfl

theorem selectedV7272Trees (h : 2 ≤ m) {u v w : Tree254 (Rim248 m) n}
    (a : Relation.ReflTransGen Sub262 u v) (b : Relation.ReflTransGen Sub262 u w)
    (k : ℕ) (F G : C(Metric248 m × Cube271 k,Metric248 n))
    (d : ∀ (x : Rim248 m) z, F (x.val,z) = eval254 v x ∧ G (x.val,z) = eval254 w x)
    (x : Rim248 m) (z : Cube271 k) (t : I) :
    join272 F G ((x.val,z),t) = canon270 h u x.val := by
  have e := (d x z).1.trans (congrFun (selectedV7262Sub a).symm x)
  have l := (d x z).2.trans (congrFun (selectedV7262Sub b).symm x)
  rw [(selectedV7272Join F G _).2.2 (e.trans l.symm),e]
  obtain ⟨H,r,q,_⟩ := selectedV7270Straighten (n := n) h
  exact (q u x 1).symm.trans (r u x.val).2

end Higher

section Reconstruction
local notation "Y₂" => Above272 U
local notation "V₂" => _root_.stdSimplex.vertex

def labels272 (s : Sim231 Y₂ n) (t : Labels252) (i : ℕ) :=
  if i ≤ n then bit272 (s (V₂ (ix242 n i))).2 else t (i-(n+1))

def record272 (s : Sim231 Y₂ n) (t : Labels252) : Mark270 n :=
  (⟨fun z => (s z).1,s.continuous.fst⟩,
   ⟨fun z => down272 (s z).2,selectedV7272Double.continuous.comp s.continuous.snd⟩,
    labels272 s t)

abbrev Allowed272 (j : ℕ) := {a : Mark270 j // aligned272 a.2.1 a.2.2}

theorem selectedV7272Label (s : Sim231 Y₂ n) (t : Labels252) (i : Fin (n+1)) :
    labels272 s t i.val = bit272 (s (V₂ i)).2 := by
  rw [labels272,if_pos (by omega : i.val ≤ n),show ix242 n i.val = i from Fin.ext (min_eq_left (by omega))]

def labelMap272 (n : ℕ) (x : Sim231 Y₂ n × Labels252) : Allowed272 n :=
  ⟨record272 x.1 x.2,⟨fun z => (x.1 z).2,x.1.continuous.snd⟩,fun _ => rfl,
    fun i => (selectedV7272Label x.1 x.2 i).symm⟩

theorem selectedV7272Recover (n : ℕ) : Function.Bijective (labelMap272 n) := by
  constructor
  · rintro ⟨s,t⟩ ⟨u,v⟩ e
    have d : record272 s t = record272 u v := congrArg Subtype.val e
    have p : labels272 s t = labels272 u v := congrArg (fun x : Mark270 n => x.2.2) d
    have q : t = v := by
      funext k
      have w := congrFun p (k+(n+1))
      simpa only [labels272,if_neg (by omega : ¬ k+(n+1) ≤ n),Nat.add_sub_cancel] using w
    have r : (forget272 U).comp s = (forget272 U).comp u := by
      apply ContinuousMap.ext
      intro x
      exact Prod.ext (congrArg (fun a : Mark270 n => a.1 x) d)
        (congrArg (fun a : Mark270 n => a.2.1 x) d)
    rcases selectedV7272Orbit U s u r with h|h
    · exact Prod.ext h q
    have w := congrFun p (0 : Fin (n+1)).val
    rw [selectedV7272Label,selectedV7272Label,h] at w
    change bit272 (flip272 (u (V₂ 0)).2) = bit272 (u (V₂ 0)).2 at w
    rw [selectedV7272Bit] at w
    cases hbit : bit272 (u (V₂ 0)).2 <;> rw [hbit] at w <;> contradiction
  rintro ⟨⟨s,g,b⟩,L,e,k⟩
  let u : Sim231 Y₂ n := ⟨fun z => (s z,L z),s.continuous.prodMk L.continuous⟩
  let t := fun i => b (i+(n+1))
  refine ⟨(u,t),Subtype.ext (Prod.ext rfl (Prod.ext (ContinuousMap.ext e) ?_))⟩
  change labels272 u t = b
  funext i
  by_cases h : i ≤ n
  · rw [labels272,if_pos h]
    exact (k (ix242 n i)).trans (congrArg b (min_eq_left h))
  rw [labels272,if_neg h]
  exact congrArg b (Nat.sub_add_cancel (by omega : n+1 ≤ i))

def alignedIso272 (j : ℕ) : (Sim231 Y₂ j × Labels252) ≃ Allowed272 j :=
  Equiv.ofBijective _ (selectedV7272Recover j)

theorem selectedV7272Boundary (s : Sim231 Y₂ (n+1)) (t : Labels252) (i : Fin (n+2)) :
    record272 (face231 s i) t = side270 i.val (record272 s t) := by
  have p : (⇑(SimplexCategory.δ i).toOrderHom) = skip263 n i.val := by
    funext j
    apply Fin.ext
    rw [selectedV7263Skip]
    exact selectedV7239Skip i j
  refine Prod.ext ?_ (Prod.ext ?_ ?_)
  · apply ContinuousMap.ext
    intro z
    change (s (M₀ (⇑(SimplexCategory.δ i).toOrderHom) z)).1 = _
    rw [p]
    rfl
  · apply ContinuousMap.ext
    intro z
    change down272 (s (M₀ (⇑(SimplexCategory.δ i).toOrderHom) z)).2 = _
    rw [p]
    rfl
  change labels272 (face231 s i) t = labels272 s t ∘ skip242 i.val
  funext j
  by_cases h : j ≤ n
  · let l : Fin (n+1) := ⟨j,by omega⟩
    change labels272 (face231 s i) t l.val = labels272 s t (skip242 i.val l.val)
    rw [selectedV7272Label,← selectedV7263Skip (n := n),selectedV7272Label]
    change bit272 (s (M₀ (⇑(SimplexCategory.δ i).toOrderHom) (V₂ l))).2 = _
    rw [p,_root_.stdSimplex.map_vertex]
  simp only [Function.comp_apply,skip242,if_neg (by omega : ¬ j < i.val),
    labels272,if_neg h,if_neg (by omega : ¬ j+1 ≤ n+1),Nat.succ_sub_succ_eq_sub]

def read272 (t : Labels252) (A : Mark262) : All257 Y₂ :=
  fun j => extend231 fun s : Sim231 Y₂ j =>
    A j (record272 s t).1 (record272 s t).2.1 (record272 s t).2.2

theorem selectedV7272Chain (t : Labels252) (A : Mark262) :
    read272 t (delta271 A) = diff257 Y₂ (read272 t A) := by
  funext j
  apply selectedV7231Ext
  intro s
  cases j with
  | zero =>
    rw [read272,selectedV7231Basis]
    rfl
  | succ n =>
    change read272 t (delta271 A) (n+1) (basis231 s) = read272 t A n (boundary236 Y₂ n (basis231 s))
    rw [boundary236,selectedV7231Basis,map_sum,read272,selectedV7231Basis]
    unfold delta271 diff262 alt242
    apply Finset.sum_congr rfl
    intro i _
    rw [map_zsmul,read272,selectedV7231Basis,selectedV7272Boundary]
    rfl

theorem selectedV7272ReadBasis (t : Labels252) (A : Mark262) (s : Sim231 Y₂ n) :
    read272 t A n (basis231 s) = A n (record272 s t).1 (record272 s t).2.1 (record272 s t).2.2 :=
  selectedV7231Basis _ _

def write272 (F : Labels252 → All257 Y₂) : Mark262 := by
  classical
  exact fun j s g b =>
    if h : aligned272 g b then
      let v := (alignedIso272 j).symm ⟨(s,g,b),h⟩
      F v.2 j (basis231 v.1)
    else 0

theorem selectedV7272Split (F : Labels252 → All257 Y₂) (t : Labels252) :
    read272 t (write272 F) = F t := by
  classical
  funext j
  apply selectedV7231Ext
  intro s
  rw [selectedV7272ReadBasis]
  let a := alignedIso272 j (s,t)
  change write272 F j a.val.1 a.val.2.1 a.val.2.2 = _
  rw [write272,dif_pos a.property]
  change F ((alignedIso272 j).symm (alignedIso272 j (s,t))).2 j
    (basis231 ((alignedIso272 j).symm (alignedIso272 j (s,t))).1) = _
  rw [Equiv.symm_apply_apply]

theorem selectedV7272Kernel (A : Mark262) : hidden272 A ↔ ∀ t, read272 t A = 0 := by
  constructor
  · intro h t
    funext j
    apply selectedV7231Ext
    intro s
    rw [selectedV7272ReadBasis]
    exact h _ _ _ _ (labelMap272 j (s,t)).property
  intro h j s g b a
  obtain ⟨⟨u,t⟩,e⟩ := (selectedV7272Recover j).2 ⟨(s,g,b),a⟩
  have p : record272 u t = (s,g,b) := congrArg Subtype.val e
  have q := selectedV7272ReadBasis t A u
  rw [p,h] at q
  exact q.symm

theorem selectedV7272Degree (A : Mark262) :
    hidden272 (delta271 A) ↔ ∀ t, diff257 Y₂ (read272 t A) = 0 := by
  rw [selectedV7272Kernel]
  simp only [selectedV7272Chain]

theorem selectedV7272Global (A : Mark262) (t : Labels252) :
    invariant272 U (read272 t A) ↔
      ∃! F, (up272 U).f F = read272 t A := by
  rw [← selectedV7272Descent]
  constructor
  · rintro ⟨F,e⟩
    refine ⟨F,e,?_⟩
    intro G h
    funext j
    apply selectedV7231Ext
    intro s
    have w := DFunLike.congr_fun (congrFun (h.trans e.symm) j) (basis231 (section272 U s))
    rw [selectedV7272Eval,selectedV7272Eval,selectedV7272Section] at w
    exact w
  rintro ⟨F,e,_⟩
  exact ⟨F,e⟩

end Reconstruction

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
#print axioms selectedV7272Side
#print axioms selectedV7272Closed
#print axioms selectedV7272Constant
#print axioms selectedV7272Single
#print axioms selectedV7272Balance
#print axioms selectedV7272Pair
#print axioms selectedV7272Walk
#print axioms selectedV7272Torsion
#print axioms selectedV7272One
#print axioms selectedV7272Section
#print axioms selectedV7272Orbit
#print axioms selectedV7272Eval
#print axioms selectedV7272Descent
#print axioms selectedV7272Reflect
#print axioms selectedV7272Pages
#print axioms selectedV7272Labels
#print axioms selectedV7272Reindex
#print axioms selectedV7272Face
#print axioms selectedV7272Aligned
#print axioms selectedV7272Repair
#print axioms selectedV7272Contrast
#print axioms selectedV7272Choices
#print axioms selectedV7272Class
#print axioms selectedV7272Ordinary
#print axioms selectedV7272Signed
#print axioms selectedV7272SignSquare
#print axioms selectedV7272Join
#print axioms selectedV7272Cubical
#print axioms selectedV7272Trees
#print axioms selectedV7272Label
#print axioms selectedV7272Recover
#print axioms selectedV7272Boundary
#print axioms selectedV7272Chain
#print axioms selectedV7272ReadBasis
#print axioms selectedV7272Split
#print axioms selectedV7272Kernel
#print axioms selectedV7272Degree
#print axioms selectedV7272Global
end
end KUOS.Architecture.QiC60KanV7272
