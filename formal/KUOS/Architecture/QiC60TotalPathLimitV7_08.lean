import KUOS.Architecture.QiC60PathShapeDescentV7_07

/-! Effective morphism descent and the ordinary Cat limit for all path shapes.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV708
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV699
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV701
open KUOS.Architecture.QiC60SharedEdgeV702
open KUOS.Architecture.QiC60SharedEdgeV703
open KUOS.Architecture.QiC60SharedEdgeV690
open KUOS.Architecture.QiC60SharedEdgeV704
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV707
open KUOS.Architecture.QiC60SharedEdgeV656N
open CategoryTheory.Limits
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

variable {a b : Fin 9}

theorem selectedV708Cast {C D : Type} [Category.{0} C] [Category.{0} D]
    {F G : C ⥤ D} (e : F = G) (x y : C) (u : F.obj x ⟶ F.obj y)
    (hx : G.obj x = F.obj x) (hy : G.obj y = F.obj y) :
    selectedV701Transport e x y u = eqToHom hx ≫ u ≫ eqToHom hy.symm := by
  subst G
  simp [selectedV701Transport]

theorem selectedV708Post {C D E : Type} [Category.{0} C] [Category.{0} D] [Category.{0} E]
    (J : D ⥤ E) {x y x' y' : D} (hx : x' = x) (hy : y' = y) (u : x ⟶ y)
    {F G : C ⥤ E} (e : F = G) (a b : C)
    (h : F.obj a = J.obj x) (k : F.obj b = J.obj y)
    (r : G.obj a = J.obj x') (s : G.obj b = J.obj y') :
    selectedV701Transport e a b (eqToHom h ≫ J.map u ≫ eqToHom k.symm) =
      eqToHom r ≫ J.map (eqToHom hx ≫ u ≫ eqToHom hy.symm) ≫ eqToHom s.symm := by
  subst G
  subst x'
  subst y'
  simp [selectedV701Transport]

variable (A B : SelectedV688Vertex a b)

def selectedV708Family (X Y : SelectedV688Space selectedV688GlobalH A B) :=
  ∀ s : Site, (selectedV706Project A B s).obj X ⟶ (selectedV706Project A B s).obj Y

def selectedV708Compatible (X Y : SelectedV688Space selectedV688GlobalH A B)
    (l : selectedV708Family A B X Y) : Prop :=
  ∀ (s t : Site) (h : s ≤ t), selectedV701Transport (selectedV706Natural A B h) X Y
    ((selectedV706Restrict A B h).map (l s)) = l t

theorem selectedV708Necessary (X Y : SelectedV688Space selectedV688GlobalH A B) (f : X ⟶ Y) :
    selectedV708Compatible A B X Y (fun s => (selectedV706Project A B s).map f) :=
  fun _ _ h => selectedV701Map (selectedV706Natural A B h) X Y f

theorem selectedV708Shape (X Y : SelectedV688Space selectedV688GlobalH A B)
    (l : selectedV708Family A B X Y) : X.1 = Y.1 :=
  selectedV688ShapeHom (selectedV700Site (Site.face (.pentagon .north)))
    (l (Site.face (.pentagon .north)))

theorem selectedV708Unique (X Y : SelectedV688Space selectedV688GlobalH A B)
    (l : selectedV708Family A B X Y) :
    selectedV708Compatible A B X Y l ↔ ∃! f : X ⟶ Y,
      ∀ s, (selectedV706Project A B s).map f = l s := by
  constructor
  · intro h
    have e := selectedV708Shape A B X Y l
    rcases X with ⟨p,x⟩
    rcases Y with ⟨q,y⟩
    change p = q at e
    subst q
    let J := fun s : Site => CategoryTheory.Sigma.incl (C := fun r : Quiver.Path A B =>
      (selectedV688Fibre (selectedV700Site s) r : Type)) p
    let ff := fun s => Functor.FullyFaithful.ofFullyFaithful (J s)
    let m : selectedV701Family p x y := fun s => (ff s).preimage
      (X := (selectedV700Project s p).obj x) (Y := (selectedV700Project s p).obj y) (l s)
    have hm (s : Site) : (J s).map (m s) = l s := (ff s).map_preimage _
    have hc : selectedV701Compatible p x y m := by
      intro s t k
      apply (J t).map_injective
      rw [hm t]
      have d := h s t k
      rw [← hm s] at d
      let ex := fun z => congrArg (fun F : selectedV688Fibre selectedV688GlobalH p ⥤
        selectedV688Fibre (selectedV700Site t) p => F.obj z) (selectedV700Natural k p).symm
      rw [selectedV708Cast _ x y _ (ex x) (ex y)]
      refine Eq.trans ?_ d
      have w := selectedV708Post (J t) (ex x) (ex y) ((selectedV700Restrict k p).map (m s))
        (selectedV706Natural A B k) ⟨p,x⟩ ⟨p,y⟩ rfl rfl rfl rfl
      simp only [eqToHom_refl, Category.id_comp, Category.comp_id] at w
      exact w.symm
    obtain ⟨f,hf,_⟩ := (selectedV701Unique p x y m).mp hc
    let I := CategoryTheory.Sigma.incl (C := fun r : Quiver.Path A B =>
      (selectedV688Fibre selectedV688GlobalH r : Type)) p
    have r (s : Site) : (selectedV706Project A B s).map (I.map f) = l s :=
      (congrArg (fun u => (J s).map u) (hf s)).trans (hm s)
    exact ⟨I.map f,r,fun g hg => selectedV706Faithful A B g _ (fun P =>
      (hg (Site.face P)).trans (r (Site.face P)).symm)⟩
  · rintro ⟨f,hf,_⟩
    have e : (fun s => (selectedV706Project A B s).map f) = l := funext hf
    exact e ▸ selectedV708Necessary A B X Y f

