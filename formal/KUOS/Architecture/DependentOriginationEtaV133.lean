import KUOS.Architecture.DependentOriginationEtaV132

/-! Local majority, restart and coupled phase clocks. Copyright Hidetoshi Itakura. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV133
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
set_option maxHeartbeats 64000000
set_option maxRecDepth 16384

noncomputable section

def detour : OrigEdge → Fin 5 → List OrigEdge
  | .northSpoke i, 0 => [.northSpoke i]
  | .northSpoke i, 1 => [.northSpoke (i+1),.upperRing i]
  | .northSpoke i, 2 => [.northSpoke (i-1),.upperRing (i-1)]
  | .northSpoke i, 3 => [.northSpoke (i+2),.upperRing (i+1),.crossShifted i,.crossAligned i]
  | .northSpoke i, _ => [.northSpoke (i-2),.upperRing (i-2),.crossAligned (i-1),.crossShifted (i-1)]
  | .southSpoke i, 0 => [.southSpoke i]
  | .southSpoke i, 1 => [.southSpoke (i+1),.lowerRing i]
  | .southSpoke i, 2 => [.southSpoke (i-1),.lowerRing (i-1)]
  | .southSpoke i, 3 => [.southSpoke (i+2),.lowerRing (i+1),.crossAligned (i+1),.crossShifted i]
  | .southSpoke i, _ => [.southSpoke (i-2),.lowerRing (i-2),.crossShifted (i-1),.crossAligned i]
  | .upperRing i, 0 => [.upperRing i]
  | .upperRing i, 1 => [.northSpoke i,.northSpoke (i+1)]
  | .upperRing i, 2 => [.crossAligned i,.crossShifted i]
  | .upperRing i, 3 => [.upperRing (i-1),.upperRing (i-2),.upperRing (i+2),.upperRing (i+1)]
  | .upperRing i, _ => [.crossShifted (i-1),.southSpoke (i-1),.southSpoke (i+1),.crossAligned (i+1)]
  | .lowerRing i, 0 => [.lowerRing i]
  | .lowerRing i, 1 => [.southSpoke i,.southSpoke (i+1)]
  | .lowerRing i, 2 => [.crossShifted i,.crossAligned (i+1)]
  | .lowerRing i, 3 => [.crossAligned i,.northSpoke i,.northSpoke (i+2),.crossShifted (i+1)]
  | .lowerRing i, _ => [.lowerRing (i-1),.lowerRing (i-2),.lowerRing (i+2),.lowerRing (i+1)]
  | .crossAligned i, 0 => [.crossAligned i]
  | .crossAligned i, 1 => [.upperRing i,.crossShifted i]
  | .crossAligned i, 2 => [.crossShifted (i-1),.lowerRing (i-1)]
  | .crossAligned i, 3 => [.northSpoke i,.northSpoke (i+1),.crossAligned (i+1),.lowerRing i]
  | .crossAligned i, _ => [.upperRing (i-1),.crossShifted (i-2),.southSpoke (i-2),.southSpoke i]
  | .crossShifted i, 0 => [.crossShifted i]
  | .crossShifted i, 1 => [.upperRing i,.crossAligned i]
  | .crossShifted i, 2 => [.crossAligned (i+1),.lowerRing i]
  | .crossShifted i, 3 => [.northSpoke (i+1),.northSpoke i,.crossShifted (i-1),.lowerRing (i-1)]
  | .crossShifted i, _ => [.upperRing (i+1),.crossShifted (i+1),.southSpoke (i+1),.southSpoke i]

theorem localPaths : ∀ e i, follow (endpoints e).1 (detour e i) = some (endpoints e).2 ∧
    (detour e i).length ≤ 4 := by decide

theorem separatePaths : ∀ e i j, i ≠ j →
    (detour e i).all (fun a => !(detour e j).contains a) = true := by decide

def message (q : Flow) (v : Vertex) : List OrigEdge → FivePhase
  | [] => 0
  | a::l => if (endpoints a).1 = v then q a + message q (endpoints a).2 l
    else -q a + message q (endpoints a).1 l

