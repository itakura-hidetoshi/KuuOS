import Kuu.F112.PolygonNativeC60AQFullPentagonPhysicalNativeGK4NGeneralSeamObserverDescent
import Mathlib.Tactic

/-! Qi v6.82 R1, assistant-authored proposal material, not a certified proof.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace Kuu.F112.Physical
open CategoryTheory
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 4000000
noncomputable section
universe uD vD uE vE
variable {p : Polygon}
variable {D : Type uD} [Category.{vD} D]
variable {E : Type uE} [Category.{vE} E]
variable {a b : D} {x y : E}
variable {ma mb : KuuNativeBlocks a b}
variable {pa pb : KuuNativeBlocks x y}

def nativeV682RootCharge
    {n n' m m' : Nat}
    {first : KuuNativeF45Tree p n m ma pa mb pb}
    {last : KuuNativeF45Tree p n' m' ma pa mb pb}
    (route : KuuNativeF45Tree.DepthRotationRoute p first last) : Int := by
  induction route with
  | chain path => exact -(Int.ofNat path.length)
  | castDepths _ _ _ => exact 1
  | trans _ _ ihLeft ihRight => exact ihLeft + ihRight
  | leftContext _ _ _ => exact 0
  | rightContext _ _ _ => exact 0

theorem nativeV682RootCharge_trans
    {n₁ n₂ n₃ m₁ m₂ m₃ : Nat}
    {first : KuuNativeF45Tree p n₁ m₁ ma pa mb pb}
    {middle : KuuNativeF45Tree p n₂ m₂ ma pa mb pb}
    {last : KuuNativeF45Tree p n₃ m₃ ma pa mb pb}
    (u : KuuNativeF45Tree.DepthRotationRoute p first middle)
    (v : KuuNativeF45Tree.DepthRotationRoute p middle last) :
    nativeV682RootCharge (.trans u v) =
      nativeV682RootCharge u + nativeV682RootCharge v := by
  rfl

section Soundness
variable {n n' m m' : Nat}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
variable {r s : KuuNativeF45Tree.DepthRotationRoute p first last}

theorem nativeV682RootCharge_original_sound
    (cell : KuuNativeF45Tree.DepthRotationRoute.PresentedCell p r s) :
    nativeV682RootCharge r = nativeV682RootCharge s := by
  induction cell with
  | ident _ => rfl
  | pentagon _ _ _ _ => change (0 : Int) = 0; rfl
  | disjointSquare _ _ => change (-2 : Int) = -2; rfl
  | symm _ ih => exact ih.symm
  | trans _ _ ihLeft ihRight => exact ihLeft.trans ihRight
  | leftContext _ _ _ => rfl
  | rightContext _ _ _ => rfl
  | precompose _ _ ih => simp only [nativeV682RootCharge_trans]; omega
  | postcompose _ _ ih => simp only [nativeV682RootCharge_trans]; omega

theorem nativeV682RootCharge_p92_sound
    (cell : NativeF55P92AssocComparison p r s) :
    nativeV682RootCharge r = nativeV682RootCharge s := by
  induction cell with
  | original old => exact nativeV682RootCharge_original_sound old
  | assocNaturality _ _ _ => change (0 : Int) = 0; rfl
  | refl _ => rfl
  | symm _ ih => exact ih.symm
  | trans _ _ ihLeft ihRight => exact ihLeft.trans ihRight
  | leftContext _ _ _ => rfl
  | rightContext _ _ _ => rfl
  | precompose _ _ ih => simp only [nativeV682RootCharge_trans]; omega
  | postcompose _ _ ih => simp only [nativeV682RootCharge_trans]; omega

theorem nativeV682RootCharge_seam_sound
    (seam : NativeF54StructuralSeam p r s) :
    nativeV682RootCharge r = nativeV682RootCharge s := by
  induction seam with
  | refl _ => rfl
  | symm _ ih => exact ih.symm
  | trans _ _ ihLeft ihRight => exact ihLeft.trans ihRight
  | reassoc _ _ _ => simp only [nativeV682RootCharge_trans]; omega
  | leftUnit route =>
      simp only [nativeV682RootCharge_trans]
      change (0 : Int) + nativeV682RootCharge route = nativeV682RootCharge route
      omega
  | rightUnit route =>
      simp only [nativeV682RootCharge_trans]
      change nativeV682RootCharge route + (0 : Int) = nativeV682RootCharge route
      omega
  | precompose _ _ ih => simp only [nativeV682RootCharge_trans]; omega
  | postcompose _ _ ih => simp only [nativeV682RootCharge_trans]; omega
  | leftContextTrans _ _ _ => rfl
  | rightContextTrans _ _ _ => rfl
  | leftContextUnit _ _ => rfl
  | rightContextUnit _ _ => rfl
  | leftContextCongruence _ _ _ => rfl
  | rightContextCongruence _ _ _ => rfl

