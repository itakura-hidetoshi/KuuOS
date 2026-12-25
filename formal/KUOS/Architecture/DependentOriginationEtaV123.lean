import KUOS.Architecture.DependentOriginationEtaV122

/-! Composite descent and higher comparisons.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV123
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


open KUOS.Architecture.DependentOriginationEtaV122

section Evaluate
variable {C : Type u} [Category.{u} C] {J : GrothendieckTopology C}
  {F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}} [F.IsPrestack J]
  {X Y Z W V : C} (A : Chart J F X) (B : Chart J F Y) (L : Chart J F V)

def fiberAt (p : Z ⟶ X) (hp : A.sieve p) := A.datum.obj (ix p hp)

def component {a : Change X W} {b : Change Y W}
    (m : shiftedChart a A ⟶ shiftedChart b B)
    (t : Z ⟶ W) (p : Z ⟶ X) (r : Z ⟶ Y)
    (hp : A.sieve p) (hr : B.sieve r) (e : a.act t = p) (k : b.act t = r) :
    fiberAt A p hp ⟶ fiberAt B r hr := by
  subst p r
  exact (show chartHom (shiftedChart a A) (shiftedChart b B) from m).hom
    (ix (R := shiftSieve a A.sieve ⊓ shiftSieve b B.sieve) t ⟨hp,hr⟩)

theorem componentId {a : Change X W} (t : Z ⟶ W) (p : Z ⟶ X)
    (hp : A.sieve p) (e : a.act t = p) :
    component A A (a := a) (b := a) (𝟙 _) t p p hp hp e e = 𝟙 _ := by
  subst p
  rfl

theorem componentSeq {a : Change X W} {b : Change Y W} {c : Change V W}
    (m : shiftedChart a A ⟶ shiftedChart b B) (n : shiftedChart b B ⟶ shiftedChart c L)
    (t : Z ⟶ W) (p : Z ⟶ X) (r : Z ⟶ Y) (s : Z ⟶ V)
    (hp : A.sieve p) (hr : B.sieve r) (hs : L.sieve s)
    (e : a.act t = p) (k : b.act t = r) (l : c.act t = s) :
    component A B m t p r hp hr e k ≫ component B L n t r s hr hs k l =
      component A L (a := a) (b := c) (m ≫ n) t p s hp hs e l := by
  subst p r s
  let T := (shiftSieve a A.sieve ⊓ shiftSieve b B.sieve) ⊓ shiftSieve c L.sieve
  have h : T t := ⟨⟨hp,hr⟩,hs⟩
  have z := seeSeq (shiftedChart a A) (shiftedChart b B) (shiftedChart c L)
    (T := T) (le_trans inf_le_left inf_le_left) (le_trans inf_le_left inf_le_right) inf_le_right m n
  exact (congrArg (fun u => u.hom (ix t h)) z).symm

