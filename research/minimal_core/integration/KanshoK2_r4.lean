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
  · simp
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
      have hit := List.find?_some h
      have n : (a j != a i) = true := hit
      change report a [i,j] = .conflict i j
      simp only [report,List.find?,n]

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
    cases a : p t <;> cases b : q t <;> simp_all [List.filter]
    omega

-- Both the reader and its claim vary with the same local evidence.
section Situated
variable {O B : Type}
def Arises (live : X → Prop) (view : X → Y) (reader : X → O)
    (claim : X → B) (y : Y) (o : O) (b : B) : Prop :=
  Settled (fun t : Subtype live => view t.val)
    (fun t => (reader t.val,claim t.val)) y (o,b)

theorem emptySupport (live : X → Prop) (view : X → Y) (reader : X → O)
    (claim : X → B) (y : Y) (o : O) (b : B)
    (none : ∀ t, view t = y → ¬ live t) :
    ¬ Arises live view reader claim y o b := by
  intro h
  obtain ⟨t,ht⟩ := h.1
  exact none t.val ht t.property

theorem observerConflict (live : X → Prop) (view : X → Y) (reader : X → O)
    (claim : X → B) (x t : X) (hx : live x) (ht : live t)
    (eq : view t = view x) (diff : reader t ≠ reader x) (o : O) (b : B) :
    ¬ Arises live view reader claim (view x) o b := by
  intro h
  exact diff (congrArg Prod.fst ((h.2 ⟨t,ht⟩ eq).trans (h.2 ⟨x,hx⟩ rfl).symm))

theorem selfReview (live : X → Prop) (view : X → Y) (reader : X → O)
    (claim : X → B) (y : Y) (o : O) (b : B) :
    Arises live view reader claim y o b ↔
      Settled (fun t : Subtype live => view t.val) (fun t => reader t.val) y o ∧
      Settled (fun t : Subtype live => view t.val) (fun t => claim t.val) y b := by
  constructor
  · intro h
    exact ⟨⟨h.1,fun t e => congrArg Prod.fst (h.2 t e)⟩,
      ⟨h.1,fun t e => congrArg Prod.snd (h.2 t e)⟩⟩
  · rintro ⟨h,k⟩
    exact ⟨h.1,fun t e => Prod.ext (h.2 t e) (k.2 t e)⟩

theorem noPrivilegedReader (live : X → Prop) (reader : X → O)
    (claim : X → B) (o : O) (b : B) :
    Arises live (fun _ => ()) reader claim () o b ↔
    (∃ t, live t) ∧ ∀ t, live t → reader t = o ∧ claim t = b := by
  constructor
  · intro h
    obtain ⟨t,_⟩ := h.1
    exact ⟨⟨t.val,t.property⟩,fun x hx =>
      ⟨congrArg Prod.fst (h.2 ⟨x,hx⟩ rfl),congrArg Prod.snd (h.2 ⟨x,hx⟩ rfl)⟩⟩
  · rintro ⟨⟨x,hx⟩,h⟩
    exact ⟨⟨⟨x,hx⟩,rfl⟩,fun t _ => Prod.ext (h t.val t.property).1 (h t.val t.property).2⟩
end Situated

section Dynamic
open R85CI R85CL
variable {I A : Type} {U V : X → A → Y} (p : Stage U I) (q : Stage V I)

theorem siteReview (h : Link p q) (k : Link q p)
    (f : Z → Sections p) (read : Z → Note) (u : Sections p) (xs : List Z)
    (e : Exact f u xs) (b : Bool) :
    review read xs = .known b ↔
      Settled (ship p q h ∘ f) (fun i => (read i).proposed) (ship p q h u) b :=
  recoverReview f read u xs e (ship p q h) (ship q p k)
    (fun t => congrFun (dynamicRound p q h k) t) b

theorem fillAlarm (h : Link p q) (H : Sections p → Type)
    (sensor : Sections p → A) :
    (∀ t, ∃ v, Settled (fun x => (ship p q h x,sensor x))
        (fun x => IsEmpty (H x)) (ship p q h t,sensor t) v) ↔
    ∀ x y, ship p q h x = ship p q h y → IsEmpty (H x) ≠ IsEmpty (H y) →
      sensor x ≠ sensor y :=
  (Kansho.settledIff (fun x => (ship p q h x,sensor x))
    (fun x => IsEmpty (H x)) False).trans (R85CU.sectionRecovery p q h H sensor)

theorem lostReader (h : Link p q) (reader : Sections p → Z)
    (claim : Sections p → Bool) (x y : Sections p)
    (same : ship p q h x = ship p q h y) (diff : reader x ≠ reader y)
    (post : Sections q → A) (o : Z) (b : Bool) :
    ¬ Arises (fun _ => True) (post ∘ ship p q h) reader claim
        (post (ship p q h y)) o b :=
  observerConflict (fun _ => True) (post ∘ ship p q h) reader claim y x True.intro True.intro (congrArg post same) diff o b

