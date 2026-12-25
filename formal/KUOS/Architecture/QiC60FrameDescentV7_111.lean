import KUOS.Architecture.QiC60RootPullbackV7_110

/-! Frame descent, groupoid fibres and higher natural families.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7111
open KUOS.Architecture.QiC60SharedEdgeV7110
open KUOS.Architecture.QiC60SharedEdgeV7109
open KUOS.Architecture.QiC60SharedEdgeV7108
open KUOS.Architecture.QiC60SharedEdgeV7107
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV7106
open KUOS.Architecture.QiC60SharedEdgeV7105

open KUOS.Architecture.QiC60SharedEdgeV794
open KUOS.Architecture.QiC60SharedEdgeV690
open KUOS.Architecture.QiC60SharedEdgeV723
open KUOS.Architecture.QiC60SharedEdgeV722
open KUOS.Architecture.QiC60SharedEdgeV7104
open KUOS.Architecture.QiC60SharedEdgeV7103
open KUOS.Architecture.QiC60SharedEdgeV701
open KUOS.Architecture.QiC60SharedEdgeV7102
open KUOS.Architecture.QiC60SharedEdgeV7101
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV691
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV707
open KUOS.Architecture.QiC60SharedEdgeV708
open KUOS.Architecture.QiC60SharedEdgeV795
open KUOS.Architecture.QiC60SharedEdgeV796
open KUOS.Architecture.QiC60SharedEdgeV7100
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 5000000
noncomputable section




local notation "D₉" => selectedV7103Omega
local notation "Z₉" => SelectedV7103Cell
variable {a b : Fin 9}


local notation "W₁" => SelectedV7109Total
local notation "B₁" => selectedV7109Ops
local notation "J₁" => SelectedV7103Pair × List SelectedV7102Root


section Frames
variable (A B : SelectedV688Vertex a b) (d : Nat)
local notation "R₁" => SelectedV7106Frame
variable (u v : selectedV7101Global A B)

def selectedV7111Change (ρ σ : R₁) : SelectedV7110Slice A B d ρ u v ≃ SelectedV7110Slice A B d σ u v :=
  (selectedV7110Decode A B d ρ u v).trans (selectedV7110Decode A B d σ u v).symm

theorem selectedV7111Decode (ρ σ : R₁) (x : SelectedV7110Slice A B d ρ u v) :
    selectedV7110Decode A B d σ u v (selectedV7111Change A B d u v ρ σ x) =
      selectedV7110Decode A B d ρ u v x :=
  (selectedV7110Decode A B d σ u v).apply_symm_apply _

theorem selectedV7111Preserve (ρ σ : R₁) (x : SelectedV7110Slice A B d ρ u v) :
    (selectedV7111Change A B d u v ρ σ x).val.five = x.val.five := by
  have h := congrArg Subtype.val (selectedV7111Decode A B d u v ρ σ x)
  exact h

theorem selectedV7111Unique (ρ σ : R₁) (x : SelectedV7110Slice A B d ρ u v) (y : SelectedV7110Slice A B d σ u v) :
    x.val.five = y.val.five ↔ selectedV7111Change A B d u v ρ σ x = y := by
  constructor
  · intro h
    exact Subtype.ext (selectedV7110Joint
      ((selectedV7111Change A B d u v ρ σ x).property.1.trans y.property.1.symm)
      ((selectedV7111Preserve A B d u v ρ σ x).trans h))
  · rintro rfl
    exact (selectedV7111Preserve A B d u v ρ σ x).symm

theorem selectedV7111Identity (ρ : R₁) (x : SelectedV7110Slice A B d ρ u v) :
    selectedV7111Change A B d u v ρ ρ x = x :=
  (selectedV7111Unique A B d u v ρ ρ x x).mp rfl

theorem selectedV7111Cocycle (ρ σ τ : R₁) (x : SelectedV7110Slice A B d ρ u v) :
    selectedV7111Change A B d u v σ τ (selectedV7111Change A B d u v ρ σ x) =
      selectedV7111Change A B d u v ρ τ x :=
  (selectedV7111Unique A B d u v σ τ _ _).mp
    ((selectedV7111Preserve A B d u v ρ σ x).trans (selectedV7111Preserve A B d u v ρ τ x).symm)

theorem selectedV7111Descent {I : Type} [Nonempty I] (r : I → R₁) (z : ∀ i, SelectedV7110Slice A B d (r i) u v) :
    (∀ i j, selectedV7111Change A B d u v (r i) (r j) (z i) = z j) ↔
    ∃! f : u ⟶ v, ∀ i, selectedV7110Decode A B d (r i) u v (z i) =
      selectedV7109Encode A B d u v f := by
  obtain ⟨k⟩ := ‹Nonempty I›
  constructor
  · intro p
    obtain ⟨f,e⟩ := (selectedV7109Full A B d u v).2 (selectedV7110Decode A B d (r k) u v (z k))
    refine ⟨f,?_,fun g q => (selectedV7109Full A B d u v).1 ((q k).symm.trans e.symm)⟩
    intro i
    exact (congrArg (selectedV7110Decode A B d (r i) u v) (p k i).symm).trans
      ((selectedV7111Decode A B d u v _ _ _).trans e.symm)
  · rintro ⟨f,p,_⟩ i j
    apply (selectedV7110Decode A B d (r j) u v).injective
    exact (selectedV7111Decode A B d u v _ _ _).trans ((p i).trans (p j).symm)

theorem selectedV7111Factor {Y : Type} (F : ∀ ρ, SelectedV7110Slice A B d ρ u v → Y) :
    (∀ ρ σ x, F σ (selectedV7111Change A B d u v ρ σ x) = F ρ x) ↔
    ∃! g : SelectedV7103Hom (selectedV7109Point A B d u) (selectedV7109Point A B d v) → Y, ∀ ρ x, g (selectedV7110Decode A B d ρ u v x) = F ρ x := by
  obtain ⟨r⟩ := selectedV7106Available
  constructor
  · intro p
    let e := selectedV7110Decode A B d r u v
    refine ⟨fun y => F r (e.symm y),fun ρ x => p ρ r x,?_⟩
    intro g q
    funext y
    exact (congrArg g (e.apply_symm_apply y).symm).trans (q r _)
  · rintro ⟨g,p,_⟩ ρ σ x
    rw [← p,← p ρ x,selectedV7111Decode]

