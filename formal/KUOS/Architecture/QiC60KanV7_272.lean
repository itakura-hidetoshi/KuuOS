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

def Up272 := {l : Word251 // ∃ n b (x : D n), reduce263 (raw272 n b x) = l}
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
    selectedV7272Chart,selectedV7272Chart,Subtype.ext_iff,Subtype.ext_iff,Subtype.ext_iff]
  exact selectedV7263Classify (raw272 n b t) (raw272 m c u)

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
  refine ⟨?_,selectedV7272Surj⟩
  apply TopologicalSpace.ext
  intro s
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
    simp only [selectedV7272Rec t _ j b _ (h 0 _)]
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
end
end KUOS.Architecture.QiC60KanV7272
