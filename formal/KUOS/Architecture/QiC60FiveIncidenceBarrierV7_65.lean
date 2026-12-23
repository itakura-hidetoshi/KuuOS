import KUOS.Architecture.QiC60GenuineFiveObstructionsV7_64

/-! Transport of native Five obstructions and the C60 incidence barrier.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV765
open KUOS.Architecture.QiC60SharedEdgeV764
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV763
open KUOS.Architecture.QiC60SharedEdgeV762
open KUOS.Architecture.QiC60SharedEdgeV761
open KUOS.Architecture.QiC60SharedEdgeV760
open KUOS.Architecture.QiC60SharedEdgeV759
open KUOS.Architecture.QiC60SharedEdgeV758
open KUOS.Architecture.QiC60SharedEdgeV757
open KUOS.Architecture.QiC60SharedEdgeV753
open KUOS.Architecture.QiC60SharedEdgeV754
open KUOS.Architecture.QiC60SharedEdgeV756
open KUOS.Architecture.QiC60SharedEdgeV718
open KUOS.Architecture.QiC60SharedEdgeV755
open KUOS.Architecture.QiC60SharedEdgeV752
open KUOS.Architecture.QiC60SharedEdgeV751
open KUOS.Architecture.QiC60SharedEdgeV750
open KUOS.Architecture.QiC60SharedEdgeV723
open KUOS.Architecture.QiC60SharedEdgeV749
open KUOS.Architecture.QiC60SharedEdgeV748
open KUOS.Architecture.QiC60SharedEdgeV742
open KUOS.Architecture.QiC60SharedEdgeV741
open KUOS.Architecture.QiC60SharedEdgeV738
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV678
open KUOS.Architecture.QiC60SharedEdgeV747
open KUOS.Architecture.QiC60SharedEdgeV746
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV713
open KUOS.Architecture.QiC60SharedEdgeV720
open KUOS.Architecture.QiC60SharedEdgeV727
open KUOS.Architecture.QiC60SharedEdgeV745
open KUOS.Architecture.QiC60SharedEdgeV711
open KUOS.Architecture.QiC60SharedEdgeV719
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV699
open KUOS.Architecture.QiC60SharedEdgeV721
open KUOS.Architecture.QiC60SharedEdgeV722
open KUOS.Architecture.QiC60SharedEdgeV743
open KUOS.Architecture.QiC60SharedEdgeV744
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 96000000
noncomputable section

open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV675
open KUOS.Architecture.QiC60SharedEdgeV676
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV621



section General
variable {C E : Type} [Category.{0} C] [Category.{0} E] {X Y Z : C}

def selectedV765Join (u : X ⟶ Y) (v : X ⟶ Z) : Prop :=
  ∃ (T : C) (i : Y ⟶ T) (j : Z ⟶ T), u ≫ i = v ≫ j

theorem selectedV765Map (J : C ⥤ E) (u : X ⟶ Y) (v : X ⟶ Z)
    (h : selectedV765Join u v) : selectedV765Join (J.map u) (J.map v) := by
  obtain ⟨T,i,j,h⟩ := h
  exact ⟨J.obj T,J.map i,J.map j,by rw [← J.map_comp,← J.map_comp,h]⟩

theorem selectedV765Reflect (J : C ⥤ E) (u : X ⟶ Y) (v : X ⟶ Z)
    (bad : ¬ selectedV765Join (J.map u) (J.map v)) : ¬ selectedV765Join u v :=
  mt (selectedV765Map J u v) bad

theorem selectedV765Preserve (J : C ⥤ E) (h : J.FullyFaithful)
    (u : X ⟶ Y) (v : X ⟶ Z)
    (reach : ∀ (T : E), (J.obj Y ⟶ T) → (J.obj Z ⟶ T) → ∃ W : C, Nonempty (T ⟶ J.obj W)) :
    selectedV765Join (J.map u) (J.map v) ↔ selectedV765Join u v := by
  refine ⟨?_,selectedV765Map J u v⟩
  rintro ⟨T,i,j,e⟩
  obtain ⟨W,⟨k⟩⟩ := reach T i j
  refine ⟨W,h.preimage (i ≫ k),h.preimage (j ≫ k),?_⟩
  apply (h.homEquiv (X := X) (Y := W)).injective
  change J.map (u ≫ h.preimage (i ≫ k)) = J.map (v ≫ h.preimage (j ≫ k))
  rw [J.map_comp,J.map_comp,h.map_preimage,h.map_preimage,← Category.assoc,e,Category.assoc]
