import KUOS.Architecture.QiC60KanV7_277

/-! Separating pure and mixed coordinates from the undetected complex.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7278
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

theorem selectedV7278Shuffle (p q : ℕ) (f g : List Bool → ℤ) :
    shuffle247 p q (fun l => f l - g l) = shuffle247 p q f - shuffle247 p q g := by
  induction p generalizing q f g with
  | zero => rfl
  | succ p hp =>
    induction q generalizing f g with
    | zero => rfl
    | succ q hq =>
      rw [shuffle247,shuffle247,shuffle247,
        hp _ (fun l => f (true::l)) (fun l => g (true::l)),
        hq (fun l => f (false::l)) (fun l => g (false::l))]
      ring

theorem selectedV7278Pair (A B : Mark262) (x : List Bool) (q : ℕ) :
    pair276 (A-B) x q = pair276 A x q - pair276 B x q := by
  apply selectedV7231Ext
  intro s
  rw [AddMonoidHom.sub_apply,pair276,pair276,pair276,selectedV7231Basis,
    selectedV7231Basis,selectedV7231Basis]
  have e : probe276 (A-B) s = probe276 A s - probe276 B s := by
    funext l
    cases l with
    | nil => exact (sub_self (0 : ℤ)).symm
    | cons => rfl
  rw [e]
  generalize trace249 (q+1) (ix242 q) = y
  cases x with
  | nil => exact (sub_self (0 : ℤ)).symm
  | cons a x =>
    cases y with
    | nil => exact (sub_self (0 : ℤ)).symm
    | cons b y =>
      exact selectedV7278Shuffle x.length y.length
        (fun l => probe276 A s (route248 a x b y l))
        (fun l => probe276 B s (route248 a x b y l))

def read278 (A : Finite275) := coord277 (diag275 A)
def pure278 (A : Finite275) := extract273 (diag275 A)
def flat278 (c : ℕ → ℤ) := slice275 (defect273 c) empty274
def trim278 (A : Finite275) := A - section277 (read278 A)
def blind278 (A : Finite275) := residual275 A ∧ read278 A = 0

theorem selectedV7278Sub (A B : Finite275) :
    read278 (A-B) = read278 A - read278 B := by
  have e (j : ℕ) : test277 (diag275 (A-B)) j =
      test277 (diag275 A) j - test277 (diag275 B) j := by
    funext x
    change pair276 (diag275 A - diag275 B) x (2*j+2) (period277 j) = _
    rw [selectedV7278Pair,AddMonoidHom.sub_apply]
    rfl
  funext j p
  cases p with
  | zero => exact (sub_self (0 : ℤ)).symm
  | succ p =>
    simp only [read278,coord277,e,selectedV7248NormSub,Pi.sub_apply]

theorem selectedV7278Zero : read278 0 = 0 ∧ section277 0 = 0 ∧ d275 0 = 0 := by
  refine ⟨?_,?_,?_⟩
  · have h := selectedV7278Sub 0 0
    rwa [sub_self,sub_self] at h
  · have e : embed277 0 = 0 := by funext q p; simp [embed277,row277]
    have h := selectedV7277Sub 0 0
    rw [sub_self,sub_self] at h
    rw [section277,e,h]
    rfl
  have h := selectedV7271Sub 0 0
  rw [sub_self,sub_self] at h
  change slice275 (delta271 0) empty274 = _
  rw [h]
  rfl

theorem selectedV7278D (A B : Finite275) : d275 (A-B) = d275 A - d275 B := by
  change slice275 (delta271 (diag275 A - diag275 B)) empty274 = _
  rw [selectedV7271Sub]
  rfl

theorem selectedV7278Read (A : Finite275) :
    read278 (d275 A) = fun j => next273 (read278 A j) := by
  unfold read278
  rw [← selectedV7277DiagonalChain]
  exact funext (selectedV7277Coord _)

theorem selectedV7278Section (r : Table277) (h : ∀ j, r j 0 = 0) :
    residual275 (section277 r) ∧ read278 (section277 r) = r :=
  ⟨(selectedV7275Kernel _).mp (selectedV7277Residual _ (selectedV7277Embed r h)) _,
    congrArg Prod.snd (selectedV7277Split r h)⟩

theorem selectedV7278Residual (A B : Finite275) (a : residual275 A) (b : residual275 B) :
    residual275 (A-B) := by
  refine ⟨?_,(selectedV7273Subtract (diag275 A) (diag275 B)).trans ?_⟩
  · intro j s g l e
    exact (congrArg₂ (· - ·) (a.1 j s g l e) (b.1 j s g l e)).trans (sub_self _)
  rw [a.2,b.2,sub_self]

theorem selectedV7278Trim (A : Finite275) :
    read278 (trim278 A) = 0 ∧ trim278 (d275 A) = d275 (trim278 A) ∧
    (residual275 A → blind278 (trim278 A)) := by
  have k := selectedV7278Section (read278 A) (fun _ => rfl)
  have z : read278 (trim278 A) = 0 := by rw [trim278,selectedV7278Sub,k.2,sub_self]
  refine ⟨z,?_,fun h => ⟨selectedV7278Residual _ _ h k.1,z⟩⟩
  unfold trim278
  rw [selectedV7278D,selectedV7277Section (read278 A) (fun _ => rfl),selectedV7278Read]

theorem selectedV7278Fix (A : Finite275) (h : read278 A = 0) : trim278 A = A := by
  rw [trim278,h,selectedV7278Zero.2.1,sub_zero]

theorem selectedV7278Pure (c : ℕ → ℤ) (h : c 0 = 0) :
    geom275 (flat278 c) = 0 ∧ pure278 (flat278 c) = c ∧ d275 (flat278 c) = flat278 (next273 c) := by
  unfold flat278 pure278
  rw [selectedV7275Reset,selectedV7274Defect,← selectedV7275Chain,selectedV7273Chain,
    selectedV7275Geometry]
  exact ⟨(selectedV7272Kernel _).mp (selectedV7273Hidden _ h) _,selectedV7273Left c h,rfl⟩

def strip278 (A : Finite275) := A - flat278 (pure278 A)
def rest278 (A : Finite275) := trim278 (strip278 A)

theorem selectedV7278Strip (A : Finite275) :
    (residual275 (strip278 A) ↔ geom275 A = 0) ∧
    strip278 (d275 A) = d275 (strip278 A) := by
  have e : diag275 (strip278 A) = diag275 A - project273 (diag275 A) := by
    change diag275 A - diag275 (slice275 (defect273 (pure278 A)) empty274) = _
    rw [selectedV7275Reset,selectedV7274Defect]
    rfl
  obtain ⟨u,_,v⟩ := selectedV7273Residual (diag275 A)
  constructor
  · rw [residual275,e,v,selectedV7275Invisible,and_iff_left u]
  unfold strip278
  rw [selectedV7278D,(selectedV7278Pure (pure278 A) rfl).2.2]
  unfold pure278
  rw [← selectedV7277DiagonalChain,selectedV7273Extract]

#print axioms selectedV7278Shuffle
#print axioms selectedV7278Pair
#print axioms selectedV7278Sub
#print axioms selectedV7278Zero
#print axioms selectedV7278D
#print axioms selectedV7278Read
#print axioms selectedV7278Section
#print axioms selectedV7278Residual
#print axioms selectedV7278Trim
#print axioms selectedV7278Fix
#print axioms selectedV7278Pure
#print axioms selectedV7278Strip
end
end KUOS.Architecture.QiC60KanV7278
