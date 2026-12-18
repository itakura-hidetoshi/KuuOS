import KUOS.DependentOriginationPointwiseComparisonCoherentEquivalenceV5_34
import Kuu.F112.Localization
import KUOS.DependentOriginationExactUniversalAmbientStrongTransCoherentExtensionV5_08
import KUOS.DependentOriginationExactLiftabilityCriterionV5_18
import KUOS.DependentOriginationGeneratedFactorizationV2_68

/-!
# Generated holonomy and the existence of higher localization factorizations
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

We keep the v2.68 syntax of derivations. Only the localized source is locally
discrete. In particular we never postulate that two parallel transformations
between fibre functors are equal. The chosen right adjoints on the raw side
need not come from the proposed factorization.
-/
namespace KUOS.Architecture.DependentOriginationEtaV3
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
open KUOS.DependentOriginationFreePathEvaluatorV2_57
open KUOS.DependentOriginationQuotientRelationIsoExistenceV2_58
open KUOS.DependentOriginationGeneratedLocalizationHolonomyV2_68
open KUOS.DependentOriginationGeneratedFactorizationV2_68
open KUOS.DependentOriginationExactUniversalAmbientStrongTransWRelationCompatibilityV5_05
open KUOS.DependentOriginationExactUniversalAmbientStrongTransGeneratedRelationV5_06
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

section SquareCalculus
universe uL vL uF vF
variable {L : Type uL} [Category.{vL} L]
  (S : Pseudofunctor (LocallyDiscrete L) Cat.{vF,uF})
  {x y z : LocallyDiscrete L} {X Y Z : Cat.{vF,uF}}
  {a : S.obj x ⟶ X} {b : S.obj y ⟶ Y} {c : S.obj z ⟶ Z}

/-- The top edge can be transported by equality in the localization.
On the raw side we keep the actual evaluated 2-isomorphism. -/
def aligned {f g : x ⟶ y} {p q : X ⟶ Y}
    (s : S.map f ≫ b ≅ a ≫ p) (t : S.map g ≫ b ≅ a ≫ q) (i : p ≅ q) : Prop :=
  ∃ h : f = g, eqToHom (congrArg (fun k => S.map k ≫ b) h) ≫ t.hom =
    s.hom ≫ a ◁ i.hom

theorem alignedOfCell {f g : x ⟶ y} {p q : X ⟶ Y}
    (s : S.map f ≫ b ≅ a ≫ p) (t : S.map g ≫ b ≅ a ≫ q) (i : p ≅ q)
    (e : f ≅ g) (h : S.map₂ e.hom ▷ b ≫ t.hom = s.hom ≫ a ◁ i.hom) :
    aligned S s t i := by
  obtain rfl := obj_ext_of_isDiscrete e.hom
  have he : e.hom = 𝟙 f := Subsingleton.elim _ _
  refine ⟨rfl, ?_⟩
  simpa only [he, S.map₂_id, id_whiskerRight, eqToHom_refl] using h

theorem alignedRefl {f : x ⟶ y} {p : X ⟶ Y}
    (s : S.map f ≫ b ≅ a ≫ p) : aligned S s s (Iso.refl p) := by
  exact ⟨rfl, by simp⟩

theorem alignedSymm {f g : x ⟶ y} {p q : X ⟶ Y}
    {s : S.map f ≫ b ≅ a ≫ p} {t : S.map g ≫ b ≅ a ≫ q} {i : p ≅ q}
    (h : aligned S s t i) : aligned S t s i.symm := by
  obtain ⟨rfl,h⟩ := h
  simp only [eqToHom_refl, Category.id_comp] at h
  refine ⟨rfl, ?_⟩
  simp only [eqToHom_refl, Category.id_comp, Iso.symm_hom, h, Category.assoc,
    ← whiskerLeft_comp, Iso.hom_inv_id, whiskerLeft_id, Category.comp_id]

