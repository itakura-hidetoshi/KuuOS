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
    rw [map_zsmul]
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
end
end KUOS.Architecture.QiC60KanV7279