end General

section Native



variable {D : Type} [Category.{0} D]
variable {E : Type} [Category.{0} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "Four" => NativeV621Four (p := p) (first := first) (last := last)
local notation "Five" => NativeV621Five (p := p) (first := first) (last := last)
local notation "S" => SelectedV675Space
local notation "step" => selectedV675Step




local notation "π₅" => selectedV675Project
open scoped Classical

theorem selectedV765Native {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) :
    selectedV765Join u v ↔ ∃ (T : S f g) (w : X ⟶ T), selectedV763Upper f g u v w := by
  constructor
  · rintro ⟨T,i,j,e⟩
    exact ⟨T,u ≫ i,⟨i,rfl⟩,⟨j,e.symm⟩⟩
  · rintro ⟨T,w,⟨i,l⟩,⟨j,r⟩⟩
    exact ⟨T,i,j,l.trans r.symm⟩

def selectedV765Read {r s : Rte} {f g h : Tri r s} (a : Four f g) (b : Four g h)
    (T : S f h) (x : (selectedV755At (.trans a b) T).carrier) :
    Σ W : S g h, (π₅ g h).obj ⟨b⟩ ⟶ W :=
  ⟨x.1.2,x.2.1.2⟩

def selectedV765Rel {r s : Rte} {f g : Tri r s} (a : Four f g) :
    (T U : S f g) → (selectedV755At a T).carrier → (selectedV755At a U).carrier → Prop :=
  match a with
  | .trans b c => fun T U x y => selectedV765Read b c T x = selectedV765Read b c U y
  | _ => fun _ _ _ _ => True

theorem selectedV765Put {r s : Rte} {f g : Tri r s} (a : Four f g)
    (T U : S f g) (i : (π₅ f g).obj ⟨a⟩ ⟶ T) (j : (π₅ f g).obj ⟨a⟩ ⟶ U) :
    selectedV765Rel a T U ((selectedV755At a T).put i) ((selectedV755At a U).put j) := by
  cases a <;> first | trivial | rfl

theorem selectedV765Act {r s : Rte} {f g : Tri r s} {a b : Four f g} (w : Five a b)
    (T U : S f g) (x : (selectedV755At b T).carrier) (y : (selectedV755At b U).carrier)
    (e : selectedV765Rel b T U x y) :
    selectedV765Rel a T U (selectedV755Act w T x) (selectedV755Act w U y) := by
  induction w
  case refl => exact e
  case trans u v iu iv =>
    exact iu T U _ _ (iv T U x y e)
  case pre => trivial
  case post => trivial
  case vcomp f g h a a' b b' u v _ _ =>
    change selectedV765Read a' b' T x = selectedV765Read a' b' U y at e
    exact congrArg (fun z : Σ W : S g h, (π₅ g h).obj ⟨b'⟩ ⟶ W =>
      (⟨z.1,step v ≫ z.2⟩ : Σ W : S g h, (π₅ g h).obj ⟨b⟩ ⟶ W)) e
  all_goals exact selectedV765Put _ T U _ _

def selectedV765Cap {r s : Rte} {f g h k : Tri r s}
    {a : Four f g} {b : Four g h} {c : Four f k} {d : Four k h}
    (w : Five (.trans a b) (.trans c d)) :
    Σ W : S g h, (π₅ g h).obj ⟨b⟩ ⟶ W :=
  selectedV765Read a b _ (selectedV755Act w ((π₅ f h).obj ⟨.trans c d⟩)
    ((selectedV755At (.trans c d) _).put (𝟙 _)))

theorem selectedV765Factor {r s : Rte} {f g h k : Tri r s}
    {a : Four f g} {b b' : Four g h} {c c' : Four f k} {d : Four k h}
    (w : Five (.trans a b) (.trans c d)) (z : Five (.trans a b') (.trans c' d))
    (i : Five c c') (j : Five b b')
    (e : step w ≫ step (.vcomp i (.refl d)) = step (.vcomp (.refl a) j) ≫ step z) :
    selectedV761Div (step j) (selectedV765Cap w).2 := by
  let T := (π₅ f h).obj ⟨.trans c d⟩
  let U := (π₅ f h).obj ⟨.trans c' d⟩
  let x := (selectedV755At (.trans c d) T).put (𝟙 _)
  let y := (selectedV755At (.trans c' d) U).put (𝟙 _)
  have l : selectedV765Rel (.trans c d) T U x
      (selectedV755Act (.vcomp i (.refl d)) U y) := by
    change (⟨(π₅ k h).obj ⟨d⟩,𝟙 _⟩ : Σ W : S k h, (π₅ k h).obj ⟨d⟩ ⟶ W) =
      ⟨(π₅ k h).obj ⟨d⟩,step (.refl d) ≫ 𝟙 _⟩
    rw [selectedV675Refl,Category.id_comp]
  have eq := selectedV755Read (.trans w (.vcomp i (.refl d))) (.trans (.vcomp (.refl a) j) z)
    ((selectedV675Comp _ _).trans (e.trans (selectedV675Comp _ _).symm)) U
  have q := selectedV765Act w T U x _ l
  change selectedV765Cap w = selectedV765Read a b U
    (selectedV755Act (.trans w (.vcomp i (.refl d))) U y) at q
  rw [eq] at q
  have hdiv : ∀ t : Σ W : S g h, (π₅ g h).obj ⟨b⟩ ⟶ W,
      t = selectedV765Read a b U (selectedV755Act (.trans (.vcomp (.refl a) j) z) U y) →
      selectedV761Div (step j) t.2 := by
    rintro _ rfl
    exact ⟨(selectedV765Cap z).2,rfl⟩
  exact hdiv _ q

end Native

variable {a b : Fin 9} {A B : SelectedV688Vertex a b}

section Flag
variable {F G : SelectedV665Receiver a b} {L : SelectedV671Steps F} {M : SelectedV671Steps G}
variable {q : SelectedV623Flag} {X Y Z : SelectedV685Local L M q}

theorem selectedV765Edge (F : SelectedV665Receiver a b) (q : SelectedV623Flag) (e : Edge) :
    ∃ (W : SelectedV685At F F q e) (u v : W ⟶ W),
      selectedV745Atom u ∧ selectedV745Atom v ∧ ¬ selectedV765Join u v := by
  let f := (F.obj (selectedV664Project.obj e) q).term
  obtain ⟨W,u,v,hu,hv,bad⟩ := selectedV764Counter f
  exact ⟨W,u,v,(selectedV753Atomic f f u).mpr ((selectedV763One f f u).mp hu),
    (selectedV753Atomic f f v).mpr ((selectedV763One f f v).mp hv),
    mt (selectedV765Native f f u v).mp bad⟩

theorem selectedV765Incidence (u : X ⟶ Y) (k : SelectedV658Generator) :
    selectedV761Div (u.app k.2.1) (selectedV765Cap (X.squares k)).2 := by
  obtain ⟨i,hi⟩ := selectedV748Realize _ _ (u.app k.1)
  obtain ⟨j,hj⟩ := selectedV748Realize _ _ (u.app k.2.1)
  rw [← hj]
  apply selectedV765Factor (X.squares k) (Y.squares k) i j
  rw [← selectedV675LeftStep,← selectedV675RightStep,hi,hj]
  exact u.comm k

theorem selectedV765Pair (u : X ⟶ Y) (v : X ⟶ Z) (k : SelectedV658Generator) :
    selectedV765Join (u.app k.2.1) (v.app k.2.1) := by
  obtain ⟨i,l⟩ := selectedV765Incidence u k
  obtain ⟨j,r⟩ := selectedV765Incidence v k
  exact ⟨_,i,j,l.trans r.symm⟩

theorem selectedV765NoLift (X : SelectedV685Local L M q) (k : SelectedV658Generator)
    {U V : SelectedV685At F G q k.2.1}
    (u : selectedV685Object X k.2.1 ⟶ U) (v : selectedV685Object X k.2.1 ⟶ V)
    (bad : ¬ selectedV765Join u v) :
    ¬ (selectedV761Div u (selectedV765Cap (X.squares k)).2 ∧
       selectedV761Div v (selectedV765Cap (X.squares k)).2) := by
  rintro ⟨⟨i,l⟩,⟨j,r⟩⟩
  exact bad ⟨_,i,j,l.trans r.symm⟩

/-- A family of edge endomorphisms lifts with fixed source and raw target
exactly when each incident square admits the prescribed factorization. -/
def selectedV765Fits (X : SelectedV685Local L M q)
    (u : ∀ e, selectedV685Object X e ⟶ selectedV685Object X e) : Prop :=
  ∀ k : SelectedV658Generator,
    selectedV761Div ((selectedV685Incoming L G k q).map (u k.2.1))
      (selectedV685Square X k ≫ (selectedV685Outgoing F M k q).map (u k.1))

theorem selectedV765Lift (X : SelectedV685Local L M q)
    (u : ∀ e, selectedV685Object X e ⟶ selectedV685Object X e) :
    selectedV765Fits X u ↔
      ∃ t : SelectedV685Squares L M q X.raw,
        ∃ f : X ⟶ (⟨X.raw,t⟩ : SelectedV685Local L M q), ∀ e, f.app e = u e := by
  constructor
  · intro h
    have build (k : SelectedV658Generator) :
        ∃ w : NativeV621Five (.trans (L.step k q) (X.raw k.2.1)) (.trans (X.raw k.1) (M.step k q)),
          selectedV685Square X k ≫ (selectedV685Outgoing F M k q).map (u k.1) =
          (selectedV685Incoming L G k q).map (u k.2.1) ≫ selectedV675Step w := by
      obtain ⟨i,hi⟩ := h k
      obtain ⟨w,hw⟩ := selectedV748Realize _ _ i
      exact ⟨w,by rw [hw,hi]⟩
    choose t ht using build
    exact ⟨t,⟨u,ht⟩,fun _ => rfl⟩
  · rintro ⟨t,f,h⟩ k
    refine ⟨selectedV675Step (t k),?_⟩
    rw [← h,← h]
    exact (f.comm k).symm

def selectedV765Double (L : SelectedV671Steps F) (q : SelectedV623Flag) :
    SelectedV685Local L L q where
  raw e := .trans (.ident (F.obj (selectedV664Project.obj e) q).term)
    (.ident (F.obj (selectedV664Project.obj e) q).term)
  squares k := .trans (.vcomp (.refl (L.step k q)) (.vLeft (.ident _)))
    (.trans ((selectedV685SelfWitness L q).squares k)
      (.symm (.vcomp (.vLeft (.ident _)) (.refl (L.step k q)))))

theorem selectedV765Witness (L : SelectedV671Steps F) (q : SelectedV623Flag)
    (k : SelectedV658Generator) :
    ∃ (u v : selectedV685Object (selectedV765Double L q) k.2.1 ⟶
        selectedV685Object (selectedV765Double L q) k.2.1),
      selectedV745Atom u ∧ selectedV745Atom v ∧ ¬ selectedV765Join u v ∧
      ¬ (selectedV761Div u (selectedV765Cap ((selectedV765Double L q).squares k)).2 ∧
         selectedV761Div v (selectedV765Cap ((selectedV765Double L q).squares k)).2) := by
  let f := (F.obj (selectedV664Project.obj k.2.1) q).term
  let a : NativeV621Four f f := .ident f
  let b : NativeV621Four f f := .trans a a
  let u : NativeV621Five b b := .symm (.refl b)
  let t : NativeV621Five a a := .symm (.refl a)
  let v : NativeV621Five b b := .vcomp t (.refl a)
  have hu : selectedV754Root u := trivial
  have hv : SelectedV754Form v := .left a t (.root t trivial)
  have bad := mt (selectedV765Native f f (selectedV675Step u) (selectedV675Step v)).mp
    (selectedV764Mixed u v hu hv (fun h => False.elim h))
  refine ⟨selectedV675Step u,selectedV675Step v,?_,?_,bad,
    selectedV765NoLift (selectedV765Double L q) k _ _ bad⟩
  · exact (selectedV753Atomic f f _).mpr ((selectedV677WeightStep u).trans
      (selectedV754Weight u (.root u hu)))
  · exact (selectedV753Atomic f f _).mpr ((selectedV677WeightStep v).trans
      (selectedV754Weight v hv))

end Flag

section Site
variable (s : Site)
local notation "Hₛ" => selectedV700Site s
local notation "Pₛ" => SelectedV688Space (selectedV700Site s) A B

def selectedV765At {U : SelectedV688Vertex a b} :
    {V : SelectedV688Vertex a b} → (p : Quiver.Path U V) →
    {X Y Z : selectedV688Fibre Hₛ p} → (X ⟶ Y) → (X ⟶ Z) →
    Nat → SelectedV623Over s → SelectedV658Generator → Prop
  | _, .nil, _, _, _, _, _, _, _, _ => True
  | _, .cons _ _, _, _, _, f, g, 0, q, e => selectedV765Join ((f.2 q).app e.2.1) ((g.2 q).app e.2.1)
  | _, .cons p _, _, _, _, f, g, n+1, q, e => selectedV765At p f.1 g.1 n q e

theorem selectedV765Path (p : Quiver.Path A B) (X Y Z : selectedV688Fibre Hₛ p)
    (f : X ⟶ Y) (g : X ⟶ Z) :
    ∀ n q k, selectedV765At s p f g n q k := by
  induction p with
  | nil => exact fun _ _ _ => trivial
  | @cons U V p d ih =>
    intro n q k
    cases n with
    | zero => exact selectedV765Pair (L := U.steps) (M := V.steps) (f.2 q) (g.2 q) k
    | succ n => exact ih X.1 Y.1 Z.1 f.1 g.1 n q k

def selectedV765Component {X Y Z : Pₛ} (f : X ⟶ Y) (g : X ⟶ Z)
    (n : Nat) (t : SelectedV623Over s) (e : SelectedV658Generator) : Prop := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨q,y⟩
  rcases Z with ⟨r,z⟩
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre Hₛ t : Type)) ⟨p,x⟩ ⟨q,y⟩ at f
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre Hₛ t : Type)) ⟨p,x⟩ ⟨r,z⟩ at g
  cases f with
  | mk f =>
    cases g with
    | mk g =>
      exact selectedV765At s p f g n t e