theorem telescope (x : Board) (q : Flow) (l : List OrigEdge) (v w : Vertex)
    (h : follow v l = some w) (k : ∀ a ∈ l, q a = grad x a) :
    message q v l = x w - x v := by
  induction l generalizing v with
  | nil =>
    have e : v = w := Option.some.inj h
    rw [message,e,sub_self]
  | cons a l ih =>
    have t : ∀ j ∈ l, q j = grad x j := fun j hj => k j (List.mem_cons_of_mem _ hj)
    rw [follow] at h
    rw [message,k a (by simp)]
    by_cases hv : (endpoints a).1 = v
    · rw [if_pos hv] at h ⊢
      rw [ih _ h t,← hv]
      unfold grad DependentOriginationEtaV130.gradient
      abel
    · rw [if_neg hv] at h ⊢
      split at h
      · rename_i e
        rw [ih _ h t,← e]
        unfold grad DependentOriginationEtaV130.gradient
        abel
      · cases h

abbrev Votes := Fin 5 → FivePhase
def replies (q : Flow) (e : OrigEdge) : Votes :=
  fun i => message q (endpoints e).1 (detour e i)

def dissent (p : Votes) (a : FivePhase) := Finset.univ.filter (fun i => p i ≠ a)

def major (p : Votes) : FivePhase :=
  ∑ a ∈ Finset.univ.filter (fun a => (dissent p a).card ≤ 2), a

theorem majorLaw (p : Votes) (a : FivePhase) (h : (dissent p a).card ≤ 2) :
    major p = a := by
  have s : Finset.univ.filter (fun b => (dissent p b).card ≤ 2) = {a} := by
    ext b
    simp only [Finset.mem_filter,Finset.mem_univ,true_and,Finset.mem_singleton]
    constructor
    · intro k
      by_contra ne
      have all : (Finset.univ : Finset (Fin 5)) ⊆ dissent p a ∪ dissent p b := by
        intro i _
        by_cases t : p i = a
        · exact Finset.mem_union_right _ (Finset.mem_filter.mpr
            ⟨Finset.mem_univ _,fun e => ne (e.symm.trans t)⟩)
        · exact Finset.mem_union_left _ (Finset.mem_filter.mpr ⟨Finset.mem_univ _,t⟩)
      have w := (Finset.card_le_card all).trans (Finset.card_union_le _ _)
      rw [Finset.card_univ,Fintype.card_fin] at w
      omega
    · rintro rfl
      exact h
  unfold major
  rw [s,Finset.sum_singleton]

def decode (q : Flow) : Flow := fun e => major (replies q e)

theorem localRepair (q d : Flow) (hq : closedFlow q) (hd : sparse 2 d) :
    decode (q+d) = q := by
  obtain ⟨B,hB,h⟩ := hd
  funext e
  apply majorLaw
  let D := dissent (replies (q+d) e) (q e)
  have witness (i : ↥D) : ∃ a ∈ detour e i.val, a ∈ B := by
    by_contra! clean
    have k := (Finset.mem_filter.mp i.property).2
    apply k
    have t := telescope (integrate q 0) (q+d) _ _ _ (localPaths e i.val).1
      (fun a ha => by rw [grad,integrateExact _ _ hq,Pi.add_apply,h a (clean a ha),add_zero])
    exact t.trans (congrFun (integrateExact q 0 hq) e)
  choose a ha hb using witness
  let f : ↥D → ↥B := fun i => ⟨a i,hb i⟩
  have inj : Function.Injective f := by
    intro i j eq
    have k : a i = a j := congrArg Subtype.val eq
    apply Subtype.ext
    by_contra ne
    have z := List.all_eq_true.mp (separatePaths e i.val j.val ne) (a i) (ha i)
    rw [k] at z
    simp [ha j] at z
  have t := Fintype.card_le_of_injective f inj
  rw [Fintype.card_coe,Fintype.card_coe] at t
  exact t.trans hB

theorem uniqueOutput (q d : Flow) (hq : closedFlow q) (hd : sparse 2 d) :
    ∀ f, sparse 2 f → closedFlow (q+d-f) → q+d-decode (q+d) = f := by
  intro f hf h
  rw [localRepair q d hq hd,add_sub_cancel_left]
  exact (recoverTwo q d hq hd).unique ⟨hd,by rw [add_sub_cancel_right]; exact hq⟩ ⟨hf,h⟩

def faults (q : Flow) := Finset.univ.filter (fun e => q e ≠ 0)

