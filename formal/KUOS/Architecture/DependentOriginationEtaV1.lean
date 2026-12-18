import KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
import Kuu.F112.Localization
import KUOS.Architecture.QiC60PositiveDescentV7_22

/-!
# Universal restriction, effective higher fibres and the C60 obstruction
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

The context variance here is covariant. J tests the raw diagram, before
localization. H tests values, using a fully faithful realization into an
ambient category. The mapping categories and the localization are ordinary.
For C60 the realization is a local functor of a genuine pseudofunctor followed
by inclusion into coherent data. No identification of its arrows is imposed.
-/

namespace KUOS.Architecture.DependentOriginationEtaV1
open CategoryTheory CategoryTheory.Functor Opposite
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV710
open KUOS.Architecture.QiC60SharedEdgeV712
open KUOS.Architecture.QiC60SharedEdgeV713
open KUOS.Architecture.QiC60SharedEdgeV717
open KUOS.Architecture.QiC60SharedEdgeV720
open KUOS.Architecture.QiC60SharedEdgeV721
open KUOS.Architecture.QiC60SharedEdgeV722

set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

universe u v uD vD uX vX uE vE
variable {C : Type u} [Category.{v} C] {D : Type uD} [Category.{vD} D]
variable {X : Type uX} [Category.{vX} X] {E : Type uE} [Category.{vE} E]

/-- The functor is specified, including its action on all arrows. -/
def imageEquivalence (R : X ⥤ E) (ff : R.FullyFaithful) (H : ObjectProperty E)
    (image : ∀ e, (∃ x, Nonempty (R.obj x ≅ e)) ↔ H e) :
    X ≌ H.FullSubcategory := by
  letI : R.Full := ff.full
  letI : R.Faithful := ff.faithful
  let L := H.lift R (fun x => (image _).mp ⟨x, ⟨Iso.refl _⟩⟩)
  letI : L.EssSurj := by
    constructor
    intro e
    obtain ⟨x, ⟨i⟩⟩ := (image e.obj).mpr e.property
    exact ⟨x, ⟨H.isoMk (X := L.obj x) (Y := e) i⟩⟩
  letI : L.IsEquivalence := {}
  exact L.asEquivalence

/-- Independently lift the whole diagram. Object choices alone do not define
a global diagram. The counit supplies the natural comparison. -/
theorem liftDiagram (R : X ⥤ E) (ff : R.FullyFaithful) (H : ObjectProperty E)
    (image : ∀ e, (∃ x, Nonempty (R.obj x ≅ e)) ↔ H e)
    (F : C ⥤ E) (h : ∀ c, H (F.obj c)) :
    ∃ G : C ⥤ X, Nonempty (G ⋙ R ≅ F) := by
  let L := imageEquivalence R ff H image
  let T := H.lift F h
  refine ⟨T ⋙ L.inverse, ⟨?_⟩⟩
  exact isoWhiskerRight (isoWhiskerLeft T L.counitIso) H.ι

def restrictRealize (η : C ⥤ D) (R : X ⥤ E) : (D ⥤ X) ⥤ (C ⥤ E) :=
  (whiskeringLeft C D X).obj η ⋙ (whiskeringRight C X E).obj R

variable (W : MorphismProperty C) (η : C ⥤ D) [η.IsLocalization W]
variable (R : X ⥤ E) (ff : R.FullyFaithful) (H : ObjectProperty E)
variable (image : ∀ e, (∃ x, Nonempty (R.obj x ≅ e)) ↔ H e)

def restrictionFullyFaithful (hR : R.FullyFaithful) :
    (restrictRealize η R).FullyFaithful :=
  (Localization.fullyFaithfulWhiskeringLeft η W X).comp (hR.whiskeringRight C)

