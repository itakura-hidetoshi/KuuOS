import KUOS.Architecture.QiC60StrictCornerDescentV6_64

/-!
Qi v6.65 R1 candidate: strict comparison descent on the existing physical
C60 presentation. Arbitrary strict receivers into the v6.25 flag product
are allowed. A comparison is determined by components at the actual
physical edges and naturality on the actual SharedSite generators.
The quotient's natural transformation lift and the actual flag product
give unique descent. No new replacement, geometric filler, raw witness
equality, or proof-relevant global strict 3-category is asserted.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV665
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV625
open KUOS.Architecture.QiC60SharedEdgeV656N
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV664
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section

variable {a b : Fin 9}

abbrev SelectedV665Receiver (a b : Fin 9) :=
  SelectedV664Space ⥤ SelectedV625Global a b

abbrev SelectedV665Components (F G : SelectedV665Receiver a b) :=
  (e : Edge) → (F.obj (selectedV664Project.obj e) ⟶
    G.obj (selectedV664Project.obj e))

def SelectedV665GeneratorNatural {F G : SelectedV665Receiver a b}
    (η : SelectedV665Components F G) : Prop :=
  ∀ (g : SelectedV658Generator) (q : SelectedV623Flag),
    F.map (selectedV664Project.map
      (Quiver.Hom.toPath g.2.2)) q ≫ η g.2.1 q =
    η g.1 q ≫ G.map (selectedV664Project.map
      (Quiver.Hom.toPath g.2.2)) q

theorem selectedV665CheckCount :
    Fintype.card (SelectedV658Generator × SelectedV623Flag) = 432000 := by
  rw [Fintype.card_prod, selectedV658GeneratorCount, selectedV623Flag_card]

/-- No additional global naturality premise: induct on the old physical
path category, retaining the actual SharedSite at every extension. -/
theorem selectedV665PathNatural {F G : SelectedV665Receiver a b}
    (η : SelectedV665Components F G)
    (h : SelectedV665GeneratorNatural η)
    {e f : Kuu.Raw Edge} (p : e ⟶ f) :
    (selectedV664Project ⋙ F).map p ≫ η f =
      η e ≫ (selectedV664Project ⋙ G).map p := by
  let A : Kuu.Raw Edge ⥤ SelectedV625Global a b := selectedV664Project ⋙ F
  let B : Kuu.Raw Edge ⥤ SelectedV625Global a b := selectedV664Project ⋙ G
  change A.map p ≫ η f = η e ≫ B.map p
  refine Paths.induction (V := Edge)
    (P := fun {x y} t => A.map t ≫ η y = η x ≫ B.map t) ?_ ?_ p
  · intro v
    let x := (Paths.of Edge).obj v
    change A.map (𝟙 x) ≫ η v = η v ≫ B.map (𝟙 x)
    have h₁ : A.map (𝟙 x) ≫ η v = 𝟙 (A.obj x) ≫ η v :=
      congrArg (fun k => k ≫ η v) (A.map_id x)
    have h₂ : 𝟙 (A.obj x) ≫ η v = η v := Category.id_comp _
    have h₃ : η v ≫ 𝟙 (B.obj x) = η v := Category.comp_id _
    have h₄ : η v ≫ B.map (𝟙 x) = η v ≫ 𝟙 (B.obj x) :=
      congrArg (fun k => η v ≫ k) (B.map_id x)
    exact Eq.trans h₁ (Eq.trans h₂ (Eq.symm (Eq.trans h₄ h₃)))
  · intro u v w prior step ih
    let t := (Paths.of Edge).map step
    change A.map prior ≫ η v = η u ≫ B.map prior at ih
    have ht : A.map t ≫ η w = η v ≫ B.map t := by
      funext q
      exact h ⟨v, w, step⟩ q
    change A.map (prior ≫ t) ≫ η w = η u ≫ B.map (prior ≫ t)
    have h₁ : A.map (prior ≫ t) ≫ η w = (A.map prior ≫ A.map t) ≫ η w :=
      congrArg (fun k => k ≫ η w) (A.map_comp prior t)
    have h₂ : (A.map prior ≫ A.map t) ≫ η w =
        A.map prior ≫ (A.map t ≫ η w) := Category.assoc _ _ _
    have h₃ : A.map prior ≫ (A.map t ≫ η w) =
        A.map prior ≫ (η v ≫ B.map t) :=
      congrArg (fun k => A.map prior ≫ k) ht
    have h₄ : (A.map prior ≫ η v) ≫ B.map t =
        A.map prior ≫ (η v ≫ B.map t) := Category.assoc _ _ _
    have h₅ : (A.map prior ≫ η v) ≫ B.map t =
        (η u ≫ B.map prior) ≫ B.map t :=
      congrArg (fun k => k ≫ B.map t) ih
    have h₆ : (η u ≫ B.map prior) ≫ B.map t =
        η u ≫ (B.map prior ≫ B.map t) := Category.assoc _ _ _
    have h₇ : η u ≫ B.map (prior ≫ t) =
        η u ≫ (B.map prior ≫ B.map t) :=
      congrArg (fun k => η u ≫ k) (B.map_comp prior t)
    exact Eq.trans h₁ (Eq.trans h₂ (Eq.trans h₃
      (Eq.trans (Eq.symm h₄) (Eq.trans h₅ (Eq.trans h₆ (Eq.symm h₇))))))