def identified (A : ℕ → Prop) (d : Flow) :=
  ∀ f : Flow, A (faults f).card → (∀ t, residual d t = residual f t) → f = d

theorem classification (A : ℕ → Prop) (d : Flow) :
    identified A d ↔ ∀ x : Board, grad x ≠ 0 → ¬ A (faults (d - grad x)).card := by
  constructor
  · intro h x hx k
    have z := h (d-grad x) k ((ambiguityTest _ _).mpr ⟨x,sub_sub_cancel _ _⟩)
    apply hx
    calc
      grad x = d - (d-grad x) := (sub_sub_cancel _ _).symm
      _ = 0 := by rw [z,sub_self]
  · intro h f k same
    obtain ⟨x,hx⟩ := (ambiguityTest d f).mp same
    by_contra ne
    apply h x (by rw [← hx]; exact sub_ne_zero.mpr (Ne.symm ne))
    rw [← hx,sub_sub_cancel]
    exact k

def gained (d g : Flow) := faults (d-g) \ faults d
def lost (d g : Flow) := faults d \ faults (d-g)

theorem budget (d g : Flow) :
    (faults (d-g)).card + (lost d g).card = (faults d).card + (gained d g).card := by
  unfold lost gained
  have dj (U V : Finset OrigEdge) : Disjoint U (V \ U) := by
    exact Finset.disjoint_left.mpr (fun _ hu hv => (Finset.mem_sdiff.mp hv).2 hu)
  rw [← Finset.card_union_of_disjoint (dj _ _),
      ← Finset.card_union_of_disjoint (dj _ _)]
  have swap (U V : Finset OrigEdge) : U ∪ (V \ U) = V ∪ (U \ V) := by
    ext e
    by_cases a : e ∈ U <;> by_cases b : e ∈ V <;> simp [a,b]
  exact congrArg Finset.card (swap _ _)

theorem exactClass (d : Flow) :
    identified (fun n => n = (faults d).card) d ↔
    ∀ x : Board, grad x ≠ 0 → (gained d (grad x)).card ≠ (lost d (grad x)).card := by
  rw [classification]
  apply forall_congr'
  intro x
  have k := budget d (grad x)
  exact imp_congr_right fun _ => by omega

theorem boundedClass (d : Flow) (k : ℕ) :
    identified (fun n => n ≤ k) d ↔ ∀ x : Board, grad x ≠ 0 →
      k + (lost d (grad x)).card < (faults d).card + (gained d (grad x)).card := by
  rw [classification]
  apply forall_congr'
  intro x
  have t := budget d (grad x)
  exact imp_congr_right fun _ => by omega

def tripleA := firstTwo + spike (.northSpoke 2) 2
def tripleB := lastThree + spike (.northSpoke 2) 2

theorem exactThree : (faults tripleA).card = 3 ∧ (faults tripleB).card = 3 ∧
    tripleA ≠ tripleB ∧ (∀ t, residual tripleA t = residual tripleB t) := by
  refine ⟨by decide,by decide,?_,by decide⟩
  exact fun e => sharp.2.2.1 (add_right_cancel e)


theorem outputLaws (x P : Board) :
    grad (collective x P) = grad x ∧ mean (collective x P) = mean P := by
  rw [formula]
  constructor
  · funext e
    simp only [grad,DependentOriginationEtaV130.gradient,add_sub_add_right_eq_sub]
  · rw [show (fun v => x v + mean (P-x)) = (fun v => mean (P-x) + x v)
        from funext (fun _ => add_comm _ _),meanShift]
    unfold mean
    simp only [Pi.sub_apply,Finset.sum_sub_distrib,mul_sub,sub_add_cancel]

theorem sameOutput (x y P Q : Board) :
    collective x P = collective y Q ↔ grad x = grad y ∧ mean P = mean Q := by
  obtain ⟨a,b⟩ := outputLaws x P
  obtain ⟨c,d⟩ := outputLaws y Q
  constructor
  · intro h
    exact ⟨a.symm.trans ((congrArg grad h).trans c),b.symm.trans ((congrArg mean h).trans d)⟩
  · rintro ⟨e,k⟩
    exact (totalChoice x P).unique ⟨a,b⟩ ⟨c.trans e.symm,d.trans k.symm⟩

def settles {α : Type} (F : ℕ → α) := ∃ N, ∀ n ≥ N, F n = F N

