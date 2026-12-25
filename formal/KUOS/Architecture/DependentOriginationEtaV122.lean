import KUOS.Architecture.DependentOriginationEtaV121

/-! Descent of chart morphisms and witnessed interchange.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV122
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


open KUOS.Architecture.DependentOriginationEtaV121

section Glue
variable {C : Type u} [Category.{u} C] {X Y Z W : C}
  {F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}} {R S : Sieve X}
  (D E : F.DescentData (legsOf R))

def ix (q : Y ⟶ X) (h : R q) : R.arrows.category := ⟨Over.mk q,h⟩

def Point (q : Y ⟶ X) (h : R q) := D.obj (ix q h) ⟶ E.obj (ix q h)

def Part (f : Y ⟶ X) := shifted (along f) D ⟶ shifted (along f) E

def readAt {f : Y ⟶ X} (m : Part D E f) (p : Z ⟶ Y) (q : Z ⟶ X)
    (h : R q) (e : p ≫ f = q) : Point D E q h := by
  subst q
  exact m.hom (ix (R := shiftSieve (along f) R) p h)

theorem readHeq {f : Y ⟶ X} (m : Part D E f) (p : Z ⟶ Y) (q : Z ⟶ X)
    (h : R q) (e : p ≫ f = q) :
    HEq (readAt D E m p q h e) (m.hom (ix (R := shiftSieve (along f) R) p (e.symm ▸ h : R (p ≫ f)))) := by
  subst q
  rfl

theorem readGlobal (m : D ⟶ E) (f : Y ⟶ X) (p : Z ⟶ Y) (q : Z ⟶ X)
    (h : R q) (e : p ≫ f = q) :
    readAt D E (shiftedMap (along f) (D := D) (E := E) m) p q h e = m.hom (ix q h) := by
  subst q
  rfl

def Link (f : Y ⟶ X) (hf : R f) (q : Z ⟶ X) (hq : R q)
    (p : Z ⟶ Y) (hp : p ≫ f = q) (a : Point D E f hf) (b : Point D E q hq) : Prop :=
  (F.map p.op.toLoc).toFunctor.map a ≫
    E.hom q (i₁ := ix f hf) (i₂ := ix q hq) p (𝟙 _) hp (Category.id_comp _) =
  D.hom q (i₁ := ix f hf) (i₂ := ix q hq) p (𝟙 _) hp (Category.id_comp _) ≫
    (F.map (𝟙 Z).op.toLoc).toFunctor.map b

theorem localLink (f : Y ⟶ X) (m : Part D E f) (p : Z ⟶ Y)
    (r : Y ⟶ X) (hr : R r) (er : 𝟙 Y ≫ f = r) (q : Z ⟶ X) (hq : R q)
    (eq : p ≫ f = q) (k : p ≫ r = q) :
    Link D E r hr q hq p k (readAt D E m (𝟙 _) r hr er) (readAt D E m p q hq eq) := by
  subst r q
  exact m.comm p (i₁ := ix (R := shiftSieve (along f) R) (𝟙 _) hr)
    (i₂ := ix (R := shiftSieve (along f) R) p hq) p (𝟙 _) (Category.comp_id _) (Category.id_comp _)

structure Matching (S : Sieve X) where
  part : ∀ {Y : C} (f : Y ⟶ X), S f → Part D E f
  agree : ∀ {Y Z : C} (f : Y ⟶ X) (hf : S f) (p : Z ⟶ Y) (q : Z ⟶ X)
    (k : p ≫ f = q) (hq : S q) (h : R q),
    readAt D E (part f hf) p q h k = readAt D E (part q hq) (𝟙 _) q h (Category.id_comp _)

variable {D E} (m : Matching D E S)
def diagonal (f : Y ⟶ X) (hf : (R ⊓ S) f) : Point D E f hf.1 :=
  readAt D E (m.part f hf.2) (𝟙 _) f hf.1 (Category.id_comp _)

theorem overlap (f : Y ⟶ X) (hf : S f) (g : Z ⟶ X) (hg : S g)
    (p : W ⟶ Y) (r : W ⟶ Z) (q : W ⟶ X) (a : p ≫ f = q) (b : r ≫ g = q) (h : R q) :
    readAt D E (m.part f hf) p q h a = readAt D E (m.part g hg) r q h b := by
  have hs : S q := a ▸ S.downward_closed hf p
  exact (m.agree f hf p q a hs h).trans (m.agree g hg r q b hs h).symm

