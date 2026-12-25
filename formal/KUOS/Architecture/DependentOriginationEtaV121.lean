import KUOS.Architecture.DependentOriginationEtaV120

/-! Refinement descent and directed higher exchange.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV121
open CategoryTheory CategoryTheory.Bicategory Opposite
open KUOS.Architecture.DependentOriginationEtaV22
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV31
open KUOS.Architecture.DependentOriginationEtaV115 (compareCover splitReflection)
open KUOS.Architecture.DependentOriginationEtaV116 (StackObjects)
open KUOS.Architecture.DependentOriginationEtaV118 (Arrows stackGen stackCriterionD stackToRaw stackToRawCriterion)
open KUOS.Architecture.DependentOriginationEtaV23
open KUOS.Architecture.DependentOriginationEtaV24
open KUOS.Architecture.DependentOriginationEtaV25
open KUOS.Architecture.DependentOriginationEtaV26
open KUOS.DependentOriginationExactUniversalLabelledBiequivalenceV4_89
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section
universe u w v t l


open KUOS.Architecture.DependentOriginationEtaV119
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.Architecture.DependentOriginationEtaV116 (fixedDiagram monoTest)
open KUOS.Architecture.DependentOriginationEtaV4 (isStackBot)


open KUOS.Architecture.DependentOriginationEtaV120
open Pseudofunctor.DescentData Pseudofunctor.LocallyDiscreteOpToCat

section Refine
variable {C : Type u} [Category.{u} C] (J : GrothendieckTopology C)
  (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) {X : C}
  {R S : Sieve X} (a : S ≤ R)

def extendIndex (j : S.arrows.category) : R.arrows.category := ⟨j.obj,a _ j.property⟩

def cut (D : F.DescentData (legsOf R)) : F.DescentData (legsOf S) where
  obj i := D.obj (extendIndex a i)
  hom _ q i j p r h k := D.hom q (i₁ := extendIndex a i) (i₂ := extendIndex a j) p r h k
  pullHom_hom _ _ g q t e i j p r h k u v b c :=
    D.pullHom_hom g q t e (i₁ := extendIndex a i) (i₂ := extendIndex a j) p r h k u v b c
  hom_self _ q i p h := D.hom_self q (i := extendIndex a i) p h
  hom_comp _ q i j k p r s h d e := D.hom_comp q (i₁ := extendIndex a i)
    (i₂ := extendIndex a j) (i₃ := extendIndex a k) p r s h d e

def trim : F.DescentData (legsOf R) ⥤ F.DescentData (legsOf S) where
  obj := cut F a
  map m := { hom i := m.hom (extendIndex a i)
             comm _ q i j p r h k := m.comm q (i₁ := extendIndex a i) (i₂ := extendIndex a j) p r h k }
  map_id _ := rfl
  map_comp _ _ := rfl

def finerTrim : finer F a ≅ trim F a :=
  Functor.isoWhiskerLeft (trim F a) (pullFunctorIdIso F (f := legsOf S)) ≪≫
    Functor.rightUnitor _

variable {F} {D E : F.DescentData (legsOf R)} (m : cut F a D ⟶ cut F a E)

def transfer {Y : C} (q : Y ⟶ X) {i : R.arrows.category} (p : Y ⟶ i.obj.left)
    (h : p ≫ legsOf R i = q) (j : S.arrows.category) (t : Y ⟶ j.obj.left)
    (k : t ≫ legsOf S j = q) :=
  D.hom q (i₁ := i) (i₂ := extendIndex a j) p t h k ≫
    (F.map t.op.toLoc).toFunctor.map (m.hom j) ≫
    E.hom q (i₁ := extendIndex a j) (i₂ := i) t p k h

theorem independent {Y : C} (q : Y ⟶ X) {i : R.arrows.category} (p : Y ⟶ i.obj.left)
    (h : p ≫ legsOf R i = q) (j : S.arrows.category) (t : Y ⟶ j.obj.left)
    (k : t ≫ legsOf S j = q) (l : S.arrows.category) (s : Y ⟶ l.obj.left)
    (e : s ≫ legsOf S l = q) :
    transfer a m q (i := i) p h j t k = transfer a m q (i := i) p h l s e := by
  have z := m.comm q (i₁ := j) (i₂ := l) t s k e
  change (F.map t.op.toLoc).toFunctor.map (m.hom j) ≫
      E.hom q (i₁ := extendIndex a j) (i₂ := extendIndex a l) t s k e =
    D.hom q (i₁ := extendIndex a j) (i₂ := extendIndex a l) t s k e ≫
      (F.map s.op.toLoc).toFunctor.map (m.hom l) at z
  unfold transfer
  rw [← E.hom_comp q (i₁ := extendIndex a j) (i₂ := extendIndex a l) (i₃ := i) t s p k e h,
    ← Category.assoc _ _ (E.hom q (i₁ := extendIndex a l) (i₂ := i) s p e h),
    z,Category.assoc,← Category.assoc,D.hom_comp]

