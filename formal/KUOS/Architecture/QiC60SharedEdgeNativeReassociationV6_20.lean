import KUOS.Architecture.QiC60SharedEdgeHorizontalFunctorV6_19

/-!
Qi v6.20 R1: native left-spine obstruction and an explicit relative
reassociation extension. Test the FULL original local structural four-cell
grammar, not just SelectedV613Four, including old witnesses and the actual
nine-face pentagonator. The new formal grammar has typed associator and
unit generators, but is kept separate from the old genuine native grammar.
The additional generators preserve the exact ordered noncommutative word;
the whole extension preserves the historical residual mod-three charge.
No equality of raw terms, old geometric filler, five-cell coherence or
global hyperdescent is inferred from these structural generators.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV620
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV613
open KUOS.Architecture.QiC60SharedEdgeV614
open KUOS.Architecture.QiC60SharedEdgeV619
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 12000000
noncomputable section
universe uD vD uE vE
variable {D : Type uD} [Category.{vD} D]
variable {E : Type uE} [Category.{vE} E]

/-- Left-spine parity of actual original F55 structural three-cell terms.
Do not inspect or identify the underlying original or structural leaves. -/
def selectedV620NativeParity
    {p : Polygon} {a b : D} {x y : E} {n n' m m' : Nat}
    {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
    {first : KuuNativeF45Tree p n m ma pa mb pb}
    {last : KuuNativeF45Tree p n' m' ma pa mb pb}
    {r s : KuuNativeF45Tree.DepthRotationRoute p first last}
    (w : NativeF55StructuralComparison p r s) : Bool := by
  induction w with
  | original _ => exact false
  | structural _ => exact false
  | trans _ _ ih _ => exact !ih

/-- Check every constructor of the FULL native four-cell grammar.
The nine-face pentagonator has eight left-spine pastings above a
two-pasting first face; both source and structural identity have even parity. -/
theorem selectedV620NativeParity_sound
    {p : Polygon} {a b : D} {x y : E} {n n' m m' : Nat}
    {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
    {first : KuuNativeF45Tree p n m ma pa mb pb}
    {last : KuuNativeF45Tree p n' m' ma pa mb pb}
    {r s : KuuNativeF45Tree.DepthRotationRoute p first last}
    {f g : NativeF55StructuralComparison p r s}
    (w : NativeK5StructuralFourCell p f g) :
    selectedV620NativeParity f = selectedV620NativeParity g := by
  induction w with
  | old _ => rfl
  | pentagonator t1 t2 t3 t4 t5 witness =>
      cases witness
      rfl
  | refl _ => rfl
  | symm _ ih => exact ih.symm
  | trans _ _ ih₁ ih₂ => exact ih₁.trans ih₂
  | precompose _ _ _ => rfl
  | postcompose _ _ ih => exact congrArg Bool.not ih

theorem selectedV620NativeNoAssoc
    {p : Polygon} {a b : D} {x y : E} {n n' m m' : Nat}
    {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
    {first : KuuNativeF45Tree p n m ma pa mb pb}
    {last : KuuNativeF45Tree p n' m' ma pa mb pb}
    {r s t u : KuuNativeF45Tree.DepthRotationRoute p first last}
    (f : NativeF55StructuralComparison p r s)
    (g : NativeF55StructuralComparison p s t)
    (h : NativeF55StructuralComparison p t u) :
    ¬ Nonempty (NativeK5StructuralFourCell p
      (.trans (.trans f g) h) (.trans f (.trans g h))) := by
  rintro ⟨w⟩
  have hp := selectedV620NativeParity_sound w
  change (!(!selectedV620NativeParity f)) = (!selectedV620NativeParity f) at hp
  have impossible (z : Bool) : (!(!z)) ≠ (!z) := by
    cases z <;> decide
  exact impossible _ hp

theorem selectedV620NativeNoRightUnit
    {p : Polygon} {a b : D} {x y : E} {n n' m m' : Nat}
    {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
    {first : KuuNativeF45Tree p n m ma pa mb pb}
    {last : KuuNativeF45Tree p n' m' ma pa mb pb}
    {r s : KuuNativeF45Tree.DepthRotationRoute p first last}
    (f : NativeF55StructuralComparison p r s) :
    ¬ Nonempty (NativeK5StructuralFourCell p
      (.trans f (.structural (.refl s))) f) := by
  rintro ⟨w⟩
  have hp := selectedV620NativeParity_sound w
  change (!selectedV620NativeParity f) = selectedV620NativeParity f at hp
  have impossible (z : Bool) : (!z) ≠ z := by
    cases z <;> decide
  exact impossible _ hp

/-- All genuine C60 shared-edge flags, not merely common selected syntax. -/
theorem selectedV620LocalNoAssoc (e : Edge) (i j : Bool)
    {a b c d : Fin 9} (f : SelectedV613Three a b)
    (g : SelectedV613Three b c) (h : SelectedV613Three c d) :
    ¬ Nonempty (NativeK5StructuralFourCell (faceAt e j)
      (selectedV613Realize e i j (.trans (.trans f g) h))
      (selectedV613Realize e i j (.trans f (.trans g h)))) :=
  selectedV620NativeNoAssoc (selectedV613Realize e i j f)
    (selectedV613Realize e i j g) (selectedV613Realize e i j h)

theorem selectedV620LocalNoRightUnit (e : Edge) (i j : Bool)
    {a b : Fin 9} (f : SelectedV613Three a b) :
    ¬ Nonempty (NativeK5StructuralFourCell (faceAt e j)
      (selectedV613Realize e i j (.trans f (.ident b)))
      (selectedV613Realize e i j f)) :=
  selectedV620NativeNoRightUnit (selectedV613Realize e i j f)

theorem selectedV620BothNoAssoc (e : Edge) (i : Bool)
    {a b c d : Fin 9} (f : SelectedV613Three a b)
    (g : SelectedV613Three b c) (h : SelectedV613Three c d) :
    ¬ (∀ j : Bool, Nonempty (NativeK5StructuralFourCell (faceAt e j)
      (selectedV613Realize e i j (.trans (.trans f g) h))
      (selectedV613Realize e i j (.trans f (.trans g h))))) :=
  fun w => selectedV620LocalNoAssoc e i false f g h (w false)

/-- The extra generators preserve the entire ordered word, not just its
abelianized charge. The three-cell syntax itself is not quotiented. -/
theorem selectedV620Assoc_word {a b c d : Fin 9}
    (f : SelectedV613Three a b) (g : SelectedV613Three b c)
    (h : SelectedV613Three c d) :
    selectedV613Word (.trans (.trans f g) h) =
      selectedV613Word (.trans f (.trans g h)) :=
  add_assoc _ _ _

theorem selectedV620LeftUnit_word {a b : Fin 9} (f : SelectedV613Three a b) :
    selectedV613Word (.trans (.ident a) f) = selectedV613Word f :=
  zero_add _

theorem selectedV620RightUnit_word {a b : Fin 9} (f : SelectedV613Three a b) :
    selectedV613Word (.trans f (.ident b)) = selectedV613Word f :=
  add_zero _

/-- A DISTINCT formal extension. The added generators are explicit
boundary-typed context moves, not claims of old native witnesses. -/
inductive SelectedV620FormalFour : {a b : Fin 9} →
    SelectedV613Three a b → SelectedV613Three a b → Type where
  | old {a b : Fin 9} {f g : SelectedV613Three a b} :
      SelectedV613Four f g → SelectedV620FormalFour f g
  | ident {a b : Fin 9} (f : SelectedV613Three a b) : SelectedV620FormalFour f f
  | reverse {a b : Fin 9} {f g : SelectedV613Three a b} :
      SelectedV620FormalFour f g → SelectedV620FormalFour g f
  | trans {a b : Fin 9} {f g h : SelectedV613Three a b} :
      SelectedV620FormalFour f g → SelectedV620FormalFour g h → SelectedV620FormalFour f h
  | precompose {a b c : Fin 9} (p : SelectedV613Three a b)
      {f g : SelectedV613Three b c} :
      SelectedV620FormalFour f g → SelectedV620FormalFour (.trans p f) (.trans p g)
  | postcompose {a b c : Fin 9} {f g : SelectedV613Three a b} :
      SelectedV620FormalFour f g → (p : SelectedV613Three b c) →
      SelectedV620FormalFour (.trans f p) (.trans g p)
  | associator {a b c d : Fin 9} (f : SelectedV613Three a b)
      (g : SelectedV613Three b c) (h : SelectedV613Three c d) :
      SelectedV620FormalFour (.trans (.trans f g) h) (.trans f (.trans g h))
  | leftUnit {a b : Fin 9} (f : SelectedV613Three a b) :
      SelectedV620FormalFour (.trans (.ident a) f) f
  | rightUnit {a b : Fin 9} (f : SelectedV613Three a b) :
      SelectedV620FormalFour (.trans f (.ident b)) f

def selectedV620Embed {a b : Fin 9} {f g : SelectedV613Three a b} :
    SelectedV613Four f g → SelectedV620FormalFour f g :=
  SelectedV620FormalFour.old

theorem selectedV620Embed_injective {a b : Fin 9} {f g : SelectedV613Three a b} :
    Function.Injective (selectedV620Embed (f := f) (g := g)) := by
  intro u v h
  change SelectedV620FormalFour.old u = SelectedV620FormalFour.old v at h
  cases h
  rfl

theorem selectedV620ModThree_sound (e : Edge) (i j : Bool)
    {a b : Fin 9} {f g : SelectedV613Three a b}
    (w : SelectedV620FormalFour f g) :
    nativeK5NaturalityCountModThree (selectedV613Word f) =
      nativeK5NaturalityCountModThree (selectedV613Word g) := by
  induction w with
  | old w => exact selectedV613ModThree e i j w
  | ident _ => rfl
  | reverse _ ih => exact ih.symm
  | trans _ _ ih₁ ih₂ => exact ih₁.trans ih₂
  | precompose p _ ih =>
      change nativeK5NaturalityCountModThree (selectedV613Word p + _) =
        nativeK5NaturalityCountModThree (selectedV613Word p + _)
      simpa only [map_add] using congrArg
        (fun z : ZMod 3 => nativeK5NaturalityCountModThree (selectedV613Word p) + z) ih
  | postcompose _ p ih =>
      change nativeK5NaturalityCountModThree (_ + selectedV613Word p) =
        nativeK5NaturalityCountModThree (_ + selectedV613Word p)
      simpa only [map_add] using congrArg
        (fun z : ZMod 3 => z + nativeK5NaturalityCountModThree (selectedV613Word p)) ih
  | associator f g h =>
      exact congrArg nativeK5NaturalityCountModThree (selectedV620Assoc_word f g h)
  | leftUnit f =>
      exact congrArg nativeK5NaturalityCountModThree (selectedV620LeftUnit_word f)
  | rightUnit f =>
      exact congrArg nativeK5NaturalityCountModThree (selectedV620RightUnit_word f)

theorem selectedV620NoNOne (e : Edge) (i j : Bool)
    (f : SelectedV613Three 0 0)
    (hf : nativeK5NaturalityCount (selectedV613Word f) = 1) :
    ¬ Nonempty (SelectedV620FormalFour f (.ident 0)) := by
  rintro ⟨w⟩
  have h := selectedV620ModThree_sound e i j w
  change nativeK5NaturalityCountModThree (selectedV613Word f) =
    nativeK5NaturalityCountModThree 0 at h
  rw [nativeK5NaturalityCountModThree_apply, hf, map_zero] at h
  exact (by decide : (1 : ZMod 3) ≠ 0) h

/-- Word equality and explicit formal reassociation coexist with the
nonexistence of a witness in BOTH the old selected and old local grammar. -/
theorem selectedV620Assoc_separation (e : Edge) (i j : Bool)
    {a b c d : Fin 9} (f : SelectedV613Three a b)
    (g : SelectedV613Three b c) (h : SelectedV613Three c d) :
    Nonempty (SelectedV620FormalFour (.trans (.trans f g) h) (.trans f (.trans g h))) ∧
    (selectedV613Word (.trans (.trans f g) h) = selectedV613Word (.trans f (.trans g h))) ∧
    ¬ Nonempty (NativeK5StructuralFourCell (faceAt e j)
      (selectedV613Realize e i j (.trans (.trans f g) h))
      (selectedV613Realize e i j (.trans f (.trans g h)))) :=
  ⟨⟨.associator f g h⟩, selectedV620Assoc_word f g h, selectedV620LocalNoAssoc e i j f g h⟩

/-- A full old-native realizer is an explicit missing obligation. -/
def SelectedV620LocalRealizer (e : Edge) (i j : Bool) : Type :=
  ∀ {a b : Fin 9} {f g : SelectedV613Three a b},
    SelectedV620FormalFour f g →
      NativeK5StructuralFourCell (faceAt e j)
        (selectedV613Realize e i j f) (selectedV613Realize e i j g)

theorem selectedV620NoOldLocalRealizer (e : Edge) (i j : Bool) :
    ¬ Nonempty (SelectedV620LocalRealizer e i j) := by
  rintro ⟨R⟩
  let f : SelectedV613Three 0 0 := .ident 0
  exact selectedV620LocalNoAssoc e i j f f f ⟨R (.associator f f f)⟩

#print axioms selectedV620NativeParity
#print axioms selectedV620NativeParity_sound
#print axioms selectedV620NativeNoAssoc
#print axioms selectedV620NativeNoRightUnit
#print axioms selectedV620LocalNoAssoc
#print axioms selectedV620LocalNoRightUnit
#print axioms selectedV620BothNoAssoc
#print axioms selectedV620Assoc_word
#print axioms selectedV620LeftUnit_word
#print axioms selectedV620RightUnit_word
#print axioms SelectedV620FormalFour
#print axioms selectedV620Embed
#print axioms selectedV620Embed_injective
#print axioms selectedV620ModThree_sound
#print axioms selectedV620NoNOne
#print axioms selectedV620Assoc_separation
#print axioms SelectedV620LocalRealizer
#print axioms selectedV620NoOldLocalRealizer

end
end KUOS.Architecture.QiC60SharedEdgeV620