theorem diagonalLink (f : Y ⟶ X) (hf : (R ⊓ S) f) (p : Z ⟶ Y)
    (q : Z ⟶ X) (hq : (R ⊓ S) q) (k : p ≫ f = q) :
    Link D E f hf.1 q hq.1 p k (diagonal m f hf) (diagonal m q hq) := by
  have z := localLink D E f (m.part f hf.2) p f hf.1 (Category.id_comp _) q hq.1 k k
  rw [m.agree f hf.2 p q k hq.2 hq.1] at z
  exact z

def collect (m : Matching D E S) :
    cut F (show R ⊓ S ≤ R from inf_le_left) D ⟶ cut F (show R ⊓ S ≤ R from inf_le_left) E where
  hom i := diagonal m i.obj.hom i.property
  comm Y q i j p r h k := by
    have hq : (R ⊓ S) q := h ▸ (R ⊓ S).downward_closed i.property p
    let a := ix i.obj.hom (R := R) i.property.1
    let b := ix j.obj.hom (R := R) j.property.1
    let c := ix q (R := R) hq.1
    have u := diagonalLink m i.obj.hom i.property p q hq h
    have v := diagonalLink m j.obj.hom j.property r q hq k
    unfold Link at u v
    change (F.map p.op.toLoc).toFunctor.map (diagonal m i.obj.hom i.property) ≫
      E.hom q (i₁ := a) (i₂ := b) p r h k =
      D.hom q (i₁ := a) (i₂ := b) p r h k ≫ (F.map r.op.toLoc).toFunctor.map (diagonal m j.obj.hom j.property)
    apply (cancel_mono (E.iso q (i₁ := b) (i₂ := c) r (𝟙 _) k (Category.id_comp _)).hom).mp
    change (_ ≫ _) ≫ E.hom q (i₁ := b) (i₂ := c) r (𝟙 _) k (Category.id_comp _) = (_ ≫ _) ≫ E.hom q (i₁ := b) (i₂ := c) r (𝟙 _) k (Category.id_comp _)
    rw [Category.assoc,E.hom_comp,Category.assoc,v,← Category.assoc,D.hom_comp]
    exact u

variable (J : GrothendieckTopology C) [F.IsPrestack J] (hr : R ∈ J X) (hs : S ∈ J X)
include hr hs in
theorem glueParts : ∃! t : D ⟶ E, ∀ {Y : C} (f : Y ⟶ X) (hf : S f),
    shiftedMap (along f) (D := D) (E := E) t = m.part f hf := by
  have ht := J.intersection_covering hr hs
  let b : R ⊓ S ≤ R := inf_le_left
  obtain ⟨t,e⟩ := (trimBijective J (F := F) b ht D E).2 (collect m)
  refine ⟨t,?_,?_⟩
  · intro Y f hf
    apply Pseudofunctor.DescentData.hom_ext
    intro i
    let q := i.obj.hom ≫ f
    have hq : (R ⊓ S) q := ⟨i.property,S.downward_closed hf _⟩
    have v := congrArg (fun z => z.hom (ix q hq)) e
    exact v.trans (m.agree f hf i.obj.hom q rfl hq.2 hq.1).symm
  · intro z hz
    apply (trimBijective J (F := F) b ht D E).1
    rw [e]
    apply Pseudofunctor.DescentData.hom_ext
    intro i
    change z.hom (ix i.obj.hom (R := R) i.property.1) = diagonal m i.obj.hom i.property
    rw [← readGlobal D E z i.obj.hom (𝟙 _) i.obj.hom i.property.1 (Category.id_comp _),hz i.obj.hom i.property.2]
    rfl
end Glue

section Charts
variable {C : Type u} [Category.{u} C] {X Y Z : C} {J : GrothendieckTopology C}
  {F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}} [F.IsPrestack J]
  (A B : Chart J F X)

def leftData := cut F (show A.sieve ⊓ B.sieve ≤ A.sieve from inf_le_left) A.datum
def rightData := cut F (show A.sieve ⊓ B.sieve ≤ B.sieve from inf_le_right) B.datum