theorem nativeV682RootCharge_structural_sound
    (cell : NativeF55StructuralComparison p r s) :
    nativeV682RootCharge r = nativeV682RootCharge s :=
  nativeGK4N_rawComparison_sound first last (fun route => nativeV682RootCharge route)
    (fun _ _ w => nativeV682RootCharge_p92_sound w)
    (fun _ _ w => nativeV682RootCharge_seam_sound w) cell

theorem nativeV682RootCharge_factor :
    ∃ lift : NativeGK4EStructuralRouteClasses first last → Int,
      ∀ route : KuuNativeF45Tree.DepthRotationRoute p first last,
        lift (nativeGK4EStructuralRouteClass first last route) =
          nativeV682RootCharge route :=
  (nativeGK4N_raw_factor_iff_two_generators first last
    (fun route => nativeV682RootCharge route)).mpr
      ⟨fun _ _ w => nativeV682RootCharge_p92_sound w,
        fun _ _ w => nativeV682RootCharge_seam_sound w⟩
end Soundness

section Embeddings
variable {n m k l : Nat}
variable {p₀ p₁ p₂ : KuuNativeBlocks a b}
variable {q₀ q₁ q₂ : KuuNativeBlocks x y}
variable {leftBefore leftAfter : KuuNativeF45Tree p n m p₀ q₀ p₁ q₁}
variable {rightBefore rightAfter : KuuNativeF45Tree p k l p₁ q₁ p₂ q₂}

theorem nativeV682LeftEmbedding_noComparison
    (rot : KuuNativeF45Tree.LocalRotation p leftBefore leftAfter)
    (later : KuuNativeF45Tree p k l p₁ q₁ p₂ q₂) :
    ¬ Nonempty (NativeF55StructuralComparison p
      (KuuNativeF45Tree.DepthRotationRoute.ofLocalRotation
        (KuuNativeF45Tree.LocalRotation.leftContext rot later))
      (KuuNativeF45Tree.DepthRotationRoute.leftContext
        (KuuNativeF45Tree.DepthRotationRoute.ofLocalRotation rot) later)) := by
  rintro ⟨w⟩
  have h := nativeV682RootCharge_structural_sound w
  change (-1 : Int) = 0 at h
  omega

theorem nativeV682RightEmbedding_noComparison
    (earlier : KuuNativeF45Tree p n m p₀ q₀ p₁ q₁)
    (rot : KuuNativeF45Tree.LocalRotation p rightBefore rightAfter) :
    ¬ Nonempty (NativeF55StructuralComparison p
      (KuuNativeF45Tree.DepthRotationRoute.ofLocalRotation
        (KuuNativeF45Tree.LocalRotation.rightContext earlier rot))
      (KuuNativeF45Tree.DepthRotationRoute.rightContext earlier
        (KuuNativeF45Tree.DepthRotationRoute.ofLocalRotation rot))) := by
  rintro ⟨w⟩
  have h := nativeV682RootCharge_structural_sound w
  change (-1 : Int) = 0 at h
  omega

theorem nativeV682SquareLeft_ne_horizontal_class
    (left : KuuNativeF45Tree.LocalRotation p leftBefore leftAfter)
    (right : KuuNativeF45Tree.LocalRotation p rightBefore rightAfter) :
    nativeGK4EStructuralRouteClass
      (.node leftBefore rightBefore) (.node leftAfter rightAfter)
      (KuuNativeF45Tree.DepthRotationRoute.squareLeftFirst left right) ≠
    nativeGK4EStructuralRouteClass
      (.node leftBefore rightBefore) (.node leftAfter rightAfter)
      (nativeF54P90HorizontalRoute
        (KuuNativeF45Tree.DepthRotationRoute.ofLocalRotation left)
        (KuuNativeF45Tree.DepthRotationRoute.ofLocalRotation right)) := by
  intro h
  rcases (nativeGK4EStructuralRouteClass_eq_iff _ _ _ _).mp h with ⟨w⟩
  have hq := nativeV682RootCharge_structural_sound w
  change (-2 : Int) = 0 at hq
  omega
end Embeddings

#print axioms nativeV682RootCharge
#print axioms nativeV682RootCharge_trans
#print axioms nativeV682RootCharge_original_sound
#print axioms nativeV682RootCharge_p92_sound
#print axioms nativeV682RootCharge_seam_sound
#print axioms nativeV682RootCharge_structural_sound
#print axioms nativeV682RootCharge_factor
#print axioms nativeV682LeftEmbedding_noComparison
#print axioms nativeV682RightEmbedding_noComparison
#print axioms nativeV682SquareLeft_ne_horizontal_class
end
end Kuu.F112.Physical
