import KUOS.Architecture.QiC60SharedEdgeNativeReassociationV6_20

/-!
Qi v6.21 R2 CANDIDATE (not Lean-tested).
R1 retained at a29845f6c5453d42695ee4d696aec09fd443e1c0.
Repair explicit route binders and disambiguate native boundary inference;
retain all original 37 declarations, 9 four-cell and 27 five-cell constructors.
Full native F54-boundary-indexed extension of the v6.20 selected grammar.
The original 3-cell terms and every old native 4-cell are retained.
The new 4- and 5-cell constructors are FORMAL, not claims of previously
existing geometric fillers. Only parallel 4-cell proofs are quotiented.
The old native obstruction, ordered word and residual charge are retained.
Input: v6.20 R1 validation HEAD b360ae337dec3e0044af6ada2f0934476487a72c.
Require independent v6.20 certification and canonical integration before
submitting this candidate against a new canonical cache.
-/

namespace KUOS.Architecture.QiC60SharedEdgeV621
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV611
open KUOS.Architecture.QiC60SharedEdgeV612
open KUOS.Architecture.QiC60SharedEdgeV613
open KUOS.Architecture.QiC60SharedEdgeV620
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 12000000
noncomputable section
universe uD vD uE vE

section Native
variable {D : Type uD} [Category.{vD} D]
variable {E : Type uE} [Category.{vE} E]
variable {p : Polygon} {a b : D} {x y : E} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)

/-- An identity in the existing native three-cell syntax. -/
def nativeV621Id (r : Rte) : Tri r r := .structural (.refl r)

/-- A separate free extension over ALL native routes, not only Fin 9. -/
inductive NativeV621Four : {r s : Rte} → Tri r s → Tri r s →
    Type (max (max uD uE) (max vD vE)) where
  | old {r s : Rte} {f g : Tri r s} :
      NativeK5StructuralFourCell p f g → NativeV621Four f g
  | ident {r s : Rte} (f : Tri r s) : NativeV621Four f f
  | reverse {r s : Rte} {f g : Tri r s} :
      NativeV621Four f g → NativeV621Four g f
  | trans {r s : Rte} {f g h : Tri r s} :
      NativeV621Four f g → NativeV621Four g h → NativeV621Four f h
  | precompose {r s t : Rte} (f : Tri r s) {g h : Tri s t} :
      NativeV621Four g h → NativeV621Four (.trans f g) (.trans f h)
  | postcompose {r s t : Rte} {f g : Tri r s} :
      NativeV621Four f g → (h : Tri s t) →
      NativeV621Four (.trans f h) (.trans g h)
  | associator {r s t u : Rte} (f : Tri r s) (g : Tri s t) (h : Tri t u) :
      NativeV621Four (.trans (.trans f g) h) (.trans f (.trans g h))
  | leftUnit {r s : Rte} (f : Tri r s) :
      NativeV621Four (.trans (nativeV621Id r) f) f
  | rightUnit {r s : Rte} (f : Tri r s) :
      NativeV621Four (.trans f (nativeV621Id s)) f

def nativeV621Embed {r s : Rte} {f g : Tri r s} :
    NativeK5StructuralFourCell p f g → NativeV621Four (p := p) (first := first) (last := last) f g := .old

theorem nativeV621Embed_injective {r s : Rte} {f g : Tri r s} :
    Function.Injective (nativeV621Embed (f := f) (g := g)) := by
  intro alpha beta h
  change NativeV621Four.old alpha = NativeV621Four.old beta at h
  cases h
  rfl

/-- A retraction/realizer into the unextended native grammar is impossible. -/
theorem nativeV621NoOldRealizer (r₀ : Rte) :
    ¬ Nonempty (∀ {r₁ s₁ : Rte} {f g : Tri r₁ s₁},
      NativeV621Four f g → NativeK5StructuralFourCell p f g) := by
  rintro ⟨R⟩
  let f : Tri r₀ r₀ := nativeV621Id r₀
  exact selectedV620NativeNoAssoc f f f ⟨R (.associator f f f)⟩

/-- All three new moves preserve the exact noncommutative word. -/
theorem nativeV621Assoc_word {r s t u : Rte} (f : Tri r s) (g : Tri s t) (h : Tri t u) :
    (NativeF55StructuralComparison.trans (.trans f g) h).p94cGroupWord =
      (NativeF55StructuralComparison.trans f (.trans g h)).p94cGroupWord :=
  add_assoc _ _ _