def sample {Y : C} (q : Y ⟶ X) (hq : S q) (i : R.arrows.category) (p : Y ⟶ i.obj.left)
    (h : p ≫ legsOf R i = q) :=
  transfer a m q (i := i) p h ⟨Over.mk q,hq⟩ (𝟙 Y) (Category.id_comp _)

theorem sampleAt {Y : C} (q : Y ⟶ X) (hq : S q) (i : R.arrows.category) (p : Y ⟶ i.obj.left)
    (h : p ≫ legsOf R i = q) (j : S.arrows.category) (t : Y ⟶ j.obj.left)
    (k : t ≫ legsOf S j = q) :
    sample a m q hq i p h = transfer a m q (i := i) p h j t k :=
  independent a m q (i := i) p h _ _ _ j t k

theorem sampleComm {Y : C} (q : Y ⟶ X) (hq : S q)
    (i j : R.arrows.category) (p : Y ⟶ i.obj.left) (r : Y ⟶ j.obj.left)
    (h : p ≫ legsOf R i = q) (k : r ≫ legsOf R j = q) :
    sample a m q hq i p h ≫ E.hom q (i₁ := i) (i₂ := j) p r h k =
    D.hom q (i₁ := i) (i₂ := j) p r h k ≫ sample a m q hq j r k := by
  unfold sample transfer
  simp only [Category.assoc,Pseudofunctor.DescentData.hom_comp,
    Pseudofunctor.DescentData.hom_comp_assoc]

