import KUOS.Architecture.QiC60SeparatePasteCompatibilityV6_93

/-! Zero-weight compatibility and localization to noninvertible components.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV694
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV675
open KUOS.Architecture.QiC60SharedEdgeV676
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV687
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV692
open KUOS.Architecture.QiC60SharedEdgeV678
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV693
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section

variable {a b : Fin 9}
variable {F G H : SelectedV665Receiver a b}
variable {A : SelectedV671Steps F} {B : SelectedV671Steps G}
variable {C : SelectedV671Steps H} {q : SelectedV623Flag}

variable {W W' : SelectedV685Local A B q} {V V' : SelectedV685Local B C q}

theorem selectedV694Raw (u : W ⟶ W')
    (h : ∀ e, selectedV685ComponentWeight u e = 0) : W.raw = W'.raw := by
  funext e
  obtain ⟨p, _⟩ := selectedV678ZeroWeightEqToHom _ _ (u.app e) (h e)
  exact congrArg (fun z : SelectedV685At F G q e => z.as.val) p

variable {r : SelectedV685Raw F G q} {s : SelectedV685Raw G H q}
variable {x x' : SelectedV685Squares A B q r} {y y' : SelectedV685Squares B C q s}

theorem selectedV694Id
    (u : (⟨r, x⟩ : SelectedV685Local A B q) ⟶ ⟨r, x'⟩)
    (h : ∀ e, selectedV685ComponentWeight u e = 0) (e : Edge) :
    u.app e = 𝟙 (selectedV685Object (⟨r, x⟩ : SelectedV685Local A B q) e) := by
  obtain ⟨p, hp⟩ := selectedV678ZeroWeightEqToHom _ _ (u.app e) (h e)
  exact hp.trans (eqToHom_refl _ p)

theorem selectedV694Square
    (u : (⟨r, x⟩ : SelectedV685Local A B q) ⟶ ⟨r, x'⟩)
    (h : ∀ e, selectedV685ComponentWeight u e = 0) (g : SelectedV658Generator) :
    selectedV675Step (x g) = selectedV675Step (x' g) := by
  have k := u.comm g
  rw [selectedV694Id u h, selectedV694Id u h, CategoryTheory.Functor.map_id, CategoryTheory.Functor.map_id,
    Category.comp_id, Category.id_comp] at k
  exact k

theorem selectedV694Fixed
    (u : (⟨r, x⟩ : SelectedV685Local A B q) ⟶ ⟨r, x'⟩)
    (v : (⟨s, y⟩ : SelectedV685Local B C q) ⟶ ⟨s, y'⟩)
    (hu : ∀ e, selectedV685ComponentWeight u e = 0)
    (hv : ∀ e, selectedV685ComponentWeight v e = 0) :
    SelectedV693Comm u v := by
  have hid (e : Edge) : selectedV687Component u v e =
      𝟙 (selectedV685Object (selectedV687Paste
        (⟨r, x⟩ : SelectedV685Local A B q) (⟨s, y⟩ : SelectedV685Local B C q)) e) := by
    unfold selectedV687Component
    rw [selectedV694Id u hu, selectedV694Id v hv]
    exact (selectedV676Bifunctor
      (F.obj (selectedV664Project.obj e) q).term
      (G.obj (selectedV664Project.obj e) q).term
      (H.obj (selectedV664Project.obj e) q).term).map_id
        (selectedV685Object (⟨r, x⟩ : SelectedV685Local A B q) e,
         selectedV685Object (⟨s, y⟩ : SelectedV685Local B C q) e)
  intro g
  rw [hid, hid, CategoryTheory.Functor.map_id, CategoryTheory.Functor.map_id, Category.comp_id, Category.id_comp]
  simp only [selectedV685Square, selectedV687Paste, selectedV675Comp,
    ← selectedV675LeftStep, ← selectedV675RightStep,
    selectedV694Square u hu g, selectedV694Square v hv g]

theorem selectedV694Zero (u : W ⟶ W') (v : V ⟶ V')
    (hu : ∀ e, selectedV685ComponentWeight u e = 0)
    (hv : ∀ e, selectedV685ComponentWeight v e = 0) :
    SelectedV693Comm u v := by
  have h := selectedV694Raw u hu
  have k := selectedV694Raw v hv
  rcases W with ⟨r₀, x₀⟩
  rcases W' with ⟨r₁, x₁⟩
  rcases V with ⟨s₀, y₀⟩
  rcases V' with ⟨s₁, y₁⟩
  change r₀ = r₁ at h
  change s₀ = s₁ at k
  subst r₁
  subst s₁
  exact selectedV694Fixed u v hu hv

theorem selectedV694Iso (u : W ⟶ W') (v : V ⟶ V')
    (hu : ∀ e, IsIso (u.app e)) (hv : ∀ e, IsIso (v.app e)) :
    SelectedV693Comm u v :=
  selectedV694Zero u v
    (fun e => (selectedV679IsIso_iff_weight_zero _ _ (u.app e)).mp (hu e))
    (fun e => (selectedV679IsIso_iff_weight_zero _ _ (v.app e)).mp (hv e))

theorem selectedV694Failure (u : W ⟶ W') (v : V ⟶ V')
    (h : ¬ SelectedV693Comm u v) :
    ((¬ SelectedV693Comm u (𝟙 V)) ∧ ∃ e, ¬ IsIso (u.app e)) ∨
    ((¬ SelectedV693Comm (𝟙 W') v) ∧ ∃ e, ¬ IsIso (v.app e)) := by
  rcases selectedV693Failure u v h with l | rbad
  · left
    refine ⟨l, ?_⟩
    by_contra! hall
    exact l (selectedV694Iso u (𝟙 V) hall (fun e => by
      change IsIso (𝟙 (selectedV685Object V e))
      infer_instance))
  · right
    refine ⟨rbad, ?_⟩
    by_contra! hall
    exact rbad (selectedV694Iso (𝟙 W') v (fun e => by
      change IsIso (𝟙 (selectedV685Object W' e))
      infer_instance) hall)

theorem selectedV694Reduction :
    SelectedV687PasteCompatible A B C q ↔
    (∀ {X X' : SelectedV685Local A B q} (u : X ⟶ X') (Y : SelectedV685Local B C q),
      (∃ e, ¬ IsIso (u.app e)) → SelectedV693Comm u (𝟙 Y)) ∧
    (∀ (X : SelectedV685Local A B q) {Y Y' : SelectedV685Local B C q} (v : Y ⟶ Y'),
      (∃ e, ¬ IsIso (v.app e)) → SelectedV693Comm (𝟙 X) v) := by
  constructor
  · intro h
    exact ⟨fun u Y _ => h u (𝟙 Y), fun X {Y Y'} v _ => h (𝟙 X) v⟩
  · intro h X X' Y Y' u v
    change SelectedV693Comm u v
    by_contra hn
    rcases selectedV694Failure u v hn with ⟨l, e⟩ | ⟨k, e⟩
    · exact l (h.1 u Y e)
    · exact k (h.2 X' v e)

#print axioms selectedV694Raw
#print axioms selectedV694Id
#print axioms selectedV694Square
#print axioms selectedV694Fixed
#print axioms selectedV694Zero
#print axioms selectedV694Iso
#print axioms selectedV694Failure
#print axioms selectedV694Reduction
end
end KUOS.Architecture.QiC60SharedEdgeV694