theorem nativeV621LeftUnit_word {r s : Rte} (f : Tri r s) :
    (NativeF55StructuralComparison.trans (nativeV621Id (p := p) (first := first) (last := last) r) f).p94cGroupWord =
      f.p94cGroupWord := zero_add _

theorem nativeV621RightUnit_word {r s : Rte} (f : Tri r s) :
    (NativeF55StructuralComparison.trans f (nativeV621Id (p := p) (first := first) (last := last) s)).p94cGroupWord =
      f.p94cGroupWord := add_zero _

/-- Stronger than a scalar invariant: every new relator lies in the SAME
existing universal noncommutative Peiffer kernel. -/
theorem nativeV621WordRelator_mem {r s : Rte} {f g : Tri r s} (w : NativeV621Four (p := p) (first := first) (last := last) f g) :
    f.p94cGroupWord - g.p94cGroupWord ∈
      nativeK5UniversalPentagonatorKernel (D := D) (E := E) := by
  induction w with
  | old w => exact w.wordRelator_mem
  | ident f => simp
  | reverse w ih =>
      have hn := (nativeK5UniversalPentagonatorKernel
        (D := D) (E := E)).neg_mem ih
      simpa [sub_eq_add_neg, neg_add_rev] using hn
  | trans left right ihLeft ihRight =>
      have ht := (nativeK5UniversalPentagonatorKernel
        (D := D) (E := E)).add_mem ihLeft ihRight
      simpa [sub_eq_add_neg, add_assoc] using ht
  | precompose prior w ih =>
      have hc := (inferInstance :
          (nativeK5UniversalPentagonatorKernel (D := D) (E := E)).Normal).conj_mem
        _ ih prior.p94cGroupWord
      simpa [NativeF55StructuralComparison.p94cGroupWord,
        sub_eq_add_neg, neg_add_rev, add_assoc] using hc
  | postcompose w suffix ih =>
      simpa [NativeF55StructuralComparison.p94cGroupWord,
        sub_eq_add_neg, neg_add_rev, add_assoc] using ih
  | associator f g h => rw [nativeV621Assoc_word, sub_self]; exact AddSubgroup.zero_mem _
  | leftUnit f => rw [nativeV621LeftUnit_word, sub_self]; exact AddSubgroup.zero_mem _
  | rightUnit f => rw [nativeV621RightUnit_word, sub_self]; exact AddSubgroup.zero_mem _

def nativeV621Relator {r s : Rte} {f g : Tri r s} (w : NativeV621Four (p := p) (first := first) (last := last) f g) :
    nativeK5UniversalPentagonatorKernel (D := D) (E := E) :=
  ⟨f.p94cGroupWord - g.p94cGroupWord, nativeV621WordRelator_mem w⟩

theorem nativeV621OldRelator {r s : Rte} {f g : Tri r s} (w : NativeK5StructuralFourCell p f g) :
    nativeV621Relator (nativeV621Embed w) = w.toUniversalPeifferRelator := by
  apply Subtype.ext
  rfl

theorem nativeV621ModThree_sound {r s : Rte} {f g : Tri r s} (w : NativeV621Four (p := p) (first := first) (last := last) f g) :
    nativeK5NaturalityCountModThree f.p94cGroupWord =
      nativeK5NaturalityCountModThree g.p94cGroupWord := by
  induction w with
  | old w => exact w.modThree_sound
  | ident _ => rfl
  | reverse _ ih => exact ih.symm
  | trans _ _ ih₁ ih₂ => exact ih₁.trans ih₂
  | precompose prior _ ih =>
      change nativeK5NaturalityCountModThree (prior.p94cGroupWord + _) =
        nativeK5NaturalityCountModThree (prior.p94cGroupWord + _)
      simpa only [map_add] using congrArg
        (fun z : ZMod 3 => nativeK5NaturalityCountModThree prior.p94cGroupWord + z) ih
  | postcompose _ suffix ih =>
      change nativeK5NaturalityCountModThree (_ + suffix.p94cGroupWord) =
        nativeK5NaturalityCountModThree (_ + suffix.p94cGroupWord)
      simpa only [map_add] using congrArg
        (fun z : ZMod 3 => z + nativeK5NaturalityCountModThree suffix.p94cGroupWord) ih
  | associator f g h =>
      exact congrArg nativeK5NaturalityCountModThree (nativeV621Assoc_word f g h)
  | leftUnit f => exact congrArg nativeK5NaturalityCountModThree (nativeV621LeftUnit_word f)
  | rightUnit f => exact congrArg nativeK5NaturalityCountModThree (nativeV621RightUnit_word f)