theorem componentMove {a a' : Change X W} {b b' : Change Y W}
    (ea : a' = a) (eb : b' = b)
    (ka : (chartFunctor J F a').toCatHom = (chartFunctor J F a).toCatHom)
    (kb : (chartFunctor J F b').toCatHom = (chartFunctor J F b).toCatHom)
    (m : shiftedChart a A ⟶ shiftedChart b B)
    (t : Z ⟶ W) (p : Z ⟶ X) (r : Z ⟶ Y)
    (hp : A.sieve p) (hr : B.sieve r) (e : a.act t = p) (k : b.act t = r)
    (e' : a'.act t = p) (k' : b'.act t = r) :
    component A B (a := a') (b := b')
      ((eqToIso ka).hom.toNatTrans.app A ≫ m ≫ (eqToIso kb).inv.toNatTrans.app B) t p r hp hr e' k' =
    component A B m t p r hp hr e k := by
  subst a' b'
  change component A B (a := a) (b := b) (𝟙 _ ≫ m ≫ 𝟙 _) t p r hp hr e k = _
  rw [Category.id_comp,Category.comp_id]

theorem componentPull {a : W ⟶ X} {b : W ⟶ Y}
    (m : shiftedChart (along a) A ⟶ shiftedChart (along b) B)
    (g : V ⟶ W) (a' : V ⟶ X) (b' : V ⟶ Y) (ha : g ≫ a = a') (hb : g ≫ b = b')
    (t : Z ⟶ V) (p : Z ⟶ X) (r : Z ⟶ Y)
    (hp : A.sieve p) (hr : B.sieve r) (e : t ≫ a' = p) (k : t ≫ b' = r)
    (e' : (t ≫ g) ≫ a = p) (k' : (t ≫ g) ≫ b = r) :
    component A B (a := along a') (b := along b')
      (pullHom (F := chartSystem J F) (M₁ := A) (M₂ := B) (f₁ := a) (f₂ := b) m g a' b' ha hb)
      t p r hp hr e k =
    component A B (a := along a) (b := along b) m (t ≫ g) p r hp hr e' k' := by
  subst a' b'
  unfold pullHom chartSystem
  rw [strictComp _ _ _ _ rfl,strictComp _ _ _ _ rfl]
  refine (componentMove A B (changeChain a g) (changeChain b g) _ _
    (chartMap (along g) (A := shiftedChart (along a) A) (B := shiftedChart (along b) B) m)
    t p r hp hr e' k' e k).trans ?_
  subst p r
  rfl

theorem componentComm {a : Change X W} {b : Change Y W}
    (m : shiftedChart a A ⟶ shiftedChart b B)
    (t : Z ⟶ W) (s : V ⟶ W) (g : V ⟶ Z) (h : g ≫ t = s)
    (p : Z ⟶ X) (r : Z ⟶ Y) (p' : V ⟶ X) (r' : V ⟶ Y)
    (hp : A.sieve p) (hr : B.sieve r) (hp' : A.sieve p') (hr' : B.sieve r')
    (e : a.act t = p) (k : b.act t = r) (e' : a.act s = p') (k' : b.act s = r')
    (u : g ≫ p = p') (v : g ≫ r = r') :
    (F.map g.op.toLoc).toFunctor.map (component A B m t p r hp hr e k) ≫
      B.datum.hom r' (i₁ := ix r hr) (i₂ := ix r' hr') g (𝟙 _) v (Category.id_comp _) =
    A.datum.hom p' (i₁ := ix p hp) (i₂ := ix p' hp') g (𝟙 _) u (Category.id_comp _) ≫
      (F.map (𝟙 V).op.toLoc).toFunctor.map (component A B m s p' r' hp' hr' e' k') := by
  cases e
  cases k
  cases e'
  cases k'
  let T := shiftSieve a A.sieve ⊓ shiftSieve b B.sieve
  exact (show chartHom (shiftedChart a A) (shiftedChart b B) from m).comm s
    (i₁ := ix (R := T) t ⟨hp,hr⟩) (i₂ := ix (R := T) s ⟨hp',hr'⟩)
    g (𝟙 _) h (Category.id_comp _)
end Evaluate

section Flatten
variable {C : Type u} [Category.{u} C] {J : GrothendieckTopology C}
  {F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}} [F.IsPrestack J]
  {X Y Z W V : C} (D : Chart J (chartSystem J F) X)

def row (i : D.sieve.arrows.category) : Chart J F i.obj.left := D.datum.obj i

structure Place (q : Y ⟶ X) where
  i : D.sieve.arrows.category
  leg : Y ⟶ i.obj.left
  valid : (row D i).sieve leg
  eqn : leg ≫ legsOf D.sieve i = q

variable {D} {q : Y ⟶ X} {q' : Z ⟶ X} {q'' : W ⟶ X}

def carried (a : Place D q) := fiberAt (row D a.i) a.leg a.valid

def down (a : Place D q) (p : Z ⟶ Y) (h : p ≫ q = q') : Place D q' where
  i := a.i
  leg := p ≫ a.leg
  valid := (row D a.i).sieve.downward_closed a.valid _
  eqn := by rw [Category.assoc,a.eqn,h]

def crossAt (a b : Place D q) (p : Z ⟶ Y) (h : p ≫ q = q') :
    carried (down a p h) ⟶ carried (down b p h) :=
  component (row D a.i) (row D b.i) (a := along a.leg) (b := along b.leg)
    (D.datum.hom q (i₁ := a.i) (i₂ := b.i) a.leg b.leg a.eqn b.eqn)
    p _ _ (down a p h).valid (down b p h).valid rfl rfl

def bridge (a b : Place D q) : carried a ⟶ carried b :=
  component (row D a.i) (row D b.i) (a := along a.leg) (b := along b.leg)
    (D.datum.hom q (i₁ := a.i) (i₂ := b.i) a.leg b.leg a.eqn b.eqn)
    (𝟙 _) _ _ a.valid b.valid (Category.id_comp _) (Category.id_comp _)

theorem bridgeId (a : Place D q) : bridge a a = 𝟙 _ := by
  unfold bridge
  rw [D.datum.hom_self q (i := a.i) a.leg a.eqn]
  exact componentId _ _ _ _ _

theorem bridgeSeq (a b c : Place D q) : bridge a b ≫ bridge b c = bridge a c := by
  unfold bridge
  rw [componentSeq,D.datum.hom_comp]

def bridgeIso (a b : Place D q) : carried a ≅ carried b where
  hom := bridge a b
  inv := bridge b a
  hom_inv_id := (bridgeSeq a b a).trans (bridgeId a)
  inv_hom_id := (bridgeSeq b a b).trans (bridgeId b)

theorem crossDown (a b : Place D q) (p : Z ⟶ Y) (h : p ≫ q = q') :
    bridge (down a p h) (down b p h) = crossAt a b p h := by
  have k := D.datum.pullHom_hom p q q' h (i₁ := a.i) (i₂ := b.i) a.leg b.leg
    a.eqn b.eqn (p ≫ a.leg) (p ≫ b.leg) rfl rfl
  unfold bridge
  dsimp only [down]
  rw [← k]
  have e := componentPull (row D a.i) (row D b.i) (a := a.leg) (b := b.leg)
    (D.datum.hom q (i₁ := a.i) (i₂ := b.i) a.leg b.leg a.eqn b.eqn)
    p _ _ rfl rfl (𝟙 Z) _ _ (down a p h).valid (down b p h).valid
    (Category.id_comp _) (Category.id_comp _) (by rw [Category.id_comp]; rfl) (by rw [Category.id_comp]; rfl)
  refine e.trans ?_
  have aux : ∀ (s : Z ⟶ Y) (_d : s = p) (u : s ≫ a.leg = p ≫ a.leg) (v : s ≫ b.leg = p ≫ b.leg),
      component (row D a.i) (row D b.i) (a := along a.leg) (b := along b.leg)
        (D.datum.hom q (i₁ := a.i) (i₂ := b.i) a.leg b.leg a.eqn b.eqn)
        s _ _ (down a p h).valid (down b p h).valid u v = crossAt a b p h := by
    intro s d u v
    subst s
    rfl
  apply aux _ (Category.id_comp _)

def lead (a : Place D q) (p : Z ⟶ Y) (h : p ≫ q = q') :
    (F.map p.op.toLoc).toFunctor.obj (carried a) ≅
      (F.map (𝟙 Z).op.toLoc).toFunctor.obj (carried (down a p h)) :=
  (row D a.i).datum.iso (p ≫ a.leg) (i₁ := ix a.leg a.valid)
    (i₂ := ix (p ≫ a.leg) (R := (row D a.i).sieve) (down a p h).valid)
    p (𝟙 _) rfl (Category.id_comp _)

theorem bridgeNatural (a b : Place D q) (p : Z ⟶ Y) (h : p ≫ q = q') :
    (F.map p.op.toLoc).toFunctor.map (bridge a b) ≫ (lead b p h).hom =
    (lead a p h).hom ≫ (F.map (𝟙 Z).op.toLoc).toFunctor.map (bridge (down a p h) (down b p h)) := by
  rw [crossDown]
  exact componentComm (row D a.i) (row D b.i) (a := along a.leg) (b := along b.leg)
    (D.datum.hom q (i₁ := a.i) (i₂ := b.i) a.leg b.leg a.eqn b.eqn)
    (𝟙 Y) p p (Category.comp_id _) a.leg b.leg _ _ a.valid b.valid
    (down a p h).valid (down b p h).valid (Category.id_comp _) (Category.id_comp _) rfl rfl rfl rfl

def transit (a : Place D q) (b : Place D q') (p : W ⟶ Y) (r : W ⟶ Z)
    (h : p ≫ q = q'') (k : r ≫ q' = q'') :=
  (lead a p h).hom ≫ (F.map (𝟙 W).op.toLoc).toFunctor.map (bridge (down a p h) (down b r k)) ≫
    (lead b r k).inv

theorem transitId (a : Place D q) (p : W ⟶ Y) (h : p ≫ q = q'') :
    transit a a p p h h = 𝟙 _ := by
  unfold transit
  rw [bridgeId,Functor.map_id,Category.id_comp,Iso.hom_inv_id]

theorem transitSeq {t : V ⟶ X} (a : Place D q) (b : Place D q') (c : Place D t)
    (p : W ⟶ Y) (r : W ⟶ Z) (s : W ⟶ V)
    (h : p ≫ q = q'') (k : r ≫ q' = q'') (l : s ≫ t = q'') :
    transit a b p r h k ≫ transit b c r s k l = transit a c p s h l := by
  unfold transit
  rw [Category.assoc,Category.assoc,Iso.inv_hom_id_assoc,← Category.assoc _ _ (lead c s l).inv,
    ← Functor.map_comp,bridgeSeq]

theorem transitSquare (a a' : Place D q) (b b' : Place D q') (p : W ⟶ Y) (r : W ⟶ Z)
    (h : p ≫ q = q'') (k : r ≫ q' = q'') :
    (F.map p.op.toLoc).toFunctor.map (bridge a a') ≫ transit a' b' p r h k =
    transit a b p r h k ≫ (F.map r.op.toLoc).toFunctor.map (bridge b b') := by
  apply (cancel_mono (lead b' r k).hom).mp
  unfold transit
  simp only [Category.assoc,Iso.inv_hom_id,Category.comp_id]
  rw [bridgeNatural b b' r k,Iso.inv_hom_id_assoc,← Category.assoc,bridgeNatural,
    Category.assoc,← Functor.map_comp,← Functor.map_comp,bridgeSeq,bridgeSeq]

variable (D)
theorem available (i : (compositeCover J F D).arrows.category) :
    Nonempty (Place D i.obj.hom) := by
  obtain ⟨Z,f,p,hf,hp,e⟩ := i.property
  exact ⟨⟨ix f hf,p,hp,e⟩⟩

def chosen (i : (compositeCover J F D).arrows.category) : Place D i.obj.hom :=
  Classical.choice (available D i)

end Flatten

end

#print axioms fiberAt
#print axioms component
#print axioms componentId
#print axioms componentSeq
#print axioms componentMove
#print axioms componentPull
#print axioms componentComm
#print axioms row
#print axioms Place
#print axioms carried
#print axioms down
#print axioms crossAt
#print axioms bridge
#print axioms bridgeId
#print axioms bridgeSeq
#print axioms bridgeIso
#print axioms crossDown
#print axioms lead
#print axioms bridgeNatural
#print axioms transit
#print axioms transitId
#print axioms transitSeq
#print axioms transitSquare
#print axioms available
#print axioms chosen
end KUOS.Architecture.DependentOriginationEtaV123
