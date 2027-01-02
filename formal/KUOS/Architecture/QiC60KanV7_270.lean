import KUOS.Architecture.QiC60KanV7_269

/-! Relative prisms, filtered neighborhoods and lifted cochain comparison.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7270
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

section Prism
variable {X Y : TopCat.{0}}

theorem selectedV7270Zero (H : C(Cylinder231 0,X)) (s t : Sim231 X 0)
    (a : ∀ z, H (0,z) = s z) (b : ∀ z, H (1,z) = t z) :
    boundary236 X 0 (prism239 H) = basis231 t - basis231 s := by
  have top : slab239 H 0 = t := by
    have e : (cut239 0 : Fin (1) →o Fin 2) = OrderHom.const _ 1 := by
      apply OrderHom.ext; funext i; simp [cut239]
    unfold slab239
    rw [Fin.val_zero,e]
    apply ContinuousMap.ext; intro z
    change H (J (M₀ (OrderHom.const (Fin (1)) (1:Fin 2)) z),M₀ id z) = _
    rw [_root_.stdSimplex.map_id_apply,selectedV7223Const,stdSimplexHomeomorphUnitInterval_one,b]
  have bot : slab239 H (Fin.last _) = s := by
    have e : (cut239 1 : Fin (1) →o Fin 2) = OrderHom.const _ 0 := by
      apply OrderHom.ext; funext i; simp [cut239,show i.val < 1 from i.isLt]
    unfold slab239
    rw [Fin.val_last,e]
    apply ContinuousMap.ext; intro z
    change H (J (M₀ (OrderHom.const (Fin (1)) (0:Fin 2)) z),M₀ id z) = _
    rw [_root_.stdSimplex.map_id_apply,selectedV7223Const,stdSimplexHomeomorphUnitInterval_zero,a]
  have l : face231 (tile239 H 0) 0 = t := (selectedV7239Middle H 0).1.trans top
  have r : face231 (tile239 H 0) 1 = s := (selectedV7239Middle H 0).2.trans bot
  simp [prism239,Fin.sum_univ_one,boundary236,selectedV7231Basis,Fin.sum_univ_two,l,r,sub_eq_add_neg]

theorem selectedV7270Push (f : C(X,Y)) (x : Ch231 X (n+1)) :
    boundary236 Y n (push236 f (n+1) x) = push236 f n (boundary236 X n x) := by
  have a : (boundary236 Y n).comp (push236 f (n+1)) =
      (push236 f n).comp (boundary236 X n) := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,push236,boundary236,selectedV7231Basis,map_sum,map_zsmul]
    rfl
  exact DFunLike.congr_fun a x

theorem selectedV7270Support (f : C(X,Y)) {A : Set X} {B : Set Y} (e : Set.MapsTo f A B) :
    support256 X A n ≤ (support256 Y B n).comap (push236 f n) := by
  apply (AddSubgroup.closure_le _).mpr
  rintro _ ⟨s,h,rfl⟩
  change push236 f n (basis231 s) ∈ support256 Y B n
  rw [push236,selectedV7231Basis]
  apply AddSubgroup.subset_closure
  refine ⟨f.comp s,?_,rfl⟩
  rintro _ ⟨z,rfl⟩
  exact e (h ⟨z,rfl⟩)

def track270 (H : C(X × I,X)) (s : Sim231 X n) : C(Cylinder231 n,X) :=
  ⟨fun z => H (s z.2,z.1),H.continuous.comp ((s.continuous.comp continuous_snd).prodMk continuous_fst)⟩

def sweep270 (H : C(X × I,X)) (n : ℕ) : Ch231 X n →+ Ch231 X (n+1) :=
  extend231 fun s => prism239 (track270 H s)