theorem reconverge (x P : ℕ → Board) :
    settles (fun n => collective (x n) (P n)) ↔
    settles (fun n => grad (x n)) ∧ settles (fun n => mean (P n)) := by
  constructor
  · rintro ⟨N,h⟩
    exact ⟨⟨N,fun n k => ((sameOutput _ _ _ _).mp (h n k)).1⟩,
      ⟨N,fun n k => ((sameOutput _ _ _ _).mp (h n k)).2⟩⟩
  · rintro ⟨⟨A,h⟩,⟨B,k⟩⟩
    refine ⟨max A B,?_⟩
    intro n hn
    exact (sameOutput _ _ _ _).mpr
      ⟨(h n (by omega)).trans (h _ (le_max_left _ _)).symm,
       (k n (by omega)).trans (k _ (le_max_right _ _)).symm⟩

/-- Completed rounds use separate mailboxes. A new round may change every input. -/
theorem restart (x P : ℕ → Board) (T : ℕ → Vertex → ℕ → PartialBoard)
    (run : ∀ r u, causal (grad (x r)) (T r u)) (live : ∀ r u, fresh (T r u))
    (init : ∀ r u v, T r u 0 v = if v = u then some (P r u) else none) :
    ∃ wait : ℕ → ℕ, ∀ readAt : ℕ → ℕ, (∀ r, wait r ≤ readAt r) →
    (settles (fun r v => mean (fun u => (T r u (readAt r) v).getD 0)) ↔
      settles (fun r => grad (x r)) ∧ settles (fun r => mean (P r))) := by
  choose wait h using fun r => distributedMean (x r) (P r) (T r) (run r) (live r) (init r)
  refine ⟨wait,?_⟩
  intro readAt k
  have eq : (fun r v => mean (fun u => (T r u (readAt r) v).getD 0)) =
      (fun r => collective (x r) (P r)) := by
    funext r v
    exact (h r _ (k r) v).2
  rw [eq,reconverge]

/-- A bounded three-level stock and a relative phase. Excess control
is encoded as two successive control letters, never as a new equality. -/
abbrev Cell := FivePhase × Fin 3
abbrev Supply := Fin 4

def drive (s : Cell) : WuxingRelationWord :=
  if s.2 = 0 then (if s.1 = 0 then [] else [.insult])
  else if s.1 = 0 then [.generation]
  else if s.2 = 1 then [.control] else [.control,.control]

def demand (r : FivePhase) : ℕ := if r = 1 then 3 else 0

def stepCell (g : Supply) (s : Cell) : Cell :=
  (advance s.1 (drive s),
    ⟨min 2 (backlog 1 (demand s.1) g.val s.2.val),by omega⟩)

theorem interaction :
    (stepCell 1 (1,1)).2 ≠ (stepCell 1 (0,1)).2 ∧
    (stepCell 1 (1,0)).1 ≠ (stepCell 1 (1,1)).1 ∧
    (stepCell 1 (1,1)).1 ≠ (stepCell 1 (1,2)).1 := by decide

def orbit (g : Supply) (s : Cell) : ℕ → Cell
  | 0 => s
  | n+1 => stepCell g (orbit g s n)

theorem orbitAdd (g : Supply) (s : Cell) (n m : ℕ) :
    orbit g s (n+m) = orbit g (orbit g s n) m := by
  induction m with
  | zero => rfl
  | succ m ih => exact congrArg (stepCell g) ih

/-- Zero labels transients. Nonzero labels give the least return time. -/
def period (g : Supply) (s : Cell) : ℕ :=
  if g = 0 then (if s = (0,0) then 1 else 0)
  else if g = 1 then
    (if s = (0,0) ∨ s = (0,1) ∨ s = (1,2) then 3
    else if s = (3,0) ∨ s = (1,1) then 2 else 0)
  else if g = 2 then (if s = (0,1) ∨ s = (1,2) then 2 else 0)
  else if s = (0,2) ∨ s = (1,2) then 2 else 0

theorem basin : ∀ g s, 0 < period g (orbit g s 7) := by decide

theorem cycleTable : ∀ g s, 0 < period g s →
    period g s ≤ 3 ∧ period g (stepCell g s) = period g s ∧
    orbit g s (period g s) = s ∧
    (1 < period g s → orbit g s 1 ≠ s) ∧
    (2 < period g s → orbit g s 2 ≠ s) := by decide