def moved {a b : Change X Y} (e : a = b)
    (m : shiftedChart a A ⟶ shiftedChart a B) : shiftedChart b A ⟶ shiftedChart b B :=
  e ▸ m

theorem movedRead {a b : Change X Y} (e : a = b) (m : shiftedChart a A ⟶ shiftedChart a B)
    (p : Z ⟶ Y) (ha : (A.sieve ⊓ B.sieve) (a.act p)) (hb : (A.sieve ⊓ B.sieve) (b.act p)) :
    HEq ((show chartHom (shiftedChart b A) (shiftedChart b B) from moved A B e m).hom
      (ix (R := shiftSieve b (A.sieve ⊓ B.sieve)) p hb))
      ((show chartHom (shiftedChart a A) (shiftedChart a B) from m).hom
        (ix (R := shiftSieve a (A.sieve ⊓ B.sieve)) p ha)) := by
  subst b
  rfl

def chartP := (chartSystem J F).presheafHom (S := X) A B

theorem strictComp (L : Cᵒᵖ ⥤ Cat.{u,u}) (f : Y ⟶ X) (g : Z ⟶ Y)
    (q : Z ⟶ X) (e : g ≫ f = q) (k : f.op.toLoc ≫ g.op.toLoc = q.op.toLoc) :
    L.toPseudofunctor'.mapComp' f.op.toLoc g.op.toLoc q.op.toLoc k =
      eqToIso (show L.map q.op = L.map f.op ≫ L.map g.op by subst q; exact L.map_comp _ _) := by
  subst q
  exact L.toPseudofunctor'.mapComp'_eq_mapComp f.op.toLoc g.op.toLoc

theorem movedCancel {a b : Change X Y} (e : a = b)
    (k : (chartFunctor J F a).toCatHom = (chartFunctor J F b).toCatHom)
    (m : shiftedChart b A ⟶ shiftedChart b B) :
    moved A B e ((eqToIso k).hom.toNatTrans.app A ≫ m ≫ (eqToIso k).inv.toNatTrans.app B) = m := by
  subst b
  change 𝟙 _ ≫ m ≫ 𝟙 _ = m
  simp

theorem overChange {U V : Over X} (f : V ⟶ U) :
    along V.hom = chainChange (along U.hom) (along f.left) :=
  (congrArg along (Over.w f).symm).trans (changeChain _ _)

theorem mapped {U V : Over X} (f : V ⟶ U) (m : (chartP A B).obj (op U)) :
    moved A B (overChange f) ((chartP A B).map f.op m) =
      chartMap (along f.left) (A := shiftedChart (along U.hom) A) (B := shiftedChart (along U.hom) B) m := by
  change moved A B (overChange f) (pullHom (F := chartSystem J F) (M₁ := A) (M₂ := B)
    (f₁ := U.hom) (f₂ := U.hom) m f.left V.hom V.hom (Over.w f) (Over.w f)) = _
  unfold pullHom chartSystem
  rw [strictComp _ _ _ _ (Over.w f)]
  exact movedCancel A B (overChange f) _ _

variable {U : Over X} {S : Sieve U}
def legOver (p : Y ⟶ U.left) : Over.mk (p ≫ U.hom) ⟶ U := Over.homMk p rfl

theorem overMem (p : Y ⟶ U.left) (h : Sieve.overEquiv U S p) : S (legOver (U := U) p) := by
  have e := (Sieve.overEquiv U).symm_apply_apply S
  rw [← e]
  exact h

variable (m : Presieve.FamilyOfElements (chartP A B) S.arrows)

def pieces (p : Y ⟶ U.left) (h : Sieve.overEquiv U S p) :
    Part (shifted (along U.hom) (leftData A B)) (shifted (along U.hom) (rightData A B)) p :=
  moved A B (changeChain U.hom p) (m (legOver p) (overMem p h))

theorem movedSeq {a b c : Change X Y} (e : a = b) (k : b = c)
    (m : shiftedChart a A ⟶ shiftedChart a B) :
    moved A B k (moved A B e m) = moved A B (e.trans k) m := by
  subst b c
  rfl

