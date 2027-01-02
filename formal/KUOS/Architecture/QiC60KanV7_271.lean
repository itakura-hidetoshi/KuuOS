import KUOS.Architecture.QiC60KanV7_270

/-! Labelled chart periods and functorial filtered comparisons.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7271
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

section Chart
def two271 (a b : Bool) (t : Labels252) : Labels252
  | 0 => a
  | 1 => b
  | n+2 => t n

def three271 (a b c : Bool) (t : Labels252) : Labels252
  | 0 => a
  | 1 => b
  | 2 => c
  | n+3 => t n

def cell271 (a b : Bool) := cell262 1 (labels264 a b false)

theorem selectedV7271Flip (a b : Bool) : cell271 (!a) (!b) = cell271 a b := by
  let v := labels264 a b false
  have h : cell262 1 (Bool.not ∘ v) = cell262 1 v :=
    ContinuousMap.ext fun x => Subtype.ext (selectedV7252Deck 1 v x)
  rw [selectedV7264Cell (Bool.not ∘ v)] at h
  exact h

abbrev Q271 := Words270 ⧸ null270
def res271 : Words270 →+ Q271 := QuotientAddGroup.mk' null270

theorem selectedV7271Zero (w : Words270) : res271 w = 0 ↔ w ∈ null270 :=
  QuotientAddGroup.eq_zero_iff w

def v271 (s : Sim231 U 1) (t : Labels252) (i j : Fin 2) (a b c d : Bool) :=
  res271 (edge270 (pack242 s (m := 1) ![i,j],cell271 a b,two271 c d t))

variable (s : Sim231 U 1) (t : Labels252) (i j l : Fin 2) (a b c d e f : Bool)

theorem selectedV7271Match (h : (a = b ↔ c = d)) : v271 s t i j a b c d = 0 := by
  have eq : cell271 a b = cell262 1 (two271 c d t) := by
    rw [selectedV7264Cell (two271 c d t)]
    change cell271 a b = cell271 c d
    cases a <;> cases b <;> cases c <;> cases d <;> first
      | rfl
      | exact selectedV7271Flip _ _
      | exact (selectedV7271Flip _ _).symm
      | simp_all
  unfold v271
  rw [eq,selectedV7271Zero]
  apply AddSubgroup.subset_closure
  exact Or.inr ⟨_,⟨selectedV7264Chart 1 _,selectedV7266Reverse 1 _⟩,rfl⟩

theorem selectedV7271Triangle :
    v271 s t j l b e d f - v271 s t i l a e c f + v271 s t i j a b c d = 0 := by
  let T : Mark270 2 := (pack242 s (m := 2) ![i,j,l],cell262 2 (labels264 a b e),three271 c d f t)
  have h : res271 (triangle270 T) = 0 :=
    (selectedV7271Zero _).mpr (AddSubgroup.subset_closure (Or.inl ⟨T,rfl⟩))
  have face (r : ℕ) (hr : r < 3) :
      side270 r T =
      (pack242 s (m := 1) (![i,j,l] ∘ skip263 1 r),
       cell271 ((labels264 a b e) (skip242 r 0)) ((labels264 a b e) (skip242 r 1)),
       three271 c d f t ∘ skip242 r) := by
    unfold side270 T
    dsimp only
    rw [selectedV7263Face _ r hr,selectedV7264Cell (labels264 a b e ∘ skip242 r)]
    refine Prod.ext ?_ rfl
    apply ContinuousMap.ext
    intro x
    change s (M₀ ![i,j,l] (M₀ (skip263 1 r) x)) = _
    rw [_root_.stdSimplex.map_comp_apply]
    rfl
  have p0 : (![i,j,l] ∘ skip263 1 0) = ![j,l] := by funext u; fin_cases u <;> rfl
  have p1 : (![i,j,l] ∘ skip263 1 1) = ![i,l] := by funext u; fin_cases u <;> rfl
  have p2 : (![i,j,l] ∘ skip263 1 2) = ![i,j] := by funext u; fin_cases u <;> rfl
  have q0 : three271 c d f t ∘ skip242 0 = two271 d f t := by
    funext u; match u with | 0 | 1 | _+2 => rfl
  have q1 : three271 c d f t ∘ skip242 1 = two271 c f t := by
    funext u; match u with | 0 | 1 | _+2 => rfl
  have q2 : three271 c d f t ∘ skip242 2 = two271 c d t := by
    funext u; match u with | 0 | 1 | _+2 => rfl
  rw [triangle270,face 0 (by decide),face 1 (by decide),face 2 (by decide),
    p0,p1,p2,q0,q1,q2,map_add,map_sub] at h
  exact h

theorem selectedV7271Double : v271 s t i j a b c d + v271 s t i j a b c d = 0 := by
  by_cases h : a = b ↔ c = d
  · rw [selectedV7271Match s t i j a b c d h,zero_add]
  have k : (!a) = b ↔ c = d := by cases a <;> cases b <;> simp_all
  have r := selectedV7271Triangle s t i i j a (!a) c c b d
  rw [selectedV7271Match s t i j (!a) b c d k,zero_sub,neg_add_eq_zero] at r
  have z := selectedV7271Triangle s t i i i a (!a) c c a c
  rw [selectedV7271Match s t i i a a c c (by simp),sub_zero] at z
  have g : v271 s t i i (!a) a c c = v271 s t i i a (!a) c c := by
    unfold v271
    rw [← selectedV7271Flip a (!a),Bool.not_not]
  rw [g] at z
  rw [← r] at z
  exact z

theorem selectedV7271Cell (u : Labels252) :
    (2 : ℤ) • edge270 (s,cell262 1 u,t) ∈ null270 := by
  have x := selectedV7271Double s (fun k => t (k+2)) 0 1 (u 0) (u 1) (t 0) (t 1)
  have y : two271 (t 0) (t 1) (fun k => t (k+2)) = t := by
    funext k; match k with | 0 | 1 | _+2 => rfl
  have p : pack242 s (m := 1) ![0,1] = s := by
    rw [show (![0,1] : Fin 2 → Fin 2) = id by funext k; fin_cases k <;> rfl]
    apply ContinuousMap.ext
    intro z
    change s (M₀ id z) = _
    rw [_root_.stdSimplex.map_id_apply]
  unfold v271 at x
  rw [p,y] at x
  rw [← selectedV7271Zero,map_zsmul,show (2 : ℤ) = 1+1 by decide,add_smul,one_smul,selectedV7264Cell u]
  exact x

end Chart

#print axioms selectedV7271Flip
#print axioms selectedV7271Zero
#print axioms selectedV7271Match
#print axioms selectedV7271Triangle
#print axioms selectedV7271Double
#print axioms selectedV7271Cell
end
end KUOS.Architecture.QiC60KanV7271