theorem periodStable (g : Supply) (s : Cell) (n : ℕ) (h : 7 ≤ n) :
    period g (orbit g s n) = period g (orbit g s 7) := by
  induction n, h using Nat.le_induction with
  | base => rfl
  | succ n _ ih =>
    have k : 0 < period g (orbit g s n) := by rw [ih]; exact basin g s
    exact ((cycleTable g _ k).2.1).trans ih

theorem returnLaw (g : Supply) (s : Cell) (h : 0 < period g s) (n : ℕ) :
    orbit g s n = s ↔ period g s ∣ n := by
  obtain ⟨cap,_,back,one,two⟩ := cycleTable g s h
  rw [Nat.dvd_iff_mod_eq_zero]
  induction n using Nat.strong_induction_on with
  | h n ih =>
    by_cases k : n < period g s
    · rw [Nat.mod_eq_of_lt k]
      have options : n = 0 ∨ n = 1 ∨ n = 2 := by omega
      rcases options with rfl|rfl|rfl
      · exact iff_of_true rfl rfl
      · exact iff_of_false (one k) (by decide)
      · exact iff_of_false (two k) (by decide)
    · have e : orbit g s n = orbit g s (n-period g s) := by
        calc
          _ = orbit g s (period g s + (n-period g s)) := by rw [Nat.add_sub_of_le (by omega : period g s ≤ n)]
          _ = _ := by rw [orbitAdd,back]
      rw [e,ih _ (by omega : n-period g s < n),Nat.mod_eq_sub_mod (by omega : period g s ≤ n)]

theorem completeCycle (g : Supply) (s : Cell) :
    (∃ n : ℕ, 0 < n ∧ orbit g s n = s) ↔ 0 < period g s := by
  constructor
  · rintro ⟨n,hn,e⟩
    have k (m : ℕ) : orbit g s (m*n) = s := by
      induction m with
      | zero => simp [orbit]
      | succ m ih => rw [Nat.succ_mul,orbitAdd,ih,e]
    have t := periodStable g s (7*n) (by omega)
    rw [k] at t
    rw [t]
    exact basin g s
  · intro h
    exact ⟨_,h,(cycleTable g s h).2.2.1⟩


abbrev Clocks := Polygon → ℕ
abbrev Network := Polygon → Cell
abbrev Inflow := Polygon → Supply

def snapshot (G : Inflow) (X : Network) (c : Clocks) : Network :=
  fun f => orbit (G f) (X f) (c f)

def lengths (G : Inflow) (X : Network) : Clocks :=
  fun f => period (G f) (orbit (G f) (X f) 7)

theorem faces : Fintype.card Polygon = 32 ∧ Fintype.card Vertex = 12 ∧
    Fintype.card Triangle = 20 := by decide

theorem asyncReturn (G : Inflow) (X : Network) (a b : Clocks)
    (ready : ∀ f, 7 ≤ a f) (later : ∀ f, a f ≤ b f) :
    snapshot G X b = snapshot G X a ↔ ∀ f, lengths G X f ∣ b f - a f := by
  rw [funext_iff]
  apply forall_congr'
  intro f
  have t := periodStable (G f) (X f) (a f) (ready f)
  have k : 0 < period (G f) (orbit (G f) (X f) (a f)) := by
    rw [t]
    exact basin _ _
  have z := returnLaw _ _ k (b f - a f)
  rw [← orbitAdd,Nat.add_sub_of_le (later f),t] at z
  exact z

theorem syncReturn (G : Inflow) (X : Network) (n k : ℕ) (h : 7 ≤ n) :
    snapshot G X (fun _ => n+k) = snapshot G X (fun _ => n) ↔
    ((∃ f, lengths G X f = 2) → 2 ∣ k) ∧ ((∃ f, lengths G X f = 3) → 3 ∣ k) := by
  rw [asyncReturn G X _ _ (fun _ => h) (fun _ => Nat.le_add_right _ _)]
  simp only [Nat.add_sub_cancel_left]
  constructor
  · intro t
    constructor <;> rintro ⟨f,hf⟩ <;> rw [← hf] <;> exact t f
  · rintro ⟨a,b⟩ f
    have pos : 0 < lengths G X f := basin _ _
    have cap : lengths G X f ≤ 3 := (cycleTable _ _ pos).1
    have opts : lengths G X f = 1 ∨ lengths G X f = 2 ∨ lengths G X f = 3 := by omega
    rcases opts with e|e|e
    · rw [e]; exact one_dvd _
    · rw [e]; exact a ⟨f,e⟩
    · rw [e]; exact b ⟨f,e⟩

