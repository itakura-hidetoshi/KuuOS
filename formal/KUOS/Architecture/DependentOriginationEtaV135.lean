import KUOS.Architecture.DependentOriginationEtaV134

/-! Full-edge dynamics and universal interpretation of action logs. Copyright Hidetoshi Itakura. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV135
open KUOS.Architecture.DependentOriginationEtaV134
open KUOS.Architecture.DependentOriginationEtaV133
open KUOS.Architecture.DependentOriginationEtaV132
open Kuu.F112.Physical
open KUOS.Architecture.WuxingCyclicPaths
open KUOS.Architecture.DependentOriginationEtaV128
open KUOS.Architecture.DependentOriginationEtaV129
open KUOS.Architecture.DependentOriginationEtaV130
open KUOS.Architecture.DependentOriginationEtaV131
open KUOS.Architecture.C60PoleExchange
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option warningAsError true
set_option maxHeartbeats 110000000
set_option maxRecDepth 16384


abbrev Link := Edge × Bool
def tailFace (c : Link) := faceAt c.1 c.2
def headFace (c : Link) := faceAt c.1 (!c.2)
def liftPort (c : Channel) : Link := (.around c.1,c.2)
def oppositeLink (c : Link) : Link := (c.1,!c.2)

theorem allEdgesCount : Fintype.card Edge = 90 ∧ Fintype.card Link = 180 ∧
    Fintype.card OrigEdge = 30 := by decide

theorem actual (c : Link) : edgeOnFace c.1 (tailFace c) ∧ edgeOnFace c.1 (headFace c) :=
  ⟨each_edge_on_faces _ _,each_edge_on_faces _ _⟩

theorem different : ∀ c, tailFace c ≠ headFace c := by decide

/-- A list of physical edges with both orientations. Its order only resolves ties. -/
def centers : List Vertex := [.north,.south,.upper 0,.upper 1,.upper 2,.upper 3,.upper 4,
    .lower 0,.lower 1,.lower 2,.lower 3,.lower 4]
def ringEdges (i : Kuu.F112.Physical.Ring) : List Edge :=
  [.cross (.northSpoke i),.cross (.southSpoke i),.cross (.upperRing i),
   .cross (.lowerRing i),.cross (.crossAligned i),.cross (.crossShifted i)]
def catalogue : List Edge :=
  ([0,1,2,3,4].flatMap ringEdges) ++ centers.flatMap (fun v =>
    [.around ⟨v,.s0⟩,.around ⟨v,.s1⟩,.around ⟨v,.s2⟩,.around ⟨v,.s3⟩,.around ⟨v,.s4⟩])
def deck : List Link := catalogue.flatMap (fun e => [(e,false),(e,true)])

theorem completeDeck : ∀ c, c ∈ deck := by
  have k : ∀ e, e ∈ catalogue := by decide
  rintro ⟨e,b⟩
  apply List.mem_flatMap.mpr
  exact ⟨e,k e,by cases b <;> simp⟩

def scan (test : Link → Bool) : List Link → Option Link
  | [] => none
  | c::l => if test c then some c else scan test l

theorem scanSound (test : Link → Bool) (l : List Link) (c : Link)
    (h : scan test l = some c) : test c = true := by
  induction l with
  | nil => cases h
  | cons a l ih =>
    rw [scan] at h
    split at h
    · rename_i e
      exact (Option.some.inj h) ▸ e
    · exact ih h

theorem scanNone (test : Link → Bool) (l : List Link) :
    scan test l = none ↔ ∀ c ∈ l, test c = false := by
  induction l with
  | nil => simp [scan]
  | cons a l ih =>
    rw [scan]
    cases h : test a <;> simp [ih,h]

def wants (X : Network) (c : Link) : Bool :=
  decide ((X (tailFace c)).2.val = 2 ∧ (X (headFace c)).2.val = 0)

def selectPort (X : Network) := scan (wants X) deck

def fastPush (a b : Cell) : Cell × Cell :=
  if 0 < a.2.val ∧ b.2.val < 2 then
    ((a.1,⟨a.2.val-1,by have t := a.2.isLt; omega⟩),
     (b.1 + (if a.1 = 0 then 1 else if a.2.val = 1 then 2 else 4),
       ⟨min 2 (b.2.val+1),by omega⟩))
  else (a,b)