def SelectedV7111Family :=
  {x : ∀ ρ, SelectedV7110Slice A B d ρ u v // ∀ ρ σ, selectedV7111Change A B d u v ρ σ (x ρ) = x σ}

def selectedV7111All : (u ⟶ v) ≃ SelectedV7111Family A B d u v := by
  let k (f : u ⟶ v) (ρ : R₁) :=
    (selectedV7110Decode A B d ρ u v).symm (selectedV7109Encode A B d u v f)
  have e (f : u ⟶ v) (ρ : R₁) : selectedV7110Decode A B d ρ u v (k f ρ) =
      selectedV7109Encode A B d u v f :=
    (selectedV7110Decode A B d ρ u v).apply_symm_apply _
  have p (f : u ⟶ v) (ρ σ : R₁) : selectedV7111Change A B d u v ρ σ (k f ρ) = k f σ := by
    apply (selectedV7110Decode A B d σ u v).injective
    rw [selectedV7111Decode,e,e]
  refine Equiv.ofBijective (fun f => ⟨k f,p f⟩) ⟨?_,?_⟩
  · intro f g h
    obtain ⟨r⟩ := selectedV7106Available
    have t : k f r = k g r := congrFun (congrArg Subtype.val h) r
    exact (selectedV7109Full A B d u v).1
      ((e f r).symm.trans ((congrArg (selectedV7110Decode A B d r u v) t).trans (e g r)))
  · intro z
    letI : Nonempty R₁ := selectedV7106Available
    obtain ⟨f,q,_⟩ := (selectedV7111Descent A B d u v id z.val).mp z.property
    refine ⟨f,Subtype.ext ?_⟩
    funext ρ
    exact (selectedV7110Decode A B d ρ u v).injective ((e f ρ).trans (q ρ).symm)

theorem selectedV7111Five (U V : SelectedV685Global A.steps B.steps) :
    Nonempty ((U ⟶ V) ≃ SelectedV7111Family A B d
      ((selectedV688GlobalSingle A B).obj U) ((selectedV688GlobalSingle A B).obj V)) := by
  obtain ⟨e⟩ := selectedV691GlobalRecovery (A := A) (B := B) U V
  exact ⟨e.trans (selectedV7111All A B d _ _)⟩
end Frames

section IsoComma
open Simplicial ComposableArrows
attribute [local instance] selectedV7109Group
variable {C : Type} [Category.{0} C] {x y : C}
local notation "M₁" => SelectedV7109Fibre
local notation "A₁" => Core (ComposableArrows C 1)

def selectedV7111Forget (x y : C) : M₁ x y ⥤ A₁ where
  obj u := ⟨u.arrow⟩
  map f := ⟨f.val⟩
  map_id u := by
    apply Core.hom_ext
    apply hom_ext₁
    · exact (show SelectedV7109Lift u u from 𝟙 u).property.1.trans u.source.inv_hom_id
    · exact (show SelectedV7109Lift u u from 𝟙 u).property.2.trans u.target.inv_hom_id
  map_comp {u v w} f g := by
    apply Core.hom_ext
    apply hom_ext₁
    · change app' (show SelectedV7109Lift u w from f ≫ g).val.hom 0 =
        app' f.val.hom 0 ≫ app' g.val.hom 0
      rw [(show SelectedV7109Lift u w from f ≫ g).property.1,f.property.1,g.property.1]
      simp
    · change app' (show SelectedV7109Lift u w from f ≫ g).val.hom 1 =
        app' f.val.hom 1 ≫ app' g.val.hom 1
      rw [(show SelectedV7109Lift u w from f ≫ g).property.2,f.property.2,g.property.2]
      simp

variable (K : Type) [Category.{0} K]

structure SelectedV7111Cone (x y : C) where
  diagram : K ⥤ A₁
  left : ∀ k, x ≅ (diagram.obj k).of.left
  right : ∀ k, y ≅ (diagram.obj k).of.right
  along : ∀ {i j} (f : i ⟶ j),
    app' (diagram.map f).iso.hom 0 = (left i).inv ≫ (left j).hom ∧
    app' (diagram.map f).iso.hom 1 = (right i).inv ≫ (right j).hom

def selectedV7111Cone (F : K ⥤ M₁ x y) : SelectedV7111Cone K x y where
  diagram := F ⋙ selectedV7111Forget x y
  left k := (F.obj k).source
  right k := (F.obj k).target
  along f := (F.map f).property

def selectedV7111Lift (z : SelectedV7111Cone K x y) : K ⥤ M₁ x y where
  obj i := ⟨(z.diagram.obj i).of,z.left i,z.right i⟩
  map f := ⟨(z.diagram.map f).iso,z.along f⟩
  map_id _ := selectedV7110Thin _ _
  map_comp _ _ := selectedV7110Thin _ _

def selectedV7111Represent (x y : C) : (K ⥤ M₁ x y) ≃ SelectedV7111Cone K x y where
  toFun := selectedV7111Cone K
  invFun := selectedV7111Lift K
  left_inv _ := rfl
  right_inv _ := rfl

theorem selectedV7111Universal (z : SelectedV7111Cone K x y) :
    ∃! F : K ⥤ M₁ x y, selectedV7111Cone K F = z :=
  ⟨selectedV7111Lift K z,rfl,fun _ h => (selectedV7111Represent K x y).injective h⟩

def selectedV7111Pull {J : Type} [Category.{0} J] (P : J ⥤ K)
    (z : SelectedV7111Cone K x y) : SelectedV7111Cone J x y where
  diagram := P ⋙ z.diagram
  left i := z.left (P.obj i)
  right i := z.right (P.obj i)
  along f := z.along (P.map f)

theorem selectedV7111Natural {J : Type} [Category.{0} J] (P : J ⥤ K)
    (F : K ⥤ M₁ x y) :
    selectedV7111Cone J (P ⋙ F) = selectedV7111Pull K P (selectedV7111Cone K F) := rfl

def selectedV7111IsoFibre (x y : C) : SSet.{0} where
  obj n := SelectedV7111Cone (Fin (n.unop.len+1)) x y
  map f := TypeCat.ofHom (selectedV7111Pull _ (SimplexCategory.toCat.map f.unop).toFunctor)
  map_id _ := rfl
  map_comp _ _ := rfl

def selectedV7111Comparison (x y : C) :
    selectedV7109Mapping x y ≅ selectedV7111IsoFibre x y where
  hom := { app := fun _ => TypeCat.ofHom (selectedV7111Cone _)
           naturality := fun _ _ _ => rfl }
  inv := { app := fun _ => TypeCat.ofHom (selectedV7111Lift _)
           naturality := fun _ _ _ => rfl }
  hom_inv_id := rfl
  inv_hom_id := rfl

theorem selectedV7111FibreRead (x y : C) :
    ∃ i : selectedV7107Space (x ⟶ y) ⟶ selectedV7111IsoFibre x y,
    ∃ r : selectedV7111IsoFibre x y ⟶ selectedV7107Space (x ⟶ y),
      i ≫ r = 𝟙 _ ∧ Nonempty (SSet.Homotopy (r ≫ i) (𝟙 _)) := by
  let e := selectedV7111Comparison x y
  refine ⟨selectedV7110Write x y ≫ e.hom,e.inv ≫ selectedV7110Read x y,?_,?_⟩
  · rw [Category.assoc,Iso.hom_inv_id_assoc,selectedV7110Retract]
  · have h := selectedV7110FamilyHomotopy e.inv e.hom
    rw [e.inv_hom_id] at h
    rw [Category.assoc]
    exact ⟨h⟩

theorem selectedV7111Exact (x y : C) (n : SimplexCategoryᵒᵖ) :
    IsEmpty ((selectedV7111IsoFibre x y).obj n) ↔ IsEmpty (x ⟶ y) := by
  let e := selectedV7111Comparison x y
  rw [← selectedV7110Empty x y n]
  exact ⟨fun p => ⟨fun u => p.false (e.hom.app n u)⟩,fun p => ⟨fun u => p.false (e.inv.app n u)⟩⟩
end IsoComma

section Multiple
variable {X : Type} (D : SelectedV7102Ops X) (h : SelectedV7102Strict D)
variable {n : Nat} {m : Fin n → Nat}
local notation "I₁" => SelectedV7104Nerve D m
local notation "B₁₁" => SelectedV7104Box
local notation "L₁" => List (Fin n × Nat)

def SelectedV7111Fits (b : B₁₁ n) : L₁ → List Bool → Prop
  | [],[] => True
  | (i,k)::l,false::s => (b i).hi ≤ k ∧ SelectedV7111Fits b l s
  | (i,k)::l,true::s => k ≤ (b i).lo ∧ SelectedV7111Fits b l s
  | _,_ => False

def SelectedV7111Inside (a b : B₁₁ n) :=
  ∀ j, (b j).lo ≤ (a j).lo ∧ (a j).hi ≤ (b j).hi

theorem selectedV7111Inside {a b : B₁₁ n} (e : SelectedV7111Inside a b) (i : Fin n) :
    (b i).lo ≤ (a i).lo ∧
    (a i).hi ≤ (b i).hi := by
  exact e i

theorem selectedV7111Local (l : L₁) (x y : SelectedV7104Grid D n) (b : B₁₁ n)
    (p : ∀ a, SelectedV7111Inside a b → ∀ s, SelectedV7111Fits a l s → x.lab a = y.lab a) :
    x.lab b = y.lab b := by
  induction l generalizing b with
  | nil => exact p b (fun _ => ⟨le_rfl,le_rfl⟩) [] trivial
  | cons t l ih =>
    obtain ⟨i,k⟩ := t
    by_cases u : (b i).hi ≤ k
    · exact ih b (fun a e s q => p a e (false::s) ⟨(selectedV7111Inside e i).2.trans u,q⟩)
    by_cases v : k ≤ (b i).lo
    · exact ih b (fun a e s q => p a e (true::s) ⟨v.trans (selectedV7111Inside e i).1,q⟩)
    · let j := i
      change ¬ (b j).hi ≤ k at u
      change ¬ k ≤ (b j).lo at v
      let L : SelectedV7104Span := ⟨(b j).lo,k,by omega⟩
      let R : SelectedV7104Span := ⟨k,(b j).hi,by omega⟩
      have sub (t : SelectedV7104Span) (lo : (b j).lo ≤ t.lo) (hi : t.hi ≤ (b j).hi)
          (a : B₁₁ n) (e : SelectedV7111Inside a (Function.update b j t)) :
          SelectedV7111Inside a b := by
        intro r
        have d := e r
        by_cases z : r = j
        · subst r
          rw [Function.update_self] at d
          exact ⟨lo.trans d.1,d.2.trans hi⟩
        · rwa [Function.update_of_ne z] at d
      have left : x.lab (Function.update b j L) = y.lab (Function.update b j L) := by
        apply ih
        intro a e s f
        refine p a (sub L le_rfl (le_of_not_ge u) a e) (false::s) ⟨?_,f⟩
        have t := (e j).2
        rw [Function.update_self] at t
        exact t
      have right : x.lab (Function.update b j R) = y.lab (Function.update b j R) := by
        apply ih
        intro a e s f
        refine p a (sub R (le_of_not_ge v) le_rfl a e) (true::s) ⟨?_,f⟩
        have t := (e j).1
        rw [Function.update_self] at t
        exact t
      have det (z : SelectedV7104Grid D n) :
          D.mul j.val (z.lab (Function.update b j L)) (z.lab (Function.update b j R)) = z.lab b := by
        have t := (z.line b j).comp _ _ _ L.valid R.valid
        change D.mul j.val (z.lab (Function.update b j L)) (z.lab (Function.update b j R)) =
          z.lab (Function.update b j (b j)) at t
        rwa [Function.update_eq_self] at t
      exact (det x).symm.trans ((congrArg₂ (D.mul j.val) left right).trans (det y))

def selectedV7111Clamp (i : Fin n) (k : Nat) (c : Bool) : SelectedV7104Order n where
  act j a := if j = i then (if c then max a k else min a k) else a
  mono j := by
    intro a b e
    by_cases q : j = i <;> cases c <;> simp [q] <;> omega

def selectedV7111Cap (i : Fin n) (k : Nat) (c : Bool) (x : I₁) : I₁ :=
  selectedV7104Pull D (selectedV7111Clamp i k c) (by
    intro j a
    by_cases q : j = i <;> cases c <;> simp [selectedV7111Clamp,q] <;> omega) x

theorem selectedV7111Away (i : Fin n) (k : Nat) (c : Bool) (l : L₁)
    (e : i ∉ l.map _root_.Prod.fst) (b : B₁₁ n) (s : List Bool) (p : SelectedV7111Fits b l s) :
    SelectedV7111Fits (selectedV7104BoxMap (selectedV7111Clamp i k c) b) l s := by
  induction l generalizing s with
  | nil => cases s <;> exact p
  | cons t l ih =>
    obtain ⟨j,a⟩ := t
    simp only [List.map,List.mem_cons,not_or] at e
    have h : j ≠ i := Ne.symm e.1
    have q : selectedV7104BoxMap (selectedV7111Clamp i k c) b j = b j := by
      simp [selectedV7104BoxMap,selectedV7111Clamp,h]
    cases s with
    | nil => contradiction
    | cons d s =>
      cases d <;> simp only [SelectedV7111Fits,q] at p ⊢ <;> exact ⟨p.1,ih e.2 s p.2⟩

theorem selectedV7111Same (i : Fin n) (k : Nat) (c : Bool) (x : I₁) (b : B₁₁ n)
    (e : if c then k ≤ (b i).lo else (b i).hi ≤ k) :
    (selectedV7111Cap D i k c x).val.lab b = x.val.lab b := by
  refine congrArg x.val.lab (show selectedV7104BoxMap (selectedV7111Clamp i k c) b = b from ?_)
  funext j
  by_cases q : j = i
  · subst j
    have t := (b i).valid
    cases c <;> simp at e
    · simp [selectedV7104BoxMap,selectedV7111Clamp,min_eq_left e,min_eq_left (t.trans e)]
    · simp [selectedV7104BoxMap,selectedV7111Clamp,max_eq_left e,max_eq_left (e.trans t)]
  · simp [selectedV7104BoxMap,selectedV7111Clamp,q]

def SelectedV7111Cover (l : L₁) (F : List Bool → I₁) :=
  ∀ s t (b : B₁₁ n), SelectedV7111Fits b l s → SelectedV7111Fits b l t →
    (F s).val.lab b = (F t).val.lab b

def SelectedV7111Glued (l : L₁) (F : List Bool → I₁) (x : I₁) :=
  ∀ s (b : B₁₁ n), SelectedV7111Fits b l s → x.val.lab b = (F s).val.lab b

include h in
theorem selectedV7111Build (l : L₁) (F : List Bool → I₁) (bounds : ∀ t ∈ l, t.2 ≤ m t.1)
    (axes : (l.map _root_.Prod.fst).Nodup) (p : SelectedV7111Cover D l F) :
    ∃ x, SelectedV7111Glued D l F x := by
  induction l generalizing F with
  | nil =>
    refine ⟨F [],?_⟩
    rintro (_|⟨b,s⟩) a e
    · rfl
    · contradiction
  | cons t l ih =>
    obtain ⟨j,k⟩ := t
    have tail : ∀ t ∈ l, t.2 ≤ m t.1 := fun t e => bounds t (List.mem_cons_of_mem _ e)
    rw [List.map,List.nodup_cons] at axes
    let G (c : Bool) (s : List Bool) := selectedV7111Cap D j k c (F (c::s))
    have q (c : Bool) : SelectedV7111Cover D l (G c) := by
      intro s t b u v
      let r := selectedV7104BoxMap (selectedV7111Clamp j k c) b
      have w (a : List Bool) (e : SelectedV7111Fits b l a) :
          SelectedV7111Fits r ((j,k)::l) (c::a) := by
        have g := selectedV7111Away j k c l axes.1 b a e
        cases c <;> refine ⟨?_,g⟩ <;> simp [r,selectedV7104BoxMap,selectedV7111Clamp]
      exact p (c::s) (c::t) r (w s u) (w t v)
    obtain ⟨x,a⟩ := ih _ tail axes.2 (q false)
    obtain ⟨y,b⟩ := ih _ tail axes.2 (q true)
    have seam : SelectedV7104Agree D x.val y.val j k := by
      intro z
      let w := Function.update z j (SelectedV7104Span.mk k k le_rfl)
      apply selectedV7111Local D l x.val y.val w
      intro r g s f
      have t := g j
      simp only [w,Function.update_self] at t
      exact (a s r f).trans ((selectedV7111Same D j k false (F (false::s)) r t.2).trans
        ((p (false::s) (true::s) r ⟨t.2,f⟩ ⟨t.1,f⟩).trans
        ((selectedV7111Same D j k true (F (true::s)) r t.1).symm.trans (b s r f).symm)))
    obtain ⟨z,e,_⟩ := (selectedV7104FiniteIff D h x y j k (bounds (j,k) (by simp))).mp seam
    refine ⟨z,?_⟩
    rintro (_|⟨c,s⟩) r t
    · contradiction
    · cases c
      · simp only [SelectedV7111Fits] at t
        exact ((e.1 r t.1).trans (a s r t.2)).trans (selectedV7111Same D j k false _ r t.1)
      · simp only [SelectedV7111Fits] at t
        exact ((e.2 r t.1).trans (b s r t.2)).trans (selectedV7111Same D j k true _ r t.1)

include h in
theorem selectedV7111Multi (l : L₁) (F : List Bool → I₁) (bounds : ∀ t ∈ l, t.2 ≤ m t.1)
    (axes : (l.map _root_.Prod.fst).Nodup) :
    SelectedV7111Cover D l F ↔ ∃! x, SelectedV7111Glued D l F x := by
  constructor
  · intro p
    obtain ⟨x,e⟩ := selectedV7111Build D h l F bounds axes p
    refine ⟨x,e,?_⟩
    intro y q
    apply Subtype.ext
    apply selectedV7104Ext
    intro z
    exact selectedV7111Local D l y.val x.val z (fun r _ s t => (q s r t).trans (e s r t).symm)
  · rintro ⟨x,e,_⟩ s t b u v
    exact (e s b u).symm.trans (e t b v)
end Multiple

section Higher
open Simplicial SSet MonoidalCategory
variable {X Y : Type} {K L : SSet.{0}}
local notation "S₁" => selectedV7108Space
local notation "o₁" => Opposite.op ⦋0⦌

def selectedV7111Vertex (K : SSet.{0}) (n : SimplexCategoryᵒᵖ) (z : K.obj n)
    (i : Fin (n.unop.len+1)) := K.map (SimplexCategory.const ⦋0⦌ n.unop i).op z

theorem selectedV7111VertexMap (K : SSet.{0}) {n m : SimplexCategoryᵒᵖ} (t : n ⟶ m)
    (z : K.obj n) (i : Fin (m.unop.len+1)) :
    selectedV7111Vertex K m (K.map t z) i = selectedV7111Vertex K n z (t.unop.toOrderHom i) := by
  unfold selectedV7111Vertex
  change (K.map t ≫ K.map (SimplexCategory.const ⦋0⦌ m.unop i).op) z = _
  rw [← K.map_comp]
  rfl

theorem selectedV7111VertexNat (a : K ⟶ L) (n : SimplexCategoryᵒᵖ) (z : K.obj n)
    (i : Fin (n.unop.len+1)) :
    selectedV7111Vertex L n (a.app n z) i = a.app o₁ (selectedV7111Vertex K n z i) :=
  (ConcreteCategory.congr_hom (a.naturality (SimplexCategory.const ⦋0⦌ n.unop i).op) z).symm

def selectedV7111Paint (f : X → Y) (p : K.obj o₁ → X → Bool → Bool) :
    S₁ X ⊗ K ⟶ S₁ Y where
  app n := TypeCat.ofHom (fun z => (f z.1.1,fun i => p (selectedV7111Vertex K n z.2 i) z.1.1 (z.1.2 i)))
  naturality n m t := by
    apply ConcreteCategory.hom_ext
    intro z
    refine _root_.Prod.ext rfl ?_
    funext i
    exact congrArg (fun r => p r z.1.1 (z.1.2 (t.unop.toOrderHom i))) (selectedV7111VertexMap K t z.2 i)

def selectedV7111Ink (u : S₁ X ⊗ K ⟶ S₁ Y) (k : K.obj o₁) (x : X) (b : Bool) :=
  (u.app o₁ ((x,fun _ => b),k)).2 0

theorem selectedV7111Recover (f : X → Y) (u : S₁ X ⊗ K ⟶ S₁ Y)
    (h : ∀ n (x : (S₁ X).obj n) (k : K.obj n), (u.app n (x,k)).1 = f x.1) :
    selectedV7111Paint f (selectedV7111Ink u) = u := by
  apply SSet.hom_ext
  intro n
  apply ConcreteCategory.hom_ext
  intro z
  refine _root_.Prod.ext (h n z.1 z.2).symm ?_
  funext i
  let t : n ⟶ o₁ := (SimplexCategory.const ⦋0⦌ n.unop i).op
  have a := ConcreteCategory.congr_hom (u.naturality t) z
  exact congrArg (fun r : (S₁ Y).obj o₁ => r.2 0) a

variable (D : SelectedV7102Ops X) (E : SelectedV7102Ops Y)
local notation "G₁" => SelectedV7104Grid

structure SelectedV7111Colour where
  get : ∀ n, G₁ D n → Bool → Bool
  order : ∀ n (a : SelectedV7104Order n) x b, get n (selectedV7104Restrict D a x) b = get n x b
  cut : ∀ n (x : G₁ D (n+1)) b, get n (selectedV7105Cut D x) b = get (n+1) x b

def selectedV7111Base : SelectedV7111Colour D :=
  ⟨fun _ _ b => b,fun _ _ _ _ => rfl,fun _ _ _ => rfl⟩

structure SelectedV7111Higher (T : SelectedV7105Natural D E) (K : SSet.{0}) where
  app : ∀ n, S₁ (G₁ D n) ⊗ K ⟶ S₁ (G₁ E n)
  fixed : ∀ n m (x : (S₁ (G₁ D n)).obj m) (k : K.obj m), ((app n).app m (x,k)).1 = T.app n x.1
  order : ∀ n (a : SelectedV7104Order n),
    (selectedV7108Map (selectedV7104Restrict D a) ▷ K) ≫ app n =
      app n ≫ selectedV7108Map (selectedV7104Restrict E a)
  cut : ∀ n, (selectedV7108Map (selectedV7105Cut D (n := n)) ▷ K) ≫ app n =
      app (n+1) ≫ selectedV7108Map (selectedV7105Cut E (n := n))

variable (T : SelectedV7105Natural D E)

def selectedV7111Colours (u : SelectedV7111Higher D E T K) (k : K.obj o₁) : SelectedV7111Colour D where
  get n := selectedV7111Ink (u.app n) k
  order n a x b := by
    exact congrArg (fun f : S₁ (G₁ D n) ⊗ K ⟶ S₁ (G₁ E n) =>
      (f.app o₁ ((x,fun _ => b),k)).2 0) (u.order n a)
  cut n x b := by
    exact congrArg (fun f : S₁ (G₁ D (n+1)) ⊗ K ⟶ S₁ (G₁ E n) =>
      (f.app o₁ ((x,fun _ => b),k)).2 0) (u.cut n)

def selectedV7111Extend (p : K.obj o₁ → SelectedV7111Colour D) :
    SelectedV7111Higher D E T K where
  app n := selectedV7111Paint (T.app n) (fun k => (p k).get n)
  fixed _ _ _ _ := rfl
  order n a := by
    apply SSet.hom_ext
    intro m
    apply ConcreteCategory.hom_ext
    intro z
    refine _root_.Prod.ext (T.order n a z.1.1) ?_
    funext i
    exact (p (selectedV7111Vertex K m z.2 i)).order n a z.1.1 (z.1.2 i)
  cut n := by
    apply SSet.hom_ext
    intro m
    apply ConcreteCategory.hom_ext
    intro z
    refine _root_.Prod.ext (T.cut n z.1.1).symm ?_
    funext i
    exact (p (selectedV7111Vertex K m z.2 i)).cut n z.1.1 (z.1.2 i)

theorem selectedV7111HigherExt {u v : SelectedV7111Higher D E T K} (e : u.app = v.app) : u = v := by
  cases u
  cases v
  cases e
  rfl

theorem selectedV7111ColourExt {u v : SelectedV7111Colour D} (e : u.get = v.get) : u = v := by
  cases u
  cases v
  cases e
  rfl

def selectedV7111Classify (K : SSet.{0}) :
    SelectedV7111Higher D E T K ≃ (K.obj o₁ → SelectedV7111Colour D) where
  toFun := selectedV7111Colours D E T
  invFun := selectedV7111Extend D E T
  left_inv u := by
    apply selectedV7111HigherExt
    funext n
    exact selectedV7111Recover (T.app n) (u.app n) (u.fixed n)
  right_inv p := by
    funext k
    apply selectedV7111ColourExt
    funext n x b
    have e : selectedV7111Vertex K o₁ k 0 = k := by
      have q : (SimplexCategory.const ⦋0⦌ ⦋0⦌ 0).op = 𝟙 o₁ := by
        apply Quiver.Hom.unop_inj
        ext i
        change Fin 1 at i
        have hi : i = 0 := Subsingleton.elim _ _
        subst i
        rfl
      unfold selectedV7111Vertex
      rw [q,K.map_id]
      rfl
    exact congrArg (fun r => (p r).get n x b) e

theorem selectedV7111Substitute (a : K ⟶ L) (p : L.obj o₁ → SelectedV7111Colour D) (n : Nat) :
    (S₁ (G₁ D n) ◁ a) ≫ (selectedV7111Extend D E T p).app n =
      (selectedV7111Extend D E T (K := K) (p ∘ a.app o₁)).app n := by
  apply SSet.hom_ext
  intro m
  apply ConcreteCategory.hom_ext
  intro z
  refine _root_.Prod.ext rfl ?_
  funext i
  exact congrArg (fun r => (p r).get n z.1.1 (z.1.2 i)) (selectedV7111VertexNat a m z.2 i)

theorem selectedV7111Fill (a : K ⟶ L) (h : Function.Injective (a.app o₁))
    (u : SelectedV7111Higher D E T K) :
    ∃ v : SelectedV7111Higher D E T L, ∀ n, (S₁ (G₁ D n) ◁ a) ≫ v.app n = u.app n := by
  classical
  let e := selectedV7111Classify D E T K
  let p := Function.extend (a.app o₁) (e u) (fun _ => selectedV7111Base D)
  have hp : p ∘ a.app o₁ = e u := funext (fun x => h.extend_apply (e u) (fun _ => selectedV7111Base D) x)
  refine ⟨selectedV7111Extend D E T p,?_⟩
  intro n
  rw [selectedV7111Substitute,hp]
  exact congrArg (fun z => SelectedV7111Higher.app z n) (e.symm_apply_apply u)
end Higher

section Criterion
open Simplicial SSet MonoidalCategory
attribute [local instance] selectedV7109Group
variable {C D : Type} [Category.{0} C] [Category.{0} D]
variable {x y : C} {u v : D}
local notation "N₁" => selectedV7109Mapping
local notation "S₁" => selectedV7107Space

def selectedV7111Transfer (f : (x ⟶ y) → (u ⟶ v)) : N₁ x y ⟶ N₁ u v :=
  selectedV7110Read x y ≫ selectedV7110Discrete f ≫ selectedV7110Write u v

theorem selectedV7111Compose (f : (x ⟶ y) → (u ⟶ v)) (g : (u ⟶ v) → (x ⟶ y))
    (p : Function.LeftInverse g f) :
    selectedV7111Transfer f ≫ selectedV7111Transfer g = selectedV7110Read x y ≫ selectedV7110Write x y := by
  have a : selectedV7110Discrete f ≫ selectedV7110Discrete g = 𝟙 _ := by
    apply SSet.hom_ext
    intro n
    apply ConcreteCategory.hom_ext
    intro z
    exact p z
  unfold selectedV7111Transfer
  rw [Category.assoc,Category.assoc,← Category.assoc (selectedV7110Write u v),
    selectedV7110Retract,Category.id_comp,← Category.assoc (selectedV7110Discrete f),a,Category.id_comp]

theorem selectedV7111Component (f : (x ⟶ y) → (u ⟶ v)) (z : x ⟶ y) :
    SSet.mapπ₀ (selectedV7111Transfer f) (selectedV7109MappingEquiv x y z) =
      selectedV7109MappingEquiv u v (f z) := by
  change selectedV7109MappingEquiv u v (f (selectedV7109Value (selectedV7109Section z))) = _
  rw [selectedV7109ValueSection]

theorem selectedV7111Criterion (f : (x ⟶ y) → (u ⟶ v)) :
    (∃ g : N₁ u v ⟶ N₁ x y, Nonempty (SSet.Homotopy (selectedV7111Transfer f ≫ g) (𝟙 _)) ∧
      Nonempty (SSet.Homotopy (g ≫ selectedV7111Transfer f) (𝟙 _))) ↔ Function.Bijective f := by
  constructor
  · rintro ⟨g,⟨p⟩,⟨q⟩⟩
    have b := selectedV7108MappingEquivalence (selectedV7111Transfer f) g p q
    let a := selectedV7109MappingEquiv x y
    let d := selectedV7109MappingEquiv u v
    have e : d.symm ∘ SSet.mapπ₀ (selectedV7111Transfer f) ∘ a = f := by
      funext z
      exact (congrArg d.symm (selectedV7111Component f z)).trans (d.symm_apply_apply _)
    have h : Function.Bijective (d.symm ∘ SSet.mapπ₀ (selectedV7111Transfer f) ∘ a) :=
      d.symm.bijective.comp (b.comp a.bijective)
    rw [e] at h
    exact h
  · intro p
    let e := Equiv.ofBijective f p
    refine ⟨selectedV7111Transfer e.symm,?_,?_⟩
    · rw [selectedV7111Compose f e.symm e.symm_apply_apply]
      exact ⟨selectedV7110Contract x y⟩
    · rw [selectedV7111Compose e.symm f e.apply_symm_apply]
      exact ⟨selectedV7110Contract u v⟩

theorem selectedV7111Faithful (F : C ⥤ D) (x y : C) :
    Function.Injective (fun z : x ⟶ y => F.map z) ↔
    Function.Injective (SSet.mapπ₀ (selectedV7111Transfer (fun z : x ⟶ y => F.map z))) := by
  constructor
  · intro h a b p
    obtain ⟨r,rfl⟩ := (selectedV7109MappingEquiv x y).surjective a
    obtain ⟨s,rfl⟩ := (selectedV7109MappingEquiv x y).surjective b
    rw [selectedV7111Component,selectedV7111Component] at p
    exact congrArg (selectedV7109MappingEquiv x y) (h ((selectedV7109MappingEquiv _ _).injective p))
  · intro h r s e
    apply (selectedV7109MappingEquiv x y).injective
    apply h
    change F.map r = F.map s at e
    rw [selectedV7111Component,selectedV7111Component,e]

theorem selectedV7111GridExtension (F G : C ⥤ D) (e : F ≅ G) (n : Nat) :
    ∃! t : (F.mapComposableArrows n).core ≅ (G.mapComposableArrows n).core,
      ∀ (x : Core (ComposableArrows C n)) i,
        (t.hom.app x).iso.hom.app i = e.hom.app (x.of.obj i) := by
  let q : F.mapComposableArrows n ≅ G.mapComposableArrows n :=
    (CategoryTheory.Functor.whiskeringRight (Fin (n+1)) C D).mapIso e
  refine ⟨q.core,fun _ _ => rfl,?_⟩
  intro t p
  apply Iso.ext
  apply NatTrans.ext
  funext x
  apply Core.hom_ext
  apply NatTrans.ext
  exact funext (p x)

theorem selectedV7111GridRestriction (F G : C ⥤ D) (e : F ≅ G)
    (a : SimplexCategoryᵒᵖ) (b : SimplexCategoryᵒᵖ) (f : a ⟶ b)
    (x : Core (ComposableArrows C a.unop.len)) :
    let q := fun n => ((CategoryTheory.Functor.whiskeringRight (Fin (n+1)) C D).mapIso e).core
    let w := (SimplexCategory.toCat.map f.unop).toFunctor
    (ComposableArrows.whiskerLeftFunctor (C := D) w).core.map ((q a.unop.len).hom.app x) =
      (q b.unop.len).hom.app ((ComposableArrows.whiskerLeftFunctor (C := C) w).core.obj x) := rfl
end Criterion

section Parametric
open Simplicial SSet
variable {X : Type} (D : SelectedV7102Ops X) (h : SelectedV7102Strict D)
variable {n : Nat} {m : Fin n → Nat} {U : SSet.{0}}
local notation "I₁" => SelectedV7104Nerve D m
local notation "S₁" => selectedV7108Space

def selectedV7111Labels (F : List Bool → (U ⟶ S₁ (I₁))) (a : SimplexCategoryᵒᵖ) (u : U.obj a) :=
  fun s => ((F s).app a u).1

include h in
theorem selectedV7111SpaceSegal (l : List (Fin n × Nat)) (F : List Bool → (U ⟶ S₁ (I₁)))
    (bounds : ∀ t ∈ l, t.2 ≤ m t.1) (axes : (l.map _root_.Prod.fst).Nodup) :
    (∀ a (u : U.obj a), SelectedV7111Cover D l (selectedV7111Labels D F a u) ∧
      ∀ s, ((F s).app a u).2 = ((F []).app a u).2) ↔
    ∃! g : U ⟶ S₁ (I₁), ∀ a (u : U.obj a),
      SelectedV7111Glued D l (selectedV7111Labels D F a u) (g.app a u).1 ∧
      ∀ s, (g.app a u).2 = ((F s).app a u).2 := by
  constructor
  · intro p
    have e (a : SimplexCategoryᵒᵖ) (u : U.obj a) :=
      (selectedV7111Multi D h l (selectedV7111Labels D F a u) bounds axes).mp (p a u).1
    choose g q using fun a u => (e a u).exists
    let v : U ⟶ S₁ (I₁) := {
      app := fun a => TypeCat.ofHom (fun u => (g a u,((F []).app a u).2))
      naturality := by
        intro a b t
        apply ConcreteCategory.hom_ext
        intro u
        have nat (s : List Bool) := ConcreteCategory.congr_hom ((F s).naturality t) u
        have r : selectedV7111Labels D F b (U.map t u) = selectedV7111Labels D F a u := by
          funext s
          have eq := congrArg _root_.Prod.fst (nat s)
          exact eq
        have w := q b (U.map t u)
        rw [r] at w
        have col := congrArg _root_.Prod.snd (nat [])
        exact _root_.Prod.ext ((e a u).unique w (q a u)) col }
    refine ⟨v,fun a u => ⟨q a u,fun s => ((p a u).2 s).symm⟩,?_⟩
    intro w t
    apply SSet.hom_ext
    intro a
    apply ConcreteCategory.hom_ext
    intro u
    exact _root_.Prod.ext ((e a u).unique (t a u).1 (q a u)) ((t a u).2 [])
  · rintro ⟨g,t,_⟩ a u
    refine ⟨?_,fun s => ((t a u).2 s).symm.trans ((t a u).2 [])⟩
    intro s r b p q
    exact ((t a u).1 s b p).symm.trans ((t a u).1 r b q)
end Parametric

section Joint
open Simplicial SSet MonoidalCategory
variable {X Y : Type} (D : SelectedV7102Ops X) (h : SelectedV7102Strict D) (E : SelectedV7102Ops Y)
local notation "S₁" => selectedV7108Space
local notation "G₁" => SelectedV7104Grid

theorem selectedV7111LabelsIff (F : SelectedV7109Natural D E) (T : SelectedV7105Natural D E) :
    Nonempty (SelectedV7110Coherent D E F (selectedV7109Promote D E T)) ↔
    ∀ n a (z : (S₁ (G₁ D n)).obj a), ((F.app n).app a z).1 = T.app n z.1 := by
  rw [selectedV7110Coherent]
  constructor
  · exact fun p n a z => selectedV7110Label (p n) a z
  · intro p n
    funext c
    obtain ⟨z,rfl⟩ := SSet.π₀.mk_surjective c
    have e : ((F.app n).app (Opposite.op ⦋0⦌) z).1 =
        (((selectedV7109Promote D E T).app n).app (Opposite.op ⦋0⦌) z).1 := p n _ z
    have aux (u v : (S₁ (G₁ E n)).obj (Opposite.op ⦋0⦌)) (r : u.1 = v.1) :
        SSet.π₀.mk (X := S₁ (G₁ E n)) u = SSet.π₀.mk (X := S₁ (G₁ E n)) v := by
      obtain ⟨x,b⟩ := u
      obtain ⟨y,d⟩ := v
      change x = y at r
      subst y
      obtain ⟨t⟩ := selectedV7108Edge x b d
      exact SSet.π₀.sound t
    exact aux _ _ e

include h in
theorem selectedV7111WeakUniversal (F : SelectedV7109Natural D E) :
    ∃! f : {f : X → Y // SelectedV7102Map D E f},
      let T := selectedV7105Act D E f.val f.property
      (∀ n a (z : (S₁ (G₁ D n)).obj a), ((F.app n).app a z).1 = T.app n z.1) ∧
      ∀ (K L : SSet.{0}) (a : K ⟶ L), Function.Injective (a.app (Opposite.op ⦋0⦌)) →
        ∀ u : SelectedV7111Higher D E T K, ∃ v : SelectedV7111Higher D E T L,
          ∀ n, (S₁ (G₁ D n) ◁ a) ≫ v.app n = u.app n := by
  obtain ⟨f,p,q⟩ := selectedV7110Universal D h E F
  refine ⟨f,⟨(selectedV7111LabelsIff D E F _).mp p,?_⟩,?_⟩
  · intro K L a t u
    exact selectedV7111Fill D E _ a t u
  · intro g r
    exact q g ((selectedV7111LabelsIff D E F _).mpr r.1)

theorem selectedV7111Synchronized (F : SelectedV7109Natural selectedV7110Ops E) :
    ∃! f : {f : SelectedV7110Cell → Y // SelectedV7102Map selectedV7110Ops E f},
      ∀ n a (z : (S₁ (G₁ selectedV7110Ops n)).obj a), ((F.app n).app a z).1 =
        (selectedV7105Act selectedV7110Ops E f.val f.property).app n z.1 := by
  obtain ⟨f,p,q⟩ := selectedV7110Universal selectedV7110Ops selectedV7110Strict E F
  exact ⟨f,(selectedV7111LabelsIff _ _ _ _).mp p,
    fun g r => q g ((selectedV7111LabelsIff _ _ _ _).mpr r)⟩
end Joint

#print axioms selectedV7111Change
#print axioms selectedV7111Decode
#print axioms selectedV7111Preserve
#print axioms selectedV7111Unique
#print axioms selectedV7111Identity
#print axioms selectedV7111Cocycle
#print axioms selectedV7111Descent
#print axioms selectedV7111Factor
#print axioms SelectedV7111Family
#print axioms selectedV7111All
#print axioms selectedV7111Five
#print axioms selectedV7111Forget
#print axioms SelectedV7111Cone
#print axioms selectedV7111Cone
#print axioms selectedV7111Lift
#print axioms selectedV7111Represent
#print axioms selectedV7111Universal
#print axioms selectedV7111Pull
#print axioms selectedV7111Natural
#print axioms selectedV7111IsoFibre
#print axioms selectedV7111Comparison
#print axioms selectedV7111FibreRead
#print axioms selectedV7111Exact
#print axioms SelectedV7111Fits
#print axioms SelectedV7111Inside
#print axioms selectedV7111Inside
#print axioms selectedV7111Local
#print axioms selectedV7111Clamp
#print axioms selectedV7111Cap
#print axioms selectedV7111Away
#print axioms selectedV7111Same
#print axioms SelectedV7111Cover
#print axioms SelectedV7111Glued
#print axioms selectedV7111Build
#print axioms selectedV7111Multi
#print axioms selectedV7111Vertex
#print axioms selectedV7111VertexMap
#print axioms selectedV7111VertexNat
#print axioms selectedV7111Paint
#print axioms selectedV7111Ink
#print axioms selectedV7111Recover
#print axioms SelectedV7111Colour
#print axioms selectedV7111Base
#print axioms SelectedV7111Higher
#print axioms selectedV7111Colours
#print axioms selectedV7111Extend
#print axioms selectedV7111HigherExt
#print axioms selectedV7111ColourExt
#print axioms selectedV7111Classify
#print axioms selectedV7111Substitute
#print axioms selectedV7111Fill
#print axioms selectedV7111Transfer
#print axioms selectedV7111Compose
#print axioms selectedV7111Component
#print axioms selectedV7111Criterion
#print axioms selectedV7111Faithful
#print axioms selectedV7111GridExtension
#print axioms selectedV7111GridRestriction
#print axioms selectedV7111Labels
#print axioms selectedV7111SpaceSegal
#print axioms selectedV7111LabelsIff
#print axioms selectedV7111WeakUniversal
#print axioms selectedV7111Synchronized
end
end KUOS.Architecture.QiC60SharedEdgeV7111
