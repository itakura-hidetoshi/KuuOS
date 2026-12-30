import Terminal19
import Depth16

/-! Finite tests chosen before the codebook. Copyright Hidetoshi Itakura. -/
open R85DA R85DB R85DC R85DD R85DE R85DF R85DG R85DH DHScale Close16
namespace Window20
set_option autoImplicit false
set_option maxHeartbeats 3000000
noncomputable section
abbrev runH (u : Hist) := u.foldl (step gate) root
abbrev answer (u : Hist) := obs (step gate) gate (runH u)

theorem simultaneous (precision : ℕ → ℕ) : ∀ d, Depth16.Exact (precision d) d :=
  (Depth16.prescribed precision).mp Terminal19.original.1

theorem exactWindow (i d : ℕ) :
    ∃ u v : Hist, close i (runH u) (runH v) ∧
      (∀ q : Query, q.length < d → answer u q = answer v q) ∧
      ∃ q : Query, q.length = d ∧ answer u q ≠ answer v q := by
  obtain ⟨x,y,⟨u,hu⟩,⟨v,hv⟩,_,_,c,w,e,s⟩ := simultaneous (fun _ => i) d
  subst x
  subst y
  obtain ⟨a,b⟩ := (safeIff (step gate) gate _ _ w).mp s
  exact ⟨u,v,c,fun q h => a q (by omega),w,e,b⟩

theorem trees (n : ℕ) :
    ∃ t : R85DD.Tree State, Certified (obs (step gate) gate) (Here (step gate) root) t ∧
      leaves t = n+1 :=
  buildTree (step gate) gate _ Terminal19.original.2 n

def Breaks (hs qs : List Query) (n : ℕ) : Prop :=
  ∀ (A : Type) (xs : List A) (decode : A → Query → Bool), xs.length ≤ n →
    ∃ u ∈ hs, ∀ a ∈ xs, ∃ q ∈ qs, decode a q ≠ answer u q

theorem extractTests (t : R85DD.Tree State) (P : State → Prop)
    (ok : Certified (obs (step gate) gate) P t)
    (reach : ∀ x, P x → Here (step gate) root x) :
    ∃ hs qs : List Query, hs.length = leaves t ∧ qs.length + 1 = leaves t ∧
      (∀ u ∈ hs, P (runH u)) ∧
      ∀ (A : Type) (xs : List A) (decode : A → Query → Bool), xs.length < leaves t →
        ∃ u ∈ hs, ∀ a ∈ xs, ∃ q ∈ qs, decode a q ≠ answer u q := by
  induction t generalizing P with
  | leaf x =>
    obtain ⟨u,e⟩ := reach x ok
    subst x
    refine ⟨[u],[],rfl,rfl,?_,?_⟩
    · intro v h
      obtain rfl := List.mem_singleton.mp h
      exact ok
    · intro A xs decode h
      refine ⟨u,by simp,?_⟩
      cases xs with
      | nil => simp
      | cons => simp [leaves] at h
  | fork q l r il ir =>
    rw [Certified] at ok
    obtain ⟨hl,ql,el,fl,pl,bl⟩ := il _ ok.1 (fun x hx => reach x hx.1)
    obtain ⟨hr,qr,er,fr,pr,br⟩ := ir _ ok.2 (fun x hx => reach x hx.1)
    refine ⟨hl ++ hr,q :: (ql ++ qr),by simp [leaves,el,er],?_,?_,?_⟩
    · simp only [List.length_cons,List.length_append,leaves]
      omega
    · intro u h
      rcases List.mem_append.mp h with m|m
      · exact (pl u m).1
      · exact (pr u m).1
    intro A xs decode h
    let p := fun a => decode a q
    have count := partitionLength xs p
    rw [leaves] at h
    by_cases small : (xs.filter (fun a => !(p a))).length < leaves l
    · obtain ⟨u,m,b⟩ := bl A _ decode small
      refine ⟨u,List.mem_append.mpr (.inl m),?_⟩
      intro a ha
      by_cases eq : decode a q = answer u q
      · have z : decode a q = false := eq.trans (pl u m).2
        obtain ⟨w,k,d⟩ := b a (List.mem_filter.mpr ⟨ha,by simp [p,z]⟩)
        exact ⟨w,List.mem_cons.mpr (.inr (List.mem_append.mpr (.inl k))),d⟩
      · exact ⟨q,by simp,eq⟩
    · have low : (xs.filter p).length < leaves r := by omega
      obtain ⟨u,m,b⟩ := br A _ decode low
      refine ⟨u,List.mem_append.mpr (.inr m),?_⟩
      intro a ha
      by_cases eq : decode a q = answer u q
      · have z : decode a q = true := eq.trans (pr u m).2
        obtain ⟨w,k,d⟩ := b a (List.mem_filter.mpr ⟨ha,z⟩)
        exact ⟨w,List.mem_cons.mpr (.inr (List.mem_append.mpr (.inr k))),d⟩
      · exact ⟨q,by simp,eq⟩

theorem universal (n : ℕ) :
    ∃ hs qs : List Query, hs.length = n+1 ∧ qs.length = n ∧ Breaks hs qs n := by
  obtain ⟨t,k,e⟩ := trees n
  obtain ⟨hs,qs,a,b,_,f⟩ := extractTests t _ k (fun _ h => h)
  exact ⟨hs,qs,a.trans e,by omega,fun A xs decode h => f A xs decode (by omega)⟩

