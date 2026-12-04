import KUOS.Architecture.QiC60SharedEdgeNativeCoherenceV6_21
import Mathlib.CategoryTheory.Products.Associator

/-!
Qi v6.22 R1 candidate, NOT Lean-tested. Depends on the independently
certified v6.21 R2 at main 7219f02b3e6110e46d633d0a396e7e3fb06810cb.
Retain the original 37 declarations; explicitly bind native route indices. Construct ordinary categories of original native three-cell
objects and explicit five-cell equivalence classes of formal four-cells.
Prove horizontal functoriality from the named v6.21 coherence generators;
construct associator and unitor natural isomorphisms. No identification of
raw trees or raw four-cell terms; no geometric five-cell or global descent.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV622
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 12000000
noncomputable section
universe uD vD uE vE uA uB uC

/-- Explicit binary quotient lift, without any scalar equality criterion. -/
def nativeV622LiftTwo {A : Type uA} {B : Type uB} {C : Type uC}
    (S : Setoid A) (T : Setoid B) (F : A → B → C)
    (h : ∀ {a a' : A} {b b' : B}, S.r a a' → T.r b b' → F a b = F a' b') :
    _root_.Quotient S → _root_.Quotient T → C :=
  _root_.Quotient.lift (fun a => _root_.Quotient.lift (F a)
    (fun b b' hb => h (S.iseqv.refl a) hb)) (by
      intro a a' ha
      funext q
      refine _root_.Quotient.inductionOn q ?_
      intro b
      exact h ha (T.iseqv.refl b))

section Native
variable {D : Type uD} [Category.{vD} D]
variable {E : Type uE} [Category.{vE} E]
variable {p : Polygon} {a b : D} {x y : E} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
/-- The underlying three-cell term remains an actual original tree. -/
structure NativeV622Obj (r s : Rte) where
  term : Tri r s

def nativeV622Object {r s : Rte} (f : Tri r s) : NativeV622Obj r s := ⟨f⟩

theorem nativeV622Object_injective {r s : Rte} :
    Function.Injective (nativeV622Object (r := r) (s := s)) := by
  intro f g h
  exact congrArg NativeV622Obj.term h

abbrev NativeV622QHom {r s : Rte} (f g : Tri r s) :=
  _root_.Quotient (nativeV621FiveSetoid (f := f) (g := g))

theorem nativeV622ClassOfFive {r s : Rte} {f g : Tri r s} {α β : NativeV621Four (p := p) (first := first) (last := last) f g}
    (w : NativeV621Five (p := p) (first := first) (last := last) α β) : nativeV621Class α = nativeV621Class β :=
  (nativeV621Class_exact α β).2 ⟨w⟩

def nativeV622Comp {r s : Rte} {f g h : Tri r s} :
    NativeV622QHom f g → NativeV622QHom g h → NativeV622QHom f h :=
  nativeV622LiftTwo _ _ (fun α β => nativeV621Class (.trans α β)) (by
    intro α α' β β' hα hβ
    obtain ⟨wα⟩ := hα
    obtain ⟨wβ⟩ := hβ
    exact nativeV622ClassOfFive (.vcomp wα wβ))

def nativeV622Reverse {r s : Rte} {f g : Tri r s} : NativeV622QHom f g → NativeV622QHom g f :=
  _root_.Quotient.lift (fun α => nativeV621Class (.reverse α)) (by
    intro α β ⟨w⟩
    exact nativeV622ClassOfFive (.reverse w))

instance nativeV622Category (r s : Rte) : Category (NativeV622Obj r s) where
  Hom X Y := NativeV622QHom X.term Y.term
  id X := nativeV621Class (.ident X.term)
  comp α β := nativeV622Comp α β
  id_comp α := by
    refine _root_.Quotient.inductionOn α ?_
    intro α₀
    exact nativeV622ClassOfFive (.vLeft α₀)
  comp_id α := by
    refine _root_.Quotient.inductionOn α ?_
    intro α₀
    exact nativeV622ClassOfFive (.vRight α₀)
  assoc α β γ := by
    refine _root_.Quotient.inductionOn α ?_
    intro α₀
    refine _root_.Quotient.inductionOn β ?_
    intro β₀
    refine _root_.Quotient.inductionOn γ ?_
    intro γ₀
    exact nativeV622ClassOfFive (.vAssoc α₀ β₀ γ₀)

def nativeV622IsoOf {r s : Rte} {f g : Tri r s} (α : NativeV621Four (p := p) (first := first) (last := last) f g) :
    nativeV622Object f ≅ nativeV622Object g where
  hom := nativeV621Class α
  inv := nativeV621Class (.reverse α)
  hom_inv_id := nativeV622ClassOfFive (.vInvRight α)
  inv_hom_id := nativeV622ClassOfFive (.vInvLeft α)

/-- Every quotient morphism has a representative; no object quotient. -/
theorem nativeV622Representable {r s : Rte} {f g : Tri r s} (q : NativeV622QHom f g) :
    ∃ α : NativeV621Four (p := p) (first := first) (last := last) f g, nativeV621Class α = q := by
  refine _root_.Quotient.inductionOn q ?_
  intro α
  exact ⟨α, rfl⟩

theorem nativeV622Hom_nonempty_iff {r s : Rte} (f g : Tri r s) :
    Nonempty (nativeV622Object f ⟶ nativeV622Object g) ↔ Nonempty (NativeV621Four (p := p) (first := first) (last := last) f g) := by
  constructor
  · rintro ⟨q⟩
    obtain ⟨α, _⟩ := nativeV622Representable (f := f) (g := g) q
    exact ⟨α⟩
  · rintro ⟨α⟩
    exact ⟨nativeV621Class α⟩

/-- Both horizontal orders are related by a named formal five-cell. -/
theorem nativeV622Horizontal_congr {r s t : Rte} {f g : Tri r s} {h k : Tri s t}
    {α α' : NativeV621Four (p := p) (first := first) (last := last) f g} {β β' : NativeV621Four (p := p) (first := first) (last := last) h k}
    (wα : NativeV621Five (p := p) (first := first) (last := last) α α') (wβ : NativeV621Five (p := p) (first := first) (last := last) β β') :
    Nonempty (NativeV621Five (p := p) (first := first) (last := last) (nativeV621Horizontal α β) (nativeV621Horizontal α' β')) :=
  ⟨.vcomp (.post wα h) (.pre g wβ)⟩

def nativeV622HorizontalClass {r s t : Rte} {f g : Tri r s} {h k : Tri s t} :
    NativeV622QHom f g → NativeV622QHom h k →
      NativeV622QHom (.trans f h) (.trans g k) :=
  nativeV622LiftTwo _ _ (fun α β => nativeV621Class (nativeV621Horizontal α β)) (by
    intro α α' β β' hα hβ
    obtain ⟨wα⟩ := hα
    obtain ⟨wβ⟩ := hβ
    exact (nativeV621Class_exact _ _).2 (nativeV622Horizontal_congr wα wβ))

/-- Derived, not a newly declared middle-four generator. -/
def nativeV622MiddleFourWitness {r s t : Rte} {f g l : Tri r s} {h k m₀ : Tri s t}
    (α : NativeV621Four (p := p) (first := first) (last := last) f g) (α' : NativeV621Four (p := p) (first := first) (last := last) g l)
    (β : NativeV621Four (p := p) (first := first) (last := last) h k) (β' : NativeV621Four (p := p) (first := first) (last := last) k m₀) :
    NativeV621Five (p := p) (first := first) (last := last) (nativeV621Horizontal (.trans α α') (.trans β β'))
      (.trans (nativeV621Horizontal α β) (nativeV621Horizontal α' β')) := by
  let A := NativeV621Four.postcompose α h
  let B := NativeV621Four.postcompose α' h
  let C := NativeV621Four.precompose l β
  let H := NativeV621Four.precompose l β'
  let I := NativeV621Four.precompose g β
  let J := NativeV621Four.postcompose α' k
  exact .trans (.vcomp (.postVert α α' h) (.preVert l β β'))
    (.trans (.vAssoc A B (.trans C H))
      (.trans (.vcomp (.refl A) (.symm (.vAssoc B C H)))
        (.trans (.vcomp (.refl A) (.vcomp (.peiffer α' β) (.refl H)))
          (.trans (.vcomp (.refl A) (.vAssoc I J H))
            (.symm (.vAssoc A I (.trans J H)))))))

def nativeV622HorizontalIdentWitness {r s t : Rte} (f : Tri r s) (h : Tri s t) :
    NativeV621Five (p := p) (first := first) (last := last) (nativeV621Horizontal (.ident f) (.ident h)) (.ident (.trans f h)) :=
  .trans (.vcomp (.postIdent f h) (.preIdent f h)) (.vLeft (.ident (.trans f h)))

theorem nativeV622Horizontal_comp {r s t : Rte} {f g l : Tri r s} {h k m₀ : Tri s t}
    (α : NativeV622QHom f g) (α' : NativeV622QHom g l)
    (β : NativeV622QHom h k) (β' : NativeV622QHom k m₀) :
    nativeV622HorizontalClass (nativeV622Comp α α') (nativeV622Comp β β') =
      nativeV622Comp (nativeV622HorizontalClass α β) (nativeV622HorizontalClass α' β') := by
  refine _root_.Quotient.inductionOn α ?_
  intro A
  refine _root_.Quotient.inductionOn α' ?_
  intro A'
  refine _root_.Quotient.inductionOn β ?_
  intro B
  refine _root_.Quotient.inductionOn β' ?_
  intro B'
  exact nativeV622ClassOfFive (nativeV622MiddleFourWitness A A' B B')

/-- Actual mathlib product-category bifunctor. -/
def nativeV622Horizontal (r s t : Rte) :
    (NativeV622Obj r s × NativeV622Obj s t) ⥤ NativeV622Obj r t where
  obj X := ⟨.trans X.1.term X.2.term⟩
  map α := nativeV622HorizontalClass α.1 α.2
  map_id X := nativeV622ClassOfFive (nativeV622HorizontalIdentWitness X.1.term X.2.term)
  map_comp α β := nativeV622Horizontal_comp α.1 β.1 α.2 β.2

def nativeV622PreClass {r s t : Rte} (f : Tri r s) {g h : Tri s t} :
    NativeV622QHom g h → NativeV622QHom (.trans f g) (.trans f h) :=
  _root_.Quotient.lift (fun α => nativeV621Class (.precompose f α)) (by
    intro α β ⟨w⟩
    exact nativeV622ClassOfFive (.pre f w))

def nativeV622PostClass {r s t : Rte} {f g : Tri r s} (h : Tri s t) :
    NativeV622QHom f g → NativeV622QHom (.trans f h) (.trans g h) :=
  _root_.Quotient.lift (fun α => nativeV621Class (.postcompose α h)) (by
    intro α β ⟨w⟩
    exact nativeV622ClassOfFive (.post w h))

def nativeV622Pre {r s : Rte} (f : Tri r s) (t : Rte) : NativeV622Obj s t ⥤ NativeV622Obj r t where
  obj X := ⟨.trans f X.term⟩
  map α := nativeV622PreClass f α
  map_id X := nativeV622ClassOfFive (.preIdent f X.term)
  map_comp α β := by
    refine _root_.Quotient.inductionOn α ?_
    intro A
    refine _root_.Quotient.inductionOn β ?_
    intro B
    exact nativeV622ClassOfFive (.preVert f A B)

def nativeV622Post {s t : Rte} (r : Rte) (h : Tri s t) : NativeV622Obj r s ⥤ NativeV622Obj r t where
  obj X := ⟨.trans X.term h⟩
  map α := nativeV622PostClass h α
  map_id X := nativeV622ClassOfFive (.postIdent X.term h)
  map_comp α β := by
    refine _root_.Quotient.inductionOn α ?_
    intro A
    refine _root_.Quotient.inductionOn β ?_
    intro B
    exact nativeV622ClassOfFive (.postVert A B h)

/-- Actual natural isomorphism between two distinct composite functors. -/
def nativeV622AssocLeft (r s t u : Rte) :
    ((NativeV622Obj r s × NativeV622Obj s t) × NativeV622Obj t u) ⥤ NativeV622Obj r u :=
  (nativeV622Horizontal r s t).prod (𝟭 (NativeV622Obj t u)) ⋙ nativeV622Horizontal r t u

def nativeV622AssocRight (r s t u : Rte) :
    ((NativeV622Obj r s × NativeV622Obj s t) × NativeV622Obj t u) ⥤ NativeV622Obj r u :=
  CategoryTheory.prod.associator (NativeV622Obj r s) (NativeV622Obj s t) (NativeV622Obj t u) ⋙
    (𝟭 (NativeV622Obj r s)).prod (nativeV622Horizontal s t u) ⋙ nativeV622Horizontal r s u

theorem nativeV622Assoc_natural {r s t u : Rte} {f f' : Tri r s} {g g' : Tri s t} {h h' : Tri t u}
    (α : NativeV622QHom f f') (β : NativeV622QHom g g') (γ : NativeV622QHom h h') :
    nativeV622Comp (nativeV622HorizontalClass (nativeV622HorizontalClass α β) γ)
      (nativeV621Class (.associator f' g' h')) =
    nativeV622Comp (nativeV621Class (.associator f g h))
      (nativeV622HorizontalClass α (nativeV622HorizontalClass β γ)) := by
  refine _root_.Quotient.inductionOn α ?_
  intro A
  refine _root_.Quotient.inductionOn β ?_
  intro B
  refine _root_.Quotient.inductionOn γ ?_
  intro C
  exact nativeV621AssocNat_eq A B C

def nativeV622AssocIso (r s t u : Rte) :
    nativeV622AssocLeft r s t u ≅ nativeV622AssocRight r s t u :=
  NatIso.ofComponents (fun X => nativeV622IsoOf (.associator X.1.1.term X.1.2.term X.2.term))
    (by intro X Y α; exact nativeV622Assoc_natural α.1.1 α.1.2 α.2)

theorem nativeV622Left_natural {r s : Rte} {f g : Tri r s} (α : NativeV622QHom f g) :
    nativeV622Comp (nativeV622PreClass (nativeV621Id (p := p) (first := first) (last := last) r) α) (nativeV621Class (.leftUnit g)) =
      nativeV622Comp (nativeV621Class (.leftUnit f)) α := by
  refine _root_.Quotient.inductionOn α ?_
  intro A
  exact nativeV621LeftNat_eq A

theorem nativeV622Right_natural {r s : Rte} {f g : Tri r s} (α : NativeV622QHom f g) :
    nativeV622Comp (nativeV622PostClass (nativeV621Id (p := p) (first := first) (last := last) s) α) (nativeV621Class (.rightUnit g)) =
      nativeV622Comp (nativeV621Class (.rightUnit f)) α := by
  refine _root_.Quotient.inductionOn α ?_
  intro A
  exact nativeV621RightNat_eq A

def nativeV622LeftIso (r s : Rte) :
    nativeV622Pre (nativeV621Id (p := p) (first := first) (last := last) r) s ≅ 𝟭 (NativeV622Obj r s) :=
  NatIso.ofComponents (fun X => nativeV622IsoOf (.leftUnit X.term))
    (by intro X Y α; exact nativeV622Left_natural α)

def nativeV622RightIso (r s : Rte) :
    nativeV622Post r (nativeV621Id (p := p) (first := first) (last := last) s) ≅ 𝟭 (NativeV622Obj r s) :=
  NatIso.ofComponents (fun X => nativeV622IsoOf (.rightUnit X.term))
    (by intro X Y α; exact nativeV622Right_natural α)

/-- Pentagon and triangle in the actual morphism spaces, not raw equality. -/
theorem nativeV622Pentagon {r s t u v : Rte} (f : Tri r s) (g : Tri s t) (h : Tri t u) (k : Tri u v) :
    (nativeV622IsoOf (.associator (.trans f g) h k)).hom ≫
      (nativeV622IsoOf (.associator f g (.trans h k))).hom =
    ((nativeV622Post r k).map (nativeV622IsoOf (.associator f g h)).hom ≫
      (nativeV622IsoOf (.associator f (.trans g h) k)).hom) ≫
        (nativeV622Pre f v).map (nativeV622IsoOf (.associator g h k)).hom :=
  nativeV621Pentagon_eq f g h k

theorem nativeV622Triangle {r s t : Rte} (f : Tri r s) (g : Tri s t) :
    (nativeV622IsoOf (.associator f (nativeV621Id (p := p) (first := first) (last := last) s) g)).hom ≫
      (nativeV622Pre f t).map (nativeV622IsoOf (.leftUnit g)).hom =
        (nativeV622Post r g).map (nativeV622IsoOf (.rightUnit f)).hom :=
  nativeV621Triangle_eq f g

/-- The residual obstruction persists even after all coherence quotients. -/
theorem nativeV622NoNOne {r : Rte} (f : Tri r r) (hf : nativeK5NaturalityCount f.p94cGroupWord = 1) :
    ¬ Nonempty (nativeV622Object f ⟶ nativeV622Object (nativeV621Id (p := p) (first := first) (last := last) r)) :=
  fun h => nativeV621NoNOne f hf ((nativeV622Hom_nonempty_iff _ _).mp h)

end Native

section OldSelected
open KUOS.Architecture.QiC60SharedEdgeV612
open KUOS.Architecture.QiC60SharedEdgeV613
open KUOS.Architecture.QiC60SharedEdgeV618

/-- Translate each old v6.18 relation by explicit formal five-cells.
This proves compatibility, NOT faithfulness of the resulting functor. -/
theorem selectedV622OldCoherence (e : Edge) (i j : Bool)
    {a b : Fin 9} {f g : SelectedV613Three a b} {α β : SelectedV613Four f g}
    (w : SelectedV618Coherence α β) :
    Nonempty (NativeV621Five (.old (selectedV613RealizeFour e i j α))
      (.old (selectedV613RealizeFour e i j β))) := by
  induction w with
  | preIdent p f =>
      let P := selectedV613Realize e i j p
      let F := selectedV613Realize e i j f
      exact ⟨.trans (.oldPre P (.refl F))
        (.trans (.pre P (.oldIdent F))
          (.trans (.preIdent P F) (.symm (.oldIdent (.trans P F)))))⟩
  | postIdent f p =>
      let F := selectedV613Realize e i j f
      let P := selectedV613Realize e i j p
      exact ⟨.trans (.oldPost (.refl F) P)
        (.trans (.post (.oldIdent F) P)
          (.trans (.postIdent F P) (.symm (.oldIdent (.trans F P)))))⟩
  | preVert p α β =>
      let P := selectedV613Realize e i j p
      let A := selectedV613RealizeFour e i j α
      let B := selectedV613RealizeFour e i j β
      exact ⟨.trans (.oldPre P (.trans A B))
        (.trans (.pre P (.oldComp A B))
          (.trans (.preVert P (.old A) (.old B))
            (.trans (.vcomp (.symm (.oldPre P A)) (.symm (.oldPre P B)))
              (.symm (.oldComp (.precompose P A) (.precompose P B))))))⟩
  | postVert α β p =>
      let P := selectedV613Realize e i j p
      let A := selectedV613RealizeFour e i j α
      let B := selectedV613RealizeFour e i j β
      exact ⟨.trans (.oldPost (.trans A B) P)
        (.trans (.post (.oldComp A B) P)
          (.trans (.postVert (.old A) (.old B) P)
            (.trans (.vcomp (.symm (.oldPost A P)) (.symm (.oldPost B P)))
              (.symm (.oldComp (.postcompose A P) (.postcompose B P))))))⟩
  | peiffer α β =>
      -- Use the typed source and target horizontal-pasting definitions.
      rw [selectedV613HorizontalTarget_realize, selectedV613HorizontalSource_realize]
      exact ⟨.trans (.oldComp _ _)
        (.trans (.vcomp (.oldPost _ _) (.oldPre _ _))
          (.trans (.peiffer _ _)
            (.trans (.vcomp (.symm (.oldPre _ _)) (.symm (.oldPost _ _)))
              (.symm (.oldComp _ _)))))⟩
  | pre p _ ih =>
      obtain ⟨z⟩ := ih
      exact ⟨.trans (.oldPre (selectedV613Realize e i j p) _)
        (.trans (.pre (selectedV613Realize e i j p) z) (.symm (.oldPre _ _)))⟩
  | post _ p ih =>
      obtain ⟨z⟩ := ih
      exact ⟨.trans (.oldPost _ (selectedV613Realize e i j p))
        (.trans (.post z (selectedV613Realize e i j p)) (.symm (.oldPost _ _)))⟩

/-- The old selected relative strict category has a genuine mathlib
receiver into the new FORMAL local category at every physical flag. -/
def selectedV622OldReceiver (e : Edge) (i j : Bool) (a b : Fin 9) :
    SelectedV618Receiver a b (NativeV622Obj (selectedV612Route e i j a)
      (selectedV612Route e i j b)) where
  obj f := nativeV622Object (selectedV613Realize e i j f)
  map α := nativeV621Class (.old (selectedV613RealizeFour e i j α))
  map_ident f := nativeV622ClassOfFive (.oldIdent (selectedV613Realize e i j f))
  map_comp α β := nativeV622ClassOfFive (.oldComp (selectedV613RealizeFour e i j α)
    (selectedV613RealizeFour e i j β))
  map_coherent w := (nativeV621Class_exact _ _).2 (selectedV622OldCoherence e i j w)

def selectedV622OldFunctor (e : Edge) (i j : Bool) (a b : Fin 9) :
    SelectedV618Space a b ⥤ NativeV622Obj (selectedV612Route e i j a)
      (selectedV612Route e i j b) :=
  selectedV618StrictReceiver (selectedV622OldReceiver e i j a b)

theorem selectedV622OldFunctor_step (e : Edge) (i j : Bool)
    {a b : Fin 9} {f g : SelectedV613Three a b} (α : SelectedV613Four f g) :
    (selectedV622OldFunctor e i j a b).map (selectedV618Step α) =
      (selectedV622OldReceiver e i j a b).map α :=
  selectedV618StrictReceiver_step (selectedV622OldReceiver e i j a b) α

end OldSelected

#print axioms nativeV622LiftTwo
#print axioms NativeV622Obj
#print axioms nativeV622Object
#print axioms nativeV622Object_injective
#print axioms NativeV622QHom
#print axioms nativeV622ClassOfFive
#print axioms nativeV622Comp
#print axioms nativeV622Reverse
#print axioms nativeV622Category
#print axioms nativeV622IsoOf
#print axioms nativeV622Representable
#print axioms nativeV622Hom_nonempty_iff
#print axioms nativeV622Horizontal_congr
#print axioms nativeV622HorizontalClass
#print axioms nativeV622MiddleFourWitness
#print axioms nativeV622HorizontalIdentWitness
#print axioms nativeV622Horizontal_comp
#print axioms nativeV622Horizontal
#print axioms nativeV622PreClass
#print axioms nativeV622PostClass
#print axioms nativeV622Pre
#print axioms nativeV622Post
#print axioms nativeV622AssocLeft
#print axioms nativeV622AssocRight
#print axioms nativeV622Assoc_natural
#print axioms nativeV622AssocIso
#print axioms nativeV622Left_natural
#print axioms nativeV622Right_natural
#print axioms nativeV622LeftIso
#print axioms nativeV622RightIso
#print axioms nativeV622Pentagon
#print axioms nativeV622Triangle
#print axioms nativeV622NoNOne
#print axioms selectedV622OldCoherence
#print axioms selectedV622OldReceiver
#print axioms selectedV622OldFunctor
#print axioms selectedV622OldFunctor_step

end
end KUOS.Architecture.QiC60SharedEdgeV622