theorem alignedTrans {f g k : x ⟶ y} {p q r : X ⟶ Y}
    {s : S.map f ≫ b ≅ a ≫ p} {t : S.map g ≫ b ≅ a ≫ q}
    {u : S.map k ≫ b ≅ a ≫ r} {i : p ≅ q} {j : q ≅ r}
    (h : aligned S s t i) (h' : aligned S t u j) : aligned S s u (i ≪≫ j) := by
  obtain ⟨rfl,h⟩ := h
  obtain ⟨rfl,h'⟩ := h'
  simp only [eqToHom_refl, Category.id_comp] at h h'
  exact ⟨rfl, by rw [eqToHom_refl, Category.id_comp, h', h, Iso.trans_hom,
    whiskerLeft_comp, Category.assoc]⟩

/-- Pasting on the left. Both endpoint transports are retained. -/
theorem alignedLeft {f : x ⟶ y} {g g' : y ⟶ z}
    {p : X ⟶ Y} {q q' : Y ⟶ Z} {r r' : X ⟶ Z}
    (s : S.map f ≫ b ≅ a ≫ p)
    {t : S.map g ≫ c ≅ b ≫ q} {t' : S.map g' ≫ c ≅ b ≫ q'}
    (u : S.map (f ≫ g) ≫ c ≅ a ≫ r) (u' : S.map (f ≫ g') ≫ c ≅ a ≫ r')
    {i : q ≅ q'} (h : aligned S t t' i)
    (e : r = p ≫ q) (e' : r' = p ≫ q')
    (hu : u.hom ≫ a ◁ eqToHom e =
      (S.mapComp f g).hom ▷ c ≫ S.map f ◁ t.hom ≫ s.hom ▷ q)
    (hu' : u'.hom ≫ a ◁ eqToHom e' =
      (S.mapComp f g').hom ▷ c ≫ S.map f ◁ t'.hom ≫ s.hom ▷ q') :
    aligned S u u' (eqToIso e ≪≫ whiskerLeftIso p i ≪≫ (eqToIso e').symm) := by
  obtain ⟨rfl,h⟩ := h
  subst r r'
  simp only [eqToHom_refl, Category.id_comp, whiskerLeft_id, Category.comp_id] at h hu hu'
  refine ⟨rfl, ?_⟩
  have ex : S.map f ◁ b ◁ i.hom ≫ s.hom ▷ q' =
      s.hom ▷ q ≫ a ◁ p ◁ i.hom :=
    whisker_exchange s.hom i.hom
  simp only [eqToHom_refl, Category.id_comp, Iso.trans_hom, eqToIso.hom, Iso.symm_hom,
    eqToIso.inv, Category.comp_id, whiskerLeftIso_hom, hu, hu', h,
    whiskerLeft_comp, Category.assoc, ex]

/-- Pasting on the right. The middle interchange is a genuine Cat square. -/
theorem alignedRight {f f' : x ⟶ y} {g : y ⟶ z}
    {p p' : X ⟶ Y} {q : Y ⟶ Z} {r r' : X ⟶ Z}
    {s : S.map f ≫ b ≅ a ≫ p} {s' : S.map f' ≫ b ≅ a ≫ p'}
    (t : S.map g ≫ c ≅ b ≫ q)
    (u : S.map (f ≫ g) ≫ c ≅ a ≫ r) (u' : S.map (f' ≫ g) ≫ c ≅ a ≫ r')
    {i : p ≅ p'} (h : aligned S s s' i)
    (e : r = p ≫ q) (e' : r' = p' ≫ q)
    (hu : u.hom ≫ a ◁ eqToHom e =
      (S.mapComp f g).hom ▷ c ≫ S.map f ◁ t.hom ≫ s.hom ▷ q)
    (hu' : u'.hom ≫ a ◁ eqToHom e' =
      (S.mapComp f' g).hom ▷ c ≫ S.map f' ◁ t.hom ≫ s'.hom ▷ q) :
    aligned S u u' (eqToIso e ≪≫ whiskerRightIso i q ≪≫ (eqToIso e').symm) := by
  obtain ⟨rfl,h⟩ := h
  subst r r'
  simp only [eqToHom_refl, Category.id_comp, whiskerLeft_id, Category.comp_id] at h hu hu'
  have ex : (a ◁ i.hom) ▷ q = a ◁ (i.hom ▷ q) := rfl
  refine ⟨rfl, ?_⟩
  simp only [eqToHom_refl, Category.id_comp, Iso.trans_hom, eqToIso.hom, Iso.symm_hom,
    eqToIso.inv, Category.comp_id, whiskerRightIso_hom, hu, hu', h,
    comp_whiskerRight, Category.assoc, ex]

theorem alignedLoop {f : x ⟶ y} {p : X ⟶ Y}
    {s : S.map f ≫ b ≅ a ≫ p} {i : p ≅ p}
    (ha : a.toFunctor.IsEquivalence) (h : aligned S s s i) :
    i = Iso.refl p := by
  obtain ⟨e,h⟩ := h
  have hi : a ◁ i.hom = 𝟙 (a ≫ p) := by
    apply (cancel_epi s.hom).mp
    simpa only [eqToHom_refl, Category.id_comp, Category.comp_id] using h.symm
  apply Iso.ext
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext y
  let x := a.toFunctor.objPreimage y
  let u := a.toFunctor.objObjPreimageIso y
  have hi' : i.hom.toNatTrans.app (a.toFunctor.obj x) = 𝟙 _ :=
    congrArg (fun z => z.toNatTrans.app x) hi
  have hnat := i.hom.toNatTrans.naturality u.hom
  rw [hi', Category.id_comp] at hnat
  exact (cancel_epi (p.toFunctor.map u.hom)).mp
    (hnat.trans (Category.comp_id _).symm)
end SquareCalculus


section WordExtension

open CategoryTheory CategoryTheory.Bicategory
open scoped CategoryTheory.Bicategory

universe wu wv wuH wvH
variable {V : Type wu} [Quiver.{wv} V]
variable (P : Pseudofunctor (LocallyDiscrete (Paths V)) Cat.{wvH,wuH})
  (E : Paths V ⥤ Cat.{wvH,wuH}) (a : ∀ X : Paths V, P.obj (.mk X) ⟶ E.obj X)

/-- In the strict target Cat the two unitors are definitionally identities.
Abstract the target arrow before eliminating the equality. -/
def wordUnit (X : Paths V) {u : E.obj X ⟶ E.obj X} (h : u = 𝟙 (E.obj X)) :
    P.map (𝟙 (.mk X : LocallyDiscrete (Paths V))) ≫ a X ≅ a X ≫ u := by
  subst u
  exact whiskerRightIso (P.mapId (.mk X)) (a X)

/-- Paste two invertible naturality squares over concatenated words. -/
def wordMul {X Y Z : Paths V} (p : X ⟶ Y) (q : Y ⟶ Z)
    {u : E.obj X ⟶ E.obj Y} {v : E.obj Y ⟶ E.obj Z} {t : E.obj X ⟶ E.obj Z}
    (h : t = u ≫ v)
    (s : P.map p.toLoc ≫ a Y ≅ a X ≫ u)
    (r : P.map q.toLoc ≫ a Z ≅ a Y ≫ v) :
    P.map (p ≫ q).toLoc ≫ a Z ≅ a X ≫ t := by
  subst t
  exact whiskerRightIso (P.mapComp p.toLoc q.toLoc) (a Z) ≪≫
    whiskerLeftIso (P.map p.toLoc) r ≪≫ whiskerRightIso s v

theorem wordUnit_hom (X : Paths V) {u : E.obj X ⟶ E.obj X} (h : u = 𝟙 (E.obj X)) :
    (wordUnit P E a X h).hom ≫ a X ◁ eqToHom h = (P.mapId (.mk X)).hom ▷ a X := by
  subst u
  rewrite [eqToHom_refl, whiskerLeft_id]
  exact Category.comp_id (wordUnit P E a X rfl).hom

theorem wordMul_hom {X Y Z : Paths V} (p : X ⟶ Y) (q : Y ⟶ Z)
    {u : E.obj X ⟶ E.obj Y} {v : E.obj Y ⟶ E.obj Z} {t : E.obj X ⟶ E.obj Z}
    (h : t = u ≫ v)
    (s : P.map p.toLoc ≫ a Y ≅ a X ≫ u) (r : P.map q.toLoc ≫ a Z ≅ a Y ≫ v) :
    (wordMul P E a p q h s r).hom ≫ a X ◁ eqToHom h =
      (P.mapComp p.toLoc q.toLoc).hom ▷ a Z ≫ P.map p.toLoc ◁ r.hom ≫ s.hom ▷ v := by
  subst t
  rewrite [eqToHom_refl, whiskerLeft_id, Category.comp_id]
  rfl

theorem wordMul_right {X Y : Paths V} (p : X ⟶ Y)
    {u : E.obj X ⟶ E.obj Y} {i : E.obj Y ⟶ E.obj Y} (hi : i = 𝟙 (E.obj Y))
    (hu : u = u ≫ i) (s : P.map p.toLoc ≫ a Y ≅ a X ≫ u) :
    wordMul P E a p (𝟙 Y) hu s (wordUnit P E a Y hi) = s := by
  subst i
  apply Iso.ext
  have hρ : (ρ_ p.toLoc).hom = 𝟙 p.toLoc := Subsingleton.elim _ _
  have hP : (P.mapComp p.toLoc (𝟙 (.mk Y : LocallyDiscrete (Paths V)))).hom = P.map p.toLoc ◁ (P.mapId (.mk Y)).inv := by
    rewrite [P.mapComp_id_right_hom, hρ]
    let d := P.map p.toLoc ◁ (P.mapId (.mk Y)).inv
    change P.map₂ (𝟙 p.toLoc) ≫ 𝟙 _ ≫ d = d
    rewrite [P.map₂_id]
    exact (Category.id_comp (𝟙 _ ≫ d)).trans (Category.id_comp d)
  change (P.mapComp p.toLoc (𝟙 (.mk Y : LocallyDiscrete (Paths V)))).hom ▷ a Y ≫
    P.map p.toLoc ◁ ((P.mapId (.mk Y)).hom ▷ a Y) ≫ s.hom = s.hom
  rw [hP]
  change P.map p.toLoc ◁ ((P.mapId (.mk Y)).inv ▷ a Y) ≫
    P.map p.toLoc ◁ ((P.mapId (.mk Y)).hom ▷ a Y) ≫ s.hom = s.hom
  exact Iso.inv_hom_id_assoc
    (whiskerLeftIso (P.map p.toLoc) (whiskerRightIso (P.mapId (.mk Y)) (a Y))) s.hom

theorem wordMul_left {X Y : V} (f : X ⟶ Y)
    {u : E.obj X ⟶ E.obj Y} {i : E.obj X ⟶ E.obj X} (hi : i = 𝟙 (E.obj X))
    (hu : u = i ≫ u) (s : P.map ((Paths.of V).map f).toLoc ≫ a Y ≅ a X ≫ u) :
    wordMul P E a (𝟙 ((Paths.of V).obj X)) ((Paths.of V).map f) hu
      (wordUnit P E a X hi) s = s := by
  subst i
  apply Iso.ext
  let k := ((Paths.of V).map f).toLoc
  have hleft : (λ_ k).hom = 𝟙 k := Subsingleton.elim _ _
  have hP : (P.mapComp (𝟙 (.mk X : LocallyDiscrete (Paths V))) k).hom = (P.mapId (.mk X)).inv ▷ P.map k := by
    rewrite [P.mapComp_id_left_hom, hleft]
    let d := (P.mapId (.mk X)).inv ▷ P.map k
    change P.map₂ (𝟙 k) ≫ 𝟙 _ ≫ d = d
    rewrite [P.map₂_id]
    exact (Category.id_comp (𝟙 _ ≫ d)).trans (Category.id_comp d)
  change (P.mapComp (𝟙 (.mk X : LocallyDiscrete (Paths V))) k).hom ▷ a Y ≫
    P.map (𝟙 (.mk X : LocallyDiscrete (Paths V))) ◁ s.hom ≫ (P.mapId (.mk X)).hom ▷ (a X ≫ u) = s.hom
  rw [hP]
  change (P.mapId (.mk X)).inv ▷ (P.map k ≫ a Y) ≫
    P.map (𝟙 (.mk X : LocallyDiscrete (Paths V))) ◁ s.hom ≫ (P.mapId (.mk X)).hom ▷ (a X ≫ u) = s.hom
  rewrite [← whisker_exchange_assoc (P.mapId (.mk X)).inv s.hom,
    ← comp_whiskerRight, Iso.inv_hom_id, id_whiskerRight]
  exact Category.comp_id (𝟙 (P.obj (.mk X)) ◁ s.hom)

/-- Concatenating a last edge is definitionally associative in the path
category. The target comparison is outside the free category, so eliminate
its three endpoint equalities before applying the compositor pentagon. -/
theorem wordMul_assoc {X Y : Paths V} {Z T : V}
    (p : X ⟶ Y) (q : Y ⟶ (Paths.of V).obj Z) (f : Z ⟶ T)
    {u : E.obj X ⟶ E.obj Y} {v : E.obj Y ⟶ E.obj Z} {w : E.obj Z ⟶ E.obj T}
    {d : E.obj X ⟶ E.obj Z} {b : E.obj Y ⟶ E.obj T} {t : E.obj X ⟶ E.obj T}
    (hd : d = u ≫ v) (hb : b = v ≫ w) (ht : t = d ≫ w) (ht' : t = u ≫ b)
    (s : P.map p.toLoc ≫ a Y ≅ a X ≫ u) (r : P.map q.toLoc ≫ a Z ≅ a Y ≫ v)
    (l : P.map ((Paths.of V).map f).toLoc ≫ a T ≅ a Z ≫ w) :
    wordMul P E a (p ≫ q) ((Paths.of V).map f) ht (wordMul P E a p q hd s r) l =
    wordMul P E a p (q ≫ (Paths.of V).map f) ht' s
      (wordMul P E a q ((Paths.of V).map f) hb r l) := by
  subst d
  subst b
  subst t
  apply Iso.ext
  let k := ((Paths.of V).map f).toLoc
  have hα : (α_ p.toLoc q.toLoc k).hom = 𝟙 ((p.toLoc ≫ q.toLoc) ≫ k) :=
    Subsingleton.elim _ _
  have hP :
      (P.mapComp (p.toLoc ≫ q.toLoc) k).hom ≫
        (P.mapComp p.toLoc q.toLoc).hom ▷ P.map k =
      (P.mapComp p.toLoc (q.toLoc ≫ k)).hom ≫
        P.map p.toLoc ◁ (P.mapComp q.toLoc k).hom := by
    have h := P.mapComp_assoc_left_hom p.toLoc q.toLoc k
    rw [hα, P.map₂_id, Category.id_comp] at h
    exact h.trans (congrArg (fun z => (P.mapComp p.toLoc (q.toLoc ≫ k)).hom ≫ z)
      (Category.comp_id (P.map p.toLoc ◁ (P.mapComp q.toLoc k).hom)))
  change (P.mapComp (p.toLoc ≫ q.toLoc) k).hom ▷ a T ≫
      P.map (p.toLoc ≫ q.toLoc) ◁ l.hom ≫
      ((P.mapComp p.toLoc q.toLoc).hom ▷ a Z ≫ P.map p.toLoc ◁ r.hom ≫ s.hom ▷ v) ▷ w =
    (P.mapComp p.toLoc (q.toLoc ≫ k)).hom ▷ a T ≫
      P.map p.toLoc ◁ ((P.mapComp q.toLoc k).hom ▷ a T ≫
        P.map q.toLoc ◁ l.hom ≫ r.hom ▷ w) ≫ s.hom ▷ (v ≫ w)
  rw [comp_whiskerRight, comp_whiskerRight, whiskerLeft_comp, whiskerLeft_comp]
  change (P.mapComp (p.toLoc ≫ q.toLoc) k).hom ▷ a T ≫
      P.map (p.toLoc ≫ q.toLoc) ◁ l.hom ≫
      (P.mapComp p.toLoc q.toLoc).hom ▷ (a Z ≫ w) ≫
      (P.map p.toLoc ◁ r.hom) ▷ w ≫ (s.hom ▷ v) ▷ w = _
  rw [whisker_exchange_assoc (P.mapComp p.toLoc q.toLoc).hom l.hom]
  change (P.mapComp (p.toLoc ≫ q.toLoc) k).hom ▷ a T ≫
      ((P.mapComp p.toLoc q.toLoc).hom ▷ P.map k) ▷ a T ≫
      (P.map p.toLoc ≫ P.map q.toLoc) ◁ l.hom ≫
      (P.map p.toLoc ◁ r.hom) ▷ w ≫ (s.hom ▷ v) ▷ w = _
  rw [← comp_whiskerRight_assoc, hP, comp_whiskerRight_assoc]
  let c1 := P.map p.toLoc ◁ ((P.mapComp q.toLoc k).hom ▷ a T)
  let c2 := P.map p.toLoc ◁ (P.map q.toLoc ◁ l.hom)
  let c3 := P.map p.toLoc ◁ (r.hom ▷ w)
  let c4 := s.hom ▷ (v ≫ w)
  exact congrArg (fun z => (P.mapComp p.toLoc (q.toLoc ≫ k)).hom ▷ a T ≫ z)
    ((Category.assoc c1 (c2 ≫ c3) c4).trans
      (congrArg (fun z => c1 ≫ z) (Category.assoc c2 c3 c4))).symm

variable (edge : ∀ {X Y : V} (f : X ⟶ Y),
    P.map ((Paths.of V).map f).toLoc ≫ a Y ≅ a X ≫ E.map ((Paths.of V).map f))

/-- Extend prescribed squares on the generating edges to all paths. -/
def wordSquare {X Y : Paths V} (p : X ⟶ Y) :
    P.map p.toLoc ≫ a Y ≅ a X ≫ E.map p :=
  @Quiver.Path.rec V _ X
    (fun Y r => P.map (Quiver.Hom.toLoc (C := Paths V) (a := X) (b := Y) r) ≫ a Y ≅
      a X ≫ E.map (X := X) (Y := Y) r)
    (wordUnit P E a X (E.map_id X))
    (fun {Y Z} pfx e ih => wordMul P E a (X := X) (Y := Y) (Z := Z) pfx ((Paths.of V).map e)
      (E.map_comp (X := X) (Y := Y) (Z := Z) pfx ((Paths.of V).map e)) ih (edge e))
    Y p

theorem wordSquare_edge {X Y : V} (f : X ⟶ Y) :
    wordSquare P E a @edge ((Paths.of V).map f) = edge f :=
  wordMul_left P E a f (E.map_id X)
    (E.map_comp (𝟙 ((Paths.of V).obj X)) ((Paths.of V).map f)) (edge f)

theorem wordSquare_nil (X : Paths V) :
    (wordSquare P E a @edge (𝟙 X)).hom ≫ a X ◁ eqToHom (E.map_id X) =
      (P.mapId (.mk X)).hom ▷ a X :=
  wordUnit_hom P E a X (E.map_id X)

theorem wordSquare_mul {X Y Z : Paths V} (p : X ⟶ Y) (q : Y ⟶ Z) :
    wordMul P E a p q (E.map_comp p q) (wordSquare P E a @edge p)
      (wordSquare P E a @edge q) = wordSquare P E a @edge (p ≫ q) := by
  let H : ∀ {T : Paths V}, (Y ⟶ T) → Prop :=
    fun {T} r => wordMul P E a p r (E.map_comp p r) (wordSquare P E a @edge p)
      (wordSquare P E a @edge r) = wordSquare P E a @edge (p ≫ r)
  change H q
  apply Paths.induction_fixed_source H
  · exact wordMul_right P E a p (E.map_id Y) (E.map_comp p (𝟙 Y)) (wordSquare P E a @edge p)
  · intro A B r f ih
    have h := wordMul_assoc P E a p r f (E.map_comp p r)
      (E.map_comp r ((Paths.of V).map f))
      (E.map_comp (p ≫ r) ((Paths.of V).map f))
      (E.map_comp p (r ≫ (Paths.of V).map f))
      (wordSquare P E a @edge p) (wordSquare P E a @edge r) (edge f)
    dsimp only [H] at ih
    rw [ih] at h
    exact h.symm

theorem wordSquare_comp {X Y Z : Paths V} (p : X ⟶ Y) (q : Y ⟶ Z) :
    (wordSquare P E a @edge (p ≫ q)).hom ≫ a X ◁ eqToHom (E.map_comp p q) =
      (P.mapComp p.toLoc q.toLoc).hom ▷ a Z ≫
        P.map p.toLoc ◁ (wordSquare P E a @edge q).hom ≫
        (wordSquare P E a @edge p).hom ▷ E.map q := by
  rw [← wordSquare_mul P E a @edge p q]
  exact wordMul_hom P E a p q (E.map_comp p q)
    (wordSquare P E a @edge p) (wordSquare P E a @edge q)

end WordExtension

section Mate
open CategoryTheory
open CategoryTheory.Bicategory
open scoped CategoryTheory.Pseudofunctor.StrongTrans CategoryTheory.Bicategory
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
open KUOS.DependentOriginationQuotientRelationIsoExistenceV2_58
open KUOS.DependentOriginationExactUniversalAmbientStrongTransWRelationCompatibilityV5_05

set_option backward.isDefEq.respectTransparency false
universe iU iV iH iL

section Natural
variable {X Y P Q : Type iH}
  [Category.{iL} X] [Category.{iL} Y] [Category.{iL} P] [Category.{iL} Q]
  {f : X ⥤ Y} {g : Y ⥤ X} {h : P ⥤ Q} {k : Q ⥤ P}
  {a : X ⥤ P} {b : Y ⥤ Q}
  (t : f ⋙ b ≅ a ⋙ h) (v : g ⋙ f ≅ 𝟭 Y) (j : h ⋙ k ≅ 𝟭 P)

/-- The same mate supplies the square on every occurrence of the inverse edge. -/
def inverseMate : g ⋙ a ≅ b ⋙ k :=
  CategoryTheory.Functor.isoWhiskerLeft (g ⋙ a) j.symm ≪≫
    (CategoryTheory.Functor.isoWhiskerLeft g (CategoryTheory.Functor.isoWhiskerRight t.symm k) ≪≫
      CategoryTheory.Functor.isoWhiskerRight v (b ⋙ k))

theorem inverseMate_first (u : f ⋙ g ≅ 𝟭 X)
    (tri : ∀ x, f.map (u.hom.app x) = v.hom.app (f.obj x)) (x : X) :
    (inverseMate t v j).hom.app (f.obj x) ≫ k.map (t.hom.app x) ≫ j.hom.app (a.obj x) =
      a.map (u.hom.app x) := by
  have hn : b.map (f.map (u.hom.app x)) ≫ t.hom.app x =
      t.hom.app (g.obj (f.obj x)) ≫ h.map (a.map (u.hom.app x)) :=
    t.hom.naturality (u.hom.app x)
  have ht : t.inv.app (g.obj (f.obj x)) ≫ b.map (v.hom.app (f.obj x)) ≫ t.hom.app x =
      h.map (a.map (u.hom.app x)) := by
    rw [← tri, hn, ← Category.assoc, t.inv_hom_id_app, Category.id_comp]
  have hm := congrArg (fun z => k.map z) ht
  simp only [k.map_comp] at hm
  have hj : j.inv.app (a.obj (g.obj (f.obj x))) ≫ k.map (h.map (a.map (u.hom.app x))) =
      a.map (u.hom.app x) ≫ j.inv.app (a.obj x) :=
    (j.inv.naturality (a.map (u.hom.app x))).symm
  change (j.inv.app (a.obj (g.obj (f.obj x))) ≫ k.map (t.inv.app (g.obj (f.obj x))) ≫
      k.map (b.map (v.hom.app (f.obj x)))) ≫ k.map (t.hom.app x) ≫ j.hom.app (a.obj x) = _
  rw [Category.assoc, Category.assoc, ← Category.assoc (k.map (b.map _)),
    ← Category.assoc (k.map (t.inv.app _)), hm, ← Category.assoc, hj,
    Category.assoc, j.inv_hom_id_app]
  exact Category.comp_id (a.map (u.hom.app x))

theorem inverseMate_second (d : k ⋙ h ≅ 𝟭 Q)
    (tri : ∀ x, h.map (j.inv.app x) ≫ d.hom.app (h.obj x) = 𝟙 (h.obj x)) (y : Y) :
    t.hom.app (g.obj y) ≫ h.map ((inverseMate t v j).hom.app y) ≫ d.hom.app (b.obj y) =
      b.map (v.hom.app y) := by
  let z := t.inv.app (g.obj y) ≫ b.map (v.hom.app y)
  have hd : h.map (k.map z) ≫ d.hom.app (b.obj y) =
      d.hom.app (h.obj (a.obj (g.obj y))) ≫ z := d.hom.naturality z
  have hs : (inverseMate t v j).hom.app y =
      j.inv.app (a.obj (g.obj y)) ≫ k.map z := by
    exact congrArg (fun r => j.inv.app (a.obj (g.obj y)) ≫ r)
      (k.map_comp (t.inv.app (g.obj y)) (b.map (v.hom.app y))).symm
  rw [hs, h.map_comp, Category.assoc, hd, ← Category.assoc (h.map (j.inv.app _)), tri]
  refine (congrArg (fun r => t.hom.app (g.obj y) ≫ r) (Category.id_comp z)).trans ?_
  dsimp only [z]
  rw [← Category.assoc, t.hom_inv_id_app]
  exact Category.id_comp (b.map (v.hom.app y))

theorem transportedTriangle (F : X ⥤ Y) (D : X ≌ Y) (e : D.functor = F) (x : X) :
    F.map ((show F ⋙ D.inverse ≅ 𝟭 X from by
      rw [← e]; exact D.unitIso.symm).inv.app x) ≫
      (show D.inverse ⋙ F ≅ 𝟭 Y from by
        rw [← e]; exact D.counitIso).hom.app (F.obj x) = 𝟙 (F.obj x) := by
  subst F
  exact D.functor_unitIso_comp x

end Natural

variable {Context : Type iU} [Category.{iV} Context] (W : MorphismProperty Context)

theorem localizedPairTriangle
    (F : HigherLocalizedDescentSystem.{iU, iV, iH, iL} (W := W))
    {X Y : LocalizedContext W} (e : X ≅ Y)
    (x : F.obj (.mk (Opposite.op (Opposite.op X)))) :
    (F.map e.hom.op.op.toLoc).toFunctor.map
      (((F.mapComp e.hom.op.op.toLoc e.inv.op.op.toLoc).inv ≫
        F.map₂ (higherLocalizedIsoHomInvRelation (W := W) e).hom ≫
        (F.mapId _).hom).toNatTrans.app x) =
      ((F.mapComp e.inv.op.op.toLoc e.hom.op.op.toLoc).inv ≫
        F.map₂ (higherLocalizedIsoInvHomRelation (W := W) e).hom ≫
        (F.mapId _).hom).toNatTrans.app ((F.map e.hom.op.op.toLoc).toFunctor.obj x) := by
  apply (cancel_epi ((Cat.Hom.toNatIso
    (F.mapComp e.inv.op.op.toLoc e.hom.op.op.toLoc)).app
    ((F.map e.hom.op.op.toLoc).toFunctor.obj x)).hom).mp
  simp only [Cat.Hom₂.comp_app, CategoryTheory.Functor.map_comp,
    Iso.app_hom, Cat.Hom.toNatIso_hom]
  rw [← Category.assoc _ ((F.mapComp e.inv.op.op.toLoc e.hom.op.op.toLoc).inv.toNatTrans.app _),
    Cat.Hom.hom_inv_id_toNatTrans_app, Category.id_comp]
  simpa only [CategoryTheory.Functor.map_comp, Category.assoc] using
    higherLocalizedPseudofunctor_iso_inv_hom_triangle_hom_app (W := W) F e x

variable (R : RawHigherContextualSystem.{iU, iV, iH, iL} (Context := Context))
  (D : PointwiseWAdjointEquivalenceData (W := W) R)
  (H : HigherLocalizationFactorization (W := W) R)
  {X Y : Context} (w : X ⟶ Y) (hw : W w)

/-- Evaluation of a formal inverse in the same comparison as the forward edge. -/
def inverseSquare :
    H.lift.map (Localization.Construction.wInv w hw).op.op.toLoc ≫
      H.comparison.app (.mk X) ≅
        H.comparison.app (.mk Y) ≫ PointwiseWAdjointEquivalenceData.inverse W D w hw := by
  apply Cat.Hom.isoMk
  exact inverseMate
    (f := (H.lift.map (W.Q.map w).op.op.toLoc).toFunctor)
    (g := (H.lift.map (Localization.Construction.wInv w hw).op.op.toLoc).toFunctor)
    (h := (R.map w.toLoc).toFunctor)
    (k := (PointwiseWAdjointEquivalenceData.inverse W D w hw).toFunctor)
    (a := (H.comparison.app (.mk X)).toFunctor) (b := (H.comparison.app (.mk Y)).toFunctor)
    (Cat.Hom.toNatIso (H.comparison.naturality w.toLoc))
    (Cat.Hom.toNatIso
      ((H.lift.mapComp (Localization.Construction.wInv w hw).op.op.toLoc
        (W.Q.map w).op.op.toLoc).symm ≪≫
        H.lift.map₂Iso (higherLocalizedIsoInvHomRelation (W := W)
          (Localization.Construction.wIso w hw)) ≪≫ H.lift.mapId _))
    (Cat.Hom.toNatIso (forwardInverseIso W R D w hw))

theorem inverseSquare_first :
    H.lift.map (W.Q.map w).op.op.toLoc ◁ (inverseSquare W R D H w hw).hom ≫
      (H.comparison.naturality w.toLoc).hom ▷ PointwiseWAdjointEquivalenceData.inverse W D w hw ≫
      H.comparison.app (.mk X) ◁ (forwardInverseIso W R D w hw).hom =
      ((H.lift.mapComp (W.Q.map w).op.op.toLoc
          (Localization.Construction.wInv w hw).op.op.toLoc).inv ≫
        H.lift.map₂ (higherLocalizedIsoHomInvRelation (W := W)
          (Localization.Construction.wIso w hw)).hom ≫ (H.lift.mapId _).hom) ▷
        H.comparison.app (.mk X) := by
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  exact inverseMate_first
    (f := (H.lift.map (W.Q.map w).op.op.toLoc).toFunctor)
    (g := (H.lift.map (Localization.Construction.wInv w hw).op.op.toLoc).toFunctor)
    (h := (R.map w.toLoc).toFunctor)
    (k := (PointwiseWAdjointEquivalenceData.inverse W D w hw).toFunctor)
    (a := (H.comparison.app (.mk X)).toFunctor) (b := (H.comparison.app (.mk Y)).toFunctor)
    (Cat.Hom.toNatIso (H.comparison.naturality w.toLoc))
    (Cat.Hom.toNatIso
      ((H.lift.mapComp (Localization.Construction.wInv w hw).op.op.toLoc
        (W.Q.map w).op.op.toLoc).symm ≪≫
        H.lift.map₂Iso (higherLocalizedIsoInvHomRelation (W := W)
          (Localization.Construction.wIso w hw)) ≪≫ H.lift.mapId _))
    (Cat.Hom.toNatIso (forwardInverseIso W R D w hw))
    (Cat.Hom.toNatIso
      ((H.lift.mapComp (W.Q.map w).op.op.toLoc
        (Localization.Construction.wInv w hw).op.op.toLoc).symm ≪≫
        H.lift.map₂Iso (higherLocalizedIsoHomInvRelation (W := W)
          (Localization.Construction.wIso w hw)) ≪≫ H.lift.mapId _))
    (localizedPairTriangle W H.lift (Localization.Construction.wIso w hw)) x

theorem inverseSquare_second :
    H.lift.map (Localization.Construction.wInv w hw).op.op.toLoc ◁
        (H.comparison.naturality w.toLoc).hom ≫
      (inverseSquare W R D H w hw).hom ▷ R.map w.toLoc ≫
      H.comparison.app (.mk Y) ◁ (inverseForwardIso W R D w hw).hom =
      ((H.lift.mapComp (Localization.Construction.wInv w hw).op.op.toLoc
          (W.Q.map w).op.op.toLoc).inv ≫
        H.lift.map₂ (higherLocalizedIsoInvHomRelation (W := W)
          (Localization.Construction.wIso w hw)).hom ≫ (H.lift.mapId _).hom) ▷
        H.comparison.app (.mk Y) := by
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext y
  exact inverseMate_second
    (f := (H.lift.map (W.Q.map w).op.op.toLoc).toFunctor)
    (g := (H.lift.map (Localization.Construction.wInv w hw).op.op.toLoc).toFunctor)
    (h := (R.map w.toLoc).toFunctor)
    (k := (PointwiseWAdjointEquivalenceData.inverse W D w hw).toFunctor)
    (a := (H.comparison.app (.mk X)).toFunctor) (b := (H.comparison.app (.mk Y)).toFunctor)
    (Cat.Hom.toNatIso (H.comparison.naturality w.toLoc))
    (Cat.Hom.toNatIso
      ((H.lift.mapComp (Localization.Construction.wInv w hw).op.op.toLoc
        (W.Q.map w).op.op.toLoc).symm ≪≫
        H.lift.map₂Iso (higherLocalizedIsoInvHomRelation (W := W)
          (Localization.Construction.wIso w hw)) ≪≫ H.lift.mapId _))
    (Cat.Hom.toNatIso (forwardInverseIso W R D w hw))
    (Cat.Hom.toNatIso (inverseForwardIso W R D w hw))
    (transportedTriangle _ (D.chosen w hw) (D.chosen_functor w hw)) y

end Mate


section Localization
open Localization.Construction
open KUOS.DependentOriginationHigherLocalizationNecessityV2_16
universe u v uH vH
variable {Context : Type u} [Category.{v} Context] (W : MorphismProperty Context)
  (R : RawHigherContextualSystem.{u,v,uH,vH} (Context := Context))
  (D : PointwiseWAdjointEquivalenceData (W := W) R)
  (H : HigherLocalizationFactorization (W := W) R)

abbrev projectWords : LocalizationPaths W ⥤ (HigherLocalizedSite W)ᵒᵖ :=
  higherLocalizedPathQuotientFunctor W ⋙ opOp W.Localization

abbrev liftedWords :=
  (projectWords W).toPseudofunctor.comp H.lift

abbrev vertexComponent (X : LocalizationPaths W) :
    (liftedWords W R H).obj (.mk X) ⟶ (freePathEvaluator W R D).obj X :=
  H.comparison.app (.mk X.obj)

/-- On a reverse edge use the same mate in both cancellation laws. -/
def edgeSquare {X Y : LocQuiver W} (f : X ⟶ Y) :
    (liftedWords W R H).map ((Paths.of (LocQuiver W)).map f).toLoc ≫
        vertexComponent W R D H Y ≅
      vertexComponent W R D H X ≫
        (freePathEvaluator W R D).map ((Paths.of (LocQuiver W)).map f) := by
  rcases f with f | w
  · exact H.comparison.naturality f.toLoc
  · exact inverseSquare W R D H w.1 w.2

def pathSquare {X Y : LocalizationPaths W} (p : X ⟶ Y) :
    H.lift.map (higherLocalizedPathArrow W p) ≫ vertexComponent W R D H Y ≅
      vertexComponent W R D H X ≫ (freePathEvaluator W R D).map p :=
  wordSquare (liftedWords W R H) (freePathEvaluator W R D)
    (vertexComponent W R D H) (edgeSquare W R D H) p

theorem pathSquare_pos {X Y : Context} (f : X ⟶ Y) :
    pathSquare W R D H (ψ₁ W f) = H.comparison.naturality f.toLoc :=
  wordSquare_edge (liftedWords W R H) (freePathEvaluator W R D)
    (vertexComponent W R D H) (edgeSquare W R D H)
    (X := ⟨X⟩) (Y := ⟨Y⟩) (Sum.inl f)

theorem pathSquare_neg {X Y : Context} (w : X ⟶ Y) (hw : W w) :
    pathSquare W R D H (ψ₂ W w hw) = inverseSquare W R D H w hw :=
  wordSquare_edge (liftedWords W R H) (freePathEvaluator W R D)
    (vertexComponent W R D H) (edgeSquare W R D H)
    (X := ⟨Y⟩) (Y := ⟨X⟩) (Sum.inr ⟨w,hw⟩)

theorem pathSquare_nil (X : LocalizationPaths W) :
    (pathSquare W R D H (𝟙 X)).hom =
      (H.lift.mapId (higherLocalizedPathObject W X)).hom ▷ vertexComponent W R D H X := by
  have h := wordSquare_nil (liftedWords W R H) (freePathEvaluator W R D)
    (vertexComponent W R D H) (edgeSquare W R D H) X
  change (pathSquare W R D H (𝟙 X)).hom ≫ vertexComponent W R D H X ◁ 𝟙 _ =
    (H.lift.map₂ (𝟙 (𝟙 (higherLocalizedPathObject W X))) ≫
      (H.lift.mapId (higherLocalizedPathObject W X)).hom) ▷ vertexComponent W R D H X at h
  rw [whiskerLeft_id, Category.comp_id, H.lift.map₂_id, Category.id_comp] at h
  exact h

theorem pathSquare_mul {X Y Z : LocalizationPaths W} (p : X ⟶ Y) (q : Y ⟶ Z) :
    (pathSquare W R D H (p ≫ q)).hom ≫
        vertexComponent W R D H X ◁ eqToHom ((freePathEvaluator W R D).map_comp p q) =
      (H.lift.mapComp (higherLocalizedPathArrow W p) (higherLocalizedPathArrow W q)).hom ▷
        vertexComponent W R D H Z ≫
      H.lift.map (higherLocalizedPathArrow W p) ◁ (pathSquare W R D H q).hom ≫
      (pathSquare W R D H p).hom ▷ (freePathEvaluator W R D).map q := by
  have h := wordSquare_comp (liftedWords W R H) (freePathEvaluator W R D)
    (vertexComponent W R D H) (edgeSquare W R D H) p q
  have hp : ((liftedWords W R H).mapComp p.toLoc q.toLoc).hom =
      (H.lift.mapComp (higherLocalizedPathArrow W p) (higherLocalizedPathArrow W q)).hom := by
    change H.lift.map₂ (𝟙 (higherLocalizedPathArrow W p ≫ higherLocalizedPathArrow W q)) ≫
      (H.lift.mapComp (higherLocalizedPathArrow W p) (higherLocalizedPathArrow W q)).hom = _
    rw [H.lift.map₂_id, Category.id_comp]
  rw [hp] at h
  exact h

def tracks {X Y : LocalizationPaths W} {p q : X ⟶ Y}
    (i : (freePathEvaluator W R D).map p ≅ (freePathEvaluator W R D).map q) : Prop :=
  aligned H.lift (pathSquare W R D H p) (pathSquare W R D H q) i

theorem tracksLeft {X Y Z : LocalizationPaths W} (k : X ⟶ Y) {p q : Y ⟶ Z}
    {i : (freePathEvaluator W R D).map p ≅ (freePathEvaluator W R D).map q}
    (h : tracks W R D H i) :
    tracks W R D H (freePathEvaluationWhiskerLeftIso W R D k i) :=
  alignedLeft H.lift (f := higherLocalizedPathArrow W k)
    (g := higherLocalizedPathArrow W p) (g' := higherLocalizedPathArrow W q)
    (t := pathSquare W R D H p) (t' := pathSquare W R D H q) (i := i)
    (r := (freePathEvaluator W R D).map (k ≫ p)) (r' := (freePathEvaluator W R D).map (k ≫ q))
    (pathSquare W R D H k) (pathSquare W R D H (k ≫ p))
    (pathSquare W R D H (k ≫ q)) h
    ((freePathEvaluator W R D).map_comp k p) ((freePathEvaluator W R D).map_comp k q)
    (pathSquare_mul W R D H k p) (pathSquare_mul W R D H k q)

theorem tracksRight {X Y Z : LocalizationPaths W} (k : Y ⟶ Z) {p q : X ⟶ Y}
    {i : (freePathEvaluator W R D).map p ≅ (freePathEvaluator W R D).map q}
    (h : tracks W R D H i) :
    tracks W R D H (freePathEvaluationWhiskerRightIso W R D k i) :=
  alignedRight H.lift (g := higherLocalizedPathArrow W k)
    (f := higherLocalizedPathArrow W p) (f' := higherLocalizedPathArrow W q)
    (s := pathSquare W R D H p) (s' := pathSquare W R D H q) (i := i)
    (r := (freePathEvaluator W R D).map (p ≫ k)) (r' := (freePathEvaluator W R D).map (q ≫ k))
    (pathSquare W R D H k) (pathSquare W R D H (p ≫ k))
    (pathSquare W R D H (q ≫ k)) h
    ((freePathEvaluator W R D).map_comp p k) ((freePathEvaluator W R D).map_comp q k)
    (pathSquare_mul W R D H p k) (pathSquare_mul W R D H q k)

theorem tracksId (X : Context) :
    tracks W R D H (generating2CellEvaluationIso W R D (.id X)) := by
  apply alignedOfCell H.lift _ _ _ ((higherPresentationUnitFunctor W).toPseudofunctor.mapId (.mk X))
  rw [pathSquare_nil, pathSquare_pos]
  have h := H.comparison.naturality_id (.mk X)
  change (H.comparison.naturality (𝟙 (.mk X))).hom ≫
      H.comparison.app (.mk X) ◁ (R.mapId (.mk X)).hom =
    (H.lift.map₂ ((higherPresentationUnitFunctor W).toPseudofunctor.mapId (.mk X)).hom ≫
      (H.lift.mapId (higherLocalizedPathObject W (ιPaths W X))).hom) ▷
        H.comparison.app (.mk X) ≫ 𝟙 _ ≫ 𝟙 _ at h
  simp only [Category.comp_id, comp_whiskerRight] at h
  exact h.symm

theorem tracksComp {X Y Z : Context} (f : X ⟶ Y) (g : Y ⟶ Z) :
    tracks W R D H (generating2CellEvaluationIso W R D (.comp f g)) := by
  apply alignedOfCell H.lift _ _ _
    ((higherPresentationUnitFunctor W).toPseudofunctor.mapComp f.toLoc g.toLoc)
  have ht := pathSquare_mul W R D H (ψ₁ W f) (ψ₁ W g)
  change (pathSquare W R D H (ψ₁ W f ≫ ψ₁ W g)).hom ≫
      H.comparison.app (.mk X) ◁ 𝟙 _ =
    (H.lift.mapComp (W.Q.map f).op.op.toLoc (W.Q.map g).op.op.toLoc).hom ▷
      H.comparison.app (.mk Z) ≫ H.lift.map (W.Q.map f).op.op.toLoc ◁
        (pathSquare W R D H (ψ₁ W g)).hom ≫ (pathSquare W R D H (ψ₁ W f)).hom ▷
          R.map g.toLoc at ht
  simp only [whiskerLeft_id] at ht
  have ht := (Category.comp_id (pathSquare W R D H (ψ₁ W f ≫ ψ₁ W g)).hom).symm.trans ht
  rw [ht, pathSquare_pos, pathSquare_pos, pathSquare_pos]
  have h := H.comparison.naturality_comp f.toLoc g.toLoc
  change (H.comparison.naturality (f.toLoc ≫ g.toLoc)).hom ≫
      H.comparison.app (.mk X) ◁ (R.mapComp f.toLoc g.toLoc).hom =
    (H.lift.map₂ ((higherPresentationUnitFunctor W).toPseudofunctor.mapComp f.toLoc g.toLoc).hom ≫
      (H.lift.mapComp (W.Q.map f).op.op.toLoc (W.Q.map g).op.op.toLoc).hom) ▷
      H.comparison.app (.mk Z) ≫ 𝟙 _ ≫ H.lift.map (W.Q.map f).op.op.toLoc ◁
        (H.comparison.naturality g.toLoc).hom ≫ 𝟙 _ ≫
        (H.comparison.naturality f.toLoc).hom ▷ R.map g.toLoc ≫ 𝟙 _ at h
  simp only [Category.id_comp, Category.comp_id, comp_whiskerRight,
    Category.assoc] at h
  exact h.symm

/-- Reassociate before substituting definitionally equal Cat endpoints. -/
theorem cancelMateComparison {S T U : Cat.{vH,uH}} {p q u v : S ⟶ T}
    (a : T ⟶ U) (i : p ≅ q) (b : p ⟶ u) (c : u ⟶ v)
    {r s : S ⟶ U} (l : q ≫ a ⟶ r) (m : r ⟶ s) (n : s ⟶ v ≫ a)
    (e : l ≫ m ≫ n = (i.inv ≫ b ≫ c) ▷ a) :
    b ▷ a ≫ c ▷ a = (i.hom ▷ a ≫ l ≫ m) ≫ n := by
  rw [Category.assoc, Category.assoc, e]
  conv_rhs => rw [← comp_whiskerRight, Iso.hom_inv_id_assoc, comp_whiskerRight]

theorem tracksFirst {X Y : Context} (w : X ⟶ Y) (hw : W w) :
    tracks W R D H (generating2CellEvaluationIso W R D (.Winv₁ w hw)) := by
  apply alignedOfCell H.lift _ _ _ (higherLocalizedIsoHomInvRelation (W := W) (wIso w hw))
  have ht := pathSquare_mul W R D H (ψ₁ W w) (ψ₂ W w hw)
  change (pathSquare W R D H (ψ₁ W w ≫ ψ₂ W w hw)).hom ≫
      H.comparison.app (.mk X) ◁ 𝟙 _ =
    (H.lift.mapComp (W.Q.map w).op.op.toLoc (wInv w hw).op.op.toLoc).hom ▷
      H.comparison.app (.mk X) ≫ H.lift.map (W.Q.map w).op.op.toLoc ◁
        (pathSquare W R D H (ψ₂ W w hw)).hom ≫ (pathSquare W R D H (ψ₁ W w)).hom ▷
          PointwiseWAdjointEquivalenceData.inverse W D w hw at ht
  simp only [whiskerLeft_id] at ht
  have ht := (Category.comp_id (pathSquare W R D H (ψ₁ W w ≫ ψ₂ W w hw)).hom).symm.trans ht
  rw [pathSquare_pos, pathSquare_neg] at ht
  rw [pathSquare_nil, ht]
  exact cancelMateComparison (H.comparison.app (.mk X))
    (H.lift.mapComp (W.Q.map w).op.op.toLoc (wInv w hw).op.op.toLoc)
    (H.lift.map₂ (higherLocalizedIsoHomInvRelation W (wIso w hw)).hom)
    (H.lift.mapId (higherLocalizedPathObject W (ιPaths W X))).hom
    (H.lift.map (W.Q.map w).op.op.toLoc ◁ (inverseSquare W R D H w hw).hom)
    ((H.comparison.naturality w.toLoc).hom ▷ PointwiseWAdjointEquivalenceData.inverse W D w hw)
    (H.comparison.app (.mk X) ◁ (forwardInverseIso W R D w hw).hom)
    (inverseSquare_first W R D H w hw)

theorem tracksSecond {X Y : Context} (w : X ⟶ Y) (hw : W w) :
    tracks W R D H (generating2CellEvaluationIso W R D (.Winv₂ w hw)) := by
  apply alignedOfCell H.lift _ _ _ (higherLocalizedIsoInvHomRelation (W := W) (wIso w hw))
  have ht := pathSquare_mul W R D H (ψ₂ W w hw) (ψ₁ W w)
  change (pathSquare W R D H (ψ₂ W w hw ≫ ψ₁ W w)).hom ≫
      H.comparison.app (.mk Y) ◁ 𝟙 _ =
    (H.lift.mapComp (wInv w hw).op.op.toLoc (W.Q.map w).op.op.toLoc).hom ▷
      H.comparison.app (.mk Y) ≫ H.lift.map (wInv w hw).op.op.toLoc ◁
        (pathSquare W R D H (ψ₁ W w)).hom ≫ (pathSquare W R D H (ψ₂ W w hw)).hom ▷
          R.map w.toLoc at ht
  simp only [whiskerLeft_id] at ht
  have ht := (Category.comp_id (pathSquare W R D H (ψ₂ W w hw ≫ ψ₁ W w)).hom).symm.trans ht
  rw [pathSquare_neg, pathSquare_pos] at ht
  rw [pathSquare_nil, ht]
  exact cancelMateComparison (H.comparison.app (.mk Y))
    (H.lift.mapComp (wInv w hw).op.op.toLoc (W.Q.map w).op.op.toLoc)
    (H.lift.map₂ (higherLocalizedIsoInvHomRelation W (wIso w hw)).hom)
    (H.lift.mapId (higherLocalizedPathObject W (ιPaths W Y))).hom
    (H.lift.map (wInv w hw).op.op.toLoc ◁ (H.comparison.naturality w.toLoc).hom)
    ((inverseSquare W R D H w hw).hom ▷ R.map w.toLoc)
    (H.comparison.app (.mk Y) ◁ (inverseForwardIso W R D w hw).hom)
    (inverseSquare_second W R D H w hw)

theorem tracksGenerator {X Y : LocalizationPaths W} {p q : X ⟶ Y}
    (i : LocalizationGenerating2Cell W p q) :
    tracks W R D H (generating2CellEvaluationIso W R D i) := by
  cases i with
  | id X => exact tracksId W R D H X
  | comp f g => exact tracksComp W R D H f g
  | Winv₁ w hw => exact tracksFirst W R D H w hw
  | Winv₂ w hw => exact tracksSecond W R D H w hw

theorem tracksClosure {X Y : LocalizationPaths W} {p q : X ⟶ Y}
    (i : GeneratedCompClosure2Cell W p q) :
    tracks W R D H (generatedCompClosure2CellEvaluationIso W R D i) := by
  induction i with
  | whisker f α g =>
    exact tracksLeft W R D H f (tracksRight W R D H g (tracksGenerator W R D H α))
  | whiskerLeft k α ih => exact tracksLeft W R D H k ih
  | whiskerRight k α ih => exact tracksRight W R D H k ih

theorem tracksGenerated {X Y : LocalizationPaths W} {p q : X ⟶ Y}
    (i : GeneratedLocalization2Cell W p q) :
    tracks W R D H (generatedLocalization2CellEvaluationIso W R D i) := by
  induction i with
  | ofCompClosure α => exact tracksClosure W R D H α
  | refl p => exact alignedRefl H.lift (pathSquare W R D H p)
  | symm α ih => exact alignedSymm H.lift ih
  | trans α β ih ih' => exact alignedTrans H.lift ih ih'

/-- Necessity for an arbitrary choice of pointwise adjoint equivalences. -/
theorem holonomyNecessary (h : HasHigherLocalizationFactorization (W := W) R) :
    GeneratedHolonomyTrivial W R D := by
  obtain ⟨M⟩ := h
  intro X Y p γ
  exact alignedLoop M.lift (s := pathSquare W R D M p)
    (i := generatedLocalization2CellEvaluationIso W R D γ)
    (M.comparison_isEquivalence X.obj) (tracksGenerated W R D M γ)

/-- Exact obstruction criterion with the original, unmodified evaluations. -/
theorem factorizationIffFlat :
    HasHigherLocalizationFactorization (W := W) R ↔ GeneratedHolonomyTrivial W R D :=
  ⟨holonomyNecessary W R D, hasHigherLocalizationFactorization_of_generatedHolonomyTrivial W R D⟩

theorem factorizationIffPathIndependent :
    HasHigherLocalizationFactorization (W := W) R ↔ GeneratedEvaluationPathIndependent W R D :=
  (factorizationIffFlat W R D).trans (generatedHolonomyTrivial_iff_evaluationPathIndependent W R D)

theorem flatChoiceIndependent (D' : PointwiseWAdjointEquivalenceData (W := W) R) :
    GeneratedHolonomyTrivial W R D ↔ GeneratedHolonomyTrivial W R D' :=
  (factorizationIffFlat W R D).symm.trans (factorizationIffFlat W R D')

theorem factorizationCriterion :
    HasHigherLocalizationFactorization (W := W) R ↔
      ∃ h : IsHigherWAdmissible W R,
        GeneratedHolonomyTrivial W R (pointwiseWAdjointEquivalenceDataOfAdmissible W h) := by
  constructor
  · intro h
    exact ⟨hasHigherLocalizationFactorization_isHigherWAdmissible W h,
      holonomyNecessary W R _ h⟩
  · rintro ⟨h,t⟩
    exact (factorizationIffFlat W R _).mpr t

theorem nonfactorizationIffWitness :
    ¬ HasHigherLocalizationFactorization (W := W) R ↔
      ∃ (X Y : LocalizationPaths W) (p : X ⟶ Y) (γ : GeneratedLocalizationLoop W p),
        generatedHolonomy W R D γ ≠ Iso.refl _ := by
  classical
  rw [factorizationIffFlat W R D]
  unfold GeneratedHolonomyTrivial
  push Not
  rfl

open KUOS.DependentOriginationGeneratedHolonomyCountermodelV2_69
open KUOS.DependentOriginationAdmissibleNonfactorizationV4_01

theorem octahedralWitness (d : PointwiseWAdjointEquivalenceData (W := allMorphisms) counterSystem) :
    ∃ (X Y : LocalizationPaths allMorphisms) (p : X ⟶ Y)
      (γ : GeneratedLocalizationLoop allMorphisms p),
        generatedHolonomy allMorphisms counterSystem d γ ≠ Iso.refl _ :=
  (nonfactorizationIffWitness allMorphisms counterSystem d).mp
    counterSystem_admissible_but_no_higherLocalizationFactorization.2

end Localization

section Physical
open Kuu.F112.Physical
open Localization.Construction
universe pv pu

abbrev physicalMarks : MorphismProperty Site := ⊤

/-- Raw C60 zigzags retain their symbols in the free path category. -/
def physicalWord {s t : Site} :
    Kuu.F112.Physical.Zigzag s t → (ιPaths physicalMarks s ⟶ ιPaths physicalMarks t)
  | .nil _ => 𝟙 _
  | .forward h p => ψ₁ physicalMarks (homOfLE h) ≫ physicalWord p
  | .backward h p => ψ₂ physicalMarks (homOfLE h) trivial ≫ physicalWord p

theorem physicalWord_append {s t u : Site} (p : Kuu.F112.Physical.Zigzag s t) (q : Kuu.F112.Physical.Zigzag t u) :
    physicalWord (Kuu.F112.Physical.append p q) = physicalWord p ≫ physicalWord q := by
  induction p with
  | nil _ => exact (Category.id_comp _).symm
  | forward h rest ih =>
    change ψ₁ physicalMarks (homOfLE h) ≫ physicalWord (Kuu.F112.Physical.append rest q) =
      (ψ₁ physicalMarks (homOfLE h) ≫ physicalWord rest) ≫ physicalWord q
    rw [ih, Category.assoc]
  | backward h rest ih =>
    change ψ₂ physicalMarks (homOfLE h) trivial ≫ physicalWord (Kuu.F112.Physical.append rest q) =
      (ψ₂ physicalMarks (homOfLE h) trivial ≫ physicalWord rest) ≫ physicalWord q
    rw [ih, Category.assoc]

theorem physicalWord_projects {s t : Site} (p : Kuu.F112.Physical.Zigzag s t) :
    (higherLocalizedPathQuotientFunctor physicalMarks).map (physicalWord p) =
      zigzagToLocalization p := by
  induction p with
  | nil s => exact (higherLocalizedPathQuotientFunctor physicalMarks).map_id _
  | forward h p ih =>
    rw [physicalWord, Functor.map_comp, ih]
    rfl
  | backward h p ih =>
    rw [physicalWord, Functor.map_comp, ih]
    rfl

/-- Every free path on the original incidence quiver is represented by a
physical zigzag, before imposing any inverse or composition relations. -/
theorem physicalWord_surjective {X Y : LocalizationPaths physicalMarks} (p : X ⟶ Y) :
    ∃ z : Kuu.F112.Physical.Zigzag X.obj Y.obj, physicalWord z = p := by
  let T : ∀ {Z : LocalizationPaths physicalMarks}, (X ⟶ Z) → Prop :=
    fun {Z} q => ∃ z : Kuu.F112.Physical.Zigzag X.obj Z.obj, physicalWord z = q
  change T p
  apply Paths.induction_fixed_source T
  · exact ⟨.nil X.obj, rfl⟩
  · intro A B k e ih
    obtain ⟨z,hz⟩ := ih
    have he : ∃ l : Kuu.F112.Physical.Zigzag A.obj B.obj,
        physicalWord l = (Paths.of (LocQuiver physicalMarks)).map e := by
      rcases e with f | ⟨w,hw⟩
      · refine ⟨.forward (leOfHom f) (.nil _), ?_⟩
        change ψ₁ physicalMarks (homOfLE (leOfHom f)) ≫ 𝟙 _ = ψ₁ physicalMarks f
        rw [Category.comp_id, show homOfLE (leOfHom f) = f from Subsingleton.elim _ _]
      · refine ⟨.backward (leOfHom w) (.nil _), ?_⟩
        change ψ₂ physicalMarks (homOfLE (leOfHom w)) trivial ≫ 𝟙 _ = ψ₂ physicalMarks w hw
        rw [Category.comp_id, show homOfLE (leOfHom w) = w from Subsingleton.elim _ _]
    obtain ⟨l,hl⟩ := he
    exact ⟨Kuu.F112.Physical.append z l, (physicalWord_append z l).trans
      (congrArg₂ (fun a b => a ≫ b) hz hl)⟩

variable (R : RawHigherContextualSystem.{0,0,pu,pv} (Context := Site))
  (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) R)

/-- Only the evaluated comparison is required to be unique. -/
def uniquePhysicalComparison {s t : Site} (p q : Kuu.F112.Physical.Zigzag s t) : Prop :=
  ∃! i : (freePathEvaluator physicalMarks R D).map (physicalWord p) ≅
        (freePathEvaluator physicalMarks R D).map (physicalWord q),
    ∃ α : GeneratedLocalization2Cell physicalMarks (physicalWord p) (physicalWord q),
      generatedLocalization2CellEvaluationIso physicalMarks R D α = i

theorem physicalKernelCriterion :
    HasHigherLocalizationFactorization (W := physicalMarks) R ↔
      ∀ {s t : Site} (p q : Kuu.F112.Physical.Zigzag s t), zigzagToLocalization p = zigzagToLocalization q →
        uniquePhysicalComparison R D p q := by
  constructor
  · intro h s t p q he
    rw [← physicalWord_projects, ← physicalWord_projects] at he
    obtain ⟨α⟩ := nonempty_generatedLocalization2Cell_of_equalInLocalization physicalMarks he
    refine ⟨_, ⟨α, rfl⟩, ?_⟩
    rintro i ⟨β,rfl⟩
    exact (factorizationIffPathIndependent physicalMarks R D).mp h β α
  · intro h
    apply (factorizationIffFlat physicalMarks R D).mpr
    intro X Y p γ
    obtain ⟨z,hz⟩ := physicalWord_surjective p
    subst p
    have hu := h z z rfl
    exact hu.unique ⟨γ,rfl⟩ ⟨.refl _,rfl⟩

theorem physicalFlagComparison (h : HasHigherLocalizationFactorization (W := physicalMarks) R)
    (e : Edge) (i j : Bool) :
    flagRawTwoStep e i j ≠ flagRawDiagonal e i j ∧
      uniquePhysicalComparison R D (flagRawTwoStep e i j) (flagRawDiagonal e i j) :=
  ⟨flagRawTwoStep_ne_diagonal e i j,
    (physicalKernelCriterion R D).mp h _ _ (physicalFlagTwoStep_localized e i j)⟩

end Physical

section DescentObjects

open CategoryTheory Opposite CategoryTheory.Pseudofunctor.LocallyDiscreteOpToCat

universe su sv sw st si
variable {C : Type su} [Category.{sv} C]
  {F G : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{sw,st}}
  (h : Pseudofunctor.StrongTrans F G)

/-- The inverse image comparison at one object of a fibre. -/
def rho {Y Z : C} (k : Y ⟶ Z) (x : F.obj (.mk (op Z))) :
    (h.app (.mk (op Y))).toFunctor.obj ((F.map k.op.toLoc).toFunctor.obj x) ≅
      (G.map k.op.toLoc).toFunctor.obj ((h.app (.mk (op Z))).toFunctor.obj x) :=
  (Cat.Hom.toNatIso (h.naturality k.op.toLoc)).app x

theorem rho_naturality {Y Z : C} (k : Y ⟶ Z) {x x' : F.obj (.mk (op Z))} (φ : x ⟶ x') :
    (h.app (.mk (op Y))).toFunctor.map ((F.map k.op.toLoc).toFunctor.map φ) ≫
      (rho h k x').hom =
    (rho h k x).hom ≫ (G.map k.op.toLoc).toFunctor.map
      ((h.app (.mk (op Z))).toFunctor.map φ) :=
  (h.naturality k.op.toLoc).hom.toNatTrans.naturality φ

/-- The composition constraint at an object, allowing a named composite. -/
theorem rho_comp {Y Z T : C} (k : Z ⟶ T) (g : Y ⟶ Z) (q : Y ⟶ T) (hq : g ≫ k = q)
    (x : F.obj (.mk (op T))) :
    (rho h q x).hom ≫
      (G.mapComp' k.op.toLoc g.op.toLoc q.op.toLoc (by grind)).hom.toNatTrans.app
        ((h.app (.mk (op T))).toFunctor.obj x) =
    (h.app (.mk (op Y))).toFunctor.map
      ((F.mapComp' k.op.toLoc g.op.toLoc q.op.toLoc (by grind)).hom.toNatTrans.app x) ≫
      (rho h g ((F.map k.op.toLoc).toFunctor.obj x)).hom ≫
      (G.map g.op.toLoc).toFunctor.map (rho h k x).hom := by
  subst q
  change (rho h (g ≫ k) x).hom ≫
      (G.mapComp' k.op.toLoc g.op.toLoc (k.op.toLoc ≫ g.op.toLoc) rfl).hom.toNatTrans.app
        ((h.app (.mk (op T))).toFunctor.obj x) =
    (h.app (.mk (op Y))).toFunctor.map
      ((F.mapComp' k.op.toLoc g.op.toLoc (k.op.toLoc ≫ g.op.toLoc) rfl).hom.toNatTrans.app x) ≫
      (rho h g ((F.map k.op.toLoc).toFunctor.obj x)).hom ≫
      (G.map g.op.toLoc).toFunctor.map (rho h k x).hom
  rw [F.mapComp'_eq_mapComp k.op.toLoc g.op.toLoc,
    G.mapComp'_eq_mapComp k.op.toLoc g.op.toLoc]
  have e := congrArg (fun z => z.toNatTrans.app x) (h.naturality_comp k.op.toLoc g.op.toLoc)
  change (rho h (g ≫ k) x).hom ≫
      (G.mapComp k.op.toLoc g.op.toLoc).hom.toNatTrans.app
        ((h.app (.mk (op T))).toFunctor.obj x) =
    (h.app (.mk (op Y))).toFunctor.map
      ((F.mapComp k.op.toLoc g.op.toLoc).hom.toNatTrans.app x) ≫ 𝟙 _ ≫
      (rho h g ((F.map k.op.toLoc).toFunctor.obj x)).hom ≫ 𝟙 _ ≫
      (G.map g.op.toLoc).toFunctor.map (rho h k x).hom ≫ 𝟙 _ at e
  simpa only [Category.id_comp, Category.comp_id] using e

/-- Conjugating a comparison by the two inverse image constraints commutes
with pulling it back along a further arrow, including both changes of composite. -/
theorem rho_pullHom {X₁ X₂ Y Y' : C}
    {x₁ : F.obj (.mk (op X₁))} {x₂ : F.obj (.mk (op X₂))}
    {f₁ : Y ⟶ X₁} {f₂ : Y ⟶ X₂}
    (φ : (F.map f₁.op.toLoc).toFunctor.obj x₁ ⟶ (F.map f₂.op.toLoc).toFunctor.obj x₂)
    (g : Y' ⟶ Y) (gf₁ : Y' ⟶ X₁) (gf₂ : Y' ⟶ X₂)
    (hgf₁ : g ≫ f₁ = gf₁) (hgf₂ : g ≫ f₂ = gf₂) :
    pullHom (F := G) ((rho h f₁ x₁).inv ≫ (h.app (.mk (op Y))).toFunctor.map φ ≫
      (rho h f₂ x₂).hom) g gf₁ gf₂ hgf₁ hgf₂ =
    (rho h gf₁ x₁).inv ≫
      (h.app (.mk (op Y'))).toFunctor.map (pullHom φ g gf₁ gf₂ hgf₁ hgf₂) ≫
      (rho h gf₂ x₂).hom := by
  apply (cancel_epi (rho h gf₁ x₁).hom).mp
  apply (cancel_mono ((Cat.Hom.toNatIso
    (G.mapComp' f₂.op.toLoc g.op.toLoc gf₂.op.toLoc (by grind))).app
      ((h.app (.mk (op X₂))).toFunctor.obj x₂)).hom).mp
  simp only [pullHom, CategoryTheory.Functor.map_comp, Category.assoc,
    Iso.app_hom, Cat.Hom.toNatIso_hom, Cat.Hom.inv_hom_id_toNatTrans_app,
    Iso.hom_inv_id_assoc]
  rw [← Category.assoc (rho h gf₁ x₁).hom, rho_comp h f₁ g gf₁ hgf₁ x₁,
    rho_comp h f₂ g gf₂ hgf₂ x₂]
  simp only [Category.assoc, Iso.map_hom_inv_id_assoc]
  rw [← CategoryTheory.Functor.map_comp_assoc (h.app (.mk (op Y'))).toFunctor
      ((F.mapComp' f₂.op.toLoc g.op.toLoc gf₂.op.toLoc (by grind)).inv.toNatTrans.app x₂),
    Cat.Hom.inv_hom_id_toNatTrans_app, CategoryTheory.Functor.map_id, Category.id_comp,
    ← Category.assoc _ (rho h g ((F.map f₂.op.toLoc).toFunctor.obj x₂)).hom,
    rho_naturality h g φ, Category.assoc]
  exact congrArg (fun z =>
    (h.app (.mk (op Y'))).toFunctor.map
        ((F.mapComp' f₁.op.toLoc g.op.toLoc gf₁.op.toLoc (by grind)).hom.toNatTrans.app x₁) ≫
      (rho h g ((F.map f₁.op.toLoc).toFunctor.obj x₁)).hom ≫
      (G.map g.op.toLoc).toFunctor.map ((h.app (.mk (op Y))).toFunctor.map φ) ≫ z)
    (Category.comp_id ((G.map g.op.toLoc).toFunctor.map (rho h f₂ x₂).hom))

variable {ι : Type si} {S : C} {X : ι → C} (f : ∀ i, X i ⟶ S)

/-- Push forward descent data along an arbitrary strong transformation. -/
def descObj (D : F.DescentData f) : G.DescentData f where
  obj i := (h.app (.mk (op (X i)))).toFunctor.obj (D.obj i)
  hom Y q i₁ i₂ f₁ f₂ hf₁ hf₂ :=
    (rho h f₁ (D.obj i₁)).inv ≫
      (h.app (.mk (op Y))).toFunctor.map (D.hom q f₁ f₂ hf₁ hf₂) ≫
      (rho h f₂ (D.obj i₂)).hom
  pullHom_hom Y' Y g q q' hq i₁ i₂ f₁ f₂ hf₁ hf₂ gf₁ gf₂ hgf₁ hgf₂ := by
    rw [rho_pullHom h (D.hom q f₁ f₂ hf₁ hf₂) g gf₁ gf₂ hgf₁ hgf₂,
      D.pullHom_hom g q q' hq f₁ f₂ hf₁ hf₂ gf₁ gf₂ hgf₁ hgf₂]
  hom_self Y q i g hg := by
    rw [D.hom_self q g hg, CategoryTheory.Functor.map_id, Category.id_comp, Iso.inv_hom_id]
  hom_comp Y q i₁ i₂ i₃ f₁ f₂ f₃ hf₁ hf₂ hf₃ := by
    simp only [Category.assoc, Iso.hom_inv_id_assoc]
    rw [← CategoryTheory.Functor.map_comp_assoc, D.hom_comp q f₁ f₂ f₃ hf₁ hf₂ hf₃]

end DescentObjects

section DescentMaps

open CategoryTheory Opposite
set_option backward.isDefEq.respectTransparency false
universe dsu dsv dsw dst dsi

variable {C : Type dsu} [Category.{dsv} C]
  {F G : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{dsw,dst}}
  (h : Pseudofunctor.StrongTrans F G)
  (he : ∀ X, (h.app X).toFunctor.IsEquivalence)
  {ι : Type dsi} {S : C} {X : ι → C} (f : ∀ i, X i ⟶ S)

/-- The transported square is the image of the original square, conjugated by
the two base-change isomorphisms. This part needs no equivalence hypothesis. -/
theorem descMapComm (D₁ D₂ : F.DescentData f)
    (r : ∀ i, D₁.obj i ⟶ D₂.obj i) {Y : C} (q : Y ⟶ S)
    {i₁ i₂ : ι} (f₁ : Y ⟶ X i₁) (f₂ : Y ⟶ X i₂)
    (hf₁ : f₁ ≫ f i₁ = q) (hf₂ : f₂ ≫ f i₂ = q) :
    (G.map f₁.op.toLoc).toFunctor.map ((h.app (.mk (op (X i₁)))).toFunctor.map (r i₁)) ≫
        (descObj h f D₂).hom q f₁ f₂ hf₁ hf₂ =
      (descObj h f D₁).hom q f₁ f₂ hf₁ hf₂ ≫
        (G.map f₂.op.toLoc).toFunctor.map ((h.app (.mk (op (X i₂)))).toFunctor.map (r i₂)) ↔
    (h.app (.mk (op Y))).toFunctor.map
        ((F.map f₁.op.toLoc).toFunctor.map (r i₁) ≫ D₂.hom q f₁ f₂ hf₁ hf₂) =
      (h.app (.mk (op Y))).toFunctor.map
        (D₁.hom q f₁ f₂ hf₁ hf₂ ≫ (F.map f₂.op.toLoc).toFunctor.map (r i₂)) := by
  have hi : (G.map f₁.op.toLoc).toFunctor.map
        ((h.app (.mk (op (X i₁)))).toFunctor.map (r i₁)) ≫ (rho h f₁ (D₂.obj i₁)).inv =
      (rho h f₁ (D₁.obj i₁)).inv ≫ (h.app (.mk (op Y))).toFunctor.map
        ((F.map f₁.op.toLoc).toFunctor.map (r i₁)) :=
    (h.naturality f₁.op.toLoc).inv.toNatTrans.naturality (r i₁)
  have hj : (h.app (.mk (op Y))).toFunctor.map
        ((F.map f₂.op.toLoc).toFunctor.map (r i₂)) ≫ (rho h f₂ (D₂.obj i₂)).hom =
      (rho h f₂ (D₁.obj i₂)).hom ≫ (G.map f₂.op.toLoc).toFunctor.map
        ((h.app (.mk (op (X i₂)))).toFunctor.map (r i₂)) :=
    (h.naturality f₂.op.toLoc).hom.toNatTrans.naturality (r i₂)
  change (G.map f₁.op.toLoc).toFunctor.map ((h.app (.mk (op (X i₁)))).toFunctor.map (r i₁)) ≫
        (rho h f₁ (D₂.obj i₁)).inv ≫
        (h.app (.mk (op Y))).toFunctor.map (D₂.hom q f₁ f₂ hf₁ hf₂) ≫
        (rho h f₂ (D₂.obj i₂)).hom =
      ((rho h f₁ (D₁.obj i₁)).inv ≫
        (h.app (.mk (op Y))).toFunctor.map (D₁.hom q f₁ f₂ hf₁ hf₂) ≫
        (rho h f₂ (D₁.obj i₂)).hom) ≫
        (G.map f₂.op.toLoc).toFunctor.map ((h.app (.mk (op (X i₂)))).toFunctor.map (r i₂)) ↔ _
  rw [← Category.assoc _ (rho h f₁ (D₂.obj i₁)).inv, hi,
    Category.assoc, Category.assoc, Category.assoc, ← hj,
    cancel_epi, ← Category.assoc, ← Category.assoc, cancel_mono,
    (h.app (.mk (op Y))).toFunctor.map_comp, (h.app (.mk (op Y))).toFunctor.map_comp]

/-- Apply the strong transformation to the entire category of descent data. -/
def descMap : F.DescentData f ⥤ G.DescentData f where
  obj D := descObj h f D
  map {D₁ D₂} φ :=
    { hom i := (h.app (.mk (op (X i)))).toFunctor.map (φ.hom i)
      comm Y q i₁ i₂ f₁ f₂ hf₁ hf₂ := by
        apply (descMapComm h f D₁ D₂ φ.hom q f₁ f₂ hf₁ hf₂).mpr
        exact congrArg (fun z => (h.app (.mk (op Y))).toFunctor.map z)
          (φ.comm q f₁ f₂ hf₁ hf₂) }
  map_id D := by
    apply Pseudofunctor.DescentData.hom_ext
    intro i
    exact (h.app (.mk (op (X i)))).toFunctor.map_id (D.obj i)
  map_comp φ ψ := by
    apply Pseudofunctor.DescentData.hom_ext
    intro i
    exact (h.app (.mk (op (X i)))).toFunctor.map_comp (φ.hom i) (ψ.hom i)

include he in
theorem descMapFaithful : (descMap h f).Faithful where
  map_injective {D₁ D₂ φ ψ} e := by
    apply Pseudofunctor.DescentData.hom_ext
    intro i
    letI := he (.mk (op (X i)))
    apply (h.app (.mk (op (X i)))).toFunctor.map_injective
    exact congrArg (fun z : (descMap h f).obj D₁ ⟶ (descMap h f).obj D₂ => z.hom i) e

include he in
theorem descMapFull : (descMap h f).Full where
  map_surjective {D₁ D₂} φ := by
    have ex : ∀ i, ∃ t : D₁.obj i ⟶ D₂.obj i,
        (h.app (.mk (op (X i)))).toFunctor.map t = φ.hom i := by
      intro i
      letI := he (.mk (op (X i)))
      let H := (h.app (.mk (op (X i)))).toFunctor
      exact ⟨H.preimage (X := D₁.obj i) (Y := D₂.obj i) (φ.hom i),
        H.map_preimage (X := D₁.obj i) (Y := D₂.obj i) (φ.hom i)⟩
    choose r hr using ex
    refine ⟨{ hom := r, comm := ?_ }, ?_⟩
    · intro Y q i₁ i₂ f₁ f₂ hf₁ hf₂
      letI := he (.mk (op Y))
      apply (h.app (.mk (op Y))).toFunctor.map_injective
      apply (descMapComm h f D₁ D₂ r q f₁ f₂ hf₁ hf₂).mp
      rw [hr i₁, hr i₂]
      exact φ.comm q f₁ f₂ hf₁ hf₂
    · exact Pseudofunctor.DescentData.hom_ext hr

end DescentMaps

section DescentComparison

open CategoryTheory Opposite
set_option backward.isDefEq.respectTransparency false
universe dciu dciv dciw dcit dcii

/-- Paste two comparison squares over a common refinement, retaining both
compositors. -/
theorem descComparisonPaste {M N : Type dcit} [Category.{dciw} M] [Category.{dciw} N]
    (A : M ⥤ N) {x y z : M} {u r s t w : N}
    (k : A.obj x ≅ u) (p : u ≅ t) (q : u ≅ w)
    (m : x ≅ y) (n : x ≅ z) (a : A.obj y ≅ r) (b : A.obj z ≅ s)
    (c : r ⟶ t) (d : s ⟶ w)
    (h₁ : k.hom ≫ p.hom = A.map m.hom ≫ a.hom ≫ c)
    (h₂ : k.hom ≫ q.hom = A.map n.hom ≫ b.hom ≫ d) :
    c ≫ p.inv ≫ q.hom = (a.inv ≫ A.map (m.inv ≫ n.hom) ≫ b.hom) ≫ d := by
  apply (cancel_epi a.hom).mp
  apply (cancel_epi (A.map m.hom)).mp
  have e := congrArg (fun j : A.obj x ⟶ t => j ≫ p.inv ≫ q.hom) h₁.symm
  simpa only [Category.assoc, Iso.hom_inv_id_assoc, Functor.map_comp,
    Iso.map_hom_inv_id_assoc, h₂] using e

variable {C : Type dciu} [Category.{dciv} C]
  {F G : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{dciw,dcit}}
  (h : Pseudofunctor.StrongTrans F G)
  {ι : Type dcii} {S : C} {X : ι → C} (f : ∀ i, X i ⟶ S)

/-- The square of descent functors commutes up to the original strong
naturality isomorphisms, for any family and without a covering assumption. -/
def descIso :
    F.toDescentData f ⋙ descMap h f ≅
      (h.app (.mk (op S))).toFunctor ⋙ G.toDescentData f := by
  refine NatIso.ofComponents (fun x => Pseudofunctor.DescentData.isoMk
    (fun i => rho h (f i) x) ?_) ?_
  · intro Y q i₁ i₂ f₁ f₂ hf₁ hf₂
    exact descComparisonPaste (h.app (.mk (op Y))).toFunctor
      (rho h q x)
      ((Cat.Hom.toNatIso (G.mapComp' (f i₁).op.toLoc f₁.op.toLoc q.op.toLoc
        (by grind))).app ((h.app (.mk (op S))).toFunctor.obj x))
      ((Cat.Hom.toNatIso (G.mapComp' (f i₂).op.toLoc f₂.op.toLoc q.op.toLoc
        (by grind))).app ((h.app (.mk (op S))).toFunctor.obj x))
      ((Cat.Hom.toNatIso (F.mapComp' (f i₁).op.toLoc f₁.op.toLoc q.op.toLoc
        (by grind))).app x)
      ((Cat.Hom.toNatIso (F.mapComp' (f i₂).op.toLoc f₂.op.toLoc q.op.toLoc
        (by grind))).app x)
      (rho h f₁ ((F.map (f i₁).op.toLoc).toFunctor.obj x))
      (rho h f₂ ((F.map (f i₂).op.toLoc).toFunctor.obj x))
      ((G.map f₁.op.toLoc).toFunctor.map (rho h (f i₁) x).hom)
      ((G.map f₂.op.toLoc).toFunctor.map (rho h (f i₂) x).hom)
      (rho_comp h (f i₁) f₁ q hf₁ x) (rho_comp h (f i₂) f₂ q hf₂ x)
  · intro x y φ
    apply Pseudofunctor.DescentData.hom_ext
    intro i
    exact rho_naturality h (f i) φ

end DescentComparison

section StackTransfer

/-- A fully faithful postcomposition reflects equivalences. Essential
surjectivity descends by lifting the isomorphism at each image object. -/
theorem cancelDescentPostcomp
    {A : Type*} {B : Type*} {D : Type*} [Category* A] [Category* B] [Category* D]
    (L : A ⥤ B) (R : B ⥤ D) [R.Full] [R.Faithful] [(L ⋙ R).IsEquivalence] :
    L.IsEquivalence where
  faithful := Functor.Faithful.of_comp L R
  full := Functor.Full.of_comp_faithful L R
  essSurj := Functor.essSurj_of_comp_fully_faithful L R

universe su sv sw st si
variable {C : Type su} [Category.{sv} C]
  {F G : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{sw,st}}

/-- Reflect effective descent for an arbitrary family through a strong
transformation whose components are equivalences. -/
theorem descentOfPointwise (h : Pseudofunctor.StrongTrans F G)
    (he : ∀ X, (h.app X).toFunctor.IsEquivalence)
    {ι : Type si} {S : C} {X : ι → C} (f : ∀ i, X i ⟶ S)
    (hG : (G.toDescentData f).IsEquivalence) :
    (F.toDescentData f).IsEquivalence := by
  letI : (descMap h f).Full := descMapFull h he f
  letI : (descMap h f).Faithful := descMapFaithful h he f
  letI : (h.app (.mk (op S))).toFunctor.IsEquivalence := he _
  letI : (G.toDescentData f).IsEquivalence := hG
  letI : (F.toDescentData f ⋙ descMap h f).IsEquivalence :=
    Functor.isEquivalence_of_iso (descIso h f).symm
  exact cancelDescentPostcomp (F.toDescentData f) (descMap h f)

/-- Reflect the stack condition on the same site through a pointwise
equivalence, using the comparison functor for each covering sieve. -/
theorem stackOfPointwise (h : Pseudofunctor.StrongTrans F G)
    (he : ∀ X, (h.app X).toFunctor.IsEquivalence)
    (J : GrothendieckTopology C) (hG : G.IsStack J) :
    F.IsStack J := by
  letI : G.IsStack J := hG
  apply Pseudofunctor.IsStack.of_isStackFor
  intro S R hR
  exact ⟨descentOfPointwise h he (fun i : R.arrows.category => i.obj.hom)
    (G.isStackFor' R hR).isEquivalence⟩

end StackTransfer

section StackCriterion

open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherLocalizationNecessityV2_16
open KUOS.DependentOriginationPointwiseEquivalenceTransportV2_17
open KUOS.DependentOriginationCoherentComparisonFactorizationV2_60
open KUOS.DependentOriginationCoherenceDefectsV2_65
open KUOS.DependentOriginationGeneratedPointwiseChoiceV2_68
open KUOS.DependentOriginationExactHigherPresentationSectorV4_50
open KUOS.DependentOriginationExactUniversalAmbientStrongTransExtensionV4_95
open KUOS.DependentOriginationExactUniversalAmbientStrongTransCoherentExtensionV5_08
open KUOS.DependentOriginationExactLiftabilityCriterionV5_18
open KUOS.DependentOriginationPointwiseComparisonCoherentEquivalenceV5_34

universe eu ev eo em
variable {C : Type eu} [Category.{ev} C] (W : MorphismProperty C)
  (A : RefinementAtlas (LocalizedContext W))
  (R : RawHigherContextualSystem.{eu,ev,eo,em} (Context := C))
  (D : PointwiseWAdjointEquivalenceData (W := W) R)

/-- The five solved equations give the specific representative-path lift,
without selecting an arbitrary inhabitant of the factorization predicate. -/
def representativeLift (t : GeneratedHolonomyTrivial W R D) :
    HigherLocalizationFactorization (W := W) R :=
  let B := coherentGeneralWFactorizationDataOfFiveTrivialDefects W R D
    (generatedPointwiseGeneralWChoiceData W R D)
    (generatedFiveCoherenceDefectsTrivialOfHolonomyTrivial W R D t)
  coherentQuotientHigherLocalizationFactorization W R D B.transport B.comparison

def rawBetweenLifts (H K : HigherLocalizationFactorization (W := W) R) :
    HigherPointwiseEquivalenceComparison
      (restrictHigherLocalizedSystem W H.lift) (restrictHigherLocalizedSystem W K.lift) :=
  HigherPointwiseEquivalenceComparison.comp
    ⟨H.comparison, H.comparison_isEquivalence⟩
    (pointwiseComparisonInverseComparison
      (R := restrictHigherLocalizedSystem W K.lift) (S := R)
      ⟨K.comparison, K.comparison_isEquivalence⟩)

/-- Any two actual lifts of the same raw system agree on stackness.
No stack condition enters the construction of the comparison. -/
theorem stackBetweenLifts (H K : HigherLocalizationFactorization (W := W) R)
    (hK : IsHigherGrothendieckDescentComplete W A K.lift) :
    IsHigherGrothendieckDescentComplete W A H.lift := by
  let E := rawBetweenLifts W R H K
  let L : Pseudofunctor.StrongTrans H.lift K.lift :=
    (higherLocalizedCanonicalStrongTransCoherenceExtension W
      (F := H.lift) (G := K.lift) E.comparison).toStrongTrans
  have he : ∀ Y, (L.app Y).toFunctor.IsEquivalence := by
    intro Y
    let Z : LocalizedContext W := unop (unop Y.as)
    let X : C := (Localization.Construction.objEquiv W).symm Z
    have hX : W.Q.obj X = Z := by
      simpa [X] using (Localization.Construction.objEquiv W).apply_symm_apply Z
    have hY :
        (LocallyDiscrete.mk ((higherPresentationUnitFunctor W).obj X) :
          LocallyDiscrete ((HigherLocalizedSite W)ᵒᵖ)) = Y := by
      apply LocallyDiscrete.ext
      change op (op (W.Q.obj X)) = Y.as
      rw [hX]
    rw [← hY]
    exact E.comparison_isEquivalence X
  exact stackOfPointwise L he A.generatedTopology hK

theorem stackLiftIndependent (H K : HigherLocalizationFactorization (W := W) R) :
    IsHigherGrothendieckDescentComplete W A H.lift ↔
      IsHigherGrothendieckDescentComplete W A K.lift :=
  ⟨stackBetweenLifts W A R K H, stackBetweenLifts W A R H K⟩

theorem exactIffRepresentative :
    ExactLiftabilityCriterion W A R ↔
      ∃ t : GeneratedHolonomyTrivial W R D,
        IsHigherGrothendieckDescentComplete W A (representativeLift W R D t).lift := by
  constructor
  · rintro ⟨K,hK⟩
    exact ⟨holonomyNecessary W R D ⟨K⟩, stackBetweenLifts W A R _ K hK⟩
  · rintro ⟨t,h⟩
    exact ⟨representativeLift W R D t, h⟩

/-- The exact higher presentation criterion, with no lift variable on the right. -/
theorem exactPresentationCriterion :
    HasExactHigherDependentOriginationPresentation (W := W) A R ↔
      ∃ (h : IsHigherWAdmissible W R)
        (t : GeneratedHolonomyTrivial W R (pointwiseWAdjointEquivalenceDataOfAdmissible W h)),
        IsHigherGrothendieckDescentComplete W A
          (representativeLift W R (pointwiseWAdjointEquivalenceDataOfAdmissible W h) t).lift := by
  rw [hasExactHigherDependentOriginationPresentation_iff_exactLiftabilityCriterion]
  constructor
  · intro m
    exact ⟨exactLiftabilityCriterion_isHigherWAdmissible W A R m,
      (exactIffRepresentative W A R _).mp m⟩
  · rintro ⟨h,e⟩
    exact (exactIffRepresentative W A R (pointwiseWAdjointEquivalenceDataOfAdmissible W h)).mpr e

end StackCriterion

section PhysicalExact

open Kuu.F112.Physical
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationExactHigherPresentationSectorV4_50
open KUOS.DependentOriginationExactLiftabilityCriterionV5_18
universe xp xq
variable (A : RefinementAtlas (LocalizedContext physicalMarks))
  (R : RawHigherContextualSystem.{0,0,xp,xq} (Context := Site))
  (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) R)

def physicalCondition : Prop :=
  ∀ {s t : Site} (p q : Kuu.F112.Physical.Zigzag s t), zigzagToLocalization p = zigzagToLocalization q →
    uniquePhysicalComparison R D p q

def physicalLift (k : physicalCondition R D) :
    HigherLocalizationFactorization (W := physicalMarks) R :=
  representativeLift physicalMarks R D
    (holonomyNecessary physicalMarks R D ((physicalKernelCriterion R D).mpr k))

theorem physicalExactPresentation :
    HasExactHigherDependentOriginationPresentation (W := physicalMarks) A R ↔
      ∃ k : physicalCondition R D,
        IsHigherGrothendieckDescentComplete physicalMarks A (physicalLift R D k).lift := by
  rw [hasExactHigherDependentOriginationPresentation_iff_exactLiftabilityCriterion]
  constructor
  · rintro ⟨K,hK⟩
    exact ⟨(physicalKernelCriterion R D).mp ⟨K⟩, stackBetweenLifts physicalMarks A R _ K hK⟩
  · rintro ⟨k,h⟩
    exact ⟨physicalLift R D k, h⟩

end PhysicalExact

end
#print axioms aligned
#print axioms alignedOfCell
#print axioms alignedRefl
#print axioms alignedSymm
#print axioms alignedTrans
#print axioms alignedLeft
#print axioms alignedRight
#print axioms alignedLoop
#print axioms wordUnit
#print axioms wordMul
#print axioms wordUnit_hom
#print axioms wordMul_hom
#print axioms wordMul_right
#print axioms wordMul_left
#print axioms wordMul_assoc
#print axioms wordSquare
#print axioms wordSquare_edge
#print axioms wordSquare_nil
#print axioms wordSquare_mul
#print axioms wordSquare_comp
#print axioms inverseMate
#print axioms inverseMate_first
#print axioms inverseMate_second
#print axioms transportedTriangle
#print axioms localizedPairTriangle
#print axioms inverseSquare
#print axioms inverseSquare_first
#print axioms inverseSquare_second
#print axioms projectWords
#print axioms liftedWords
#print axioms vertexComponent
#print axioms edgeSquare
#print axioms pathSquare
#print axioms pathSquare_pos
#print axioms pathSquare_neg
#print axioms pathSquare_nil
#print axioms pathSquare_mul
#print axioms tracks
#print axioms tracksLeft
#print axioms tracksRight
#print axioms tracksId
#print axioms tracksComp
#print axioms cancelMateComparison
#print axioms tracksFirst
#print axioms tracksSecond
#print axioms tracksGenerator
#print axioms tracksClosure
#print axioms tracksGenerated
#print axioms holonomyNecessary
#print axioms factorizationIffFlat
#print axioms factorizationIffPathIndependent
#print axioms flatChoiceIndependent
#print axioms factorizationCriterion
#print axioms nonfactorizationIffWitness
#print axioms octahedralWitness
#print axioms physicalMarks
#print axioms physicalWord
#print axioms physicalWord_append
#print axioms physicalWord_projects
#print axioms physicalWord_surjective
#print axioms uniquePhysicalComparison
#print axioms physicalKernelCriterion
#print axioms physicalFlagComparison
#print axioms rho
#print axioms rho_naturality
#print axioms rho_comp
#print axioms rho_pullHom
#print axioms descObj
#print axioms descMapComm
#print axioms descMap
#print axioms descMapFaithful
#print axioms descMapFull
#print axioms descComparisonPaste
#print axioms descIso
#print axioms cancelDescentPostcomp
#print axioms descentOfPointwise
#print axioms stackOfPointwise
#print axioms representativeLift
#print axioms rawBetweenLifts
#print axioms stackBetweenLifts
#print axioms stackLiftIndependent
#print axioms exactIffRepresentative
#print axioms exactPresentationCriterion
#print axioms physicalCondition
#print axioms physicalLift
#print axioms physicalExactPresentation
end KUOS.Architecture.DependentOriginationEtaV3