theorem mixedSix :
    ∃ G : Inflow, ∃ X : Network, ∀ n ≥ 7, ∀ k : ℕ,
      snapshot G X (fun _ => n+k) = snapshot G X (fun _ => n) ↔ 6 ∣ k := by
  let G : Inflow := fun _ => 1
  let X : Network := fun f => match f with
    | .pentagon _ => (0,0)
    | .hexagon _ => (3,0)
  refine ⟨G,X,?_⟩
  intro n hn k
  have p : ∃ f, lengths G X f = 3 := ⟨.pentagon .north,by unfold G X; decide⟩
  have q : ∃ f, lengths G X f = 2 := ⟨.hexagon (.top 0),by unfold G X; decide⟩
  rw [syncReturn _ _ _ _ hn]
  simp only [p,q,true_implies]
  omega

def fairClock (c : ℕ → Clocks) :=
  (∀ n f, c n f ≤ c (n+1) f ∧ c (n+1) f ≤ c n f + 1) ∧
  ∀ f N, ∃ n, N ≤ c n f

theorem readyTime (c : ℕ → Clocks) (h : fairClock c) :
    ∃ n, ∀ m ≥ n, ∀ f, 7 ≤ c m f := by
  choose t ht using fun f => h.2 f 7
  refine ⟨Finset.univ.sup t,?_⟩
  intro m hm f
  have k : t f ≤ m := le_trans (Finset.le_sup (f := t) (Finset.mem_univ f)) hm
  exact (ht f).trans ((monotone_nat_of_le_succ (fun n => (h.1 n f).1)) k)

theorem asyncPeriod (G : Inflow) (X : Network) (c : ℕ → Clocks) (fairness : fairClock c)
    (k : ℕ) :
    (∃ N, ∀ n ≥ N, snapshot G X (c (n+k)) = snapshot G X (c n)) ↔
    ∃ N, ∀ n ≥ N, ∀ f, lengths G X f ∣ c (n+k) f - c n f := by
  obtain ⟨t,ht⟩ := readyTime c fairness
  have law (n : ℕ) (hn : t ≤ n) := asyncReturn G X (c n) (c (n+k)) (ht n hn)
    (fun f => (monotone_nat_of_le_succ (fun j => (fairness.1 j f).1)) (Nat.le_add_right n k))
  constructor
  · rintro ⟨N,h⟩
    exact ⟨max t N,fun n hn => (law n (by omega)).mp (h n (by omega))⟩
  · rintro ⟨N,h⟩
    exact ⟨max t N,fun n hn => (law n (by omega)).mpr (h n (by omega))⟩

/-- A pentagon may process only as many rounds as all five neighbouring
hexagons have reported. This supplies an incidence-aware schedule. -/
def gated (a : Triangle → ℕ) : Clocks
  | .hexagon t => a t
  | .pentagon v => min (a (cornerTriangle v .s0)) (min (a (cornerTriangle v .s1))
    (min (a (cornerTriangle v .s2)) (min (a (cornerTriangle v .s3)) (a (cornerTriangle v .s4)))))

theorem gateLaw (a : Triangle → ℕ) (v : Vertex) (n : ℕ) :
    n ≤ gated a (.pentagon v) ↔ ∀ s : Slot, n ≤ gated a (.hexagon (cornerTriangle v s)) := by
  simp only [gated,le_min_iff]
  constructor
  · rintro ⟨h0,h1,h2,h3,h4⟩ s
    cases s <;> assumption
  · intro h
    exact ⟨h _,h _,h _,h _,h _⟩

