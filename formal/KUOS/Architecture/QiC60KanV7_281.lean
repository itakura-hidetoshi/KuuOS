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
  simp [cycle281,a]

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

theorem selectedV7281Exact (x : C₈ n) (a : closed281 n x) (h : power242 n x = 0) :
    ∃ y, bd n y = x := by
  let W := QuotientAddGroup.mk' (bd n).range
  have w : ∀ y, W (bd n y) = 0 := fun y =>
    (QuotientAddGroup.eq_zero_iff _).mpr ⟨y,rfl⟩
  suffices W x = 0 from (QuotientAddGroup.eq_zero_iff _).mp this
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
          (selectedV7281Boundary _).2,z,sub_zero,sub_zero,sub_zero,sub_self]
      rw [map_sub,map_sub,selectedV7281Project,ih.2,sub_self,sub_zero])
    exact ⟨fun x => DFunLike.congr_fun u.1 x,fun x => DFunLike.congr_fun u.2 x⟩

#print axioms selectedV7281Even
#print axioms selectedV7281Odd
#print axioms selectedV7281Parity
#print axioms selectedV7281Cycle
#print axioms selectedV7281Value
#print axioms selectedV7281Zero
#print axioms selectedV7281Project
#print axioms selectedV7281Boundary
#print axioms selectedV7281Exact
#print axioms selectedV7281Lift
#print axioms selectedV7281Hom
end
end KUOS.Architecture.QiC60KanV7281
