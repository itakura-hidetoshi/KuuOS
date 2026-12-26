import Kansho
import Physical
import R85CVSite
open Kansho Kuu.F112.Physical CategoryTheory
namespace KanshoK2
variable {X Y Z : Type}

-- Recursive review of a report. Exhaustion never means a fixed point.
inductive Exit where
  | exhausted (v : Bool)
  | stable (v : Bool)

def reflectN (r : Bool → Bool) : Nat → Bool → Exit
  | 0, b => .exhausted b
  | n+1, b => if r b = b then .stable b else reflectN r n (r b)

theorem fixed (r : Bool → Bool) (n : Nat) (b v : Bool)
    (h : reflectN r n b = .stable v) : r v = v := by
  induction n generalizing b with
  | zero => cases h
  | succ n ih =>
    rw [reflectN] at h
    split at h
    · cases h
      assumption
    · exact ih _ h

theorem twoSteps (r : Bool → Bool) (b : Bool) (h : ¬ ∃ t, r t = t) (n : Nat) :
    reflectN r (n+2) b = reflectN r n b := by
  have k := R85CV.delayed r b h
  rw [reflectN, if_neg k.1, reflectN, if_neg (R85CV.delayed r (r b) h).1,k.2]

theorem stableRead (n : Nat) (b : Bool) : reflectN id (n+1) b = .stable b := by
  simp [reflectN]

-- No globally chosen phase. Edges are used in both directions.
abbrev Phase := ZMod 5
def delta (g : Polygon → Phase) (e : Edge) (side : Bool) :=
  g (faceAt e (!side)) - g (faceAt e side)

theorem transport (g : Polygon → Phase) (e : Edge) (side : Bool) (v : Phase) :
    edgeOnFace e (faceAt e side) ∧ edgeOnFace e (faceAt e (!side)) ∧
    v + g (faceAt e side) + delta g e side = v + g (faceAt e (!side)) := by
  refine ⟨each_edge_on_faces e side,each_edge_on_faces e (!side),?_⟩
  unfold delta
  rw [add_assoc,add_comm (g (faceAt e side)),sub_add_cancel]

theorem returnPath (g : Polygon → Phase) (e : Edge) (s : Bool) (v : Phase) :
    v + delta g e s + delta g e (!s) = v := by
  simp only [delta,Bool.not_not,add_assoc,sub_add_sub_cancel,sub_self,add_zero]

theorem cycleTest (path : List Phase) :
    (∃ b, b + path.sum = b) ↔ path.sum = 0 := R85CV.cycle path

theorem lostOrder (k : Phase → Y) :
    ¬ ∃ d : Y → List Phase, ∀ w, d (k w.sum) = w :=
  R85CV.extendHistory [0] [] (by simp) (by simp) k

-- Same counit and discrete evaluation used by TwoTruths v3.
universe u v
variable {C : Type u} [Category.{v} C]
def recover (E : C ≌ Discrete Subject) (x : C) := (E.functor.obj x).as
def present (E : C ≌ Discrete Subject) (s : Subject) := E.inverse.obj (Discrete.mk s)

theorem roundTrip (E : C ≌ Discrete Subject) (s : Subject) :
    recover E (present E s) = s :=
  Discrete.eq_of_hom (E.counitIso.app (Discrete.mk s)).hom

theorem noteEta (E : C ≌ Discrete Subject) (x y : Subject) (v s : Bool) :
    inspectPair (recover E (present E x)) (recover E (present E y)) v s =
      inspectPair x y v s := by rw [roundTrip,roundTrip]

theorem noteCell (E : C ≌ Discrete Subject) {x y : C} (a : x ⟶ y)
    (t : Subject) (v s : Bool) :
    inspectPair (recover E x) t v s = inspectPair (recover E y) t v s := by
  have h : recover E x = recover E y := Discrete.eq_of_hom (E.functor.map a)
  rw [h]

theorem recoverReview (f : X → Y) (read : X → Note) (u : Y) (xs : List X)
    (e : Exact f u xs) (pack : Y → Z) (back : Z → Y) (h : ∀ y, back (pack y) = y)
    (b : Bool) : review read xs = .known b ↔
      Settled (pack ∘ f) (fun i => (read i).proposed) (pack u) b := by
  apply knownIff
  intro i
  rw [e i]
  exact ⟨fun t => congrArg pack t,fun t => (h _).symm.trans ((congrArg back t).trans (h u))⟩