theorem gateFair (a : ℕ → Triangle → ℕ)
    (step : ∀ n t, a n t ≤ a (n+1) t ∧ a (n+1) t ≤ a n t + 1)
    (live : ∀ t N, ∃ n, N ≤ a n t) : fairClock (fun n => gated (a n)) := by
  constructor
  · intro n f
    cases f with
    | hexagon t => exact step n t
    | pentagon v =>
      constructor
      · apply (gateLaw _ _ _).mpr
        intro s
        exact ((gateLaw (a n) v _).mp le_rfl s).trans (step n _).1
      · apply Nat.sub_le_iff_le_add.mp
        apply (gateLaw _ _ _).mpr
        intro s
        have h := (gateLaw (a (n+1)) v _).mp le_rfl s
        exact Nat.sub_le_iff_le_add.mpr (h.trans (step n _).2)
  · intro f N
    choose t ht using fun u => live u N
    let m := Finset.univ.sup t
    have all (u : Triangle) : N ≤ a m u := by
      have k : t u ≤ m := Finset.le_sup (f := t) (Finset.mem_univ u)
      exact (ht u).trans ((monotone_nat_of_le_succ (fun j => (step j u).1)) k)
    refine ⟨m,?_⟩
    cases f with
    | hexagon u => exact all u
    | pentagon v => exact (gateLaw _ _ _).mpr (fun _ => all _)

theorem irregular (G : Inflow) (X : Network) (c : ℕ → Clocks) (h : fairClock c)
    (f : Polygon) (moving : 1 < lengths G X f)
    (gaps : ∀ k : ℕ, 0 < k → ∀ N : ℕ, ∃ n ≥ N, c (n+k) f = c n f + 1) :
    ¬ ∃ k : ℕ, 0 < k ∧ ∃ N, ∀ n ≥ N, snapshot G X (c (n+k)) = snapshot G X (c n) := by
  rintro ⟨k,hk,p⟩
  obtain ⟨N,t⟩ := (asyncPeriod G X c h k).mp p
  obtain ⟨n,hn,e⟩ := gaps k hk N
  have z := t n hn f
  rw [e,Nat.add_sub_cancel_left] at z
  exact (not_le.mpr moving) (Nat.le_of_dvd (by decide : 0 < 1) z)

def archive (g : Supply) (s : Cell) : ℕ → List WuxingRelationWord
  | 0 => []
  | n+1 => archive g s n ++ [drive (orbit g s n)]

theorem archiveLength (g : Supply) (s : Cell) (n : ℕ) : (archive g s n).length = n := by
  induction n with
  | zero => rfl
  | succ n ih => rw [archive,List.length_append,ih]; rfl

theorem archiveEquality (G : Inflow) (X : Network) (a b : Clocks) :
    (fun f => archive (G f) (X f) (a f)) = (fun f => archive (G f) (X f) (b f)) ↔ a = b := by
  constructor
  · intro h
    funext f
    exact (archiveLength _ _ _).symm.trans
      ((congrArg List.length (congrFun h f)).trans (archiveLength _ _ _))
  · rintro rfl
    rfl

end
#print axioms detour
#print axioms localPaths
#print axioms separatePaths
#print axioms message
#print axioms telescope
#print axioms Votes
#print axioms replies
#print axioms dissent
#print axioms major
#print axioms majorLaw
#print axioms decode
#print axioms localRepair
#print axioms uniqueOutput
#print axioms faults
#print axioms identified
#print axioms classification
#print axioms gained
#print axioms lost
#print axioms budget
#print axioms exactClass
#print axioms boundedClass
#print axioms tripleA
#print axioms tripleB
#print axioms exactThree
#print axioms outputLaws
#print axioms sameOutput
#print axioms settles
#print axioms reconverge
#print axioms restart
#print axioms Cell
#print axioms Supply
#print axioms drive
#print axioms demand
#print axioms stepCell
#print axioms interaction
#print axioms orbit
#print axioms orbitAdd
#print axioms period
#print axioms basin
#print axioms cycleTable
#print axioms periodStable
#print axioms returnLaw
#print axioms completeCycle
#print axioms Clocks
#print axioms Network
#print axioms Inflow
#print axioms snapshot
#print axioms lengths
#print axioms faces
#print axioms asyncReturn
#print axioms syncReturn
#print axioms mixedSix
#print axioms fairClock
#print axioms readyTime
#print axioms asyncPeriod
#print axioms gated
#print axioms gateLaw
#print axioms gateFair
#print axioms irregular
#print axioms archive
#print axioms archiveLength
#print axioms archiveEquality
end KUOS.Architecture.DependentOriginationEtaV133