theorem bits (b : ℕ) :
    ∃ hs qs : List Query, hs.length = 2^b+1 ∧ qs.length = 2^b ∧ Breaks hs qs (2^b) :=
  universal (2^b)

theorem bounded (n : ℕ) :
    ∃ H Q : ℕ, ∀ (A : Type) (xs : List A) (decode : A → Query → Bool), xs.length ≤ n →
      ∃ u : Hist, u.length ≤ H ∧ ∀ a ∈ xs, ∃ q : Query, q.length ≤ Q ∧ decode a q ≠ answer u q := by
  have bound (ws : List Query) : ∃ k : ℕ, ∀ w ∈ ws, w.length ≤ k := by
    induction ws with
    | nil => exact ⟨0,by simp⟩
    | cons x xs ih =>
      obtain ⟨k,h⟩ := ih
      refine ⟨x.length + k,?_⟩
      intro w m
      rcases List.mem_cons.mp m with rfl|t
      · omega
      · have := h w t
        omega
  obtain ⟨hs,qs,_,_,f⟩ := universal n
  obtain ⟨H,l⟩ := bound hs
  obtain ⟨Q,r⟩ := bound qs
  refine ⟨H,Q,?_⟩
  intro A xs decode h
  obtain ⟨u,m,b⟩ := f A xs decode h
  refine ⟨u,l u m,?_⟩
  intro a ha
  obtain ⟨q,t,d⟩ := b a ha
  exact ⟨q,r q t,d⟩

theorem escape {A : Type} (xs : List A) (encode : Hist → A)
    (decode : A → Query → Bool) (exactAll : ∀ u q, decode (encode u) q = answer u q) :
    ∃ u, encode u ∉ xs := by
  obtain ⟨hs,qs,_,_,f⟩ := universal xs.length
  obtain ⟨u,_,b⟩ := f A xs decode le_rfl
  refine ⟨u,fun h => ?_⟩
  obtain ⟨q,_,d⟩ := b _ h
  exact d (exactAll u q)

theorem forget {A : Type} (encode : Hist → A) (decode : A → Query → Bool)
    (u v : Hist) (q : Query) (same : encode u = encode v) (diff : answer u q ≠ answer v q) :
    decode (encode u) q ≠ answer u q ∨ decode (encode v) q ≠ answer v q := by
  by_cases h : decode (encode u) q = answer u q
  · exact Or.inr (fun k => diff (h.symm.trans ((congrArg (fun a => decode a q) same).trans k)))
  · exact Or.inl h

def Compatible (localRow : List Query → Query → Bool) : Prop :=
  ∀ S T : List Query, (∀ q ∈ S, q ∈ T) → ∀ q ∈ S, localRow S q = localRow T q

theorem glue (localRow : List Query → Query → Bool) (h : Compatible localRow) :
    ∃! f : Query → Bool, ∀ S : List Query, ∀ q ∈ S, f q = localRow S q := by
  refine ⟨fun q => localRow [q] q,?_,?_⟩
  · intro S q m
    exact h [q] S (fun w hw => (List.mem_singleton.mp hw).symm ▸ m) q (by simp)
  · intro f hf
    exact funext (fun q => hf [q] q (by simp))

theorem realize (localRow : List Query → Query → Bool) (h : Compatible localRow) :
    (∃ u, ∀ S : List Query, ∀ q ∈ S, answer u q = localRow S q) ↔
    ∃ u, ∀ q, answer u q = localRow [q] q := by
  constructor
  · rintro ⟨u,hu⟩
    exact ⟨u,fun q => hu [q] q (by simp)⟩
  · rintro ⟨u,hu⟩
    refine ⟨u,?_⟩
    intro S q m
    exact (hu q).trans (h [q] S (fun w hw => (List.mem_singleton.mp hw).symm ▸ m) q (by simp))

end
#print axioms simultaneous
#print axioms exactWindow
#print axioms trees
#print axioms extractTests
#print axioms universal
#print axioms bits
#print axioms bounded
#print axioms escape
#print axioms forget
#print axioms glue
#print axioms realize
end Window20

open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``Window20.simultaneous, ``Window20.exactWindow, ``Window20.trees, ``Window20.extractTests, ``Window20.universal, ``Window20.bits, ``Window20.bounded, ``Window20.escape, ``Window20.forget, ``Window20.glue, ``Window20.realize]
  let mut hits : Array String := #[]
  let mut rows : Array String := #[]
  while !todo.isEmpty do
    let n := todo.back!
    todo := todo.pop
    if seen.contains n then continue
    seen := seen.insert n
    let some ci := env.find? n | throwError "missing constant {n}"
    let m := match env.getModuleIdxFor? n with
      | some idx => env.header.moduleNames[idx.toNat]!.toString
      | none => "local"
    let label := m ++ " " ++ n.toString
    rows := rows.push label
    if label.contains "GrayGrade" || label.contains "GradedThreeCell" ||
        m.contains "DependentOriginationGray" || label.contains "sorryAx" then
      hits := hits.push label
    todo := todo ++ ci.type.getUsedConstants
    if let some v := ci.value? (allowOpaque := true) then
      todo := todo ++ v.getUsedConstants
    match ci with
    | .inductInfo i => todo := todo ++ i.ctors.toArray
    | _ => pure ()
  Lean.Elab.Command.liftIO do
    IO.FS.writeFile "dcg-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"

