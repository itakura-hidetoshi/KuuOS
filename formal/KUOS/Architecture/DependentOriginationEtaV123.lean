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
  rw [bridgeId,CategoryTheory.Functor.map_id,Category.id_comp,Iso.hom_inv_id]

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
  obtain ⟨Z,p,f,hf,hp,e⟩ := i.property
  exact ⟨⟨ix f hf,p,hp,e⟩⟩

def chosen (i : (compositeCover J F D).arrows.category) : Place D i.obj.hom :=
  Classical.choice (available D i)

variable {D}
def slot (i : D.sieve.arrows.category) (p : Y ⟶ i.obj.left) (hp : (row D i).sieve p)
    (e : p ≫ legsOf D.sieve i = q) : Place D q := ⟨i,p,hp,e⟩

theorem sameRow (i : D.sieve.arrows.category) (a : Y ⟶ i.obj.left) (b : Z ⟶ i.obj.left)
    (ha : (row D i).sieve a) (hb : (row D i).sieve b)
    (ea : a ≫ legsOf D.sieve i = q) (eb : b ≫ legsOf D.sieve i = q')
    (p : W ⟶ Y) (r : W ⟶ Z) (h : p ≫ q = q'') (k : r ≫ q' = q'')
    (s : W ⟶ i.obj.left) (u : p ≫ a = s) (v : r ≫ b = s) :
    transit (slot i a ha ea) (slot i b hb eb) p r h k =
      (row D i).datum.hom s (i₁ := ix a ha) (i₂ := ix b hb) p r u v := by
  let d := (row D i).datum
  have aux : ∀ (x y : W ⟶ i.obj.left) (hx : (row D i).sieve x) (hy : (row D i).sieve y)
      (ex : x ≫ legsOf D.sieve i = q'') (ey : y ≫ legsOf D.sieve i = q'')
      (l : p ≫ a = x) (m : r ≫ b = y) (_ : x = y),
      d.hom x (i₁ := ix a ha) (i₂ := ix x hx) p (𝟙 _) l (Category.id_comp _) ≫
       (F.map (𝟙 W).op.toLoc).toFunctor.map (bridge (slot i x hx ex) (slot i y hy ey)) ≫
       d.hom y (i₁ := ix y hy) (i₂ := ix b hb) (𝟙 _) r (Category.id_comp _) m =
       d.hom s (i₁ := ix a ha) (i₂ := ix b hb) p r u v := by
    intro x y hx hy ex ey l m j
    cases j
    have z : x = s := l.symm.trans u
    cases z
    rw [bridgeId]
    erw [(F.map (𝟙 W).op.toLoc).toFunctor.map_id (carried (slot i s hx ex)),Category.id_comp,d.hom_comp]
  exact aux _ _ (down (slot i a ha ea) p h).valid (down (slot i b hb eb) r k).valid
    (down (slot i a ha ea) p h).eqn (down (slot i b hb eb) r k).eqn rfl rfl (u.trans v.symm)

theorem sandwich (a : Place D q) (b : Place D q') (c d : Place D q'')
    (p : V ⟶ Y) (r : V ⟶ Z) (g : V ⟶ W) (t : V ⟶ X)
    (h : p ≫ q = t) (k : r ≫ q' = t) (l : g ≫ q'' = t) :
    transit a c p g h l ≫ (F.map g.op.toLoc).toFunctor.map (bridge c d) ≫
      transit d b g r l k = transit a b p r h k := by
  rw [transitSquare c d b b g r l k,bridgeId,CategoryTheory.Functor.map_id,Category.comp_id,transitSeq]

theorem transitPull (a : Place D q) (b : Place D q') (p : W ⟶ Y) (r : W ⟶ Z)
    (h : p ≫ q = q'') (k : r ≫ q' = q'') (g : V ⟶ W) (t : V ⟶ X) (l : g ≫ q'' = t)
    (u : V ⟶ Y) (v : V ⟶ Z) (hu : g ≫ p = u) (hv : g ≫ r = v)
    (eu : u ≫ q = t) (ev : v ≫ q' = t) :
    pullHom (transit a b p r h k) g u v hu hv = transit a b u v eu ev := by
  subst u v
  let c := down a p h
  let d := down b r k
  have m := sameRow a.i a.leg (p ≫ a.leg) a.valid c.valid a.eqn c.eqn
    (g ≫ p) g eu l (g ≫ p ≫ a.leg) (Category.assoc _ _ _) rfl
  have n := sameRow b.i (r ≫ b.leg) b.leg d.valid b.valid d.eqn b.eqn
    g (g ≫ r) l ev (g ≫ r ≫ b.leg) rfl (Category.assoc _ _ _)
  have z := sandwich a b c d (g ≫ p) (g ≫ r) g t eu ev l
  change transit (slot a.i a.leg a.valid a.eqn) (slot a.i (p ≫ a.leg) c.valid c.eqn) _ _ eu l ≫
    (F.map g.op.toLoc).toFunctor.map (bridge c d) ≫
    transit (slot b.i (r ≫ b.leg) d.valid d.eqn) (slot b.i b.leg b.valid b.eqn) _ _ l ev = _ at z
  rw [m,n] at z
  unfold transit
  rw [pullSeq _ _ g (g ≫ p) g (g ≫ r) rfl (Category.comp_id _) rfl,
    pullSeq _ _ g g g (g ≫ r) (Category.comp_id _) (Category.comp_id _) rfl,pullMap]
  unfold lead
  simp only [Pseudofunctor.DescentData.iso_hom,Pseudofunctor.DescentData.iso_inv]
  erw [(row D a.i).datum.pullHom_hom g (p ≫ a.leg) _ rfl (i₁ := ix a.leg a.valid) (i₂ := ix (p ≫ a.leg) (R := (row D a.i).sieve) c.valid) p (𝟙 W) rfl (Category.id_comp _) _ g rfl (Category.comp_id _),
    (row D b.i).datum.pullHom_hom g (r ≫ b.leg) _ rfl (i₁ := ix (r ≫ b.leg) (R := (row D b.i).sieve) d.valid) (i₂ := ix b.leg b.valid) (𝟙 W) r (Category.id_comp _) rfl g _ (Category.comp_id _) rfl]
  exact z

variable (D)
def flat : Chart J F X where
  sieve := compositeCover J F D
  covers := compositeCovers J F D
  datum :=
    { obj i := carried (chosen D i)
      hom _ _ i j p r h k := transit (chosen D i) (chosen D j) p r h k
      pullHom_hom _ _ g _ t l i j p r h k u v hu hv :=
        transitPull (chosen D i) (chosen D j) p r h k g t l u v hu hv
          (by rw [← hu,Category.assoc]; exact (congrArg (g ≫ ·) h).trans l)
          (by rw [← hv,Category.assoc]; exact (congrArg (g ≫ ·) k).trans l)
      hom_self _ _ i p h := transitId (chosen D i) p h
      hom_comp _ _ i j k p r s h e l := transitSeq (chosen D i) (chosen D j) (chosen D k) p r s h e l }

def joint (i : D.sieve.arrows.category) :=
  shiftSieve (along i.obj.hom) (compositeCover J F D) ⊓ (row D i).sieve

def localIso (i : D.sieve.arrows.category) :
    cut F (show joint D i ≤ (shiftedChart (along i.obj.hom) (flat D)).sieve from inf_le_left)
      (shiftedChart (along i.obj.hom) (flat D)).datum ≅
    cut F (show joint D i ≤ (row D i).sieve from inf_le_right) (row D i).datum := by
  refine Pseudofunctor.DescentData.isoMk (fun j =>
    bridgeIso (chosen D (ix (j.obj.hom ≫ i.obj.hom) j.property.1))
      (slot i j.obj.hom j.property.2 rfl)) ?_
  intro W q j k p r h l
  let a := chosen D (ix (j.obj.hom ≫ i.obj.hom) j.property.1)
  let b := chosen D (ix (k.obj.hom ≫ i.obj.hom) k.property.1)
  let c : Place D (j.obj.hom ≫ i.obj.hom) := slot i j.obj.hom j.property.2 rfl
  let d : Place D (k.obj.hom ≫ i.obj.hom) := slot i k.obj.hom k.property.2 rfl
  have u : p ≫ j.obj.hom ≫ i.obj.hom = q ≫ i.obj.hom :=
    (Category.assoc _ _ _).symm.trans (congrArg (· ≫ i.obj.hom) h)
  have v : r ≫ k.obj.hom ≫ i.obj.hom = q ≫ i.obj.hom :=
    (Category.assoc _ _ _).symm.trans (congrArg (· ≫ i.obj.hom) l)
  have z := transitSquare a c b d p r u v
  unfold c d at z
  rw [sameRow i _ _ _ _ _ _ p r u v q h l] at z
  exact z

def localChart (i : D.sieve.arrows.category) :
    shiftedChart (along i.obj.hom) (flat D) ≅ row D i where
  hom := (localIso D i).hom
  inv := (trim F (show (row D i).sieve ⊓ (shiftedChart (along i.obj.hom) (flat D)).sieve ≤ joint D i
    from le_inf inf_le_right inf_le_left)).map (localIso D i).inv
  hom_inv_id := by
    let A := shiftedChart (along i.obj.hom) (flat D)
    have h : joint D i ∈ J i.obj.left := J.intersection_covering A.covers (row D i).covers
    apply seeFaithful A A h inf_le_left inf_le_left
    refine (seeSeq A (row D i) A (T := joint D i) inf_le_left inf_le_right inf_le_left _ _).trans ?_
    exact (localIso D i).hom_inv_id
  inv_hom_id := by
    let A := shiftedChart (along i.obj.hom) (flat D)
    have h : joint D i ∈ J i.obj.left := J.intersection_covering A.covers (row D i).covers
    apply seeFaithful (row D i) (row D i) h inf_le_right inf_le_right
    refine (seeSeq (row D i) A (row D i) (T := joint D i) inf_le_right inf_le_left inf_le_right _ _).trans ?_
    exact (localIso D i).inv_hom_id

def spread (i : D.sieve.arrows.category) (p : Y ⟶ i.obj.left) (q : Y ⟶ X) (h : p ≫ i.obj.hom = q) :
    shiftedChart (along q) (flat D) ⟶ shiftedChart (along p) (row D i) :=
  ((chartSystem J F).mapComp' i.obj.hom.op.toLoc p.op.toLoc q.op.toLoc
    (by change (p ≫ i.obj.hom).op.toLoc = _; rw [h])).hom.toNatTrans.app (flat D) ≫
    chartMap (along p) (A := shiftedChart (along i.obj.hom) (flat D)) (B := row D i) (localChart D i).hom

theorem spreadAt (i : D.sieve.arrows.category) (p : Y ⟶ i.obj.left) (q : Y ⟶ X) (h : p ≫ i.obj.hom = q)
    (t : Z ⟶ Y) (hs : (flat D).sieve (t ≫ q)) (ht : (row D i).sieve (t ≫ p))
    (e : (t ≫ p) ≫ i.obj.hom = t ≫ q) :
    component (flat D) (row D i) (a := along q) (b := along p) (spread D i p q h)
      t _ _ hs ht rfl rfl =
    bridge (chosen D (ix (t ≫ q) hs)) (slot i (t ≫ p) ht e) := by
  let m := chartMap (along p) (A := shiftedChart (along i.obj.hom) (flat D)) (B := row D i) (localChart D i).hom
  have eq : along q = chainChange (along i.obj.hom) (along p) :=
    (congrArg along h.symm).trans (changeChain _ _)
  have k := congrArg (fun c => (chartFunctor J F c).toCatHom) eq
  have l := componentMove (flat D) (row D i) eq (a := chainChange (along i.obj.hom) (along p))
    (b := along p) (b' := along p) rfl k rfl m t _ _ hs ht e rfl rfl rfl
  change component (flat D) (row D i) (a := along q) (b := along p)
    ((eqToIso k).hom.toNatTrans.app (flat D) ≫ m ≫ 𝟙 _) t _ _ hs ht rfl rfl = _ at l
  rw [Category.comp_id] at l
  unfold spread chartSystem
  rw [strictComp _ _ _ _ h]
  refine l.trans ?_
  have aux : ∀ (s : Z ⟶ X) (hs : (flat D).sieve s) (e : (t ≫ p) ≫ i.obj.hom = s),
      component (flat D) (row D i) (a := chainChange (along i.obj.hom) (along p)) (b := along p)
        m t s (t ≫ p) hs ht e rfl = bridge (chosen D (ix s hs)) (slot i (t ≫ p) ht e) := by
    intro s hs e
    subst s
    rfl
  exact aux _ hs e

theorem spreadComm (i j : D.sieve.arrows.category) (p : Y ⟶ i.obj.left) (r : Y ⟶ j.obj.left)
    (q : Y ⟶ X) (h : p ≫ i.obj.hom = q) (k : r ≫ j.obj.hom = q) :
    spread D i p q h ≫
      (show shiftedChart (along p) (row D i) ⟶ shiftedChart (along r) (row D j) from
        D.datum.hom q (i₁ := i) (i₂ := j) p r h k) = spread D j r q k := by
  let A := shiftedChart (along q) (flat D)
  let B := shiftedChart (along p) (row D i)
  let L := shiftedChart (along r) (row D j)
  let T := (A.sieve ⊓ B.sieve) ⊓ L.sieve
  have ht : T ∈ J Y := J.intersection_covering (J.intersection_covering A.covers B.covers) L.covers
  apply seeFaithful A L ht (le_trans inf_le_left inf_le_left) inf_le_right
  apply Pseudofunctor.DescentData.hom_ext
  intro v
  let t := v.obj.hom
  have ha : (flat D).sieve (t ≫ q) := v.property.1.1
  have hb : (row D i).sieve (t ≫ p) := v.property.1.2
  have hl : (row D j).sieve (t ≫ r) := v.property.2
  have u : (t ≫ p) ≫ i.obj.hom = t ≫ q := by rw [Category.assoc,h]
  have w : (t ≫ r) ≫ j.obj.hom = t ≫ q := by rw [Category.assoc,k]
  let n : B ⟶ L := D.datum.hom q (i₁ := i) (i₂ := j) p r h k
  have z := componentSeq (flat D) (row D i) (row D j) (a := along q) (b := along p)
    (c := along r) (spread D i p q h) n t _ _ _ ha hb hl rfl rfl rfl
  refine z.symm.trans ?_
  refine Eq.trans ?_ (spreadAt D j r q k t ha hl w).symm
  rw [spreadAt D i p q h t ha hb u]
  have l := D.datum.pullHom_hom t q (t ≫ q) rfl (i₁ := i) (i₂ := j) p r h k _ _ rfl rfl
  have aux := componentPull (row D i) (row D j) (a := p) (b := r) n t _ _ rfl rfl (𝟙 _)
    _ _ hb hl (Category.id_comp _) (Category.id_comp _)
    (congrArg (· ≫ p) (Category.id_comp t)) (congrArg (· ≫ r) (Category.id_comp t))
  have km : ∀ (s : v.obj.left ⟶ Y) (a : s = t),
      component (row D i) (row D j) (a := along p) (b := along r) n s _ _ hb hl
        (congrArg (· ≫ p) a) (congrArg (· ≫ r) a) =
      component (row D i) (row D j) (a := along p) (b := along r) n t _ _ hb hl rfl rfl := by
    intro s a
    subst s
    rfl
  have aux' := aux.trans (km _ (Category.id_comp t))
  unfold n at aux'
  rw [l] at aux'
  refine (congrArg (fun x => bridge (chosen D (ix (t ≫ q) ha)) (slot i (t ≫ p) hb u) ≫ x) aux'.symm).trans ?_
  exact bridgeSeq _ (slot i (t ≫ p) hb u) (slot j (t ≫ r) hl w)

def realization : (compareCover (chartSystem J F) D.sieve).obj (flat D) ≅ D.datum := by
  refine Pseudofunctor.DescentData.isoMk (localChart D) ?_
  intro Y q i j p r h k
  let G := chartSystem J F
  let M : G.obj ⟨op X⟩ := flat D
  let a := (Cat.Hom.toNatIso (G.mapComp' i.obj.hom.op.toLoc p.op.toLoc q.op.toLoc
    (by change (p ≫ i.obj.hom).op.toLoc = _; rw [show p ≫ i.obj.hom = q from h]))).app M
  let b := (Cat.Hom.toNatIso (G.mapComp' j.obj.hom.op.toLoc r.op.toLoc q.op.toLoc
    (by change (r ≫ j.obj.hom).op.toLoc = _; rw [show r ≫ j.obj.hom = q from k]))).app M
  change (G.map p.op.toLoc).toFunctor.map (localChart D i).hom ≫
    D.datum.hom q (i₁ := i) (i₂ := j) p r h k =
    (a.inv ≫ b.hom) ≫ (G.map r.op.toLoc).toFunctor.map (localChart D j).hom
  apply (cancel_epi a.hom).mp
  rw [Category.assoc a.inv, Iso.hom_inv_id_assoc,← Category.assoc]
  exact spreadComm D i j p r q h k

theorem complete (J : GrothendieckTopology C) (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u})
    [F.IsPrestack J] : Assembles J F := by
  intro X D
  let e := compositeLe J F D
  exact ⟨flat D,⟨((finerIso (chartSystem J F) e).app (flat D)).symm ≪≫
    (finer (chartSystem J F) e).mapIso (realization D)⟩⟩

theorem chartStack (J : GrothendieckTopology C) (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u})
    [F.IsPrestack J] : (chartSystem J F).IsStack J :=
  (chartStackIff J F).mpr (complete J F)

end Flatten

section Higher


open KUOS.Architecture.DependentOriginationEtaV112
variable {X : Type u} {Q : Type w} {R : Q → Type v} {D : Type t}
  {step : ∀ q, X → R q → X → Prop} {g : X → D}
  {U V : Port.{u,w,v,t,l} step g} {p q r : U ⟶ V}
  {x y z : Trail p q} {s t' u' : Trail q r}



def switchSide {a b : Reduction x y} : Switch a b → ℕ
  | .cross _ _ _ _ => 0
  | .left _ _ => 1
  | .right _ _ => 2

def initialSide {a b : Reduction x y} : Four a b → ℕ
  | .nil _ => 0
  | .cons s _ => switchSide s

variable {a b c : Reduction x y} {d e f : Reduction y z}

def pushLeft (a : Reduction x y) {d e : Reduction y z} :
    Four d e → Four (joinRed a d) (joinRed a e)
  | .nil _ => .nil _
  | .cons k l => .cons (.left a k) (pushLeft a l)

def pushRight {a b : Reduction x y} (d : Reduction y z) :
    Four a b → Four (joinRed a d) (joinRed b d)
  | .nil _ => .nil _
  | .cons k l => .cons (.right k d) (pushRight d l)

theorem pushLeftPaste (a : Reduction x y) (h : Four d e) (k : Four e f) :
    pushLeft a (paste h k) = paste (pushLeft a h) (pushLeft a k) := by
  induction h with
  | nil => rfl
  | cons s t ih => exact congrArg (Four.cons (.left a s)) (ih k)

theorem pushRightPaste (d : Reduction y z) (h : Four a b) (k : Four b c) :
    pushRight d (paste h k) = paste (pushRight d h) (pushRight d k) := by
  induction h with
  | nil => rfl
  | cons s t ih => exact congrArg (Four.cons (.right s d)) (ih k)

def horizontalFour (h : Four a b) (k : Four d e) :
    Four (joinRed a d) (joinRed b e) := paste (pushRight d h) (pushLeft b k)

def reverseFour (h : Four a b) (k : Four d e) :
    Four (joinRed a d) (joinRed b e) := paste (pushLeft a k) (pushRight e h)

def sizeFour {a b : Reduction x y} : Four a b → ℕ
  | .nil _ => 0
  | .cons _ h => sizeFour h + 1

theorem fourOrders (h : Four a b) (k : Four d e) :
    horizontalFour h k = reverseFour h k ↔ sizeFour h = 0 ∨ sizeFour k = 0 := by
  cases h with
  | nil => exact ⟨fun _ => Or.inl rfl,fun _ => (pasteUnit _).symm⟩
  | cons s h =>
    cases k with
    | nil => exact ⟨fun _ => Or.inr rfl,fun _ => pasteUnit _⟩
    | cons t k =>
      constructor
      · intro h
        have e : (2 : ℕ) = 1 := congrArg initialSide h
        contradiction
      · rintro (u|u) <;> exact (Nat.succ_ne_zero _ u).elim

theorem sizePaste (h : Four a b) (k : Four b c) :
    sizeFour (paste h k) = sizeFour h + sizeFour k := by
  induction h with
  | nil => simp [paste,sizeFour]
  | cons s t ih => simp only [paste,sizeFour,ih]; omega

theorem sizeLeft (a : Reduction x y) (k : Four d e) : sizeFour (pushLeft a k) = sizeFour k := by
  induction k with
  | nil => rfl
  | cons s t ih => exact congrArg Nat.succ ih

theorem sizeRight (d : Reduction y z) (h : Four a b) : sizeFour (pushRight d h) = sizeFour h := by
  induction h with
  | nil => rfl
  | cons s t ih => exact congrArg Nat.succ ih

inductive Five : {x y : Trail p q} → {a b : Reduction x y} → Four a b → Four a b → Type (max u w v t l) where
  | unit {x y : Trail p q} {a b : Reduction x y} (h : Four a b) : Five h h
  | square {x y z : Trail p q} {a b : Reduction x y} {d e : Reduction y z}
      (h : Four a b) (k : Four d e) (u : sizeFour h ≠ 0) (v : sizeFour k ≠ 0) :
      Five (horizontalFour h k) (reverseFour h k)
  | chain {x y : Trail p q} {a b : Reduction x y} {h k l : Four a b}
      (u : Five h k) (v : Five k l) : Five h l
  | context {x y : Trail p q} {a b c : Reduction x y} {h k : Four a b} {l m : Four b c}
      (u : Five h k) (v : Five l m) : Five (paste h l) (paste k m)

theorem fiveSize {h k : Four a b} (u : Five h k) : sizeFour h = sizeFour k := by
  induction u with
  | unit => rfl
  | square h k _ _ => simp only [horizontalFour,reverseFour,sizePaste,sizeLeft,sizeRight,Nat.add_comm]
  | chain _ _ u v => exact u.trans v
  | context _ _ u v => rw [sizePaste,sizePaste,u,v]

def fifthExchange (h : Four a b) (k : Four d e) : Five (horizontalFour h k) (reverseFour h k) := by
  by_cases t : sizeFour h = 0 ∨ sizeFour k = 0
  · rw [(fourOrders h k).mpr t]
    exact .unit _
  · exact .square h k (fun u => t (.inl u)) (fun v => t (.inr v))

def fifthInterchange (h : Four a b) (k : Four b c) (l : Four d e) (m : Four e f) :
    Five (horizontalFour (paste h k) (paste l m)) (paste (horizontalFour h l) (horizontalFour k m)) := by
  unfold horizontalFour
  rw [pushRightPaste,pushLeftPaste,pasteAssoc,← pasteAssoc (pushRight d k),
    pasteAssoc (pushRight d h),← pasteAssoc (pushLeft b l)]
  exact .context (.unit _) (.context (fifthExchange k l) (.unit _))
end Higher

section Coherence
variable {C : Type u} [Category.{u} C] (J : GrothendieckTopology C)
  {S T U V : C} (f : T ⟶ S) (g : U ⟶ T)
  (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) (A B : F.obj ⟨op S⟩)

def baseObject (A : F.obj ⟨op S⟩) :
    (F.map (g ≫ f).op.toLoc).toFunctor.obj A ≅
    (F.map g.op.toLoc).toFunctor.obj ((F.map f.op.toLoc).toFunctor.obj A) :=
  (Cat.Hom.toNatIso (F.mapComp' f.op.toLoc g.op.toLoc (g ≫ f).op.toLoc rfl)).app A

def sequential :=
  twiceIso f g _ _ _ (F.overMapCompPresheafHomIso A B f)
    (F.overMapCompPresheafHomIso ((F.map f.op.toLoc).toFunctor.obj A) ((F.map f.op.toLoc).toFunctor.obj B) g)

theorem conjugate (t : V ⟶ U) (q q' : V ⟶ S) (h : t ≫ g ≫ f = q) (k : (t ≫ g) ≫ f = q')
    (e : 𝟙 V ≫ q = q') (x : (F.map q.op.toLoc).toFunctor.obj A ⟶ (F.map q.op.toLoc).toFunctor.obj B) :
    let a := Cat.Hom.toNatIso (F.mapComp' (g ≫ f).op.toLoc t.op.toLoc q.op.toLoc
      (by change (t ≫ g ≫ f).op.toLoc = _; rw [h]))
    let b := Cat.Hom.toNatIso (F.mapComp' f.op.toLoc (t ≫ g).op.toLoc q'.op.toLoc
      (by change ((t ≫ g) ≫ f).op.toLoc = _; rw [k]))
    let c := Cat.Hom.toNatIso (F.mapComp' g.op.toLoc t.op.toLoc (t ≫ g).op.toLoc rfl)
    (F.map t.op.toLoc).toFunctor.map (baseObject f g F A).inv ≫
      ((a.app A).inv ≫ x) ≫ (a.app B).hom ≫ (F.map t.op.toLoc).toFunctor.map (baseObject f g F B).hom =
    ((c.app ((F.map f.op.toLoc).toFunctor.obj A)).inv ≫
      ((b.app A).inv ≫ pullHom (F := F) (M₁ := A) (M₂ := B) (f₁ := q) (f₂ := q) x (𝟙 V) q' q' e e) ≫
       (b.app B).hom) ≫ (c.app ((F.map f.op.toLoc).toFunctor.obj B)).hom := by
  have j : q = q' := (Category.id_comp q).symm.trans e
  cases j
  dsimp only [baseObject,Cat.Hom.toNatIso]
  rw [pullHom_id]
  simp only [Category.assoc]
  erw [F.mapComp'_inv_whiskerRight_mapComp'₀₂₃_inv_app_assoc f.op.toLoc g.op.toLoc t.op.toLoc
    (g ≫ f).op.toLoc (t ≫ g).op.toLoc q.op.toLoc rfl rfl
    (by change (t ≫ g ≫ f).op.toLoc = _; rw [h]),
    F.mapComp'₀₂₃_hom_comp_mapComp'_hom_whiskerRight_app f.op.toLoc g.op.toLoc t.op.toLoc
    (g ≫ f).op.toLoc (t ≫ g).op.toLoc q.op.toLoc rfl rfl
    (by change (t ≫ g ≫ f).op.toLoc = _; rw [h])]
  simp

theorem rawComparison (X : (Over U)ᵒᵖ)
    (x : (F.presheafHom A B).obj ((Over.map (g ≫ f)).op.obj X)) :
    (F.map X.unop.hom.op.toLoc).toFunctor.map (baseObject f g F A).inv ≫
      (F.overMapCompPresheafHomIso A B (g ≫ f)).hom.app X x ≫
      (F.map X.unop.hom.op.toLoc).toFunctor.map (baseObject f g F B).hom =
    (sequential f g F A B).hom.app X x := by
  have z := conjugate f g F A B X.unop.hom _ _ rfl rfl
    ((Category.id_comp _).trans (Category.assoc _ _ _).symm) x
  dsimp only at z
  rw [← Category.assoc _ _ ((F.map X.unop.hom.op.toLoc).toFunctor.map (baseObject f g F B).hom)] at z
  exact z

def comparisonHom :=
  (homBase J (g ≫ f) F A B).symm ≪≫ baseIso J (g ≫ f) _ _ (sequential f g F A B)

theorem comparisonCoherent :
    homBase J (g ≫ f) F A B ≪≫ comparisonHom J f g F A B =
      twiceIso f g _ _ _ (homBase J f F A B)
        (homBase J g F ((F.map f.op.toLoc).toFunctor.obj A) ((F.map f.op.toLoc).toFunctor.obj B)) := by
  unfold comparisonHom sequential
  rw [← Iso.trans_assoc,Iso.self_symm_id,Iso.refl_trans,twiceHom]

theorem comparisonUnit (X : (Over U)ᵒᵖ)
    (x : (F.presheafHom A B).obj ((Over.map (g ≫ f)).op.obj X)) :
    (comparisonHom J f g F A B).hom.app X
      ((insertHom J F _ _).app X ((F.overMapCompPresheafHomIso A B (g ≫ f)).hom.app X x)) =
    (insertHom J F _ _).app X
      ((F.map X.unop.hom.op.toLoc).toFunctor.map (baseObject f g F A).inv ≫
       (F.overMapCompPresheafHomIso A B (g ≫ f)).hom.app X x ≫
       (F.map X.unop.hom.op.toLoc).toFunctor.map (baseObject f g F B).hom) := by
  rw [rawComparison,← changeRaw]
  have h := congrArg (fun z => z.app X) (baseEquation J (g ≫ f) _ _ (sequential f g F A B))
  have k := ConcreteCategory.congr_hom h x
  let e := homBase J (g ≫ f) F A B
  let t := baseIso J (g ≫ f) _ _ (sequential f g F A B)
  change t.hom.app X (e.inv.app X (e.hom.app X _)) = _
  rw [Iso.hom_inv_id_app_apply]
  exact k
end Coherence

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
#print axioms slot
#print axioms sameRow
#print axioms sandwich
#print axioms transitPull
#print axioms flat
#print axioms joint
#print axioms localIso
#print axioms localChart
#print axioms spread
#print axioms spreadAt
#print axioms spreadComm
#print axioms realization
#print axioms complete
#print axioms chartStack
#print axioms switchSide
#print axioms initialSide
#print axioms pushLeft
#print axioms pushRight
#print axioms pushLeftPaste
#print axioms pushRightPaste
#print axioms horizontalFour
#print axioms reverseFour
#print axioms sizeFour
#print axioms fourOrders
#print axioms sizePaste
#print axioms sizeLeft
#print axioms sizeRight
#print axioms Five
#print axioms fiveSize
#print axioms fifthExchange
#print axioms fifthInterchange
#print axioms baseObject
#print axioms sequential
#print axioms conjugate
#print axioms rawComparison
#print axioms comparisonHom
#print axioms comparisonCoherent
#print axioms comparisonUnit
end KUOS.Architecture.DependentOriginationEtaV123