def execute (want grant veto : Bool) (issued live : Nat) :=
  want && grant && !veto && decide (issued = live)

theorem executeIff (w g v : Bool) (i l : Nat) :
    execute w g v i l = true ↔ w = true ∧ g = true ∧ v = false ∧ i = l := by
  simp [execute,and_assoc]

theorem noAuthority (w v : Bool) (i l : Nat) : execute w false v i l = false := by
  simp [execute]

theorem masked (f : X → Y) (permit : X → Prop) (x y : X)
    (same : f x = f y) (ok : permit x) (rev : ¬ permit y) (post : Y → Z)
    (allow : Z → Prop) (safe : ∀ t, allow (post (f t)) → permit t) :
    ∃ t, permit t ∧ ¬ allow (post (f t)) :=
  R85CT.authority f permit x y same ok rev post allow safe

-- Keep the first witness and the first counter-witness.
def keep (a : X → Bool) (xs : List X) : List X :=
  match report a xs with
  | .missing => []
  | .known _ => xs.take 1
  | .conflict i j => [i,j]

theorem bounded (a : X → Bool) (xs : List X) : (keep a xs).length ≤ 2 := by
  unfold keep
  split
  · decide
  · simp only [List.length_take]; omega
  · simp

theorem preserve (a : X → Bool) (xs : List X) : report a (keep a xs) = report a xs := by
  cases xs with
  | nil => rfl
  | cons i rest =>
    unfold keep
    simp only [report]
    cases h : rest.find? (fun j => a j != a i) with
    | none => rfl
    | some j =>
      have n : a j ≠ a i := by simpa using List.find?_some h
      simp [report,List.find?,n]

theorem noHistory (a : X → Bool) (x : X) (post : List X → Y) :
    ¬ ∃ d : Y → List X, ∀ xs, d (post (keep a xs)) = xs := by
  apply R85CT.noInverse (keep a) [x] [x,x] _ (by simp) post
  simp [keep,report,List.find?]

theorem bitCost (f : X → Y) (a : X → Bool) (B : Type) [Fintype B]
    [∀ y, Fintype (R85CV.Fibre f a y)] :
    (∃ code : X → B, ∃ d : Y × B → Bool, ∀ t, d (f t,code t) = a t) ↔
      ∀ y, Fintype.card (R85CV.Fibre f a y) ≤ Fintype.card B :=
  R85CV.exactAlphabet f a false B

def changed (r : Bool → Bool) : Nat :=
  (if r false = false then 0 else 1) + (if r true = true then 0 else 1)

theorem changeLoss (r : Bool → Bool) :
    (changed r = 1 ↔ r false = r true) ∧
    (changed r = 2 ↔ ¬ ∃ x, r x = x) := by
  have all : (∃ x, r x = x) ↔ r false = false ∨ r true = true := by
    constructor
    · rintro ⟨x,h⟩
      cases x
      · exact Or.inl h
      · exact Or.inr h
    · rintro (h|h)
      · exact ⟨false,h⟩
      · exact ⟨true,h⟩
  rw [all]
  unfold changed
  cases r false <;> cases r true <;> decide

theorem collapse (r : Bool → Bool) (h : changed r = 1) (post : Bool → Y) :
    ¬ ∃ d : Y → Bool, ∀ t, d (post (r t)) = t :=
  R85CT.noInverse r false true ((changeLoss r).1.mp h) (by decide) post

theorem pairedBound (p q : X → Bool) (xs : List X)
    (sub : ∀ t, q t = true → p t = true) :
    (xs.filter q).length ≤ (xs.filter p).length := by
  induction xs with
  | nil => exact le_rfl
  | cons t ts ih =>
    have h := sub t
    cases a : p t <;> cases b : q t <;> simp_all [List.filter] <;> omega
#print axioms fixed
#print axioms twoSteps
#print axioms stableRead
#print axioms transport
#print axioms returnPath
#print axioms cycleTest
#print axioms lostOrder
#print axioms roundTrip
#print axioms noteEta
#print axioms noteCell
#print axioms recoverReview
#print axioms executeIff
#print axioms noAuthority
#print axioms masked
#print axioms bounded
#print axioms preserve
#print axioms noHistory
#print axioms bitCost
#print axioms changeLoss
#print axioms collapse
#print axioms pairedBound
end KanshoK2