theorem movedMap {a b : Change X Y} (e : a = b) (p : Z ⟶ Y)
    (m : shiftedChart a A ⟶ shiftedChart a B) :
    moved A B (congrArg (fun v => chainChange v (along p)) e)
      (chartMap (along p) (A := shiftedChart a A) (B := shiftedChart a B) m) =
    chartMap (along p) (A := shiftedChart b A) (B := shiftedChart b B) (moved A B e m) := by
  subst b
  rfl

theorem pieceLaw (hm : m.Compatible) (f : Y ⟶ U.left) (hf : Sieve.overEquiv U S f)
    (p : Z ⟶ Y) (hq : Sieve.overEquiv U S (p ≫ f)) :
    moved (shiftedChart (along U.hom) A) (shiftedChart (along U.hom) B) (changeChain f p)
      (pieces A B m (p ≫ f) hq) =
    chartMap (along p) (A := shiftedChart (chainChange (along U.hom) (along f)) A)
      (B := shiftedChart (chainChange (along U.hom) (along f)) B) (pieces A B m f hf) := by
  let w : Over.mk ((p ≫ f) ≫ U.hom) ⟶ Over.mk (f ≫ U.hom) := Over.homMk p (Category.assoc _ _ _).symm
  have eq : w ≫ legOver (U := U) f = legOver (U := U) (p ≫ f) := by ext; rfl
  have t₀ := hm.to_sieveCompatible (legOver (U := U) f) w (overMem f hf)
  have auxEq : ∀ (k : Over.mk ((p ≫ f) ≫ U.hom) ⟶ U) (hk : S k),
      k = legOver (U := U) (p ≫ f) → m (legOver (p ≫ f)) (overMem _ hq) = m k hk := by
    intro k hk ek
    subst k
    rfl
  have t := (auxEq _ (S.downward_closed (overMem _ hf) w) eq).trans t₀
  have aux : ∀ {a b : Change U.left Z} (h : a = b)
      (v : shiftedChart a (shiftedChart (along U.hom) A) ⟶ shiftedChart a (shiftedChart (along U.hom) B)),
      moved (shiftedChart (along U.hom) A) (shiftedChart (along U.hom) B) h v =
        moved A B (congrArg (fun d => chainChange (along U.hom) d) h) v := by
    intro a b h v
    subst b
    rfl
  rw [aux]
  unfold pieces
  rw [t,← movedMap,movedSeq]
  have z := mapped A B w (m (legOver f) (overMem f hf))
  have l := congrArg (fun u => moved A B
    (congrArg (fun v => chainChange v (along p)) (changeChain U.hom f)) u) z
  dsimp only at l
  erw [movedSeq] at l
  exact l

theorem readLaw {A B : Chart J F X} (f : Y ⟶ X) (p : Z ⟶ Y)
    (u : Part (leftData A B) (rightData A B) f)
    (v : Part (leftData A B) (rightData A B) (p ≫ f))
    (e : moved A B (changeChain f p) v =
      chartMap (along p) (A := shiftedChart (along f) A) (B := shiftedChart (along f) B) u)
    (h : (A.sieve ⊓ B.sieve) (p ≫ f)) :
    readAt _ _ u p (p ≫ f) h rfl = readAt _ _ v (𝟙 _) (p ≫ f) h (Category.id_comp _) := by
  have hi : (A.sieve ⊓ B.sieve) (𝟙 Z ≫ p ≫ f) := by rw [Category.id_comp]; exact h
  have hj : (A.sieve ⊓ B.sieve) ((𝟙 Z ≫ p) ≫ f) := by rw [Category.id_comp]; exact h
  have t := movedRead A B (changeChain f p) v (𝟙 Z) hi hj
  rw [e] at t
  apply eq_of_heq
  refine HEq.trans ?_ (HEq.trans t (readHeq _ _ v (𝟙 _) _ h (Category.id_comp _)).symm)
  have k : ∀ (r : Z ⟶ Y) (hr : (A.sieve ⊓ B.sieve) (r ≫ f)), r = p →
      HEq (readAt _ _ u p (p ≫ f) h rfl)
        (u.hom (ix (R := shiftSieve (along f) (A.sieve ⊓ B.sieve)) r hr)) := by
    intro r hr er
    subst r
    rfl
  exact k _ hj (Category.id_comp _)