theorem selectedV765Site {X Y Z : Pₛ} (f : X ⟶ Y) (g : X ⟶ Z) :
    ∀ n q k, selectedV765Component s f g n q k := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨q,y⟩
  rcases Z with ⟨r,z⟩
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre Hₛ t : Type)) ⟨p,x⟩ ⟨q,y⟩ at f
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre Hₛ t : Type)) ⟨p,x⟩ ⟨r,z⟩ at g
  cases f with
  | mk f =>
    cases g with
    | mk g =>
      exact selectedV765Path s p x _ _ f g
end Site

variable (D : SelectedV721Object A B)
local notation "R₂" => selectedV722Comparison A B
local notation "E₂" => CostructuredArrow (selectedV722Comparison A B) D

theorem selectedV765Leg {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) :
    selectedV765Join (selectedV750View D f P) (selectedV750View D g P) := by
  obtain ⟨⟨i,hi⟩,⟨j,hj⟩⟩ := selectedV757LegUpper D f g P (Site.face P) le_rfl
  exact ⟨_,i,j,hi.trans hj.symm⟩

theorem selectedV765Face {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) :
    ¬ selectedV751Face D f g P ↔
      (∃ w, selectedV757Upper D f g P w) ∧
      ∀ w, selectedV757Upper D f g P w → ¬ selectedV757Lower D X P w := by
  rw [selectedV757Face]
  constructor
  · intro h
    exact ⟨⟨_,selectedV757LegUpper D f g P (Site.face P) le_rfl⟩,
      fun w a b => h ⟨w,a,b⟩⟩
  · rintro ⟨_,h⟩ ⟨w,a,b⟩
    exact h w a b

#print axioms selectedV765Join
#print axioms selectedV765Map
#print axioms selectedV765Reflect
#print axioms selectedV765Preserve
#print axioms selectedV765Native
#print axioms selectedV765Read
#print axioms selectedV765Rel
#print axioms selectedV765Put
#print axioms selectedV765Act
#print axioms selectedV765Cap
#print axioms selectedV765Factor
#print axioms selectedV765Edge
#print axioms selectedV765Incidence
#print axioms selectedV765Pair
#print axioms selectedV765NoLift
#print axioms selectedV765Fits
#print axioms selectedV765Lift
#print axioms selectedV765Double
#print axioms selectedV765Witness
#print axioms selectedV765At
#print axioms selectedV765Path
#print axioms selectedV765Component
#print axioms selectedV765Site
#print axioms selectedV765Leg
#print axioms selectedV765Face
end
end KUOS.Architecture.QiC60SharedEdgeV765