include ff image in
theorem restrictionImage (F : C ⥤ E) :
    (∃ K : D ⥤ X, Nonempty ((restrictRealize η R).obj K ≅ F)) ↔
      W.IsInvertedBy F ∧ ∀ c, H (F.obj c) := by
  constructor
  · rintro ⟨K, ⟨i⟩⟩
    refine ⟨(MorphismProperty.IsInvertedBy.iff_of_iso W i).mp ?_, ?_⟩
    · exact MorphismProperty.IsInvertedBy.of_comp W η (Localization.inverts η W) (K ⋙ R)
    · exact fun c => (image _).mp ⟨K.obj (η.obj c), ⟨i.app c⟩⟩
  · rintro ⟨hw, hh⟩
    obtain ⟨G, ⟨i⟩⟩ := liftDiagram R ff H image F hh
    have hGR := (MorphismProperty.IsInvertedBy.iff_of_iso W i).mpr hw
    have hG : W.IsInvertedBy G := by
      intro a b f hf
      letI : IsIso (R.map (G.map f)) := hGR f hf
      exact ff.isIso_of_isIso_map (G.map f)
    exact ⟨Localization.lift G hG η, ⟨isoWhiskerRight (Localization.fac G hG η) R ≪≫ i⟩⟩

/- A prescribed comparison admits exactly one lift, also for noninvertible arrows. -/
include W ff in
theorem restrictionUnique {K L : D ⥤ X}
    (τ : (restrictRealize η R).obj K ⟶ (restrictRealize η R).obj L) :
    ∃! σ : K ⟶ L, (restrictRealize η R).map σ = τ := by
  let p := restrictionFullyFaithful W η R ff
  exact ⟨p.preimage τ, p.map_preimage τ, fun σ h =>
    p.map_injective (h.trans (p.map_preimage τ).symm)⟩

include W ff in
theorem factorUniqueIso {K L : D ⥤ X} {F : C ⥤ E}
    (i : (restrictRealize η R).obj K ≅ F) (j : (restrictRealize η R).obj L ≅ F) :
    ∃! e : K ≅ L, (restrictRealize η R).mapIso e = i ≪≫ j.symm := by
  let p := (restrictionFullyFaithful W η R ff).isoEquiv (X := K) (Y := L)
  exact ⟨p.symm (i ≪≫ j.symm), p.apply_symm_apply _, fun e h =>
    p.injective (h.trans (p.apply_symm_apply _).symm)⟩

def admissible (J : ObjectProperty (C ⥤ E)) : ObjectProperty (C ⥤ E) :=
  fun F => W.IsInvertedBy F ∧ (∀ c, H (F.obj c)) ∧ J F

def preserving (J : ObjectProperty (C ⥤ E)) : ObjectProperty (D ⥤ X) :=
  fun K => J ((restrictRealize η R).obj K)

variable (J : ObjectProperty (C ⥤ E)) [J.IsClosedUnderIsomorphisms]

/-- Exact mapping equivalence for an independent, isomorphism-stable test J. -/
def relativeRepresentation (hR : R.FullyFaithful)
    (hH : ∀ e, (∃ x, Nonempty (R.obj x ≅ e)) ↔ H e) :
    (preserving η R J).FullSubcategory ≌ (admissible W H J).FullSubcategory := by
  let L := (preserving η R J).ι ⋙ restrictRealize η R
  refine imageEquivalence L
    ((preserving η R J).fullyFaithfulι.comp (restrictionFullyFaithful W η R hR))
    (admissible W H J) ?_
  intro F
  constructor
  · rintro ⟨K, ⟨i⟩⟩
    obtain ⟨hw, hh⟩ := (restrictionImage W η R hR H hH F).mp ⟨K.obj, ⟨i⟩⟩
    exact ⟨hw, hh, J.prop_of_iso i K.property⟩
  · rintro ⟨hw, hh, hj⟩
    obtain ⟨K, ⟨i⟩⟩ := (restrictionImage W η R hR H hH F).mpr ⟨hw, hh⟩
    exact ⟨⟨K, J.prop_of_iso i.symm hj⟩, ⟨i⟩⟩

/- Unrestricted functors work exactly when every composite passes J.
The equivalence must be implemented by restriction, up to natural iso. -/
include ff image in
theorem unrestrictedCriterion :
    (∃ e : (D ⥤ X) ≌ (admissible W H J).FullSubcategory,
      Nonempty (e.functor ⋙ (admissible W H J).ι ≅ restrictRealize η R)) ↔
      ∀ K : D ⥤ X, J ((restrictRealize η R).obj K) := by
  constructor
  · rintro ⟨e, ⟨i⟩⟩ K
    exact J.prop_of_iso (i.app K) (e.functor.obj K).property.2.2
  · intro h
    have hi : ∀ F, (∃ K, Nonempty ((restrictRealize η R).obj K ≅ F)) ↔
        admissible W H J F := by
      intro F
      constructor
      · rintro ⟨K, ⟨i⟩⟩
        obtain ⟨hw, hh⟩ := (restrictionImage W η R ff H image F).mp ⟨K, ⟨i⟩⟩
        exact ⟨hw, hh, J.prop_of_iso i (h K)⟩
      · exact fun p => (restrictionImage W η R ff H image F).mpr ⟨p.1, p.2.1⟩
    exact ⟨imageEquivalence _ (restrictionFullyFaithful W η R ff) _ hi, ⟨Iso.refl _⟩⟩