def chartMatching (hm : m.Compatible) : Matching (shifted (along U.hom) (leftData A B))
    (shifted (along U.hom) (rightData A B)) (Sieve.overEquiv U S) where
  part := pieces A B m
  agree f hf p q k hq h := by
    subst q
    exact readLaw (A := shiftedChart (along U.hom) A) (B := shiftedChart (along U.hom) B)
      f p _ _ (pieceLaw A B m hm f hf p hq) h

theorem chartAmalgamation (hm : m.Compatible) (t : (chartP A B).obj (op U)) :
    m.IsAmalgamation t ↔ ∀ {Y : C} (f : Y ⟶ U.left) (hf : Sieve.overEquiv U S f),
      shiftedMap (along f) (D := shifted (along U.hom) (leftData A B))
        (E := shifted (along U.hom) (rightData A B)) t = (chartMatching A B m hm).part f hf := by
  constructor
  · intro h Y f hf
    have z := mapped A B (legOver (U := U) f) t
    rw [h _ (overMem f hf)] at z
    exact z.symm
  · intro h V g hg
    have aux : ∀ (Y : C) (f : Y ⟶ U.left) (hf : S (legOver (U := U) f)),
        (chartP A B).map (legOver (U := U) f).op t = m (legOver f) hf := by
      intro Y f hf
      have h' : Sieve.overEquiv U S f := ⟨_,legOver f,𝟙 _,hf,(Category.id_comp f).symm⟩
      have e := (mapped A B (legOver (U := U) f) t).trans (h f h')
      have k : ∀ {a b : Change X Y} (w : a = b),
          Function.Injective (moved A B w) := by
        intro a b w
        subst b
        exact fun _ _ he => he
      exact k (changeChain U.hom f) e
    obtain ⟨Y,v,rfl⟩ := Over.mk_surjective V
    obtain ⟨f,w,rfl⟩ := Over.homMk_surjective g
    change Y ⟶ U.left at f
    change f ≫ U.hom = v at w
    subst v
    exact aux Y f hg

theorem chartPrestack : (chartSystem J F).IsPrestack J where
  isSheaf {X} A B := by
    rw [isSheaf_iff_isSheaf_of_type]
    intro U S hs m hm
    let a : Chart J F X := A
    let b : Chart J F X := B
    have hr := shiftCovers (along U.hom) (a.sieve ⊓ b.sieve)
      (J.intersection_covering a.covers b.covers)
    obtain ⟨t,ht,hu⟩ := glueParts (chartMatching a b m hm) J hr ((J.mem_over_iff S).mp hs)
    exact ⟨t,(chartAmalgamation a b m hm t).mpr ht,
      fun z hz => hu z ((chartAmalgamation a b m hm z).mp hz)⟩
end Charts

section Double
variable {C : Type u} [Category.{u} C] (J : GrothendieckTopology C)
  {S T U : C} (f : T ⟶ S) (g : U ⟶ T)
  (P : (Over S)ᵒᵖ ⥤ Type u) (Q : (Over T)ᵒᵖ ⥤ Type u) (R : (Over U)ᵒᵖ ⥤ Type u)
  (a : (Over.map f).op ⋙ P ≅ Q) (b : (Over.map g).op ⋙ Q ≅ R)

def twiceIso : (Over.map (g ≫ f)).op ⋙ P ≅ R :=
  Functor.isoWhiskerRight (NatIso.op (Over.mapComp g f).symm) P ≪≫
    Functor.associator (Over.map g).op (Over.map f).op P ≪≫ Functor.isoWhiskerLeft (Over.map g).op a ≪≫ b

theorem twiceBase :
    baseIso J (g ≫ f) P R (twiceIso f g P Q R a b) =
    twiceIso f g _ _ _ (baseIso J f P Q a) (baseIso J g Q R b) := by
  apply Iso.ext
  apply (pulledLocal J (g ≫ f) P _ ((J.over U).sheafify_isSheaf R)).1
  change pulledUnit J (g ≫ f) P ≫ baseForward J (g ≫ f) P R _ = _
  rw [baseEquation]
  ext X x
  let i := (NatIso.op (Over.mapComp g f).symm).hom.app X
  let y := P.map i x
  have e₀ := congrArg (fun z => z.app ((Over.map g).op.obj X)) (baseEquation J f P Q a)
  have d₀ := congrArg (fun z => z.app X) (baseEquation J g Q R b)
  have e := ConcreteCategory.congr_hom e₀ y
  have d := ConcreteCategory.congr_hom d₀ (a.hom.app ((Over.map g).op.obj X) y)
  change (baseForward J f P Q a).app _ (((J.over S).toSheafify P).app _ y) =
    ((J.over T).toSheafify Q).app _ (a.hom.app _ y) at e
  change (baseForward J g Q R b).app X (((J.over T).toSheafify Q).app _ (a.hom.app _ y)) =
    ((J.over U).toSheafify R).app X (b.hom.app X (a.hom.app _ y)) at d
  change ((J.over U).toSheafify R).app X (b.hom.app X (a.hom.app _ y)) =
    (baseForward J g Q R b).app X ((baseForward J f P Q a).app _ (((J.over S).sheafify P).map i
      (((J.over S).toSheafify P).app _ x)))
  have n := NatTrans.naturality_apply ((J.over S).toSheafify P) i x
  erw [← n, e,d]

variable (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) (A B : F.obj ⟨op S⟩)
theorem twiceHom :
    baseIso J (g ≫ f) _ _ (twiceIso f g _ _ _ (F.overMapCompPresheafHomIso A B f)
      (F.overMapCompPresheafHomIso ((F.map f.op.toLoc).toFunctor.obj A) ((F.map f.op.toLoc).toFunctor.obj B) g)) =
    twiceIso f g _ _ _ (homBase J f F A B)
      (homBase J g F ((F.map f.op.toLoc).toFunctor.obj A) ((F.map f.op.toLoc).toFunctor.obj B)) :=
  twiceBase J f g _ _ _ _ _
end Double

section Composite
open KUOS.Architecture.DependentOriginationEtaV19
open KUOS.Architecture.DependentOriginationEtaV30
open KUOS.Architecture.DependentOriginationEtaV32
open KUOS.Architecture.DependentOriginationEtaV6
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.Architecture.DependentOriginationEtaV118
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.DependentOriginationGeneratedLocalizationHolonomyV2_68

variable {C : Type u} [Category.{u} C] (J : GrothendieckTopology C)
  (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) [F.IsPrestack J]
  {X : C} (D : Chart J (chartSystem J F) X)

def innerCover {Y : C} {f : Y ⟶ X} (h : D.sieve f) : Chart J F Y :=
  D.datum.obj (ix f h)

def compositeCover : Sieve X :=
  Sieve.bind D.sieve fun _ _ h => (innerCover J F D h).sieve

theorem compositeCovers : compositeCover J F D ∈ J X :=
  J.bind_covering D.covers fun _ _ h => (innerCover J F D h).covers

theorem compositeLe : compositeCover J F D ≤ D.sieve := by
  rintro Y f ⟨Z, e₁, e₂, h₁, _, h₃⟩
  rw [← h₃]
  exact D.sieve.downward_closed h₁ _

def Assembles : Prop := ∀ (X : C) (D : Chart J (chartSystem J F) X),
    ∃ M : Chart J F X, Nonempty ((compareCover (chartSystem J F) (compositeCover J F D)).obj M ≅
      (finer (chartSystem J F) (compositeLe J F D)).obj D.datum)

theorem chartStackIff : (chartSystem J F).IsStack J ↔ Assembles J F := by
  letI := chartPrestack (J := J) (F := F)
  constructor
  · intro h X D
    exact ⟨realize J _ D,⟨onFiner J _ D (compositeLe J F D)⟩⟩
  · intro h
    apply KUOS.Architecture.DependentOriginationEtaV121.effective J (F := chartSystem J F)
    intro X D
    exact ⟨_,compositeLe J F D,compositeCovers J F D,h X D⟩

theorem edgePair {K : Type*} [Bicategory K] {X Y Z T : K} (f : X ⟶ Y) (g : Y ⟶ Z)
    (a : (Bicategory.precomp T f).IsEquivalence) (b : (Bicategory.precomp T g).IsEquivalence) :
    (Bicategory.precomp T (f ≫ g)).IsEquivalence := by
  let e : Bicategory.precomp T (f ≫ g) ≅ Bicategory.precomp T g ⋙ Bicategory.precomp T f :=
    NatIso.ofComponents (fun h => α_ f g h) (fun k => Bicategory.associator_naturality_right f g k)
  exact Functor.isEquivalence_of_iso e.symm

structure Stages where
  first : (Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) → Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}
  prestack : ∀ A, (first A).IsPrestack J
  assemble : ∀ A, @Assembles C _ J (first A) (prestack A)
  unit₁ : ∀ A, A ⟶ first A
  unit₂ : ∀ A, first A ⟶ @chartSystem C _ J (first A) (prestack A)
  extend₁ : ∀ A (Z : StackObjects J), (Bicategory.precomp Z.val (unit₁ A)).IsEquivalence
  extend₂ : ∀ A (Z : StackObjects J), (Bicategory.precomp Z.val (unit₂ A)).IsEquivalence