theorem fastCorrect : ∀ a b, fastPush a b = push a b := by decide

def transport (c : Link) (X : Network) : Network :=
  let z := fastPush (X (tailFace c)) (X (headFace c))
  fun f => if f = tailFace c then z.1 else if f = headFace c then z.2 else X f

theorem oldStep (c : Channel) (X : Network) : transport (liftPort c) X = exchange c X := by
  unfold transport
  rw [fastCorrect]
  rfl

theorem ends (c : Link) (X : Network) :
    transport c X (tailFace c) = (push (X (tailFace c)) (X (headFace c))).1 ∧
    transport c X (headFace c) = (push (X (tailFace c)) (X (headFace c))).2 := by
  simp [transport,fastCorrect,(different c).symm]

def autoMove (X : Network) : Network :=
  match selectPort X with
  | none => X
  | some c => transport c X

def run (X : Network) : ℕ → Network
  | 0 => X
  | n+1 => autoMove (run X n)

def trial : Network := fun f => if f = .hexagon (.top 0) then (0,2) else (0,0)

def trialResult : Bool :=
  match selectPort trial with
  | some (.cross _,_) => (selectPort (autoMove trial)).isNone
  | _ => false

theorem hexExample : trialResult = true := by decide

noncomputable section

theorem book (w : Cell → ℕ) (X : Network) (c : Link) :
    total w (transport c X) + (w (X (tailFace c)) + w (X (headFace c))) =
    total w X + (w (transport c X (tailFace c)) + w (transport c X (headFace c))) := by
  have point (f : Polygon) :
      w (transport c X f) + ((if tailFace c = f then w (X (tailFace c)) else 0) +
        (if headFace c = f then w (X (headFace c)) else 0)) =
      w (X f) + ((if tailFace c = f then w (transport c X (tailFace c)) else 0) +
        (if headFace c = f then w (transport c X (headFace c)) else 0)) := by
    by_cases h : f = tailFace c
    · subst f
      simp [(different c).symm,add_comm]
    by_cases k : f = headFace c
    · subst f
      simp [different c,add_comm]
    simp [transport,h,k,Ne.symm h,Ne.symm k]
  have all := Finset.sum_congr (rfl : (Finset.univ : Finset Polygon) = Finset.univ) (fun f _ => point f)
  simpa [total,Finset.sum_add_distrib] using all


theorem conserved (c : Link) (X : Network) : total stock (transport c X) = total stock X := by
  have h := book stock X c
  rw [(ends c X).1,(ends c X).2,localAccount] at h
  exact Nat.add_right_cancel h

def energy (a : Cell) := (stock a)^2
def bits (a : Cell) : ℕ := if stock a = 1 then 1 else 0
def ways (a : Cell) : ℕ := if stock a = 1 then 2 else 1

theorem entropy (X : Network) :
    ∏ f, ways (X f) = 2 ^ total bits X := by
  have k : ∀ a, ways a = 2 ^ bits a := by decide
  simp only [total,k,Finset.prod_pow_eq_pow_sum]

theorem localOpt : ∀ a b : Cell,
    (energy (push a b).1 + energy (push a b).2 < energy a + energy b ↔
      stock a = 2 ∧ stock b = 0) ∧
    (bits a + bits b < bits (push a b).1 + bits (push a b).2 ↔
      stock a = 2 ∧ stock b = 0) := by decide

theorem improves (X : Network) (c : Link) :
    (total energy (transport c X) < total energy X ↔ wants X c = true) ∧
    (total bits X < total bits (transport c X) ↔ wants X c = true) := by
  have e := book energy X c
  have b := book bits X c
  rw [(ends c X).1,(ends c X).2] at e b
  have k : wants X c = true ↔ stock (X (tailFace c)) = 2 ∧ stock (X (headFace c)) = 0 :=
    by simp [wants,stock]
  obtain ⟨u,v⟩ := localOpt (X (tailFace c)) (X (headFace c))
  rw [k]
  omega

