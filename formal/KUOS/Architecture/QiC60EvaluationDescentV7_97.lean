import KUOS.Architecture.QiC60PathEvaluationV7_96

/-! External evaluation, coherent binary selection, and two-index descent.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV797
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV676
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV687
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV690
open KUOS.Architecture.QiC60SharedEdgeV693
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV696
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV708
open KUOS.Architecture.QiC60SharedEdgeV709
open KUOS.Architecture.QiC60SharedEdgeV796
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section
variable {J K : Type} [Category.{0} J] [Category.{0} K]
section Graph
variable {D E : Type} [Category.{0} D] [Category.{0} E] (L : D → E)

def selectedV797Universal (J : Type) [Category.{0} J] :
    (J ⥤ SelectedV796Graph L) ≃
      {p : (J ⥤ D) × (J ⥤ E) // ∀ i, p.2.obj i = L (p.1.obj i)} where
  toFun F := ⟨(F ⋙ selectedV796Source L,F ⋙ selectedV796Target L),fun _ => rfl⟩
  invFun p := selectedV796Lift L p.val.1 p.val.2 p.property
  left_inv F := by
    refine CategoryTheory.Functor.ext (fun _ => rfl) ?_
    intro i j f
    simp only [eqToHom_refl,Category.id_comp,Category.comp_id]
    refine _root_.Prod.ext rfl ?_
    change 𝟙 _ ≫ (F.map f).2 ≫ 𝟙 _ = (F.map f).2
    rw [Category.id_comp,Category.comp_id]
  right_inv := by
    rintro ⟨⟨F,G⟩,e⟩
    refine Subtype.ext (_root_.Prod.ext rfl ?_)
    change selectedV796Lift L F G e ⋙ selectedV796Target L = G
    refine CategoryTheory.Functor.ext (fun i => (e i).symm) ?_
    intro i j f
    rfl

theorem selectedV797Unique (F : J ⥤ D) (G : J ⥤ E) (e : ∀ i, G.obj i = L (F.obj i)) :
    ∃! H : J ⥤ SelectedV796Graph L,
      H ⋙ selectedV796Source L = F ∧ H ⋙ selectedV796Target L = G := by
  let U := selectedV797Universal L J
  let p : {p : (J ⥤ D) × (J ⥤ E) // ∀ i, p.2.obj i = L (p.1.obj i)} := ⟨(F,G),e⟩
  have h := congrArg Subtype.val (U.apply_symm_apply p)
  refine ⟨U.symm p,⟨congrArg _root_.Prod.fst h,congrArg _root_.Prod.snd h⟩,?_⟩
  rintro H ⟨h₁,h₂⟩
  exact U.injective ((show U H = p from Subtype.ext (_root_.Prod.ext h₁ h₂)).trans
    (U.apply_symm_apply p).symm)

def selectedV797Pair {F G : J ⥤ SelectedV796Graph L}
    (u : F ⋙ selectedV796Source L ⟶ G ⋙ selectedV796Source L)
    (v : F ⋙ selectedV796Target L ⟶ G ⋙ selectedV796Target L) : F ⟶ G where
  app i := (u.app i,v.app i)
  naturality _ _ f := _root_.Prod.ext (u.naturality f) (v.naturality f)

theorem selectedV797Two {F G : J ⥤ SelectedV796Graph L}
    (u : F ⋙ selectedV796Source L ⟶ G ⋙ selectedV796Source L)
    (v : F ⋙ selectedV796Target L ⟶ G ⋙ selectedV796Target L) :
    ∃! α : F ⟶ G, Functor.whiskerRight α (selectedV796Source L) = u ∧
      selectedV796Transform L α = v := by
  refine ⟨selectedV797Pair L u v,⟨rfl,rfl⟩,?_⟩
  rintro α ⟨rfl,rfl⟩
  rfl

structure SelectedV797Domain {D E : Type} (L : D → E) where
  val : D

instance selectedV797Category : Category.{0} (SelectedV797Domain L) where
  Hom X Y := { _f : X.val ⟶ Y.val // Nonempty (L X.val ⟶ L Y.val) }
  id _ := ⟨𝟙 _,⟨𝟙 _⟩⟩
  comp f g := ⟨f.val ≫ g.val, f.property.elim (fun u => g.property.elim (fun v => ⟨u ≫ v⟩))⟩
  id_comp f := Subtype.ext (Category.id_comp f.val)
  comp_id f := Subtype.ext (Category.comp_id f.val)
  assoc f g h := Subtype.ext (Category.assoc f.val g.val h.val)

def selectedV797Forget : SelectedV797Domain L ⥤ D where
  obj X := X.val
  map f := f.val
  map_id _ := rfl
  map_comp _ _ := rfl

theorem selectedV797Maximum (R : ∀ X Y : D, (X ⟶ Y) → Prop) :
    (∀ X Y f, R X Y f → ∃ g : (⟨X⟩ : SelectedV796Graph L) ⟶ ⟨Y⟩,
      (selectedV796Source L).map g = f) ↔
    ∀ X Y f, R X Y f → ∃! g : (⟨X⟩ : SelectedV797Domain L) ⟶ ⟨Y⟩,
      (selectedV797Forget L).map g = f := by
  constructor
  · intro h X Y f hf
    obtain ⟨g,_⟩ := h X Y f hf
    exact ⟨⟨f,⟨g.2⟩⟩,rfl,fun _ k => Subtype.ext k⟩
  · intro h X Y f hf
    obtain ⟨g,_,_⟩ := h X Y f hf
    exact (selectedV796Liftable L ⟨X⟩ ⟨Y⟩ f).mpr g.property

theorem selectedV797Selection :
    (∃ S : SelectedV797Domain L ⥤ SelectedV796Graph L,
      S ⋙ selectedV796Source L = selectedV797Forget L) ↔
    ∃ T : SelectedV797Domain L ⥤ E, ∀ X, T.obj X = L X.val := by
  constructor
  · rintro ⟨S,h⟩
    exact ⟨S ⋙ selectedV796Target L,fun X => congrArg L (congrArg (fun F => F.obj X) h)⟩
  · rintro ⟨T,e⟩
    exact ⟨selectedV796Lift L (selectedV797Forget L) T e,rfl⟩
end Graph

variable {a b : Fin 9}
local notation "H₁" => selectedV688GlobalH
local notation "P₁" => SelectedV688Space selectedV688GlobalH
section Binary
variable (A B C : SelectedV688Vertex a b)

def selectedV797Paste (X : H₁ A B × H₁ B C) : H₁ A C :=
  selectedV687GlobalPaste X.1 X.2

theorem selectedV797Flags {X Y : H₁ A B × H₁ B C} (f : X ⟶ Y) :
    Nonempty (selectedV797Paste A B C X ⟶ selectedV797Paste A B C Y) ↔
      ∀ q, SelectedV693Comm (f.1 q) (f.2 q) := by
  constructor
  · rintro ⟨g⟩ q
    exact (selectedV696Hom (f.1 q) (f.2 q)).mp ⟨g q⟩
  · intro h
    exact ⟨fun q => ⟨selectedV687Component (f.1 q) (f.2 q),h q⟩⟩

local notation "M₁" => SelectedV797Domain (selectedV797Paste A B C)

def selectedV797Choose : M₁ ⥤ H₁ A C where
  obj X := selectedV797Paste A B C X.val
  map f := fun q => ⟨selectedV687Component (f.val.1 q) (f.val.2 q),
    (selectedV797Flags A B C f.val).mp f.property q⟩
  map_id X := by
    funext q
    apply selectedV685Hom_ext
    intro e
    exact (selectedV676Bifunctor
      (A.receiver.obj (selectedV664Project.obj e) q).term
      (B.receiver.obj (selectedV664Project.obj e) q).term
      (C.receiver.obj (selectedV664Project.obj e) q).term).map_id
        (selectedV685Object (X.val.1 q) e,selectedV685Object (X.val.2 q) e)
  map_comp {X Y Z} f g := by
    funext q
    apply selectedV685Hom_ext
    intro e
    exact (selectedV676Bifunctor
      (A.receiver.obj (selectedV664Project.obj e) q).term
      (B.receiver.obj (selectedV664Project.obj e) q).term
      (C.receiver.obj (selectedV664Project.obj e) q).term).map_comp
        (⟨(f.val.1 q).app e,(f.val.2 q).app e⟩ :
          (selectedV685Object (X.val.1 q) e,selectedV685Object (X.val.2 q) e) ⟶
          (selectedV685Object (Y.val.1 q) e,selectedV685Object (Y.val.2 q) e))
        (⟨(g.val.1 q).app e,(g.val.2 q).app e⟩ :
          (selectedV685Object (Y.val.1 q) e,selectedV685Object (Y.val.2 q) e) ⟶
          (selectedV685Object (Z.val.1 q) e,selectedV685Object (Z.val.2 q) e))

theorem selectedV797Section :
    ∃! S : M₁ ⥤ SelectedV796Graph (selectedV797Paste A B C),
      S ⋙ selectedV796Source _ = selectedV797Forget (selectedV797Paste A B C) ∧
      S ⋙ selectedV796Target _ = selectedV797Choose A B C :=
  selectedV797Unique _ _ _ (fun _ => rfl)

theorem selectedV797Proper :
    ∃ X Y : H₁ A A × H₁ A A, Nonempty (X ⟶ Y) ∧
      ¬ Nonempty ((⟨X⟩ : SelectedV797Domain (selectedV797Paste A A A)) ⟶ ⟨Y⟩) := by
  let T := selectedV685SelfGlobal A.steps
  let U : H₁ A A := fun q => selectedV695Before (T q)
  let V : H₁ A A := fun q => selectedV695After (T q)
  let f : U ⟶ V := fun q => selectedV695Move (T q)
  let g : (U,T) ⟶ (V,T) := (f,𝟙 T)
  refine ⟨(U,T),(V,T),⟨g⟩,?_⟩
  rintro ⟨k⟩
  obtain ⟨q⟩ : Nonempty SelectedV623Flag :=
    Fintype.card_pos_iff.mp (by rw [selectedV623Flag_card]; decide)
  exact (selectedV695Counterexample (T q) (T q)).1 ((selectedV797Flags A A A g).mp k.property q)
end Binary

section Horizontal
variable {A B C : SelectedV688Vertex a b}

def selectedV797Join (F : J ⥤ P₁ A B) (G : J ⥤ P₁ B C) :=
  selectedV690Pair F G ⋙ selectedV688Compose H₁ A B C

variable {F F' F'' : J ⥤ P₁ A B} {G G' G'' : J ⥤ P₁ B C}

def selectedV797Horizontal (u : F ⟶ F') (v : G ⟶ G') :
    selectedV797Join F G ⟶ selectedV797Join F' G' :=
  Functor.whiskerRight
    (show selectedV690Pair F G ⟶ selectedV690Pair F' G' from
      { app := fun j => (u.app j,v.app j)
        naturality := fun _ _ f => _root_.Prod.ext (u.naturality f) (v.naturality f) })
    (selectedV688Compose H₁ A B C)

theorem selectedV797Interchange (u : F ⟶ F') (w : F' ⟶ F'')
    (v : G ⟶ G') (z : G' ⟶ G'') :
    selectedV797Horizontal (u ≫ w) (v ≫ z) =
      selectedV797Horizontal u v ≫ selectedV797Horizontal w z := by
  apply NatTrans.ext
  funext j
  exact (selectedV688Compose H₁ A B C).map_comp
    (⟨u.app j,v.app j⟩ : (F.obj j,G.obj j) ⟶ (F'.obj j,G'.obj j))
    (⟨w.app j,z.app j⟩ : (F'.obj j,G'.obj j) ⟶ (F''.obj j,G''.obj j))

theorem selectedV797Reflect (u : F ⟶ F') (v : G ⟶ G') (j : J) :
    IsIso ((selectedV797Horizontal u v).app j) ↔ IsIso (u.app j) ∧ IsIso (v.app j) := by
  change IsIso (selectedV689Horizontal H₁ (u.app j) (v.app j)) ↔ _
  rw [selectedV709Classification A C,selectedV709Classification A B,selectedV709Classification B C]
  constructor
  · intro h
    have k := fun t e => Nat.eq_zero_of_add_eq_zero
      ((selectedV709Add A B C (u.app j) (v.app j) t e).symm.trans (h t e))
    exact ⟨fun t e => (k t e).1,fun t e => (k t e).2⟩
  · rintro ⟨h,k⟩ t e
    rw [selectedV709Add A B C,h t e,k t e,Nat.zero_add]

def selectedV797Embed {T : SelectedV688Vertex a b} (p : Quiver.Path A T)
    (B : SelectedV688Vertex a b) :=
  selectedV796External p B ⋙ selectedV688GlobalSingle A B

def selectedV797Evaluate {T : SelectedV688Vertex a b} (p : Quiver.Path A T)
    (B : SelectedV688Vertex a b) {X Y : J ⥤ SelectedV796Graph (selectedV796Eval p B)}
    (u : X ⟶ Y) : X ⋙ selectedV797Embed p B ⟶ Y ⋙ selectedV797Embed p B :=
  Functor.whiskerRight u (selectedV797Embed p B)
end Horizontal

section Descent
variable {A B : SelectedV688Vertex a b}
variable (F G : J ⥤ (K ⥤ P₁ A B))
local notation "π₁" => selectedV706Project A B

def selectedV797Family :=
  ∀ i j, selectedV708Family A B ((F.obj i).obj j) ((G.obj i).obj j)

def selectedV797Compatible (l : selectedV797Family F G) : Prop :=
  (∀ i j, selectedV708Compatible A B _ _ (l i j)) ∧
  (∀ i j k (f : j ⟶ k) s, (π₁ s).map ((F.obj i).map f) ≫ l i k s =
    l i j s ≫ (π₁ s).map ((G.obj i).map f)) ∧
  (∀ i k (f : i ⟶ k) j s, (π₁ s).map ((F.map f).app j) ≫ l k j s =
    l i j s ≫ (π₁ s).map ((G.map f).app j))

theorem selectedV797Modification (l : selectedV797Family F G) :
    selectedV797Compatible F G l ↔
      ∃! m : F ⟶ G, ∀ i j s, (π₁ s).map ((m.app i).app j) = l i j s := by
  constructor
  · rintro ⟨h,h₁,h₂⟩
    have t := fun i j => (selectedV708Unique A B _ _ (l i j)).mp (h i j)
    let u := fun i j => Classical.choose (t i j)
    have hu : ∀ i j s, (π₁ s).map (u i j) = l i j s :=
      fun i j => (Classical.choose_spec (t i j)).1
    have v : ∀ i, ∃! α : F.obj i ⟶ G.obj i, ∀ j, α.app j = u i j := by
      intro i
      apply (selectedV796Natural _ _ (u i)).mpr
      intro j k f s
      rw [Functor.map_comp,Functor.map_comp,hu,hu]
      exact h₁ i j k f s
    let w := fun i => Classical.choose (v i)
    have hw : ∀ i j, (w i).app j = u i j := fun i => (Classical.choose_spec (v i)).1
    let m : F ⟶ G :=
      { app := w
        naturality := by
          intro i k f
          apply NatTrans.ext
          funext j
          change (F.map f).app j ≫ (w k).app j = (w i).app j ≫ (G.map f).app j
          apply (selectedV796Joint _ _ _ _).mpr
          intro s
          rw [Functor.map_comp,Functor.map_comp,hw,hw,hu,hu]
          exact h₂ i k f j s }
    have hm : ∀ i j s, (π₁ s).map ((m.app i).app j) = l i j s := by
      intro i j s
      change (π₁ s).map ((w i).app j) = _
      rw [hw,hu]
    refine ⟨m,hm,?_⟩
    intro n hn
    apply NatTrans.ext
    funext i
    apply NatTrans.ext
    funext j
    exact (selectedV796Joint _ _ _ _).mpr (fun s => (hn i j s).trans (hm i j s).symm)
  · rintro ⟨m,hm,_⟩
    refine ⟨?_,?_,?_⟩
    · intro i j
      rw [show l i j = fun s => (π₁ s).map ((m.app i).app j) from funext (fun s => (hm i j s).symm)]
      exact selectedV708Necessary A B _ _ _
    · intro i j k f s
      rw [← hm,← hm,← Functor.map_comp,← Functor.map_comp,(m.app i).naturality f]
    · intro i k f j s
      have e : (F.map f).app j ≫ (m.app k).app j = (m.app i).app j ≫ (G.map f).app j :=
        congrArg (fun α => α.app j) (m.naturality f)
      rw [← hm,← hm,← Functor.map_comp,← Functor.map_comp,e]
end Descent

#print axioms selectedV797Universal
#print axioms selectedV797Unique
#print axioms selectedV797Pair
#print axioms selectedV797Two
#print axioms SelectedV797Domain
#print axioms selectedV797Category
#print axioms selectedV797Forget
#print axioms selectedV797Maximum
#print axioms selectedV797Selection
#print axioms selectedV797Paste
#print axioms selectedV797Flags
#print axioms selectedV797Choose
#print axioms selectedV797Section
#print axioms selectedV797Proper
#print axioms selectedV797Join
#print axioms selectedV797Horizontal
#print axioms selectedV797Interchange
#print axioms selectedV797Reflect
#print axioms selectedV797Embed
#print axioms selectedV797Evaluate
#print axioms selectedV797Family
#print axioms selectedV797Compatible
#print axioms selectedV797Modification
end
end KUOS.Architecture.QiC60SharedEdgeV797