def fromStages (s : Stages J) : Arrows J where
  out A := by
    letI := s.prestack A
    exact ⟨chartSystem J (s.first A),(chartStackIff J (s.first A)).mpr (s.assemble A)⟩
  edge A := s.unit₁ A ≫ s.unit₂ A
  test A Z := edgePair _ _ (s.extend₁ A Z) (s.extend₂ A Z)

theorem stageGenerators (s : Stages J) (E : Type w) [Bicategory.{u,u} E] :
    LocalAndEssential (stackGen J (fromStages J s) E) ∧
      LocalAndEssential (stackDReverse J (fromStages J s) E) := by
  have h := stackDUniversal J (fromStages J s) E
  exact ⟨h.1,h.2.1⟩

theorem stageRaw (W : MorphismProperty C) (K : GrothendieckTopology (LocalizedContext W))
    (s : Stages K) : LocalAndEssential (stackToRaw W K (fromStages K s)) :=
  stackToRawCriterion W K (fromStages K s)
end Composite

section Fourth

open KUOS.Architecture.DependentOriginationEtaV112
variable {X : Type u} {Q : Type w} {R : Q → Type v} {D : Type t}
  {step : ∀ q, X → R q → X → Prop} {g : X → D}
  {U V : Port.{u,w,v,t,l} step g} {p q r : U ⟶ V}
  {x y z : Trail p q} {s t' u' : Trail q r}