/-- Raw covariant contexts use the opposite site and the double opposite
variance correction. J is a genuine Grothendieck topology. -/
def sheafTest (T : GrothendieckTopology Cᵒᵖ) (Y : Type uE) [Category.{vE} Y] :
    ObjectProperty (C ⥤ Y) :=
  fun F => Presheaf.IsSheaf T ((opOpEquivalence C).functor ⋙ F)

instance sheafTestClosed (T : GrothendieckTopology Cᵒᵖ) :
    (sheafTest T E).IsClosedUnderIsomorphisms where
  of_iso i h := (Presheaf.isSheaf_of_iso_iff
    (J := T) (isoWhiskerLeft (opOpEquivalence C).functor i)).mp h

section PhysicalFibres
variable {a b : Fin 9} (A B : SelectedV688Vertex a b)

def zeroFibre : ObjectProperty (SelectedV721Object A B) :=
  fun Y => selectedV720Zero A B Y.family Y.glue

def physicalFF : (selectedV722Comparison A B).FullyFaithful :=
  (selectedV713FullyFaithful A B).comp (selectedV721FullyFaithful A B)

theorem physicalImage (Y : SelectedV721Object A B) :
    (∃ M, Nonempty ((selectedV722Comparison A B).obj M ≅ Y)) ↔ zeroFibre A B Y := by
  constructor
  · rintro ⟨M, ⟨i⟩⟩
    exact (selectedV721Image A B Y).mp ⟨(selectedV713Comparison A B).obj M, ⟨i⟩⟩
  · intro h
    obtain ⟨Z, ⟨j⟩⟩ := (selectedV721Image A B Y).mpr h
    obtain ⟨M, ⟨i⟩⟩ := selectedV713Essential A B Z
    exact ⟨M, ⟨(selectedV721Include A B).mapIso i ≪≫ j⟩⟩

/-- The H test comes from the hom functor of the path pseudofunctor. -/
theorem physicalHigher (P Q : SelectedV717Vertex a b) :
    (selectedV717Comparison a b).mapFunctor P Q ⋙ selectedV721Include P.val Q.val =
      selectedV722Comparison P.val Q.val := by
  rw [selectedV717Local]
  rfl

/-- Any site, any presentation marks, genuine C60 coherent values. -/
def physicalRepresentation (T : GrothendieckTopology Cᵒᵖ) :
    (preserving W.Q (selectedV722Comparison A B)
      (sheafTest T (SelectedV721Object A B))).FullSubcategory ≌
    (admissible W (zeroFibre A B) (sheafTest T (SelectedV721Object A B))).FullSubcategory :=
  relativeRepresentation W W.Q (selectedV722Comparison A B) (zeroFibre A B)
    (sheafTest T (SelectedV721Object A B)) (physicalFF A B) (physicalImage A B)

/-- Explicit essential-image decision, including simultaneous transport of
all arrows of an arbitrary context category. -/
theorem physicalFactor (F : C ⥤ SelectedV721Object A B) :
    (∃ K : W.Localization ⥤ SelectedV688Space selectedV688GlobalH A B,
      Nonempty ((W.Q ⋙ K) ⋙ selectedV722Comparison A B ≅ F)) ↔
    W.IsInvertedBy F ∧ ∀ c, selectedV720Zero A B (F.obj c).family (F.obj c).glue :=
  restrictionImage W W.Q (selectedV722Comparison A B) (physicalFF A B)
    (zeroFibre A B) (physicalImage A B) F