theorem pullSeq {Y Z A B L : C} {M : F.obj ⟨op A⟩} {N : F.obj ⟨op B⟩} {H : F.obj ⟨op L⟩}
    {p : Y ⟶ A} {q : Y ⟶ B} {r : Y ⟶ L}
    (u : (F.map p.op.toLoc).toFunctor.obj M ⟶ (F.map q.op.toLoc).toFunctor.obj N)
    (v : (F.map q.op.toLoc).toFunctor.obj N ⟶ (F.map r.op.toLoc).toFunctor.obj H)
    (g : Z ⟶ Y) (p' : Z ⟶ A) (q' : Z ⟶ B) (r' : Z ⟶ L)
    (hp : g ≫ p = p') (hq : g ≫ q = q') (hr : g ≫ r = r') :
    pullHom (u ≫ v) g p' r' hp hr =
      pullHom u g p' q' hp hq ≫ pullHom v g q' r' hq hr := by
  simp [pullHom, ← reassoc_of% Cat.Hom₂.comp_app]

theorem pullMap {Y Z A : C} {M N : F.obj ⟨op A⟩} (w : M ⟶ N)
    (p : Y ⟶ A) (g : Z ⟶ Y) (p' : Z ⟶ A) (hp : g ≫ p = p') :
    pullHom ((F.map p.op.toLoc).toFunctor.map w) g p' p' hp hp =
      (F.map p'.op.toLoc).toFunctor.map w := by
  unfold pullHom
  rw [F.mapComp'_inv_naturality, ← Category.assoc]
  simp

theorem samplePull {Y Z : C} (q : Y ⟶ X) (hq : S q)
    (i : R.arrows.category) (p : Y ⟶ i.obj.left) (h : p ≫ legsOf R i = q)
    (g : Z ⟶ Y) (q' : Z ⟶ X) (k : g ≫ q = q') (hq' : S q')
    (r : Z ⟶ i.obj.left) (e : g ≫ p = r) (d : r ≫ legsOf R i = q') :
    pullHom (sample a m q hq i p h) g r r e e = sample a m q' hq' i r d := by
  let j : S.arrows.category := ⟨Over.mk q,hq⟩
  rw [sampleAt a m q' hq' i r d j g k]
  unfold sample transfer
  rw [pullSeq _ _ g r g r e (Category.comp_id _) e,
    pullSeq _ _ g g g r (Category.comp_id _) (Category.comp_id _) e,
    pullMap]
  erw [D.pullHom_hom g q q' k (i₁ := i) (i₂ := extendIndex a j) p (𝟙 _) h
    (Category.id_comp _) r g e (Category.comp_id _),
    E.pullHom_hom g q q' k (i₁ := extendIndex a j) (i₂ := i) (𝟙 _) p
      (Category.id_comp _) h g r (Category.comp_id _) e]


def localArrow (i : R.arrows.category) :
    (compareCover F (S.pullback (legsOf R i))).obj (D.obj i) ⟶
    (compareCover F (S.pullback (legsOf R i))).obj (E.obj i) where
  hom j := sample a m (j.obj.hom ≫ legsOf R i) j.property i j.obj.hom rfl
  comm Y q j l p r hp hr := by
    let f := legsOf R i
    have hq : S (q ≫ f) := by
      change p ≫ j.obj.hom = q at hp
      rw [← hp,Category.assoc]
      exact S.downward_closed j.property p
    let x := sample a m (j.obj.hom ≫ f) j.property i j.obj.hom rfl
    let y := sample a m (l.obj.hom ≫ f) l.property i l.obj.hom rfl
    have e : pullHom x p q q hp hp = pullHom y r q q hr hr :=
      (samplePull a m _ j.property i j.obj.hom rfl p (q ≫ f)
        (by rw [← Category.assoc]; exact congrArg (· ≫ f) hp) hq q hp rfl).trans
      (samplePull a m _ l.property i l.obj.hom rfl r (q ≫ f)
        (by rw [← Category.assoc]; exact congrArg (· ≫ f) hr) hq q hr rfl).symm
    dsimp only [compareCover,Pseudofunctor.toDescentData,ofObj]
    rw [map_eq_pullHom x p q q hp hp,map_eq_pullHom y r q q hr hr,e]
    simp only [Category.assoc,Cat.Hom.hom_inv_id_toNatTrans_app_assoc]

variable [F.IsPrestack J] (hs : S ∈ J X)

theorem separated {Y : C} (q : Y ⟶ X) {A B : F.obj ⟨op Y⟩} {u v : A ⟶ B}
    (k : ∀ (Z : C) (p : Z ⟶ Y), S (p ≫ q) →
      (F.map p.op.toLoc).toFunctor.map u = (F.map p.op.toLoc).toFunctor.map v)
    (hs : S ∈ J X) : u = v := by
  let L := compareCover F (S.pullback q)
  letI : L.Faithful := (F.isPrestackFor' _ (J.pullback_stable q hs)).fullyFaithful.faithful
  apply L.map_injective
  apply Pseudofunctor.DescentData.hom_ext
  intro i
  exact k _ i.obj.hom i.property

def patch (hs : S ∈ J X) (i : R.arrows.category) : D.obj i ⟶ E.obj i := by
  let L := compareCover F (S.pullback (legsOf R i))
  letI : L.Full := (F.isPrestackFor' _ (J.pullback_stable (legsOf R i) hs)).fullyFaithful.full
  exact L.preimage (localArrow a m i)

theorem patchSpec (hs : S ∈ J X) (i : R.arrows.category)
    {Y : C} (p : Y ⟶ i.obj.left) (q : Y ⟶ X) (e : p ≫ legsOf R i = q) (hq : S q) :
    (F.map p.op.toLoc).toFunctor.map (patch J a m hs i) = sample a m q hq i p e := by
  subst q
  let L := compareCover F (S.pullback (legsOf R i))
  letI : L.Full := (F.isPrestackFor' _ (J.pullback_stable (legsOf R i) hs)).fullyFaithful.full
  letI : L.Faithful := (F.isPrestackFor' _ (J.pullback_stable (legsOf R i) hs)).fullyFaithful.faithful
  let j : (S.pullback (legsOf R i)).arrows.category := ⟨Over.mk p,hq⟩
  have eq : L.map (patch J a m hs i) = localArrow a m i := L.map_preimage _
  exact congrArg (fun t => Pseudofunctor.DescentData.Hom.hom t j) eq

def restore (hs : S ∈ J X) : D ⟶ E where
  hom := patch J a m hs
  comm Y q i j p r hp hr := by
    refine separated J q ?_ hs
    intro Z g h
    let u := g ≫ p
    let v := g ≫ r
    have hu : u ≫ legsOf R i = g ≫ q := by rw [show u = g ≫ p from rfl,Category.assoc,hp]
    have hv : v ≫ legsOf R j = g ≫ q := by rw [show v = g ≫ r from rfl,Category.assoc,hr]
    rw [map_eq_pullHom _ g u v rfl rfl,map_eq_pullHom (D.hom q p r hp hr ≫ _) g u v rfl rfl,
      pullSeq _ _ g u u v rfl rfl rfl,pullSeq _ _ g u v v rfl rfl rfl,
      pullMap,pullMap,D.pullHom_hom g q (g ≫ q) rfl p r hp hr u v rfl rfl,E.pullHom_hom g q (g ≫ q) rfl p r hp hr u v rfl rfl,
      patchSpec J a m hs i u _ hu h,patchSpec J a m hs j v _ hv h,sampleComm]

theorem restores (hs : S ∈ J X) : (trim F a).map (restore J a m hs) = m := by
  apply Pseudofunctor.DescentData.hom_ext
  intro i
  let j := extendIndex a i
  let q := legsOf S i
  have e := patchSpec J a m hs j (𝟙 i.obj.left) q (Category.id_comp _) i.property
  rw [sampleAt a m q i.property j _ _ i (𝟙 _) (Category.id_comp _)] at e
  unfold transfer at e
  rw [D.hom_self,E.hom_self,Category.id_comp] at e
  let L : (F.map (𝟙 i.obj.left).op.toLoc).toFunctor ≅ 𝟭 (F.obj ⟨op i.obj.left⟩) :=
    Cat.Hom.toNatIso (F.mapId ⟨op i.obj.left⟩)
  letI : (F.map (𝟙 i.obj.left).op.toLoc).toFunctor.Faithful := Functor.Faithful.of_iso L.symm
  exact (F.map (𝟙 i.obj.left).op.toLoc).toFunctor.map_injective (e.trans (Category.comp_id _))
  all_goals exact Category.id_comp _

theorem recovers (hs : S ∈ J X) (t : D ⟶ E) : restore J a ((trim F a).map t) hs = t := by
  apply Pseudofunctor.DescentData.hom_ext
  intro i
  refine separated J (legsOf R i) ?_ hs
  intro Y p k
  let q := p ≫ legsOf R i
  let j : S.arrows.category := ⟨Over.mk q,k⟩
  change (F.map p.op.toLoc).toFunctor.map (patch J a ((trim F a).map t) hs i) = _
  rw [patchSpec J a _ hs i p q rfl k]
  unfold sample transfer
  have z := t.comm q (i₁ := i) (i₂ := extendIndex a j) p (𝟙 _) rfl (Category.id_comp _)
  erw [← Category.assoc,← z,Category.assoc,E.hom_comp,E.hom_self q p rfl,Category.comp_id]

include hs in
theorem trimBijective (D E : F.DescentData (legsOf R)) :
    Function.Bijective ((trim F a).map : (D ⟶ E) → _) :=
  ⟨fun t u e => (recovers J a hs t).symm.trans
      ((congrArg (fun m => restore J a (D := D) (E := E) m hs) e).trans (recovers J a hs u)),
   fun t => ⟨restore J a t hs, restores J a t hs⟩⟩

include hs in
theorem refinementFull : (finer F a).Full ∧ (finer F a).Faithful := by
  obtain ⟨e⟩ := (Functor.FullyFaithful.nonempty_iff_map_bijective (trim F a)).mpr
    (trimBijective J a hs)
  let b := e.ofIso (finerTrim F a).symm
  exact ⟨b.full,b.faithful⟩

theorem effective (h : ∀ (Y : C) (D : Chart J F Y), ∃ (T : Sieve Y) (b : T ≤ D.sieve),
    T ∈ J Y ∧ ∃ M : F.obj ⟨op Y⟩,
      Nonempty ((compareCover F T).obj M ≅ (finer F b).obj D.datum)) : F.IsStack J := by
  apply effectiveOnRefinement J F
  intro Y D
  obtain ⟨T,b,k,M,e⟩ := h Y D
  have z := refinementFull J (F := F) b k
  exact ⟨T,b,k,z.1,z.2,M,e⟩
end Refine


section Charts
variable {C : Type u} [Category.{u} C] {J : GrothendieckTopology C}
  {F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}} {X : C}
  (A B D E : Chart J F X)

def chartHom :=
  cut F (show A.sieve ⊓ B.sieve ≤ A.sieve from inf_le_left) A.datum ⟶
  cut F (show A.sieve ⊓ B.sieve ≤ B.sieve from inf_le_right) B.datum

def chartId : chartHom A A := 𝟙 (cut F (show A.sieve ⊓ A.sieve ≤ A.sieve from inf_le_left) A.datum)

def see {T : Sieve X} (ha : T ≤ A.sieve) (hb : T ≤ B.sieve) (u : chartHom A B) :
    cut F ha A.datum ⟶ cut F hb B.datum :=
  (trim F (le_inf ha hb)).map u

variable [F.IsPrestack J]

theorem seeFaithful {T : Sieve X} (ht : T ∈ J X) (ha : T ≤ A.sieve) (hb : T ≤ B.sieve) :
    Function.Injective (see A B ha hb) :=
  (trimBijective J (F := F) (le_inf ha hb) ht _ _).1

def chartSeq (u : chartHom A B) (v : chartHom B D) : chartHom A D := by
  let T := (A.sieve ⊓ B.sieve) ⊓ D.sieve
  have ha : T ≤ A.sieve := le_trans inf_le_left inf_le_left
  have hb : T ≤ B.sieve := le_trans inf_le_left inf_le_right
  have hd : T ≤ D.sieve := inf_le_right
  have ht : T ∈ J X := J.intersection_covering (J.intersection_covering A.covers B.covers) D.covers
  exact restore J (le_inf ha hd)
    (D := cut F (show A.sieve ⊓ D.sieve ≤ A.sieve from inf_le_left) A.datum)
    (E := cut F (show A.sieve ⊓ D.sieve ≤ D.sieve from inf_le_right) D.datum)
    (see A B ha hb u ≫ see B D hb hd v) ht

theorem seeSeq {T : Sieve X} (ha : T ≤ A.sieve) (hb : T ≤ B.sieve) (hd : T ≤ D.sieve)
    (u : chartHom A B) (v : chartHom B D) :
    see A D ha hd (chartSeq A B D u v) = see A B ha hb u ≫ see B D hb hd v := by
  let L := (A.sieve ⊓ B.sieve) ⊓ D.sieve
  have pa : L ≤ A.sieve := le_trans inf_le_left inf_le_left
  have pb : L ≤ B.sieve := le_trans inf_le_left inf_le_right
  have pd : L ≤ D.sieve := inf_le_right
  have hL : L ∈ J X := J.intersection_covering (J.intersection_covering A.covers B.covers) D.covers
  have eq : see A D pa pd (chartSeq A B D u v) = see A B pa pb u ≫ see B D pb pd v :=
    restores J (le_inf pa pd)
      (D := cut F (show A.sieve ⊓ D.sieve ≤ A.sieve from inf_le_left) A.datum)
      (E := cut F (show A.sieve ⊓ D.sieve ≤ D.sieve from inf_le_right) D.datum)
      (see A B pa pb u ≫ see B D pb pd v) hL
  exact congrArg (trim F (show T ≤ L from le_inf (le_inf ha hb) hd)).map eq

theorem chartAssoc (u : chartHom A B) (v : chartHom B D) (w : chartHom D E) :
    chartSeq A D E (chartSeq A B D u v) w = chartSeq A B E u (chartSeq B D E v w) := by
  let T := (A.sieve ⊓ B.sieve) ⊓ (D.sieve ⊓ E.sieve)
  have ha : T ≤ A.sieve := le_trans inf_le_left inf_le_left
  have hb : T ≤ B.sieve := le_trans inf_le_left inf_le_right
  have hd : T ≤ D.sieve := le_trans inf_le_right inf_le_left
  have he : T ≤ E.sieve := le_trans inf_le_right inf_le_right
  have ht : T ∈ J X := J.intersection_covering (J.intersection_covering A.covers B.covers)
    (J.intersection_covering D.covers E.covers)
  apply seeFaithful A E ht ha he
  rw [seeSeq A D E ha hd he,seeSeq A B D ha hb hd,seeSeq A B E ha hb he,
    seeSeq B D E hb hd he,Category.assoc]

scoped instance chartCategory (J : GrothendieckTopology C)
    (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) [F.IsPrestack J] (X : C) :
    Category.{u} (Chart J F X) where
  Hom := chartHom
  id := chartId
  comp {A B D} := chartSeq A B D
  id_comp {A B} u := by
    have ht := J.intersection_covering A.covers B.covers
    apply seeFaithful A B ht inf_le_left inf_le_right
    rw [seeSeq A A B inf_le_left inf_le_left inf_le_right]
    exact Category.id_comp _
  comp_id {A B} u := by
    have ht := J.intersection_covering A.covers B.covers
    apply seeFaithful A B ht inf_le_left inf_le_right
    rw [seeSeq A B B inf_le_left inf_le_right inf_le_right]
    exact Category.comp_id _
  assoc {A B D E} := chartAssoc A B D E
end Charts



section Substitution
variable {C : Type u} [Category.{u} C] {J : GrothendieckTopology C}
  {X Y Z : C} {F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}}

structure Change (X Y : C) where
  act : ∀ {W : C}, (W ⟶ Y) → (W ⟶ X)
  law : ∀ {W V : C} (p : W ⟶ Y) (g : V ⟶ W), g ≫ act p = act (g ≫ p)

def along (f : Y ⟶ X) : Change X Y where
  act p := p ≫ f
  law p g := (Category.assoc g p f).symm

def same (X : C) : Change X X where
  act p := p
  law _ _ := rfl

def chainChange (a : Change X Y) (b : Change Y Z) : Change X Z where
  act p := a.act (b.act p)
  law p g := by rw [a.law,b.law]

theorem changeId : along (𝟙 X) = same X := by
  unfold along same
  congr 1
  funext W p
  exact Category.comp_id p

theorem changeChain (f : Y ⟶ X) (g : Z ⟶ Y) :
    along (g ≫ f) = chainChange (along f) (along g) := by
  unfold chainChange along
  congr 1
  funext W p
  exact (Category.assoc p g f).symm

variable (a : Change X Y)
def shiftSieve (R : Sieve X) : Sieve Y where
  arrows _ f := R (a.act f)
  downward_closed := by
    intro W V f h g
    rw [← a.law]
    exact R.downward_closed h _

theorem shiftCovers (R : Sieve X) (h : R ∈ J X) : shiftSieve a R ∈ J Y := by
  refine J.superset_covering ?_ (J.pullback_stable (a.act (𝟙 Y)) h)
  intro W p k
  change R (p ≫ a.act (𝟙 Y)) at k
  rw [a.law,Category.comp_id] at k
  exact k

def shiftedIndex {R : Sieve X} (i : (shiftSieve a R).arrows.category) :
    R.arrows.category := ⟨Over.mk (a.act i.obj.hom),i.property⟩

theorem shiftedEq {R : Sieve X} {i : (shiftSieve a R).arrows.category} {W : C}
    {q : W ⟶ Y} {p : W ⟶ i.obj.left} (h : p ≫ legsOf (shiftSieve a R) i = q) :
    p ≫ legsOf R (shiftedIndex a i) = a.act q :=
  (a.law i.obj.hom p).trans (congrArg a.act h)

def shifted {R : Sieve X} (D : F.DescentData (legsOf R)) :
    F.DescentData (legsOf (shiftSieve a R)) where
  obj i := D.obj (shiftedIndex a i)
  hom _ q i j p r h k := D.hom (a.act q) (i₁ := shiftedIndex a i) (i₂ := shiftedIndex a j)
    p r (shiftedEq a h) (shiftedEq a k)
  pullHom_hom _ _ g q t e i j p r h k u v b c :=
    D.pullHom_hom g (a.act q) (a.act t) ((a.law q g).trans (congrArg a.act e))
      (i₁ := shiftedIndex a i) (i₂ := shiftedIndex a j) p r (shiftedEq a h) (shiftedEq a k) u v b c
  hom_self _ q i p h := D.hom_self (a.act q) (i := shiftedIndex a i) p (shiftedEq a h)
  hom_comp _ q i j k p r s h d e := D.hom_comp (a.act q) (i₁ := shiftedIndex a i)
    (i₂ := shiftedIndex a j) (i₃ := shiftedIndex a k) p r s
    (shiftedEq a h) (shiftedEq a d) (shiftedEq a e)

def shiftedMap {R : Sieve X} {D E : F.DescentData (legsOf R)} (m : D ⟶ E) :
    shifted a D ⟶ shifted a E where
  hom i := m.hom (shiftedIndex a i)
  comm _ q i j p r h k := m.comm (a.act q) (i₁ := shiftedIndex a i) (i₂ := shiftedIndex a j)
    p r (shiftedEq a h) (shiftedEq a k)

def shiftedChart (A : Chart J F X) : Chart J F Y :=
  ⟨shiftSieve a A.sieve,shiftCovers a _ A.covers,shifted a A.datum⟩

variable [F.IsPrestack J]
def chartMap {A B : Chart J F X} (m : A ⟶ B) : shiftedChart a A ⟶ shiftedChart a B :=
  shiftedMap a (R := A.sieve ⊓ B.sieve)
    (D := cut F (show A.sieve ⊓ B.sieve ≤ A.sieve from inf_le_left) A.datum)
    (E := cut F (show A.sieve ⊓ B.sieve ≤ B.sieve from inf_le_right) B.datum) m

theorem chartMapComp {A B D : Chart J F X} (m : A ⟶ B) (n : B ⟶ D) :
    chartMap a (m ≫ n) = chartMap a m ≫ chartMap a n := by
  let T := (A.sieve ⊓ B.sieve) ⊓ D.sieve
  have ha : T ≤ A.sieve := le_trans inf_le_left inf_le_left
  have hb : T ≤ B.sieve := le_trans inf_le_left inf_le_right
  have hd : T ≤ D.sieve := inf_le_right
  have hT : T ∈ J X := J.intersection_covering (J.intersection_covering A.covers B.covers) D.covers
  have pa : shiftSieve a T ≤ (shiftedChart a A).sieve := fun _ _ k => ha _ k
  have pb : shiftSieve a T ≤ (shiftedChart a B).sieve := fun _ _ k => hb _ k
  have pd : shiftSieve a T ≤ (shiftedChart a D).sieve := fun _ _ k => hd _ k
  apply seeFaithful _ _ (shiftCovers a T hT) pa pd
  refine Eq.trans ?_ (seeSeq _ _ _ pa pb pd (chartMap a m) (chartMap a n)).symm
  exact congrArg (fun z => shiftedMap a (D := cut F ha A.datum) (E := cut F hd D.datum) z)
    (seeSeq A B D ha hb hd m n)

def chartFunctor (J : GrothendieckTopology C)
    (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) [F.IsPrestack J] (b : Change X Y) :
    Chart J F X ⥤ Chart J F Y where
  obj := shiftedChart b
  map := chartMap b
  map_id _ := rfl
  map_comp m n := chartMapComp b m n

def chartDiagram (J : GrothendieckTopology C)
    (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) [F.IsPrestack J] : Cᵒᵖ ⥤ Cat.{u,u} where
  obj X := Cat.of (Chart J F X.unop)
  map f := (chartFunctor J F (along f.unop)).toCatHom
  map_id X := by
    change (chartFunctor J F (along (𝟙 X.unop))).toCatHom = _
    rw [changeId]
    rfl
  map_comp f g := by
    rw [unop_comp,changeChain]
    rfl

def chartSystem (J : GrothendieckTopology C)
    (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) [F.IsPrestack J] :
    Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u} :=
  (chartDiagram J F).toPseudofunctor'
end Substitution

section Base
open KUOS.Architecture.DependentOriginationEtaV119 (seq)
variable {C : Type u} [Category.{u} C] (J : GrothendieckTopology C)
  {S T : C} (f : T ⟶ S) (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u})
  (A B D : F.obj ⟨op S⟩) (X : (Over T)ᵒᵖ)

theorem changeRaw (x : (F.presheafHom A B).obj ((Over.map f).op.obj X)) :
    (homBase J f F A B).hom.app X ((insertHom J F A B).app _ x) =
      (insertHom J F ((F.map f.op.toLoc).toFunctor.obj A) ((F.map f.op.toLoc).toFunctor.obj B)).app X ((F.overMapCompPresheafHomIso A B f).hom.app X x) := by
  have h := congrArg (fun t => t.app X) (homBaseUnit J f F A B)
  exact ConcreteCategory.congr_hom h x

theorem changeIdentity :
    (homBase J f F A A).hom.app X (sectionId J F A ((Over.map f).op.obj X)) =
      sectionId J F ((F.map f.op.toLoc).toFunctor.obj A) X := by
  unfold sectionId
  rw [changeRaw]
  congr 1
  let e := (Cat.Hom.toNatIso (F.mapComp' f.op.toLoc X.unop.hom.op.toLoc
    ((Over.map f).obj X.unop).hom.op.toLoc)).app A
  change (e.inv ≫ 𝟙 _) ≫ e.hom = _
  rw [Category.comp_id,Iso.inv_hom_id]
  rfl

theorem rawComp (x : (F.presheafHom A B).obj ((Over.map f).op.obj X))
    (y : (F.presheafHom B D).obj ((Over.map f).op.obj X)) :
    (F.overMapCompPresheafHomIso A D f).hom.app X (x ≫ y) =
      (F.overMapCompPresheafHomIso A B f).hom.app X x ≫
      (F.overMapCompPresheafHomIso B D f).hom.app X y := by
  let e := Cat.Hom.toNatIso (F.mapComp' f.op.toLoc X.unop.hom.op.toLoc
    ((Over.map f).obj X.unop).hom.op.toLoc)
  change ((e.app A).inv ≫ x ≫ y) ≫ (e.app D).hom =
    (((e.app A).inv ≫ x) ≫ (e.app B).hom) ≫ ((e.app B).inv ≫ y) ≫ (e.app D).hom
  simp

theorem changeMap {Y : (Over T)ᵒᵖ} (p : X ⟶ Y)
    (x : (sections J F A B).obj ((Over.map f).op.obj X)) :
    (sections J F ((F.map f.op.toLoc).toFunctor.obj A) ((F.map f.op.toLoc).toFunctor.obj B)).map p ((homBase J f F A B).hom.app X x) =
    (homBase J f F A B).hom.app Y ((sections J F A B).map ((Over.map f).op.map p) x) :=
  (NatTrans.naturality_apply (homBase J f F A B).hom p x).symm

theorem changeComposition (x : (sections J F A B).obj ((Over.map f).op.obj X))
    (y : (sections J F B D).obj ((Over.map f).op.obj X)) :
    (homBase J f F A D).hom.app X (seq J F A B D _ x y) =
      seq J F ((F.map f.op.toLoc).toFunctor.obj A) ((F.map f.op.toLoc).toFunctor.obj B) ((F.map f.op.toLoc).toFunctor.obj D) X ((homBase J f F A B).hom.app X x) ((homBase J f F B D).hom.app X y) := by
  apply localExt (J.over T) (F.presheafHom ((F.map f.op.toLoc).toFunctor.obj A) ((F.map f.op.toLoc).toFunctor.obj D)) (sliceCover J f (U := X.unop)
    (common (J.over S) (F.presheafHom A B) (F.presheafHom B D) x y))
  intro Y p k
  obtain ⟨⟨a,ha⟩,⟨b,hb⟩⟩ := k
  rw [changeMap,seqMap,seqMap,changeMap,changeMap]
  erw [← ha,← hb,seqInsert,changeRaw,changeRaw,changeRaw,seqInsert,rawComp]

def baseFunctor : Label J F ((Over.map f).op.obj X) ⥤ Label J F X where
  obj a := ⟨(F.map f.op.toLoc).toFunctor.obj a.val⟩
  map {a b} x := (homBase J f F a.val b.val).hom.app X x
  map_id a := changeIdentity J f F a.val X
  map_comp {a b c} x y := changeComposition J f F a.val b.val c.val X x y
end Base


section Exchange
open KUOS.Architecture.DependentOriginationEtaV112
variable {X : Type u} {Q : Type w} {R : Q → Type v} {D : Type t}
  {step : ∀ q, X → R q → X → Prop} {g : X → D}
  {U V : Port.{u,w,v,t,l} step g} {p q r : U ⟶ V}
  {x y z : Trail p q} {s t' u' : Trail q r}

def horizontal (a : Reduction x y) (b : Reduction s t') :
    Reduction (follow x s) (follow y t') :=
  joinRed (afterRed s a) (beforeRed y b)

def oppositeOrder (a : Reduction x y) (b : Reduction s t') :
    Reduction (follow x s) (follow y t') :=
  joinRed (beforeRed x b) (afterRed t' a)

def countSteps {x y : Trail p q} : Reduction x y → ℕ
  | .stop _ => 0
  | .next _ b => countSteps b + 1

def lastContext {x y : Trail p q} : Move x y → ℕ
  | .atom _ => 0
  | .before _ _ => 1
  | .after _ _ => 2

def firstContext {x y : Trail p q} : Reduction x y → ℕ
  | .stop _ => 0
  | .next a _ => lastContext a

theorem ordersEqual (a : Reduction x y) (b : Reduction s t') :
    horizontal a b = oppositeOrder a b ↔ countSteps a = 0 ∨ countSteps b = 0 := by
  cases a with
  | stop =>
    exact ⟨fun _ => Or.inl rfl,fun _ => (joinStop (beforeRed _ b)).symm⟩
  | next a c =>
    cases b with
    | stop => exact ⟨fun _ => Or.inr rfl,fun _ => joinStop _⟩
    | next b d =>
      constructor
      · intro h
        have e : (2 : ℕ) = 1 := congrArg firstContext h
        contradiction
      · rintro (e|e) <;> exact (Nat.succ_ne_zero _ e).elim

theorem exchangeWhen (a : Reduction x y) (b : Reduction y z)
    (c : Reduction s t') (d : Reduction t' u') (h : countSteps b = 0 ∨ countSteps c = 0) :
    horizontal (joinRed a b) (joinRed c d) = joinRed (horizontal a c) (horizontal b d) := by
  have e := (ordersEqual b c).mpr h
  unfold horizontal oppositeOrder at *
  rw [afterJoin,beforeJoin,joinAssoc,← joinAssoc (afterRed s b),e,joinAssoc,joinAssoc]

theorem exchangeFails (a : Reduction x y) (c : Reduction s t')
    (ha : countSteps a ≠ 0) (hc : countSteps c ≠ 0) :
    horizontal (joinRed (.stop x) a) (joinRed c (.stop t')) ≠
      joinRed (horizontal (.stop x) c) (horizontal a (.stop t')) := by
  rw [joinStop]
  change horizontal a c ≠ joinRed (beforeRed x c) (joinRed (afterRed t' a) (.stop _))
  rw [joinStop]
  exact fun e => ((ordersEqual a c).mp e).elim ha hc

structure ExchangeWitness (a : Reduction x y) (b : Reduction s t') where
  left : Reduction (follow x s) (follow y t')
  right : Reduction (follow x s) (follow y t')
  left_eq : left = horizontal a b
  right_eq : right = oppositeOrder a b
  preserved : total (follow x s) = total (follow y t')

def exchangeWitness (a : Reduction x y) (b : Reduction s t') : ExchangeWitness a b :=
  ⟨horizontal a b,oppositeOrder a b,rfl,rfl,(reductionSound (horizontal a b)).1⟩
end Exchange
end
#print axioms extendIndex
#print axioms cut
#print axioms trim
#print axioms finerTrim
#print axioms transfer
#print axioms independent
#print axioms sample
#print axioms sampleAt
#print axioms sampleComm
#print axioms pullSeq
#print axioms pullMap
#print axioms samplePull
#print axioms localArrow
#print axioms separated
#print axioms patch
#print axioms patchSpec
#print axioms restore
#print axioms restores
#print axioms recovers
#print axioms trimBijective
#print axioms refinementFull
#print axioms effective
#print axioms chartHom
#print axioms chartId
#print axioms see
#print axioms seeFaithful
#print axioms chartSeq
#print axioms seeSeq
#print axioms chartAssoc
#print axioms chartCategory
#print axioms Change
#print axioms along
#print axioms same
#print axioms chainChange
#print axioms changeId
#print axioms changeChain
#print axioms shiftSieve
#print axioms shiftCovers
#print axioms shiftedIndex
#print axioms shiftedEq
#print axioms shifted
#print axioms shiftedMap
#print axioms shiftedChart
#print axioms chartMap
#print axioms chartMapComp
#print axioms chartFunctor
#print axioms chartDiagram
#print axioms chartSystem
#print axioms changeRaw
#print axioms changeIdentity
#print axioms rawComp
#print axioms changeMap
#print axioms changeComposition
#print axioms baseFunctor
#print axioms horizontal
#print axioms oppositeOrder
#print axioms countSteps
#print axioms lastContext
#print axioms firstContext
#print axioms ordersEqual
#print axioms exchangeWhen
#print axioms exchangeFails
#print axioms ExchangeWitness
#print axioms exchangeWitness
end KUOS.Architecture.DependentOriginationEtaV121