theorem stable (X : Network) :
    (selectPort X = none ↔ ∀ c, total energy X ≤ total energy (transport c X)) ∧
    (selectPort X = none ↔ ∀ c, total bits (transport c X) ≤ total bits X) := by
  have k : selectPort X = none ↔ ∀ c, wants X c ≠ true := by
    rw [selectPort,scanNone]
    exact ⟨fun h c => by rw [h c (completeDeck c)]; decide,
      fun h c _ => by simpa using h c⟩
  rw [k]
  constructor
  · exact forall_congr' (fun c => by unfold Ne; rw [← (improves X c).1,not_lt])
  · exact forall_congr' (fun c => by unfold Ne; rw [← (improves X c).2,not_lt])

theorem progress (X : Network) :
    total stock (autoMove X) = total stock X ∧
    ((selectPort X = none ∧ autoMove X = X) ∨ total full (autoMove X) + 1 = total full X) := by
  unfold autoMove
  cases h : selectPort X with
  | none => exact ⟨rfl,Or.inl ⟨rfl,rfl⟩⟩
  | some c =>
    have t := scanSound (wants X) deck c h
    have k : stock (X (tailFace c)) = 2 ∧ stock (X (headFace c)) = 0 := of_decide_eq_true t
    have a := book full X c
    rw [(ends c X).1,(ends c X).2] at a
    have z := drops _ _ k.1 k.2
    refine ⟨conserved c X,Or.inr ?_⟩
    change total full (transport c X) + 1 = total full X
    omega

set_option maxHeartbeats 3000000

theorem halts (X : Network) (n : ℕ) :
    total stock (run X n) = total stock X ∧
    (total full X ≤ n → selectPort (run X n) = none) := by
  have inv : total stock (run X n) = total stock X ∧
      (selectPort (run X n) = none ∨ total full (run X n) + n = total full X) := by
    induction n with
    | zero =>
      rw [run,Nat.add_zero]
      exact ⟨Eq.refl _,Or.inr (Eq.refl _)⟩
    | succ n ih =>
      obtain ⟨a,b⟩ := progress (run X n)
      rw [run]
      refine ⟨a.trans ih.1,?_⟩
      rcases b with ⟨h,k⟩|b
      · exact Or.inl (by rw [k,h])
      · rcases ih.2 with h|h
        · have eq : autoMove (run X n) = run X n := by simp [autoMove,h]
          rw [eq] at b
          omega
        · exact Or.inr (by omega)
  refine ⟨inv.1,?_⟩
  intro h
  rcases inv.2 with z|z
  · exact z
  · rcases (progress (run X n)).2 with ⟨t,_⟩|t
    · exact t
    · omega


/-- Two shuttles share the pentagon but reach different hexagons. -/
def central : Network := fun f => if f = .pentagon .north then (0,1) else (0,0)

theorem coupled :
    bounce rightPort (bounce leftPort central) ≠ bounce leftPort (bounce rightPort central) ∧
    ¬ sync (bounce rightPort (bounce leftPort central)) := by
  constructor
  · intro e
    exact (by decide : bounce rightPort (bounce leftPort central) (.hexagon (.top 0)) ≠
      bounce leftPort (bounce rightPort central) (.hexagon (.top 0))) (congrFun e _)
  · intro h
    exact (by decide : (bounce rightPort (bounce leftPort central) (.hexagon (.top 0))).1 ≠
      (bounce rightPort (bounce leftPort central) (.hexagon (.top 1))).1)
      (h (.hexagon (.top 0)) (.hexagon (.top 1)))

theorem fullSync (X : Network) :
    sync X ↔ ∀ c : Link, (X (tailFace c)).1 = (X (headFace c)).1 :=
  ⟨fun h _ => h _ _,fun h => (syncIff X).mpr (fun c => h (liftPort c))⟩

def wrong (p : FivePhase) (a : Cell) : ℕ := if a.1 = p then 0 else 1
def boundary (p : FivePhase) (X : Network) (c : Link) : Bool :=
  decide ((X (tailFace c)).1 = p ∧ (X (headFace c)).1 ≠ p)
def marked (p : FivePhase) (X : Network) : Network :=
  fun f => (if (X f).1 = p then 1 else 0,(X f).2)