theorem selectedV7270Stay (H : C(X × I,X)) (A : Set X)
    (e : ∀ x ∈ A, ∀ t, H (x,t) ∈ A) :
    support256 X A n ≤ (support256 X A (n+1)).comap (sweep270 H n) := by
  apply (AddSubgroup.closure_le _).mpr
  rintro _ ⟨s,h,rfl⟩
  change sweep270 H n (basis231 s) ∈ support256 X A (n+1)
  rw [sweep270,selectedV7231Basis,prism239]
  apply AddSubgroup.sum_mem
  intro i _
  apply AddSubgroup.zsmul_mem
  apply AddSubgroup.subset_closure
  refine ⟨tile239 (track270 H s) i,?_,rfl⟩
  rintro _ ⟨z,rfl⟩
  exact e _ (h ⟨M₀ (drop239 i) z,rfl⟩) (J (M₀ (cut239 (i.val+1)) z))

variable (H : C(X × I,X)) (f : C(X,X)) (a : ∀ x, H (x,0) = x) (b : ∀ x, H (x,1) = f x)
include a b

theorem selectedV7270Start (x : Ch231 X 0) :
    boundary236 X 0 (sweep270 H 0 x) = push236 f 0 x - x := by
  have e : (boundary236 X 0).comp (sweep270 H 0) = push236 f 0 - AddMonoidHom.id _ := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,sweep270,push236,selectedV7231Basis,
      AddMonoidHom.sub_apply,AddMonoidHom.id_apply]
    exact selectedV7270Zero (track270 H s) s (f.comp s) (fun z => a _) (fun z => b _)
  exact DFunLike.congr_fun e x

theorem selectedV7270Prism (x : Ch231 X (n+1)) :
    boundary236 X (n+1) (sweep270 H (n+1) x) =
      push236 f (n+1) x - x - sweep270 H n (boundary236 X n x) := by
  have e : (boundary236 X (n+1)).comp (sweep270 H (n+1)) =
      push236 f (n+1) - AddMonoidHom.id _ - (sweep270 H n).comp (boundary236 X n) := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,sweep270,push236,selectedV7231Basis,
      AddMonoidHom.sub_apply,AddMonoidHom.id_apply]
    rw [selectedV7239Prism (track270 H s) s (f.comp s) (fun z => a _) (fun z => b _)]
    simp only [boundary236,selectedV7231Basis,map_sum,map_zsmul]
    rfl
  exact DFunLike.congr_fun e x

theorem selectedV7270Relative (A : Set X) (stay : ∀ x ∈ A, ∀ t, H (x,t) ∈ A)
    (stop : ∀ x, f x ∈ A) (x : Ch231 X (n+1))
    (h : boundary236 X n x ∈ support256 X A n) :
    ∃ y : Ch231 X (n+2), x - boundary236 X (n+1) y ∈ support256 X A (n+1) := by
  have t : push236 f (n+1) x ∈ support256 X A (n+1) := by
    have m : support256 X Set.univ (n+1) = ⊤ := by
      apply top_unique
      intro z _
      have r : (QuotientAddGroup.mk' (support256 X Set.univ (n+1))) = 0 := by
        apply selectedV7231Ext
        intro s
        exact QuotientAddGroup.eq_zero_iff _ |>.mpr
          (AddSubgroup.subset_closure ⟨s,Set.subset_univ _,rfl⟩)
      exact (QuotientAddGroup.eq_zero_iff _).mp (DFunLike.congr_fun r z)
    exact selectedV7270Support f (A := Set.univ) (B := A) (fun z _ => stop z)
      (show x ∈ support256 X Set.univ (n+1) by rw [m]; trivial)
  refine ⟨-sweep270 H (n+1) x,?_⟩
  rw [map_neg,selectedV7270Prism H f a b]
  convert (support256 X A (n+1)).sub_mem t
    (show sweep270 H n (boundary236 X n x) ∈ support256 X A (n+1) from selectedV7270Stay H A stay h) using 1
  abel
end Prism

#print axioms selectedV7270Zero
#print axioms selectedV7270Push
#print axioms selectedV7270Support
#print axioms selectedV7270Stay
#print axioms selectedV7270Start
#print axioms selectedV7270Prism
#print axioms selectedV7270Relative
end
end KUOS.Architecture.QiC60KanV7270
