import KUOS.Architecture.QiC60EvaluationDescentV7_97

/-! Finite nonempty evaluations. The recursive domain retains every internal test.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV798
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

open KUOS.Architecture.QiC60SharedEdgeV797
variable {a b : Fin 9} {A B C : SelectedV688Vertex a b}
local notation "H₁" => selectedV688GlobalH
local notation "D₁" => selectedV688Fibre selectedV688GlobalH

structure SelectedV798Plan {E : Type} [Category.{0} E] (L : J → E) where
  ok : J → J → Prop
  refl : ∀ X, ok X X
  trans : ∀ {X Y Z}, ok X Y → ok Y Z → ok X Z
  act : ∀ {X Y}, (X ⟶ Y) → ok X Y → (L X ⟶ L Y)
  unit : ∀ X, act (𝟙 X) (refl X) = 𝟙 (L X)
  mul : ∀ {X Y Z} (f : X ⟶ Y) (g : Y ⟶ Z) (h : ok X Y) (k : ok Y Z),
    act (f ≫ g) (trans h k) = act f h ≫ act g k

section
variable {E : Type} [Category.{0} E] {L : J → E} (P : SelectedV798Plan L)
structure SelectedV798Dom (P : SelectedV798Plan L) where
  val : J

instance selectedV798Cat : Category.{0} (SelectedV798Dom P) where
  Hom X Y := { _f : X.val ⟶ Y.val // P.ok X.val Y.val }
  id X := ⟨𝟙 _,P.refl X.val⟩
  comp f g := ⟨f.val ≫ g.val,P.trans f.property g.property⟩
  id_comp f := Subtype.ext (Category.id_comp f.val)
  comp_id f := Subtype.ext (Category.comp_id f.val)
  assoc f g h := Subtype.ext (Category.assoc f.val g.val h.val)

def selectedV798Evaluate : SelectedV798Dom P ⥤ E where
  obj X := L X.val
  map f := P.act f.val f.property
  map_id X := P.unit X.val
  map_comp f g := P.mul f.val g.val f.property g.property

def selectedV798Include : SelectedV798Dom P ⥤ SelectedV797Domain L where
  obj X := ⟨X.val⟩
  map f := ⟨f.val,⟨P.act f.val f.property⟩⟩
  map_id _ := rfl
  map_comp _ _ := rfl

theorem selectedV798Faithful {X Y : SelectedV798Dom P} (f g : X ⟶ Y) :
    (selectedV798Include P).map f = (selectedV798Include P).map g → f = g :=
  fun h => Subtype.ext (congrArg Subtype.val h)

theorem selectedV798Full :
    (∀ X Y : SelectedV798Dom P,
      ∀ u : (selectedV798Include P).obj X ⟶ (selectedV798Include P).obj Y,
        ∃! f : X ⟶ Y, (selectedV798Include P).map f = u) ↔
    ∀ X Y : J, (X ⟶ Y) → Nonempty (L X ⟶ L Y) → P.ok X Y := by
  constructor
  · intro h X Y f k
    obtain ⟨g,_,_⟩ := h ⟨X⟩ ⟨Y⟩ ⟨f,k⟩
    exact g.property
  · intro h X Y u
    exact ⟨⟨u.val,h X.val Y.val u.val u.property⟩,rfl,
      fun _ k => selectedV798Faithful P _ _ k⟩

theorem selectedV798Section :
    ∃! S : SelectedV798Dom P ⥤ SelectedV796Graph L,
      S ⋙ selectedV796Source _ = selectedV798Include P ⋙ selectedV797Forget L ∧
      S ⋙ selectedV796Target _ = selectedV798Evaluate P :=
  selectedV797Unique _ _ _ (fun _ => rfl)
end

def selectedV798Leaf (F : J ⥤ H₁ A B) : SelectedV798Plan F.obj where
  ok _ _ := True
  refl _ := trivial
  trans _ _ := trivial
  act f _ := F.map f
  unit X := F.map_id X
  mul f g _ _ := F.map_comp f g

variable {L : J → H₁ A B} {R : K → H₁ B C}
  (P : SelectedV798Plan L) (Q : SelectedV798Plan R)

def selectedV798Node : SelectedV798Plan (fun X : J × K => selectedV687GlobalPaste (L X.1) (R X.2)) where
  ok X Y := P.ok X.1 Y.1 ∧ Q.ok X.2 Y.2 ∧
    Nonempty (selectedV687GlobalPaste (L X.1) (R X.2) ⟶ selectedV687GlobalPaste (L Y.1) (R Y.2))
  refl _ := ⟨P.refl _,Q.refl _,⟨𝟙 _⟩⟩
  trans h k := ⟨P.trans h.1 k.1,Q.trans h.2.1 k.2.1,
    h.2.2.elim (fun f => k.2.2.elim (fun g => ⟨f ≫ g⟩))⟩
  act {X Y} f h := (selectedV797Choose A B C).map
    (X := ⟨(L X.1,R X.2)⟩) (Y := ⟨(L Y.1,R Y.2)⟩)
    ⟨(P.act f.1 h.1,Q.act f.2 h.2.1),h.2.2⟩
  unit X := by
    change (selectedV797Choose A B C).map (X := ⟨(L X.1,R X.2)⟩) (Y := ⟨(L X.1,R X.2)⟩)
      ⟨(P.act (𝟙 X.1) (P.refl _),Q.act (𝟙 X.2) (Q.refl _)),⟨𝟙 _⟩⟩ = _
    rw [P.unit,Q.unit]
    exact (selectedV797Choose A B C).map_id ⟨(L X.1,R X.2)⟩
  mul {X Y Z} f g h k := by
    have e : P.act (f ≫ g).1 (P.trans h.1 k.1) = P.act f.1 h.1 ≫ P.act g.1 k.1 :=
      P.mul f.1 g.1 _ _
    have d : Q.act (f ≫ g).2 (Q.trans h.2.1 k.2.1) = Q.act f.2 h.2.1 ≫ Q.act g.2 k.2.1 :=
      Q.mul f.2 g.2 _ _
    rw [e,d]
    exact (selectedV797Choose A B C).map_comp
      (X := ⟨(L X.1,R X.2)⟩) (Y := ⟨(L Y.1,R Y.2)⟩) (Z := ⟨(L Z.1,R Z.2)⟩)
      ⟨(P.act f.1 h.1,Q.act f.2 h.2.1),h.2.2⟩
      ⟨(P.act g.1 k.1,Q.act g.2 k.2.1),k.2.2⟩

theorem selectedV798Flags {X Y : J × K} (f : X ⟶ Y) :
    (selectedV798Node P Q).ok X Y ↔
    ∃ (h : P.ok X.1 Y.1) (k : Q.ok X.2 Y.2),
      ∀ q, SelectedV693Comm (P.act f.1 h q) (Q.act f.2 k q) := by
  have e := fun (h : P.ok X.1 Y.1) (k : Q.ok X.2 Y.2) =>
    selectedV797Flags A B C
      (⟨P.act f.1 h,Q.act f.2 k⟩ : (L X.1,R X.2) ⟶ (L Y.1,R Y.2))
  exact ⟨fun h => ⟨h.1,h.2.1,(e h.1 h.2.1).mp h.2.2⟩,
    fun ⟨h,k,w⟩ => ⟨h,k,(e h k).mpr w⟩⟩

def selectedV798Left {S : SelectedV688Vertex a b} :
    {T : SelectedV688Vertex a b} → (p : Quiver.Path S T) → (U : SelectedV688Vertex a b) →
    SelectedV798Plan (selectedV796Eval p U)
  | _, .nil, U => selectedV798Leaf (CategoryTheory.Prod.snd (Discrete PUnit) (H₁ S U))
  | _, @Quiver.Path.cons _ _ _ _ T p _, U =>
    selectedV798Node (selectedV798Left p T) (selectedV798Leaf (𝟭 (H₁ T U)))

def selectedV798Path (p : Quiver.Path A B) (U : SelectedV688Vertex a b) :=
  selectedV798Evaluate (selectedV798Left p U)

theorem selectedV798Object (p : Quiver.Path A B) (U : SelectedV688Vertex a b)
    (X : SelectedV798Dom (selectedV798Left p U)) :
    (selectedV798Path p U).obj X = selectedV796Eval p U X.val := rfl

theorem selectedV798Step (p : Quiver.Path A B) (e : B ⟶ C) (U : SelectedV688Vertex a b)
    (X Y : D₁ (p.cons e) × H₁ C U) :
    (selectedV798Left (p.cons e) U).ok X Y ↔
      (selectedV798Left p C).ok X.1 Y.1 ∧
      Nonempty (selectedV796Eval (p.cons e) U X ⟶ selectedV796Eval (p.cons e) U Y) :=
  ⟨fun h => ⟨h.1,h.2.2⟩,fun h => ⟨h.1,trivial,h.2⟩⟩

section
variable {F G M N O : J ⥤ H₁ A B}

theorem selectedV798Compare (c : ∀ j, F.obj j ⟶ G.obj j) :
    (∃! u : F ⟶ G, ∀ j, u.app j = c j) ↔
      ∀ i j (f : i ⟶ j) q, F.map f q ≫ c j q = c i q ≫ G.map f q := by
  constructor
  · rintro ⟨u,h,_⟩ i j f q
    rw [← h,← h]
    exact congrFun (u.naturality f) q
  · intro h
    exact ⟨{ app := c, naturality := fun i j f => funext (h i j f) },
      fun _ => rfl,fun _ k => NatTrans.ext (funext k)⟩

theorem selectedV798Pentagon (u : F ⟶ G) (v : G ⟶ M) (w : M ⟶ N)
    (r : F ⟶ O) (s : O ⟶ N) :
    u ≫ v ≫ w = r ≫ s ↔ ∀ i q, u.app i q ≫ v.app i q ≫ w.app i q = r.app i q ≫ s.app i q :=
  ⟨fun h i q => congrFun (congrArg (fun t : F ⟶ N => t.app i) h) q,
   fun h => NatTrans.ext (funext fun i => funext (h i))⟩

theorem selectedV798Triangle (u : F ⟶ G) (v : G ⟶ M) (w : F ⟶ M) :
    u ≫ v = w ↔ ∀ i q, u.app i q ≫ v.app i q = w.app i q :=
  ⟨fun h i q => congrFun (congrArg (fun t : F ⟶ M => t.app i) h) q,
   fun h => NatTrans.ext (funext fun i => funext (h i))⟩

theorem selectedV798NoUnit (i : J) (I : H₁ A A) (h : F.obj i = selectedV687GlobalPaste I (G.obj i)) :
    ¬ Nonempty (F ⟶ G) := by
  rintro ⟨u⟩
  have k := u.app i
  rw [h] at k
  exact (selectedV687GlobalNoLeftUnit I (G.obj i)).1 ⟨k⟩
end

local notation "P₁" => SelectedV688Space selectedV688GlobalH
section
variable {F G M : J ⥤ (K ⥤ P₁ A B)} {U V W : J ⥤ (K ⥤ P₁ B C)}
theorem selectedV798Joint (u v : F ⟶ G) :
    u = v ↔ ∀ i j s, (selectedV706Project A B s).map ((u.app i).app j) =
      (selectedV706Project A B s).map ((v.app i).app j) := by
  constructor
  · rintro rfl i j s
    rfl
  · intro h
    apply NatTrans.ext
    funext i
    apply NatTrans.ext
    funext j
    exact (selectedV796Joint _ _ _ _).mpr (h i j)

theorem selectedV798Exchange (u : F ⟶ G) (v : G ⟶ M) (r : U ⟶ V) (s : V ⟶ W) (i : J) :
    selectedV797Horizontal ((u ≫ v).app i) ((r ≫ s).app i) =
      selectedV797Horizontal (u.app i) (r.app i) ≫ selectedV797Horizontal (v.app i) (s.app i) :=
  selectedV797Interchange _ _ _ _
end

#print axioms SelectedV798Plan
#print axioms SelectedV798Dom
#print axioms selectedV798Cat
#print axioms selectedV798Evaluate
#print axioms selectedV798Include
#print axioms selectedV798Faithful
#print axioms selectedV798Full
#print axioms selectedV798Section
#print axioms selectedV798Leaf
#print axioms selectedV798Node
#print axioms selectedV798Flags
#print axioms selectedV798Left
#print axioms selectedV798Path
#print axioms selectedV798Object
#print axioms selectedV798Step
#print axioms selectedV798Compare
#print axioms selectedV798Pentagon
#print axioms selectedV798Triangle
#print axioms selectedV798NoUnit
#print axioms selectedV798Joint
#print axioms selectedV798Exchange
end
end KUOS.Architecture.QiC60SharedEdgeV798