/-- At a positive comparison, even a map from a global section does not
admit promotion to a comparison isomorphism. -/
theorem positiveOutside :
    ∃ T : SelectedV688Vertex 0 0, ∃ Y : SelectedV721Object T T,
      (∃ (s t : Site) (h : s ≤ t) (q : SelectedV623Over t) (e : Edge),
        selectedV720Weight T T Y.family Y.glue h q e = 1) ∧
      (∃ M, Nonempty ((selectedV722Comparison T T).obj M ⟶ Y)) ∧
      ¬ ∃ M, Nonempty ((selectedV722Comparison T T).obj M ≅ Y) := by
  obtain ⟨T, _, Y, w, m, n⟩ := selectedV722Closed
  refine ⟨T, Y, w, m, ?_⟩
  intro h
  obtain ⟨V, ⟨r⟩⟩ := (selectedV720Frame T T Y.family Y.glue).mp ((physicalImage T T Y).mp h)
  exact (n V).false r

/-- The independent physical site localization can itself serve as the source. -/
def physicalSiteRepresentation (T : GrothendieckTopology Siteᵒᵖ) :
    (preserving siteLocalizationQ (selectedV722Comparison A B)
      (sheafTest T (SelectedV721Object A B))).FullSubcategory ≌
    (admissible (⊤ : MorphismProperty Site) (zeroFibre A B)
      (sheafTest T (SelectedV721Object A B))).FullSubcategory := by
  letI := siteLocalization_universal
  exact relativeRepresentation (⊤ : MorphismProperty Site) siteLocalizationQ
    (selectedV722Comparison A B) (zeroFibre A B) (sheafTest T (SelectedV721Object A B))
    (physicalFF A B) (physicalImage A B)

end PhysicalFibres

/-- A cover with a nonconstant locally compatible two-colouring excludes
restriction of all functors along every proposed unit, even up to iso. -/
theorem colouredObstruction (A : RefinementAtlas C) (c : C)
    (colour : A.Index c → Bool)
    (compat : ∀ i j (z : C), (A.chart c i ⟶ z) → (A.chart c j ⟶ z) → colour i = colour j)
    (i j : A.Index c) (diff : colour i ≠ colour j) (L : C ⥤ D) :
    ¬ sheafTest A.generatedTopology (Type 0) (L ⋙ (Functor.const D).obj Bool) := by
  intro h
  let P := (opOpEquivalence C).functor ⋙ L ⋙ (Functor.const D).obj Bool
  have hp : Presheaf.IsSheaf A.generatedTopology P := h
  have hs : Presieve.IsSheafFor P (A.presieveAt (op c)) :=
    (Presieve.isSheafFor_iff_generate (P := P) _).mpr
      (hp.isSheafFor _ (A.generate_presieveAt_mem_generatedTopology (op c)))
  rw [RefinementAtlas.presieveAt, Presieve.isSheafFor_arrows_iff] at hs
  obtain ⟨x, hx, _⟩ := hs (fun k => colour k)
    (fun r s z f g _ => compat r s (unop z) f.unop g.unop)
  exact diff ((hx i).symm.trans (hx j))

/-- A declared test atlas on the physical site. At each edge its two
incident polygons cover. At all other sites both charts are identities. -/
def faceAtlas : RefinementAtlas Site where
  Index _ := Bool
  chart s k := match s with
    | .edge e => .face (faceAt e k)
    | t => t
  toChart s k := by
    cases s with
    | vertex d => exact 𝟙 _
    | face p => exact 𝟙 _
    | edge e => exact homOfLE (show Site.edge e ≤ Site.face (faceAt e k) from each_edge_on_faces e k)

theorem faceMaximal {p : Polygon} {z : Site} (f : Site.face p ⟶ z) :
    z = Site.face p := by
  have h : incidence (Site.face p) z := leOfHom f
  cases z with
  | vertex d => exact False.elim h
  | edge e => exact False.elim h
  | face q => exact congrArg Site.face (show p = q from h).symm

theorem physicalConstantFails (L : Site ⥤ D) :
    ¬ sheafTest faceAtlas.generatedTopology (Type 0) (L ⋙ (Functor.const D).obj Bool) := by
  let a : AroundEdge := ⟨.north, .s0⟩
  refine colouredObstruction faceAtlas (.edge (.around a)) (fun k => k) ?_ false true
    (by decide) L
  intro i j z f g
  have p := faceMaximal (p := faceAt (.around a) i) f
  have q := faceMaximal (p := faceAt (.around a) j) g
  have eq := p.symm.trans q
  cases i <;> cases j <;> first | rfl | cases eq