theorem nativeV621NoNOne {r : Rte} (f : Tri r r)
    (hf : nativeK5NaturalityCount f.p94cGroupWord = 1) :
    ¬ Nonempty (NativeV621Four (p := p) (first := first) (last := last) f (nativeV621Id (p := p) (first := first) (last := last) r)) := by
  rintro ⟨w⟩
  have h := nativeV621ModThree_sound w
  change nativeK5NaturalityCountModThree f.p94cGroupWord =
    nativeK5NaturalityCountModThree 0 at h
  rw [nativeK5NaturalityCountModThree_apply, hf, map_zero] at h
  exact (by decide : (1 : ZMod 3) ≠ 0) h

/-- Horizontal composites in their two proof-relevant orders. -/
def nativeV621Horizontal {r s t : Rte} {f g : Tri r s} {h k : Tri s t}
    (alpha : NativeV621Four (p := p) (first := first) (last := last) f g) (beta : NativeV621Four (p := p) (first := first) (last := last) h k) :
    NativeV621Four (p := p) (first := first) (last := last) (.trans f h) (.trans g k) :=
  .trans (.postcompose alpha h) (.precompose g beta)

def nativeV621HorizontalAlt {r s t : Rte} {f g : Tri r s} {h k : Tri s t}
    (alpha : NativeV621Four (p := p) (first := first) (last := last) f g) (beta : NativeV621Four (p := p) (first := first) (last := last) h k) :
    NativeV621Four (p := p) (first := first) (last := last) (.trans f h) (.trans g k) :=
  .trans (.precompose f beta) (.postcompose alpha k)

/-- The two paths of the associator pentagon, with common native boundary. -/
def nativeV621PentagonShort {r s t u v : Rte} (f : Tri r s) (g : Tri s t) (h : Tri t u) (k : Tri u v) :
    NativeV621Four (p := p) (first := first) (last := last) (.trans (.trans (.trans f g) h) k) (.trans f (.trans g (.trans h k))) :=
  .trans (.associator (.trans f g) h k) (.associator f g (.trans h k))

def nativeV621PentagonLong {r s t u v : Rte} (f : Tri r s) (g : Tri s t) (h : Tri t u) (k : Tri u v) :
    NativeV621Four (p := p) (first := first) (last := last) (.trans (.trans (.trans f g) h) k) (.trans f (.trans g (.trans h k))) :=
  .trans (.trans (.postcompose (.associator f g h) k)
    (.associator f (.trans g h) k)) (.precompose f (.associator g h k))

/-- The two paths of the unitor triangle. -/
def nativeV621TriangleLong {r s t : Rte} (f : Tri r s) (g : Tri s t) :
    NativeV621Four (p := p) (first := first) (last := last) (.trans (.trans f (nativeV621Id (p := p) (first := first) (last := last) s)) g) (.trans f g) :=
  .trans (.associator f (nativeV621Id (p := p) (first := first) (last := last) s) g) (.precompose f (.leftUnit g))

def nativeV621TriangleShort {r s t : Rte} (f : Tri r s) (g : Tri s t) :
    NativeV621Four (p := p) (first := first) (last := last) (.trans (.trans f (nativeV621Id (p := p) (first := first) (last := last) s)) g) (.trans f g) :=
  .postcompose (.rightUnit f) g