theorem noBoundary (p : FivePhase) (X : Network) (seed : ∃ f, (X f).1 = p)
    (h : scan (boundary p X) deck = none) : ∀ f, (X f).1 = p := by
  have t (c : Link) : (X (tailFace c)).1 = p → (X (headFace c)).1 = p := by
    intro a
    by_contra b
    have k := (scanNone _ _).mp h c (completeDeck c)
    simp [boundary,a,b] at k
  have s : sync (marked p X) := by
    apply (fullSync _).mpr
    intro c
    have rev : (X (headFace c)).1 = p → (X (tailFace c)).1 = p := by
      simpa [oppositeLink,tailFace,headFace] using t (oppositeLink c)
    have eq : (X (tailFace c)).1 = p ↔ (X (headFace c)).1 = p := ⟨t c,rev⟩
    simp only [marked,eq]
  obtain ⟨u,hu⟩ := seed
  intro f
  by_contra hf
  have k := s u f
  simp [marked,hu,hf] at k
  exact (by decide : (1 : FivePhase) ≠ 0) k

def align (p : FivePhase) (c : Link) (X : Network) : Network :=
  fun f => if f = headFace c then
    (advance (X f).1 (compileShift (p - (X f).1)),(X f).2) else X f

theorem aligned (p : FivePhase) (c : Link) (X : Network) :
    align p c X (headFace c) = (p,(X (headFace c)).2) := by
  simp [align,advance,compiled]

theorem correctionStep (p : FivePhase) (X : Network) (c : Link)
    (h : boundary p X c = true) :
    total (wrong p) (align p c X) + 1 = total (wrong p) X ∧
    ∀ f, stock (align p c X f) = stock (X f) := by
  have bad : (X (headFace c)).1 ≠ p := (of_decide_eq_true h).2
  have pt (f : Polygon) : wrong p (align p c X f) + (if headFace c = f then 1 else 0) =
      wrong p (X f) := by
    by_cases a : f = headFace c
    · subst f
      rw [aligned]
      simp [wrong,bad]
    · simp [align,a,Ne.symm a]
  constructor
  · have k := Finset.sum_congr (rfl : (Finset.univ : Finset Polygon) = Finset.univ) (fun f _ => pt f)
    simpa [Finset.sum_add_distrib,total] using k
  · intro f
    by_cases a : f = headFace c
    · subst f
      rw [aligned]
      rfl
    · simp [align,a]

def restore (p : FivePhase) (X : Network) : ℕ → Network
  | 0 => X
  | n+1 => match scan (boundary p X) deck with
    | none => X
    | some c => restore p (align p c X) n

theorem resync (p : FivePhase) (X : Network) (n : ℕ)
    (seed : ∃ f, (X f).1 = p) (h : total (wrong p) X ≤ n) :
    ∀ f, (restore p X n f).1 = p ∧ stock (restore p X n f) = stock (X f) := by
  induction n generalizing X with
  | zero =>
    intro f
    have k : wrong p (X f) ≤ total (wrong p) X :=
      Finset.single_le_sum (f := fun g => wrong p (X g)) (fun _ _ => Nat.zero_le _) (Finset.mem_univ f)
    refine ⟨?_,rfl⟩
    change (X f).1 = p
    by_contra ne
    rw [wrong,if_neg ne] at k
    omega
  | succ n ih =>
    intro f
    rw [restore]
    cases e : scan (boundary p X) deck with
    | none => exact ⟨noBoundary p X seed e f,rfl⟩
    | some c =>
      obtain ⟨a,b⟩ := correctionStep p X c (scanSound _ _ _ e)
      have s : ∃ u, (align p c X u).1 = p := ⟨headFace c,by rw [aligned]⟩
      have t := ih (align p c X) s (by omega) f
      exact ⟨t.1,t.2.trans (b f)⟩

theorem afterInteraction (X : Network) (f : Polygon) :
    sync (restore (X f).1 X 32) := by
  have h : total (wrong (X f).1) X ≤ 32 := by
    have k : total (wrong (X f).1) X ≤ ∑ _i : Polygon, (1 : ℕ) := by
      apply Finset.sum_le_sum
      intro i _
      unfold wrong
      split <;> decide
    simpa [faces.1] using k
  have a := resync (X f).1 X 32 ⟨f,rfl⟩ h
  exact fun u v => (a u).1.trans (a v).1.symm

/-- A read time for every edge of every detour, including stale but unmodified values. -/
abbrev ReadTimes := OrigEdge → Fin 5 → OrigEdge → ℕ
def sampled (Q : ℕ → Flow) (r : ReadTimes) (e : OrigEdge) (i : Fin 5) : Flow :=
  fun j => Q (r e i j) j