theorem sectionRound (h : Link p q) (k : Link q p)
    (reader : Sections p → Z) (claim : Sections p → Bool) (x : Sections p) :
    Arises (fun _ => True) (ship p q h) reader claim (ship p q h x) (reader x) (claim x) := by
  refine ⟨⟨⟨x,True.intro⟩,rfl⟩,?_⟩
  intro t e
  have left : Function.LeftInverse (ship q p k) (ship p q h) :=
    fun z => congrFun (dynamicRound p q h k) z
  have eq : t.val = x := left.injective e
  exact congrArg (fun z => (reader z,claim z)) eq
end Dynamic


-- The primary entry is a family of licensed histories above one root.
-- No reader, verdict or observation is passed separately to contemplate.
section Origin
open R85CI R85CL R85CM R85BE
variable {A R : Type} {U V : X → A → Y}
    (p : Stage U Polygon) (q : Stage V Polygon)

structure Origin (r : R) where
  History : Type
  source : History → Data U p.obs
  valid : History → Prop
  left : Sections p → Subject
  right : Sections p → Subject
  checked : Sections p → Bool
  spent : Sections p → Bool

variable {r : R} (d : Origin p r)

def localView (t : d.History) := writeIn p (d.source t)

def derivedNote (t : d.History) :=
  let u := localView p d t
  inspectPair (d.left u) (d.right u) (d.checked u) (d.spent u)

noncomputable def observed (h : Link p q) (t : d.History) :=
  writeIn q (pushFace p q h d.source t)

theorem viaDescent (h : Link p q) (t : d.History) :
    observed p q d h t = ship p q h (localView p d t) :=
  naturalFace p q h d.source t

-- Entire source-dependent note is retained, not only the proposed bit.
def contemplate (h : Link p q) (u : Sections q) (n : Note) (b : Bool) :=
  Arises d.valid (observed p q d h) (derivedNote p d)
    (fun t => (derivedNote p d t).proposed) u n b

theorem supportedNote (h : Link p q) (u : Sections q) (n : Note) (b : Bool)
    (ok : contemplate p q d h u n b) :
    ∃ t, d.valid t ∧ ship p q h (localView p d t) = u ∧
      derivedNote p d t = n ∧ n.proposed = b := by
  obtain ⟨t,ht⟩ := ok.1
  have k := ok.2 t ht
  have e : derivedNote p d t.val = n := congrArg Prod.fst k
  have f : (derivedNote p d t.val).proposed = b := congrArg Prod.snd k
  exact ⟨t.val,t.property,(viaDescent p q d h t.val).symm.trans ht,e,
    (congrArg Note.proposed e.symm).trans f⟩

theorem noSelfValidation (h : Link p q) (u : Sections q)
    (empty : IsEmpty (Fill q (pushFace p q h d.source) u)) (n : Note) (b : Bool) :
    ¬ contemplate p q d h u n b := by
  intro ok
  obtain ⟨t,ht⟩ := ok.1
  exact empty.false ⟨t.val,ht⟩

theorem derivedConflict (h : Link p q) (x y : d.History)
    (hx : d.valid x) (hy : d.valid y)
    (same : observed p q d h x = observed p q d h y)
    (different : derivedNote p d x ≠ derivedNote p d y) (n : Note) (b : Bool) :
    ¬ contemplate p q d h (observed p q d h y) n b :=
  observerConflict d.valid (observed p q d h) (derivedNote p d)
    (fun t => (derivedNote p d t).proposed) y x hy hx same different n b

theorem derivedEnough (h : Link p q) (inj : Function.Injective (ship p q h))
    (x : d.History) (hx : d.valid x) :
    contemplate p q d h (observed p q d h x) (derivedNote p d x)
      (derivedNote p d x).proposed := by
  refine ⟨⟨⟨x,hx⟩,rfl⟩,?_⟩
  intro t e
  have eq := inj ((viaDescent p q d h t.val).symm.trans
    (e.trans (viaDescent p q d h x)))
  change (derivedNote p d t.val, (derivedNote p d t.val).proposed) = _
  unfold derivedNote
  rw [eq]

theorem distinctEvidence (h : Link p q) (u : Sections p)
    (x y : Fill p d.source u) (ne : x ≠ y) :
    generated p q h d.source u x ≠ generated p q h d.source u y :=
  fun e => ne (evidenceFaithful p q h d.source u e)

theorem obstructionCriterion (h : Link p q) :
    (∀ face : Unit → Data U p.obs, ∀ u : Sections p, IsEmpty (Fill p face u) →
        IsEmpty (Fill q (pushFace p q h face) (ship p q h u))) ↔
      Function.Injective (ship p q h) :=
  allObstructions p q h
end Origin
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
#print axioms emptySupport
#print axioms observerConflict
#print axioms selfReview
#print axioms noPrivilegedReader
#print axioms siteReview
#print axioms fillAlarm
#print axioms lostReader
#print axioms sectionRound
#print axioms viaDescent
#print axioms supportedNote
#print axioms noSelfValidation
#print axioms derivedConflict
#print axioms derivedEnough
#print axioms distinctEvidence
#print axioms obstructionCriterion
end KanshoK2