/-- A separately DECLARED proof-relevant formal five-cell grammar.
No old geometric five-cell is asserted, and no equality of raw four-cell
terms is inferred. All rules have fixed parallel native boundaries. -/
inductive NativeV621Five : {r s : Rte} → {f g : Tri r s} →
    NativeV621Four (p := p) (first := first) (last := last) f g → NativeV621Four (p := p) (first := first) (last := last) f g →
    Type (max (max uD uE) (max vD vE)) where
  | refl {r s : Rte} {f g : Tri r s} (alpha : NativeV621Four (p := p) (first := first) (last := last) f g) :
      NativeV621Five alpha alpha
  | symm {r s : Rte} {f g : Tri r s} {alpha beta : NativeV621Four (p := p) (first := first) (last := last) f g} :
      NativeV621Five alpha beta → NativeV621Five beta alpha
  | trans {r s : Rte} {f g : Tri r s} {alpha beta gamma : NativeV621Four (p := p) (first := first) (last := last) f g} :
      NativeV621Five alpha beta → NativeV621Five beta gamma → NativeV621Five alpha gamma
  | vcomp {r s : Rte} {f g h : Tri r s}
      {alpha alpha' : NativeV621Four (p := p) (first := first) (last := last) f g} {beta beta' : NativeV621Four (p := p) (first := first) (last := last) g h} :
      NativeV621Five alpha alpha' → NativeV621Five beta beta' →
      NativeV621Five (.trans alpha beta) (.trans alpha' beta')
  | reverse {r s : Rte} {f g : Tri r s} {alpha beta : NativeV621Four (p := p) (first := first) (last := last) f g} :
      NativeV621Five alpha beta → NativeV621Five (.reverse alpha) (.reverse beta)
  | pre {r s t : Rte} (f : Tri r s) {g h : Tri s t} {alpha beta : NativeV621Four (p := p) (first := first) (last := last) g h} :
      NativeV621Five alpha beta → NativeV621Five (.precompose f alpha) (.precompose f beta)
  | post {r s t : Rte} {f g : Tri r s} {alpha beta : NativeV621Four (p := p) (first := first) (last := last) f g}
      (w : NativeV621Five alpha beta) (h : Tri s t) :
      NativeV621Five (.postcompose alpha h) (.postcompose beta h)
  | vAssoc {r s : Rte} {f g h k : Tri r s}
      (alpha : NativeV621Four (p := p) (first := first) (last := last) f g) (beta : NativeV621Four (p := p) (first := first) (last := last) g h) (gamma : NativeV621Four (p := p) (first := first) (last := last) h k) :
      NativeV621Five (.trans (.trans alpha beta) gamma) (.trans alpha (.trans beta gamma))
  | vLeft {r s : Rte} {f g : Tri r s} (alpha : NativeV621Four (p := p) (first := first) (last := last) f g) :
      NativeV621Five (.trans (.ident f) alpha) alpha
  | vRight {r s : Rte} {f g : Tri r s} (alpha : NativeV621Four (p := p) (first := first) (last := last) f g) :
      NativeV621Five (.trans alpha (.ident g)) alpha
  | vInvLeft {r s : Rte} {f g : Tri r s} (alpha : NativeV621Four (p := p) (first := first) (last := last) f g) :
      NativeV621Five (.trans (.reverse alpha) alpha) (.ident g)
  | vInvRight {r s : Rte} {f g : Tri r s} (alpha : NativeV621Four (p := p) (first := first) (last := last) f g) :
      NativeV621Five (.trans alpha (.reverse alpha)) (.ident f)
  | oldIdent {r s : Rte} (f : Tri r s) :
      NativeV621Five (.old (.refl f)) (.ident f)
  | oldReverse {r s : Rte} {f g : Tri r s} (w : NativeK5StructuralFourCell p f g) :
      NativeV621Five (.old (.symm w)) (.reverse (.old w))
  | oldComp {r s : Rte} {f g h : Tri r s}
      (alpha : NativeK5StructuralFourCell p f g) (beta : NativeK5StructuralFourCell p g h) :
      NativeV621Five (.old (.trans alpha beta)) (.trans (.old alpha) (.old beta))
  | oldPre {r s t : Rte} (f : Tri r s) {g h : Tri s t}
      (w : NativeK5StructuralFourCell p g h) :
      NativeV621Five (.old (.precompose f w)) (.precompose f (.old w))
  | oldPost {r s t : Rte} {f g : Tri r s} (w : NativeK5StructuralFourCell p f g) (h : Tri s t) :
      NativeV621Five (.old (.postcompose w h)) (.postcompose (.old w) h)
  | preIdent {r s t : Rte} (f : Tri r s) (g : Tri s t) :
      NativeV621Five (.precompose f (.ident g)) (.ident (.trans f g))
  | postIdent {r s t : Rte} (f : Tri r s) (g : Tri s t) :
      NativeV621Five (.postcompose (.ident f) g) (.ident (.trans f g))
  | preVert {r s t : Rte} (f : Tri r s) {g h k : Tri s t}
      (alpha : NativeV621Four (p := p) (first := first) (last := last) g h) (beta : NativeV621Four (p := p) (first := first) (last := last) h k) :
      NativeV621Five (.precompose f (.trans alpha beta))
        (.trans (.precompose f alpha) (.precompose f beta))
  | postVert {r s t : Rte} {f g h : Tri r s}
      (alpha : NativeV621Four (p := p) (first := first) (last := last) f g) (beta : NativeV621Four (p := p) (first := first) (last := last) g h) (k : Tri s t) :
      NativeV621Five (.postcompose (.trans alpha beta) k)
        (.trans (.postcompose alpha k) (.postcompose beta k))
  | peiffer {r s t : Rte} {f g : Tri r s} {h k : Tri s t}
      (alpha : NativeV621Four (p := p) (first := first) (last := last) f g) (beta : NativeV621Four (p := p) (first := first) (last := last) h k) :
      NativeV621Five (nativeV621Horizontal alpha beta) (nativeV621HorizontalAlt alpha beta)
  | assocNat {r s t u : Rte} {f f' : Tri r s} {g g' : Tri s t} {h h' : Tri t u}
      (alpha : NativeV621Four (p := p) (first := first) (last := last) f f') (beta : NativeV621Four (p := p) (first := first) (last := last) g g') (gamma : NativeV621Four (p := p) (first := first) (last := last) h h') :
      NativeV621Five
        (.trans (nativeV621Horizontal (nativeV621Horizontal alpha beta) gamma) (.associator f' g' h'))
        (.trans (.associator f g h) (nativeV621Horizontal alpha (nativeV621Horizontal beta gamma)))
  | leftNat {r s : Rte} {f g : Tri r s} (alpha : NativeV621Four (p := p) (first := first) (last := last) f g) :
      NativeV621Five (.trans (.precompose (nativeV621Id (p := p) (first := first) (last := last) r) alpha) (.leftUnit g))
        (.trans (.leftUnit f) alpha)
  | rightNat {r s : Rte} {f g : Tri r s} (alpha : NativeV621Four (p := p) (first := first) (last := last) f g) :
      NativeV621Five (.trans (.postcompose alpha (nativeV621Id (p := p) (first := first) (last := last) s)) (.rightUnit g))
        (.trans (.rightUnit f) alpha)
  | pentagon {r s t u v : Rte} (f : Tri r s) (g : Tri s t) (h : Tri t u) (k : Tri u v) :
      NativeV621Five (nativeV621PentagonShort f g h k) (nativeV621PentagonLong f g h k)
  | triangle {r s t : Rte} (f : Tri r s) (g : Tri s t) :
      NativeV621Five (nativeV621TriangleLong f g) (nativeV621TriangleShort f g)

/-- The quotient identifies only parallel four-cell proofs according to
explicit formal five-cell evidence, not equal word observations. -/
def nativeV621FiveSetoid {r s : Rte} {f g : Tri r s} : Setoid (NativeV621Four (p := p) (first := first) (last := last) f g) where
  r alpha beta := Nonempty (NativeV621Five alpha beta)
  iseqv := ⟨fun alpha => ⟨.refl alpha⟩,
    fun h => h.elim (fun w => ⟨.symm w⟩),
    fun h k => h.elim (fun w => k.elim (fun z => ⟨.trans w z⟩))⟩

def nativeV621Class {r s : Rte} {f g : Tri r s} (alpha : NativeV621Four (p := p) (first := first) (last := last) f g) :
    _root_.Quotient (nativeV621FiveSetoid (f := f) (g := g)) := _root_.Quotient.mk _ alpha

theorem nativeV621Class_exact {r s : Rte} {f g : Tri r s} (alpha beta : NativeV621Four (p := p) (first := first) (last := last) f g) :
    nativeV621Class alpha = nativeV621Class beta ↔ Nonempty (NativeV621Five alpha beta) := by
  constructor
  · intro h; exact _root_.Quotient.exact h
  · intro h; exact _root_.Quotient.sound h

/-- The ordered relator descends along each formal five-cell, as a boundary
observable; its converse is deliberately NOT claimed. -/
theorem nativeV621FiveRelator_sound {r s : Rte} {f g : Tri r s} {alpha beta : NativeV621Four (p := p) (first := first) (last := last) f g}
    (_w : NativeV621Five alpha beta) : nativeV621Relator alpha = nativeV621Relator beta := by
  apply Subtype.ext
  rfl

def nativeV621ClassRelator {r s : Rte} {f g : Tri r s} :
    _root_.Quotient (nativeV621FiveSetoid (f := f) (g := g)) →
      nativeK5UniversalPentagonatorKernel (D := D) (E := E) :=
  _root_.Quotient.lift (fun w => nativeV621Relator w)
    (by intro alpha beta ⟨w⟩; exact nativeV621FiveRelator_sound w)

theorem nativeV621Pentagon_eq {r s t u v : Rte} (f : Tri r s) (g : Tri s t) (h : Tri t u) (k : Tri u v) :
    nativeV621Class (nativeV621PentagonShort f g h k) =
      nativeV621Class (nativeV621PentagonLong f g h k) :=
  (nativeV621Class_exact _ _).2 ⟨.pentagon f g h k⟩

theorem nativeV621Triangle_eq {r s t : Rte} (f : Tri r s) (g : Tri s t) :
    nativeV621Class (nativeV621TriangleLong f g) =
      nativeV621Class (nativeV621TriangleShort f g) :=
  (nativeV621Class_exact _ _).2 ⟨.triangle f g⟩

theorem nativeV621AssocNat_eq {r s t u : Rte} {f f' : Tri r s} {g g' : Tri s t} {h h' : Tri t u}
    (alpha : NativeV621Four (p := p) (first := first) (last := last) f f') (beta : NativeV621Four (p := p) (first := first) (last := last) g g') (gamma : NativeV621Four (p := p) (first := first) (last := last) h h') :
    nativeV621Class (.trans (nativeV621Horizontal (nativeV621Horizontal alpha beta) gamma)
      (.associator f' g' h')) = nativeV621Class (.trans (.associator f g h)
        (nativeV621Horizontal alpha (nativeV621Horizontal beta gamma))) :=
  (nativeV621Class_exact _ _).2 ⟨.assocNat alpha beta gamma⟩

theorem nativeV621LeftNat_eq {r s : Rte} {f g : Tri r s} (alpha : NativeV621Four (p := p) (first := first) (last := last) f g) :
    nativeV621Class (.trans (.precompose (nativeV621Id (p := p) (first := first) (last := last) r) alpha) (.leftUnit g)) =
      nativeV621Class (.trans (.leftUnit f) alpha) :=
  (nativeV621Class_exact _ _).2 ⟨.leftNat alpha⟩

theorem nativeV621RightNat_eq {r s : Rte} {f g : Tri r s} (alpha : NativeV621Four (p := p) (first := first) (last := last) f g) :
    nativeV621Class (.trans (.postcompose alpha (nativeV621Id (p := p) (first := first) (last := last) s)) (.rightUnit g)) =
      nativeV621Class (.trans (.rightUnit f) alpha) :=
  (nativeV621Class_exact _ _).2 ⟨.rightNat alpha⟩

theorem nativeV621Peiffer_eq {r s t : Rte} {f g : Tri r s} {h k : Tri s t}
    (alpha : NativeV621Four (p := p) (first := first) (last := last) f g) (beta : NativeV621Four (p := p) (first := first) (last := last) h k) :
    nativeV621Class (nativeV621Horizontal alpha beta) =
      nativeV621Class (nativeV621HorizontalAlt alpha beta) :=
  (nativeV621Class_exact _ _).2 ⟨.peiffer alpha beta⟩

end Native

/-- Simultaneous realization of every v6.20 selected formal four-cell in the
NEW local native extension at each actual C60 shared-edge flag. -/
def selectedV621RealizeFour (e : Edge) (i j : Bool)
    {a b : Fin 9} {f g : SelectedV613Three a b} (w : SelectedV620FormalFour f g) :
    NativeV621Four (selectedV613Realize e i j f) (selectedV613Realize e i j g) := by
  induction w with
  | old w => exact .old (selectedV613RealizeFour e i j w)
  | ident f => exact .ident (selectedV613Realize e i j f)
  | reverse _ ih => exact .reverse ih
  | trans _ _ ih₁ ih₂ => exact .trans ih₁ ih₂
  | precompose f _ ih => exact .precompose (selectedV613Realize e i j f) ih
  | postcompose _ h ih => exact .postcompose ih (selectedV613Realize e i j h)
  | associator f g h =>
      exact .associator (selectedV613Realize e i j f)
        (selectedV613Realize e i j g) (selectedV613Realize e i j h)
  | leftUnit f => exact .leftUnit (selectedV613Realize e i j f)
  | rightUnit f => exact .rightUnit (selectedV613Realize e i j f)

theorem selectedV621Old_realize (e : Edge) (i j : Bool)
    {a b : Fin 9} {f g : SelectedV613Three a b} (w : SelectedV613Four f g) :
    selectedV621RealizeFour e i j (selectedV620Embed w) =
      nativeV621Embed (selectedV613RealizeFour e i j w) := rfl

theorem selectedV621BothRelators (e : Edge) (i : Bool)
    {a b : Fin 9} {f g : SelectedV613Three a b} (w : SelectedV620FormalFour f g) :
    nativeV621Relator (selectedV621RealizeFour e i false w) =
      nativeV621Relator (selectedV621RealizeFour e i true w) := by
  apply Subtype.ext
  change (selectedV613Realize e i false f).p94cGroupWord -
    (selectedV613Realize e i false g).p94cGroupWord =
    (selectedV613Realize e i true f).p94cGroupWord -
    (selectedV613Realize e i true g).p94cGroupWord
  simp only [selectedV613Realize_word]

/-- Actual flagwise boundary specialization, including all 90 edges and
both endpoint/face choices. This is not a Site-valued higher diagram. -/
theorem selectedV621PentagonAt (e : Edge) (i j : Bool) {a b c d k : Fin 9}
    (f : SelectedV613Three a b) (g : SelectedV613Three b c)
    (h : SelectedV613Three c d) (z : SelectedV613Three d k) :
    nativeV621Class (nativeV621PentagonShort (selectedV613Realize e i j f)
      (selectedV613Realize e i j g) (selectedV613Realize e i j h) (selectedV613Realize e i j z)) =
    nativeV621Class (nativeV621PentagonLong (selectedV613Realize e i j f)
      (selectedV613Realize e i j g) (selectedV613Realize e i j h) (selectedV613Realize e i j z)) :=
  nativeV621Pentagon_eq _ _ _ _

theorem selectedV621TriangleAt (e : Edge) (i j : Bool) {a b c : Fin 9}
    (f : SelectedV613Three a b) (g : SelectedV613Three b c) :
    nativeV621Class (nativeV621TriangleLong (selectedV613Realize e i j f) (selectedV613Realize e i j g)) =
    nativeV621Class (nativeV621TriangleShort (selectedV613Realize e i j f) (selectedV613Realize e i j g)) :=
  nativeV621Triangle_eq _ _

/-- The existing genuine nine-face witness is retained, not replaced by a
formal associator. Its local relator agrees with the old witness. -/
theorem selectedV621CycleRelator (e : Edge) (i j : Bool) :
    nativeV621Relator (selectedV621RealizeFour e i j (selectedV620Embed SelectedV613Four.pentagonator)) =
    (selectedV613RealizeFour e i j SelectedV613Four.pentagonator).toUniversalPeifferRelator := by
  rw [selectedV621Old_realize]
  exact nativeV621OldRelator _

#print axioms nativeV621Id
#print axioms NativeV621Four
#print axioms nativeV621Embed
#print axioms nativeV621Embed_injective
#print axioms nativeV621NoOldRealizer
#print axioms nativeV621Assoc_word
#print axioms nativeV621LeftUnit_word
#print axioms nativeV621RightUnit_word
#print axioms nativeV621WordRelator_mem
#print axioms nativeV621Relator
#print axioms nativeV621OldRelator
#print axioms nativeV621ModThree_sound
#print axioms nativeV621NoNOne
#print axioms nativeV621Horizontal
#print axioms nativeV621HorizontalAlt
#print axioms nativeV621PentagonShort
#print axioms nativeV621PentagonLong
#print axioms nativeV621TriangleLong
#print axioms nativeV621TriangleShort
#print axioms NativeV621Five
#print axioms nativeV621FiveSetoid
#print axioms nativeV621Class
#print axioms nativeV621Class_exact
#print axioms nativeV621FiveRelator_sound
#print axioms nativeV621ClassRelator
#print axioms nativeV621Pentagon_eq
#print axioms nativeV621Triangle_eq
#print axioms nativeV621AssocNat_eq
#print axioms nativeV621LeftNat_eq
#print axioms nativeV621RightNat_eq
#print axioms nativeV621Peiffer_eq
#print axioms selectedV621RealizeFour
#print axioms selectedV621Old_realize
#print axioms selectedV621BothRelators
#print axioms selectedV621PentagonAt
#print axioms selectedV621TriangleAt
#print axioms selectedV621CycleRelator

end
end KUOS.Architecture.QiC60SharedEdgeV621