def mixedDecode (Q : ℕ → Flow) (r : ReadTimes) : Flow :=
  fun e => major (fun i => replies (sampled Q r e i) e i)

def cleanReads (P : Board) (Q : ℕ → Flow) (r : ReadTimes) :=
  ∀ e, ∃ bad : Finset (Fin 5), bad.card ≤ 2 ∧
    ∀ i ∉ bad, ∀ j ∈ detour e i, Q (r e i j) j = grad P j

theorem asyncDecode (P : Board) (Q : ℕ → Flow) (r : ReadTimes)
    (h : cleanReads P Q r) : mixedDecode Q r = grad P := by
  funext e
  obtain ⟨B,k,t⟩ := h e
  apply majorLaw
  refine le_trans (Finset.card_le_card ?_) k
  intro i hi
  by_contra b
  exact (Finset.mem_filter.mp hi).2
    (telescope P (sampled Q r e i) _ _ _ (localPaths e i).1 (t i b))

theorem asyncRestore (P : Board) (Q : ℕ → Flow) (r : ReadTimes) (h : cleanReads P Q r) :
    collective (integrate (mixedDecode Q r) 0) P = P := by
  rw [asyncDecode _ _ _ h]
  have k : grad (integrate (grad P) 0) = grad P := integrateExact _ _ (gradientClosed P)
  rw [independent _ P P k]
  exact (fixedCollective P P).mpr rfl

theorem overlap (X : ℕ → Network) (cs : ℕ → Link)
    (move : ∀ n, X (n+1) = transport (cs n) (X n))
    (Q : ℕ → Flow) (r : ℕ → ReadTimes)
    (h : ∀ n, cleanReads (phases (X n)) Q (r n)) (n : ℕ) :
    total stock (X n) = total stock (X 0) ∧
    collective (integrate (mixedDecode Q (r n)) 0) (phases (X n)) = phases (X n) := by
  refine ⟨?_,asyncRestore _ _ _ (h n)⟩
  induction n with
  | zero => rfl
  | succ n ih => rw [move,conserved,ih]

/-- Only accepted signals at the selected receiving face enter its action word.
The original port sequence is retained separately. -/
def emitted (X : Network) (c : Link) (f : Polygon) : WuxingRelationWord :=
  if f = headFace c ∧ active (X (tailFace c)) (X (headFace c)) then
    drive (X (tailFace c)) else []

def finishRun (X : Network) : List Link → Network
  | [] => X
  | c::cs => finishRun (transport c X) cs

def history (X : Network) (f : Polygon) : List Link → WuxingRelationWord
  | [] => []
  | c::cs => emitted X c f ++ history (transport c X) f cs

theorem singleAction (X : Network) (c : Link) (f : Polygon) :
    (transport c X f).1 = advance (X f).1 (emitted X c f) := by
  by_cases t : f = headFace c
  · subst f
    rw [(ends c X).2]
    by_cases h : active (X (tailFace c)) (X (headFace c))
    · simp only [emitted,eq_self_iff_true,true_and,if_pos h]
      exact (signal _ _ h).2.1
    · simp [push,emitted,h,advance]
  · by_cases k : f = tailFace c
    · subst f
      rw [(ends c X).1]
      simp only [push,emitted,if_neg (show ¬ (tailFace c = headFace c ∧
        active (X (tailFace c)) (X (headFace c))) from fun h => t h.1)]
      split <;> simp [advance]
    · simp [transport,k,t,emitted,advance]

theorem historyLaw (X : Network) (f : Polygon) (l : List Link) :
    (finishRun X l f).1 = advance (X f).1 (history X f l) := by
  induction l generalizing X with
  | nil => simp [finishRun,history,advance]
  | cons c l ih => rw [finishRun,history,ih,singleAction,advanceAppend]

theorem historyComp (X : Network) (f : Polygon) (l r : List Link) :
    history X f (l ++ r) = history X f l ++ history (finishRun X l) f r := by
  induction l generalizing X with
  | nil => simp [history,finishRun]
  | cons c l ih => simp only [List.cons_append,history,finishRun,ih,List.append_assoc]

section Interpretation
open CategoryTheory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.C60PhaseObservationV1
open KUOS.Architecture.DependentOriginationEtaV116 (StackObjects)
open KUOS.Architecture.DependentOriginationEtaV125 (universalHom constructed)
open KUOS.Architecture.DependentOriginationEtaV126 (observe stackEta)
open KUOS.Architecture.DependentOriginationEtaV127 (localReturn)
universe u
variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
  (F : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) (Z : StackObjects J)