def selectedV708Equiv (X Y : SelectedV688Space selectedV688GlobalH A B) :
    (X ⟶ Y) ≃ {l : selectedV708Family A B X Y // selectedV708Compatible A B X Y l} where
  toFun f := ⟨fun s => (selectedV706Project A B s).map f, selectedV708Necessary A B X Y f⟩
  invFun l := Classical.choose ((selectedV708Unique A B X Y l.val).mp l.property)
  left_inv f := ((Classical.choose_spec ((selectedV708Unique A B X Y _).mp
    (selectedV708Necessary A B X Y f))).2 f (fun _ => rfl)).symm
  right_inv l := Subtype.ext (funext (Classical.choose_spec
    ((selectedV708Unique A B X Y l.val).mp l.property)).1)

theorem selectedV708Conj {C D : Type} [Category.{0} C] [Category.{0} D]
    {F G : C ⥤ D} (e : F = G) {x y : C} (u : x ⟶ y)
    {a b : D} (h : a = F.obj x) (k : b = F.obj y) (r : a = G.obj x) (s : b = G.obj y) :
    eqToHom h ≫ F.map u ≫ eqToHom k.symm = eqToHom r ≫ G.map u ≫ eqToHom s.symm := by
  subst G
  rfl

theorem selectedV708Exists (T : Cone (selectedV706Diagram A B)) :
    ∃! F : T.pt ⥤ SelectedV688Space selectedV688GlobalH A B,
      ∀ s, F ⋙ selectedV706Project A B s = (T.π.app s).toFunctor := by
  have mapped {C D : Type} [Category.{0} C] [Category.{0} D]
      (J : C ⥤ D) {x y : C} (h : x = y) :
      J.map (eqToHom h) = eqToHom (congrArg J.obj h) := by
    subst y
    exact J.map_id x
  let L : ∀ s : Site, T.pt ⥤ SelectedV688Space (selectedV700Site s) A B :=
    fun s => (T.π.app s).toFunctor
  have nat (s t : Site) (k : s ≤ t) : L s ⋙ selectedV706Restrict A B k = L t :=
    congrArg (fun m : T.pt ⟶ (selectedV706Diagram A B).obj t => m.toFunctor)
      (T.w (homOfLE k))
  have obj (x : T.pt) := (selectedV707Descent A B (fun s => (L s).obj x)).mp
    (fun s t k => congrArg (fun F : T.pt ⥤ SelectedV688Space (selectedV700Site t) A B =>
      F.obj x) (nat s t k))
  let O := fun x => Classical.choose (obj x)
  have E (x : T.pt) (s : Site) : (selectedV706Project A B s).obj (O x) = (L s).obj x :=
    (Classical.choose_spec (obj x)).1 s
  let D := fun (x y : T.pt) (u : x ⟶ y) (s : Site) =>
    eqToHom (E x s) ≫ (L s).map u ≫ eqToHom (E y s).symm
  have good (x y : T.pt) (u : x ⟶ y) : selectedV708Compatible A B (O x) (O y) (D x y u) := by
    intro s t k
    let R := selectedV706Restrict A B k
    let z := fun w => congrArg (fun F : T.pt ⥤ SelectedV688Space (selectedV700Site t) A B =>
      F.obj w) (nat s t k)
    have r := selectedV708Conj (nat s t k) u ((E x t).trans (z x).symm)
      ((E y t).trans (z y).symm) (E x t) (E y t)
    let w := fun o => congrArg (fun F : SelectedV688Space selectedV688GlobalH A B ⥤
      SelectedV688Space (selectedV700Site t) A B => F.obj o) (selectedV706Natural A B k).symm
    refine Eq.trans ?_ r
    rw [selectedV708Cast _ _ _ _ (w (O x)) (w (O y))]
    simp [D, Category.assoc, mapped]
  have lift (x y : T.pt) (u : x ⟶ y) :=
    (selectedV708Unique A B (O x) (O y) (D x y u)).mp (good x y u)
  let M := fun (x y : T.pt) (u : x ⟶ y) => Classical.choose (lift x y u)
  have H (x y : T.pt) (u : x ⟶ y) (s : Site) :
      (selectedV706Project A B s).map (M x y u) = D x y u s :=
    (Classical.choose_spec (lift x y u)).1 s
  let F : T.pt ⥤ SelectedV688Space selectedV688GlobalH A B :=
    { obj := O
      map := fun {x y} u => M x y u
      map_id := by
        intro x
        apply selectedV706Faithful A B
        intro P
        rw [H]
        simp [D]
      map_comp := by
        intro x y z u v
        apply selectedV706Faithful A B
        intro P
        rw [H, CategoryTheory.Functor.map_comp, H, H]
        simp [D, Category.assoc] }
  refine ⟨F, ?_, ?_⟩
  · intro s
    apply CategoryTheory.Functor.hext
    · exact fun x => E x s
    · intro x y u
      exact (conj_eqToHom_iff_heq _ _ (E x s) (E y s)).1 (H x y u s)
  · intro G hG
    have e (x : T.pt) : G.obj x = O x :=
      (Classical.choose_spec (obj x)).2 (G.obj x) (fun s =>
        congrArg (fun K : T.pt ⥤ SelectedV688Space (selectedV700Site s) A B =>
          K.obj x) (hG s))
    apply CategoryTheory.Functor.hext
    · exact e
    · intro x y u
      apply (conj_eqToHom_iff_heq _ _ (e x) (e y)).1
      apply selectedV706Faithful A B
      intro P
      let s := Site.face P
      let J := selectedV706Project A B s
      have d := selectedV708Conj (F := G ⋙ J) (G := L s) (hG s) u rfl rfl
        ((congrArg J.obj (e x)).trans (E x s)) ((congrArg J.obj (e y)).trans (E y s))
      change J.map (G.map u) = J.map (eqToHom (e x) ≫ M x y u ≫ eqToHom (e y).symm)
      simp only [eqToHom_refl, Category.id_comp, Category.comp_id] at d
      refine Eq.trans d ?_
      simp [J, H, D, Category.assoc, mapped]

def selectedV708Lift (T : Cone (selectedV706Diagram A B)) :
    T.pt ⥤ SelectedV688Space selectedV688GlobalH A B :=
  Classical.choose (selectedV708Exists A B T)

theorem selectedV708Fac (T : Cone (selectedV706Diagram A B)) (s : Site) :
    selectedV708Lift A B T ⋙ selectedV706Project A B s = (T.π.app s).toFunctor :=
  (Classical.choose_spec (selectedV708Exists A B T)).1 s

theorem selectedV708Uniq (T : Cone (selectedV706Diagram A B)) (m : T.pt ⟶ (selectedV706Cone A B).pt)
    (h : ∀ s, m ≫ (selectedV706Cone A B).π.app s = T.π.app s) :
    m = (selectedV708Lift A B T).toCatHom := by
  apply Cat.ext
  apply (Classical.choose_spec (selectedV708Exists A B T)).2 m.toFunctor
  intro s
  exact congrArg (fun n : T.pt ⟶ (selectedV706Diagram A B).obj s => n.toFunctor) (h s)

def selectedV708IsLimit : IsLimit (selectedV706Cone A B) where
  lift T := (selectedV708Lift A B T).toCatHom
  fac T s := Cat.ext (selectedV708Fac A B T s)
  uniq := selectedV708Uniq A B

#print axioms selectedV708Cast
#print axioms selectedV708Post
#print axioms selectedV708Family
#print axioms selectedV708Compatible
#print axioms selectedV708Necessary
#print axioms selectedV708Shape
#print axioms selectedV708Unique
#print axioms selectedV708Equiv
#print axioms selectedV708Conj
#print axioms selectedV708Exists
#print axioms selectedV708Lift
#print axioms selectedV708Fac
#print axioms selectedV708Uniq
#print axioms selectedV708IsLimit
end
end KUOS.Architecture.QiC60SharedEdgeV708