/-- No carrier D and unit L can represent these raw sheaves by ALL
Type-valued functors. The conclusion allows a natural isomorphism of the
underlying restriction functor and arbitrary additional admissibility tests. -/
theorem physicalNoGo (L : Site ⥤ D) (P : ObjectProperty (Site ⥤ Type 0))
    (requiresJ : ∀ F, P F → sheafTest faceAtlas.generatedTopology (Type 0) F) :
    ¬ ∃ e : (D ⥤ Type 0) ≌ P.FullSubcategory,
      Nonempty (e.functor ⋙ P.ι ≅ (whiskeringLeft Site D (Type 0)).obj L) := by
  rintro ⟨e, ⟨i⟩⟩
  let K := (Functor.const D).obj Bool
  exact physicalConstantFails L ((sheafTest faceAtlas.generatedTopology (Type 0)).prop_of_iso
    (i.app K) (requiresJ _ (e.functor.obj K).property))

/-- In any target, two monic restriction legs in different colour classes
force the value at the root to be subterminal. -/
theorem colouredSubterminal (A : RefinementAtlas C) (c : C)
    (colour : A.Index c → Bool)
    (compat : ∀ i j (z : C), (A.chart c i ⟶ z) → (A.chart c j ⟶ z) → colour i = colour j)
    (i j : A.Index c) (diff : colour i ≠ colour j)
    (F : C ⥤ E) (h : sheafTest A.generatedTopology E F)
    [Mono (F.map (A.toChart c i))] [Mono (F.map (A.toChart c j))] :
    IsSubterminal (F.obj c) := by
  intro Z x y
  let b (k : A.Index c) : Z ⟶ F.obj c := if colour k = colour i then x else y
  have hp : Presheaf.IsSheaf A.generatedTopology ((opOpEquivalence C).functor ⋙ F) := h
  obtain ⟨t, ht, _⟩ := hp.existsUnique_amalgamation_ofArrows
    (S := op c) (I := A.Index c) (X := fun k => op (A.chart c k)) (fun k => (A.toChart c k).op)
    (A.generate_presieveAt_mem_generatedTopology (op c))
    (fun k => b k ≫ F.map (A.toChart c k)) (by
      intro U r s f g w
      have hw : A.toChart c r ≫ f.unop = A.toChart c s ≫ g.unop := by
        simpa using congrArg Quiver.Hom.unop w
      have hb : b r = b s := by unfold b; rw [compat r s (unop U) f.unop g.unop]
      change (b r ≫ F.map (A.toChart c r)) ≫ F.map f.unop =
        (b s ≫ F.map (A.toChart c s)) ≫ F.map g.unop
      rw [Category.assoc, Category.assoc, ← F.map_comp, ← F.map_comp, hw, hb])
  have h1 : t = b i := (cancel_mono (F.map (A.toChart c i))).mp (ht i)
  have h2 : t = b j := (cancel_mono (F.map (A.toChart c j))).mp (ht j)
  simpa [b, Ne.symm diff] using h1.symm.trans h2

/-- All 182 sites, via the same connectivity argument as path shape descent. -/
theorem physicalCollapse (F : Site ⥤ E)
    (hw : (⊤ : MorphismProperty Site).IsInvertedBy F)
    (hj : sheafTest faceAtlas.generatedTopology E F) (s : Site) :
    IsSubterminal (F.obj s) := by
  let a : AroundEdge := ⟨.north, .s0⟩
  let e := Site.edge (.around a)
  letI : IsIso (F.map (faceAtlas.toChart e false)) := hw _ trivial
  letI : IsIso (F.map (faceAtlas.toChart e true)) := hw _ trivial
  have root : IsSubterminal (F.obj e) := by
    refine colouredSubterminal faceAtlas e (fun k => k) ?_ false true (by decide) F hj
    intro i j z f g
    have p := faceMaximal (p := faceAt (.around a) i) f
    have q := faceMaximal (p := faceAt (.around a) j) g
    have eq := p.symm.trans q
    cases i <;> cases j <;> first | rfl | cases eq
  let L : Site → Prop := fun t => IsSubterminal (F.obj t)
  have step : ∀ t u : Site, t ≤ u → L t = L u := by
    intro t u h
    let f := F.map (homOfLE h)
    letI : IsIso f := hw (homOfLE h) trivial
    apply propext
    constructor
    · intro p Z x y
      exact (cancel_mono (CategoryTheory.inv f)).mp (p _ _)
    · intro p Z x y
      exact (cancel_mono f).mp (p _ _)
  exact (KUOS.Architecture.QiC60SharedEdgeV707.selectedV707Constant L step e s).mp root