def extend (R : F ⟶ Z.val) : ((constructed J).out F).val ⟶ Z.val :=
  (universalHom J F Z).inverse.obj R

def comparison (R : F ⟶ Z.val) : (stackEta J).app F ≫ extend J F Z R ≅ R :=
  (universalHom J F Z).counitIso.app R

theorem uniqueLift (U V : ((constructed J).out F).val ⟶ Z.val)
    (m : (stackEta J).app F ≫ U ⟶ (stackEta J).app F ≫ V) :
    ∃! n : U ⟶ V, (universalHom J F Z).functor.map n = m := by
  let H := (universalHom J F Z).functor
  refine ⟨H.preimage m,H.map_preimage m,?_⟩
  intro n h
  exact H.map_injective (h.trans (H.map_preimage m).symm)

variable (g : NativeC60FivePhaseGauge) (v : Vertex) (i : K)
    {A : F.obj ⟨op i⟩} (L : Dart → WuxingRelation → (A ⟶ A))

theorem etaTransport (R : F ⟶ Z.val) (X : Network) (f : Polygon) (l : List Link) :
    let a := execute g v L (X f).1 (history X f l)
    let b := ((comparison J F Z R).hom.as.app ⟨op i⟩).toNatTrans.app A
    ((extend J F Z R).app ⟨op i⟩).toFunctor.map ((observe J F i).map a) ≫ b =
      b ≫ (R.app ⟨op i⟩).toFunctor.map a :=
  ((comparison J F Z R).hom.as.app ⟨op i⟩).toNatTrans.naturality
    (execute g v L (X f).1 (history X f l))

theorem etaCompose (X : Network) (f : Polygon) (l r : List Link) :
    (observe J F i).map (execute g v L (X f).1 (history X f (l ++ r))) =
    (observe J F i).map (execute g v L (X f).1 (history X f l)) ≫
    (observe J F i).map (execute g v L (finishRun X l f).1 (history (finishRun X l) f r)) := by
  rw [historyComp,observedAppend,historyLaw X f l]

theorem etaDirected (X : Network) (f : Polygon) (l : List Link) :
    ¬ IsIso ((observe J F i).map (execute g v L (X f).1 (history X f l))) ↔
      ¬ localReturn J F (execute g v L (X f).1 (history X f l)) :=
  returnCriterion g v J F i L _ _

end Interpretation
end
#print axioms Link
#print axioms tailFace
#print axioms headFace
#print axioms liftPort
#print axioms oppositeLink
#print axioms allEdgesCount
#print axioms actual
#print axioms different
#print axioms centers
#print axioms ringEdges
#print axioms catalogue
#print axioms deck
#print axioms completeDeck
#print axioms scan
#print axioms scanSound
#print axioms scanNone
#print axioms wants
#print axioms selectPort
#print axioms fastPush
#print axioms fastCorrect
#print axioms transport
#print axioms oldStep
#print axioms ends
#print axioms autoMove
#print axioms run
#print axioms trial
#print axioms trialResult
#print axioms hexExample
#print axioms book
#print axioms conserved
#print axioms energy
#print axioms bits
#print axioms ways
#print axioms entropy
#print axioms localOpt
#print axioms improves
#print axioms stable
#print axioms progress
#print axioms halts
#print axioms central
#print axioms coupled
#print axioms fullSync
#print axioms wrong
#print axioms boundary
#print axioms marked
#print axioms noBoundary
#print axioms align
#print axioms aligned
#print axioms correctionStep
#print axioms restore
#print axioms resync
#print axioms afterInteraction
#print axioms ReadTimes
#print axioms sampled
#print axioms mixedDecode
#print axioms cleanReads
#print axioms asyncDecode
#print axioms asyncRestore
#print axioms overlap
#print axioms emitted
#print axioms finishRun
#print axioms history
#print axioms singleAction
#print axioms historyLaw
#print axioms historyComp
#print axioms extend
#print axioms comparison
#print axioms uniqueLift
#print axioms etaTransport
#print axioms etaCompose
#print axioms etaDirected
end KUOS.Architecture.DependentOriginationEtaV135