theorem stepsJoin (a : Reduction x y) (b : Reduction y z) :
    countSteps (joinRed a b) = countSteps a + countSteps b := by
  induction a with
  | stop => simp [countSteps,joinRed]
  | next a c ih => simp only [joinRed,countSteps,ih]; omega

theorem stepsBefore (a : Reduction s t') (x : Trail p q) :
    countSteps (beforeRed x a) = countSteps a := by
  induction a with
  | stop => rfl
  | next a c ih => exact congrArg Nat.succ ih

theorem stepsAfter (a : Reduction x y) (s : Trail q r) :
    countSteps (afterRed s a) = countSteps a := by
  induction a with
  | stop => rfl
  | next a c ih => exact congrArg Nat.succ ih

inductive Switch : {p q : U ⟶ V} → {x y : Trail p q} → Reduction x y → Reduction x y → Type (max u w v t l) where
  | cross {p q r : U ⟶ V} {x y : Trail p q} {s t' : Trail q r}
      (a : Reduction x y) (b : Reduction s t') (ha : countSteps a ≠ 0) (hb : countSteps b ≠ 0) :
      Switch (horizontal a b) (oppositeOrder a b)
  | left {p q : U ⟶ V} {x y z : Trail p q} (a : Reduction x y) {b c : Reduction y z}
      (e : Switch b c) : Switch (joinRed a b) (joinRed a c)
  | right {p q : U ⟶ V} {x y z : Trail p q} {a b : Reduction x y} (e : Switch a b)
      (c : Reduction y z) : Switch (joinRed a c) (joinRed b c)

theorem switchSteps {a b : Reduction x y} (e : Switch a b) : countSteps a = countSteps b := by
  induction e with
  | cross a b _ _ => simp only [horizontal,oppositeOrder,stepsJoin,stepsBefore,stepsAfter,Nat.add_comm]
  | left a e ih => rw [stepsJoin,stepsJoin,ih]
  | right e c ih => rw [stepsJoin,stepsJoin,ih]

inductive Four : Reduction x y → Reduction x y → Type (max u w v t l) where
  | nil (a : Reduction x y) : Four a a
  | cons {a b c : Reduction x y} (e : Switch a b) (d : Four b c) : Four a c

variable {a b c d : Reduction x y}
def paste {a b : Reduction x y} : Four a b → Four b c → Four a c
  | .nil _, e => e
  | .cons s f, e => .cons s (paste f e)

theorem pasteUnit (e : Four a b) : paste e (.nil b) = e := by
  induction e with
  | nil => rfl
  | cons s f ih => exact congrArg (Four.cons s) ih

theorem pasteAssoc (e : Four a b) (f : Four b c) (h : Four c d) :
    paste (paste e f) h = paste e (paste f h) := by
  induction e with
  | nil => rfl
  | cons s g ih => exact congrArg (Four.cons s) (ih f)

scoped instance fourthCategory (x y : Trail p q) : Category (Reduction x y) where
  Hom := Four
  id := Four.nil
  comp := paste
  id_comp _ := rfl
  comp_id := pasteUnit
  assoc := pasteAssoc

theorem fourSteps (e : Four a b) : countSteps a = countSteps b := by
  induction e with
  | nil => rfl
  | cons s f ih => exact (switchSteps s).trans ih

def crossing (a : Reduction x y) (b : Reduction s t') :
    Four (horizontal a b) (oppositeOrder a b) := by
  by_cases h : countSteps a = 0 ∨ countSteps b = 0
  · rw [(ordersEqual a b).mpr h]
    exact .nil _
  · exact .cons (.cross a b (fun k => h (.inl k)) (fun k => h (.inr k))) (.nil _)

def interchange (a : Reduction x y) (b : Reduction y z) (c : Reduction s t') (d : Reduction t' u') :
    Four (horizontal (joinRed a b) (joinRed c d)) (joinRed (horizontal a c) (horizontal b d)) := by
  by_cases h : countSteps b = 0 ∨ countSteps c = 0
  · rw [exchangeWhen a b c d h]
    exact .nil _
  · unfold horizontal
    rw [afterJoin,beforeJoin,joinAssoc,← joinAssoc (afterRed s b),
      joinAssoc (afterRed s a),← joinAssoc (beforeRed y c)]
    exact .cons (.left _ (.right (.cross b c (fun k => h (.inl k)) (fun k => h (.inr k))) _)) (.nil _)

end Fourth
end

#print axioms ix
#print axioms Point
#print axioms Part
#print axioms readAt
#print axioms readHeq
#print axioms readGlobal
#print axioms Link
#print axioms localLink
#print axioms Matching
#print axioms diagonal
#print axioms overlap
#print axioms diagonalLink
#print axioms collect
#print axioms glueParts
#print axioms leftData
#print axioms rightData
#print axioms moved
#print axioms movedRead
#print axioms chartP
#print axioms strictComp
#print axioms movedCancel
#print axioms overChange
#print axioms mapped
#print axioms legOver
#print axioms overMem
#print axioms pieces
#print axioms movedSeq
#print axioms movedMap
#print axioms pieceLaw
#print axioms readLaw
#print axioms chartMatching
#print axioms chartAmalgamation
#print axioms chartPrestack
#print axioms twiceIso
#print axioms twiceBase
#print axioms twiceHom
#print axioms innerCover
#print axioms compositeCover
#print axioms compositeCovers
#print axioms compositeLe
#print axioms Assembles
#print axioms chartStackIff
#print axioms edgePair
#print axioms Stages
#print axioms fromStages
#print axioms stageGenerators
#print axioms stageRaw
#print axioms stepsJoin
#print axioms stepsBefore
#print axioms stepsAfter
#print axioms Switch
#print axioms switchSteps
#print axioms Four
#print axioms paste
#print axioms pasteUnit
#print axioms pasteAssoc
#print axioms fourthCategory
#print axioms fourSteps
#print axioms crossing
#print axioms interchange
end KUOS.Architecture.DependentOriginationEtaV122