/-- Subterminal values and descent for the corresponding constants suffice,
including in the presence of empty covering sieves. -/
theorem subterminalDescent (T : GrothendieckTopology Cᵒᵖ) (F : C ⥤ E)
    (hw : (⊤ : MorphismProperty C).IsInvertedBy F)
    (hs : ∀ c, IsSubterminal (F.obj c))
    (hc : ∀ c, sheafTest T E ((Functor.const C).obj (F.obj c))) : sheafTest T E F := by
  intro Z c S hS x _
  let P := (opOpEquivalence C).functor ⋙ (Functor.const C).obj (F.obj c.unop)
  have hp : Presieve.IsSheafFor (P ⋙ coyoneda.obj (op Z)) S.arrows :=
    hc c.unop Z S hS
  let y : Presieve.FamilyOfElements (P ⋙ coyoneda.obj (op Z)) S.arrows := by
    intro u f hf
    letI : IsIso (F.map f.unop) := hw f.unop trivial
    exact (x f hf : Z ⟶ F.obj (unop u)) ≫ CategoryTheory.inv (F.map f.unop)
  obtain ⟨t, _, _⟩ := hp y (by
    intro _ _ _ _ _ _ _ _ _ _
    exact hs c.unop _ _)
  refine ⟨t, ?_, ?_⟩
  · intro u _ _
    exact hs u.unop _ _
  · intro _ _
    exact hs c.unop _ _

/-- For this physical site and W = top, testing every localized diagram
is equivalent to testing constants. No assumptions on the size of X. -/
theorem physicalConstantCriterion (L : Site ⥤ D)
    (hw : (⊤ : MorphismProperty Site).IsInvertedBy L) :
    (∀ K : D ⥤ X, sheafTest faceAtlas.generatedTopology E ((L ⋙ K) ⋙ R)) ↔
      ∀ x : X, sheafTest faceAtlas.generatedTopology E ((Functor.const Site).obj (R.obj x)) := by
  constructor
  · intro h x
    let K := (Functor.const D).obj x
    let i : ((L ⋙ K) ⋙ R) ≅ (Functor.const Site).obj (R.obj x) :=
      NatIso.ofComponents (fun _ => Iso.refl _) (by
        intro c d f
        change R.map (𝟙 x) ≫ 𝟙 _ = 𝟙 _ ≫ 𝟙 _
        rw [R.map_id])
    exact (sheafTest faceAtlas.generatedTopology E).prop_of_iso i (h K)
  · intro h K
    let F := (L ⋙ K) ⋙ R
    have w : (⊤ : MorphismProperty Site).IsInvertedBy F :=
      MorphismProperty.IsInvertedBy.of_comp _ L hw (K ⋙ R)
    refine subterminalDescent _ F w ?_ (fun c => h (K.obj (L.obj c)))
    intro c
    let U := (Functor.const Site).obj (F.obj c)
    have hu : (⊤ : MorphismProperty Site).IsInvertedBy U := by
      intro i j f _
      change IsIso (𝟙 (F.obj c))
      infer_instance
    exact physicalCollapse U hu (h (K.obj (L.obj c))) c

#print axioms imageEquivalence
#print axioms liftDiagram
#print axioms restrictRealize
#print axioms restrictionFullyFaithful
#print axioms restrictionImage
#print axioms restrictionUnique
#print axioms factorUniqueIso
#print axioms admissible
#print axioms preserving
#print axioms relativeRepresentation
#print axioms unrestrictedCriterion
#print axioms sheafTest
#print axioms sheafTestClosed
#print axioms zeroFibre
#print axioms physicalFF
#print axioms physicalImage
#print axioms physicalHigher
#print axioms physicalRepresentation
#print axioms physicalFactor
#print axioms positiveOutside
#print axioms physicalSiteRepresentation
#print axioms colouredObstruction
#print axioms faceAtlas
#print axioms faceMaximal
#print axioms physicalConstantFails
#print axioms physicalNoGo
#print axioms colouredSubterminal
#print axioms physicalCollapse
#print axioms subterminalDescent
#print axioms physicalConstantCriterion
end
end KUOS.Architecture.DependentOriginationEtaV1