abbrev SelectedV665Compatible (F G : SelectedV665Receiver a b) :=
  {η : SelectedV665Components F G // SelectedV665GeneratorNatural η}

def selectedV665RawComparison {F G : SelectedV665Receiver a b}
    (η : SelectedV665Compatible F G) :
    selectedV664Project ⋙ F ⟶ selectedV664Project ⋙ G where
  app := η.val
  naturality _ _ p := selectedV665PathNatural η.val η.property p

def selectedV665Lift {F G : SelectedV665Receiver a b}
    (η : SelectedV665Compatible F G) : F ⟶ G :=
  Kuu.descendComparison selectedV664Relations (selectedV665RawComparison η)

theorem selectedV665Lift_app {F G : SelectedV665Receiver a b}
    (η : SelectedV665Compatible F G) (e : Edge) :
    (selectedV665Lift η).app (selectedV664Project.obj e) = η.val e := rfl

def selectedV665Read {F G : SelectedV665Receiver a b}
    (α : F ⟶ G) : SelectedV665Compatible F G :=
  ⟨fun e => α.app (selectedV664Project.obj e), by
    intro g q
    exact congrFun (α.naturality
      (selectedV664Project.map (Quiver.Hom.toPath g.2.2))) q⟩

theorem selectedV665Read_lift {F G : SelectedV665Receiver a b}
    (η : SelectedV665Compatible F G) : selectedV665Read (selectedV665Lift η) = η := by
  apply Subtype.ext
  funext e
  exact selectedV665Lift_app η e

theorem selectedV665Lift_read {F G : SelectedV665Receiver a b}
    (α : F ⟶ G) : selectedV665Lift (selectedV665Read α) = α := by
  apply CategoryTheory.Quotient.natTrans_ext (r := selectedV664Relations)
  apply NatTrans.ext
  funext e
  rfl

def selectedV665ComparisonEquiv (F G : SelectedV665Receiver a b) :
    (F ⟶ G) ≃ SelectedV665Compatible F G where
  toFun := selectedV665Read
  invFun := selectedV665Lift
  left_inv := selectedV665Lift_read
  right_inv := selectedV665Read_lift

theorem selectedV665Unique_iff {F G : SelectedV665Receiver a b}
    (η : SelectedV665Components F G) :
    (∃! α : F ⟶ G, ∀ e : Edge,
      α.app (selectedV664Project.obj e) = η e) ↔
      SelectedV665GeneratorNatural η := by
  constructor
  · rintro ⟨α, h, _⟩
    have eq : (selectedV665Read α).val = η := funext h
    rw [← eq]
    exact (selectedV665Read α).property
  · intro h
    refine ⟨selectedV665Lift ⟨η, h⟩, fun e => selectedV665Lift_app ⟨η, h⟩ e, ?_⟩
    intro β hb
    apply (selectedV665ComparisonEquiv F G).injective
    apply Subtype.ext
    funext e
    exact (hb e).trans (selectedV665Lift_app ⟨η, h⟩ e).symm

theorem selectedV665Obstruction {F G : SelectedV665Receiver a b}
    (η : SelectedV665Components F G) (h : ¬ SelectedV665GeneratorNatural η) :
    ¬ ∃ α : F ⟶ G, ∀ e : Edge,
      α.app (selectedV664Project.obj e) = η e := by
  rintro ⟨α, ha⟩
  apply h
  have eq : (selectedV665Read α).val = η := funext ha
  rw [← eq]
  exact (selectedV665Read α).property

def selectedV665Id (F : SelectedV665Receiver a b) : SelectedV665Compatible F F :=
  selectedV665Read (𝟙 F)

def selectedV665Comp {F G H : SelectedV665Receiver a b}
    (α : SelectedV665Compatible F G) (β : SelectedV665Compatible G H) :
    SelectedV665Compatible F H :=
  ⟨fun e => α.val e ≫ β.val e, by
    intro g q
    change _ ≫ (α.val g.2.1 q ≫ β.val g.2.1 q) =
      (α.val g.1 q ≫ β.val g.1 q) ≫ _
    rw [← Category.assoc, α.property g q, Category.assoc,
      β.property g q, ← Category.assoc]⟩

theorem selectedV665Lift_id (F : SelectedV665Receiver a b) :
    selectedV665Lift (selectedV665Id F) = 𝟙 F :=
  selectedV665Lift_read (𝟙 F)

theorem selectedV665Lift_comp {F G H : SelectedV665Receiver a b}
    (α : SelectedV665Compatible F G) (β : SelectedV665Compatible G H) :
    selectedV665Lift (selectedV665Comp α β) =
      selectedV665Lift α ≫ selectedV665Lift β := by
  apply CategoryTheory.Quotient.natTrans_ext (r := selectedV664Relations)
  apply NatTrans.ext
  funext e
  rfl

def selectedV665Eval (q : SelectedV623Flag) (a b : Fin 9) :
    SelectedV625Global a b ⥤ SelectedV623Local q a b :=
  Pi.eval (fun q : SelectedV623Flag => SelectedV623Local q a b) q

abbrev SelectedV665FlagComparisons (F G : SelectedV665Receiver a b) :=
  (q : SelectedV623Flag) →
    ((selectedV664Project ⋙ F) ⋙ selectedV665Eval q a b ⟶
      (selectedV664Project ⋙ G) ⋙ selectedV665Eval q a b)

def selectedV665FlagRead {F G : SelectedV665Receiver a b}
    (α : F ⟶ G) : SelectedV665FlagComparisons F G :=
  fun q => Functor.whiskerRight (Functor.whiskerLeft selectedV664Project α) (selectedV665Eval q a b)

def selectedV665FlagLift {F G : SelectedV665Receiver a b}
    (α : SelectedV665FlagComparisons F G) : F ⟶ G :=
  Kuu.descendComparison selectedV664Relations (NatTrans.pi' α)

def selectedV665FlagEquiv (F G : SelectedV665Receiver a b) :
    (F ⟶ G) ≃ SelectedV665FlagComparisons F G where
  toFun := selectedV665FlagRead
  invFun := selectedV665FlagLift
  left_inv α := by
    apply CategoryTheory.Quotient.natTrans_ext (r := selectedV664Relations)
    apply NatTrans.ext
    funext e q
    rfl
  right_inv α := by
    funext q
    apply NatTrans.ext
    funext e
    rfl

theorem selectedV665FaceReflect {F G : SelectedV665Receiver a b}
    (α β : F ⟶ G) :
    α = β ↔ ∀ p : Polygon,
      Functor.whiskerRight α (selectedV625Project (Site.face p) a b) =
      Functor.whiskerRight β (selectedV625Project (Site.face p) a b) := by
  constructor
  · intro h p
    rw [h]
  · intro h
    apply NatTrans.ext
    funext X
    exact (selectedV625Faces_hom_reflect (α.app X) (β.app X)).2
      (fun p => NatTrans.congr_app (h p) X)

theorem selectedV665Restrict {F G : SelectedV665Receiver a b}
    (α : F ⟶ G) {s t : Site} (h : s ≤ t) :
    Functor.whiskerRight (Functor.whiskerRight α (selectedV625Project s a b))
      (selectedV623Restrict h a b) =
      Functor.whiskerRight α (selectedV625Project t a b) := by
  apply NatTrans.ext
  funext X q
  rfl

theorem selectedV665Lift_site_app {F G : SelectedV665Receiver a b}
    (η : SelectedV665Compatible F G) (s : Site) (e : Edge)
    (q : SelectedV623Over s) :
    (Functor.whiskerRight (selectedV665Lift η) (selectedV625Project s a b)).app
      (selectedV664Project.obj e) q = η.val e q.val := rfl

#print axioms SelectedV665Receiver
#print axioms SelectedV665Components
#print axioms SelectedV665GeneratorNatural
#print axioms selectedV665CheckCount
#print axioms selectedV665PathNatural
#print axioms SelectedV665Compatible
#print axioms selectedV665RawComparison
#print axioms selectedV665Lift
#print axioms selectedV665Lift_app
#print axioms selectedV665Read
#print axioms selectedV665Read_lift
#print axioms selectedV665Lift_read
#print axioms selectedV665ComparisonEquiv
#print axioms selectedV665Unique_iff
#print axioms selectedV665Obstruction
#print axioms selectedV665Id
#print axioms selectedV665Comp
#print axioms selectedV665Lift_id
#print axioms selectedV665Lift_comp
#print axioms selectedV665Eval
#print axioms SelectedV665FlagComparisons
#print axioms selectedV665FlagRead
#print axioms selectedV665FlagLift
#print axioms selectedV665FlagEquiv
#print axioms selectedV665FaceReflect
#print axioms selectedV665Restrict
#print axioms selectedV665Lift_site_app
end
end KUOS.Architecture.QiC60SharedEdgeV665
