import Close16

/-! Simultaneous arbitrary precision and *exact* least depth.
The equivalence is not used as an independent proof of either side.
Copyright Hidetoshi Itakura. -/
open R85DA R85DB R85DC R85DD R85DE R85DF R85DG R85DH DHScale Close16
namespace Depth16
set_option autoImplicit false
set_option maxHeartbeats 3000000
noncomputable abbrev F := step gate
abbrev P := Here F root
def Exact (i d : ℕ) :=
  ∃ x y : State, P x ∧ P y ∧ x.a ≠ x.c ∧ y.a ≠ y.c ∧ close i x y ∧
    ∃ w : Query, w.length = d ∧ Safe F gate x y w

theorem force (x : State) (h : x.k = 3) : gate x = true := by simp [gate,h]

theorem colorNet {B : Type} [Fintype B] (f : State → B) :
    Net F root (fun x y => f x = f y) := by
  classical
  have aux (l : List B) :
      ∃ xs : List State, ∀ x, P x → f x ∈ l → ∃ y ∈ xs, P y ∧ f x = f y := by
    induction l with
    | nil => exact ⟨[],by simp⟩
    | cons c cs ih =>
      obtain ⟨xs,r⟩ := ih
      by_cases h : ∃ y, P y ∧ f y = c
      · obtain ⟨y,p,e⟩ := h
        refine ⟨y::xs,?_⟩
        intro x q k
        rcases List.mem_cons.mp k with a|a
        · exact ⟨y,List.mem_cons_self,p,a.trans e.symm⟩
        obtain ⟨z,t,m,g⟩ := r x q a
        exact ⟨z,List.mem_cons_of_mem _ t,m,g⟩
      refine ⟨xs,?_⟩
      intro x q k
      exact r x q ((List.mem_cons.mp k).resolve_left (fun e => h ⟨x,q,e⟩))
  obtain ⟨xs,h⟩ := aux Finset.univ.toList
  exact ⟨xs,fun x p => h x p (by simp)⟩

theorem joint (i d : ℕ) :
    Net F root (fun x y => close i x y ∧
      ∀ w : Query, w.length ≤ d → obs F gate x w = obs F gate y w) := by
  classical
  let l := (probes d).toFinset
  let B := Fin (24*i+1)
  let cut := fun n => (⟨n % (24*i+1),Nat.mod_lt _ (by omega)⟩ : B)
  let f : State → Fin 4 × B × B × B × (↥l → Bool) :=
    fun x => (⟨x.k%4,by omega⟩,cut (bin i x.a (mass x)),cut (bin i x.b (mass x)),
      cut (bin i x.c (mass x)),fun w => obs F gate x w.val)
  have recover (x : State) (g : good x) :
      ((f x).1.val,(f x).2.1.val,(f x).2.2.1.val,(f x).2.2.2.1.val) = DHScale.code i x := by
    simp only [f,cut,DHScale.code,Nat.mod_eq_of_lt (show x.k < 4 from Nat.lt_succ_of_le g.2.2.2.2),
      Nat.mod_eq_of_lt (upper i x.a _ g.1 (by unfold mass; omega)),
      Nat.mod_eq_of_lt (upper i x.b _ g.1 (by unfold mass; omega)),
      Nat.mod_eq_of_lt (upper i x.c _ g.1 (by unfold mass; omega))]
  obtain ⟨xs,c⟩ := colorNet f
  refine ⟨xs,?_⟩
  intro x p
  obtain ⟨y,u,q,e⟩ := c x p
  have g := goodReach gate force x p
  have k := goodReach gate force y q
  have t : DHScale.code i x = DHScale.code i y := by rw [← recover x g,← recover y k,e]
  refine ⟨y,u,q,⟨congrArg Prod.fst t,mass y,mass x,k.1,g.1,
    same i x y g k t,same i y x k g t.symm⟩,?_⟩
  intro w m
  let v : ↥l := ⟨w,List.mem_toFinset.mpr (includes d w m)⟩
  exact congrArg (fun z => z.2.2.2.2 v) e

theorem least (x y : State) (h : ∃ w : Query, obs F gate x w ≠ obs F gate y w) :
    ∃ w : Query, Safe F gate x y w := by
  classical
  let R := fun n => ∃ w : Query, w.length = n ∧ obs F gate x w ≠ obs F gate y w
  have k : ∃ n, R n := by obtain ⟨w,e⟩ := h; exact ⟨_,w,rfl,e⟩
  obtain ⟨w,l,e⟩ := Nat.find_spec k
  refine ⟨w,(safeIff F gate x y w).mpr ⟨?_,e⟩⟩
  intro v m
  by_contra a
  exact Nat.find_min k (l ▸ m : v.length < Nat.find k) ⟨v,rfl,a⟩

def age (n : ℕ) (x : State) := Residue15.level x ∨ n ≤ x.k

theorem nextAge (x : State) (p : P x) (n : ℕ) (h : age n x) (b : Bool) :
    age (n+1) (F x b) := by
  cases e : gate x with
  | true =>
    left
    rw [F,step,e]
    exact Residue15.active x b (Residue15.reachable gate x p).1
  | false =>
    rw [F,step,e]
    simp only [Bool.false_eq_true,↓reduceIte]
    rcases h with l|l
    · exact Or.inl (Residue15.silent x l)
    exact Or.inr (Nat.succ_le_succ l)

theorem asymmetric (n : ℕ) (x : State) (p : P x) (a : age n x) (k : 4 ≤ n) :
    x.a ≠ x.c := by
  have h := (goodReach gate force x p).2.2.2.2
  exact Residue15.different x (a.resolve_right (by omega))

theorem peel (i d : ℕ) (w : Query) (x y : State) (p : P x) (q : P y)
    (c : close i x y) (s : Safe F gate x y w) (n : ℕ) (a : age n x) (b : age n y)
    (m : d ≤ w.length) (k : d+4 ≤ n+w.length) : Exact i d := by
  induction w generalizing x y n with
  | nil =>
    simp only [List.length_nil] at m k
    exact ⟨x,y,p,q,asymmetric n x p a (by omega),asymmetric n y q b (by omega),
      c,[],by simp; omega,s⟩
  | cons j w ih =>
    by_cases l : (j::w).length = d
    · exact ⟨x,y,p,q,asymmetric n x p a (by omega),asymmetric n y q b (by omega),c,j::w,l,s⟩
    obtain ⟨u,v⟩ := (safeIff F gate _ _ _).mp s
    have e : gate x = gate y := u [] (by simp)
    have g : Safe F gate (F x j) (F y j) w :=
      (safeIff F gate _ _ _).mpr ⟨fun t z => u (j::t) (by simpa using z),v⟩
    simp only [List.length_cons] at l m k
    exact ih _ _ (reachStep F root x p j) (reachStep F root y q j) (stable gate i x y c e j)
      g (n+1) (nextAge x p n a j) (nextAge y q n b j) (by omega) (by omega)

theorem exactNear (h : live F gate root []) (i d : ℕ) : Exact i d := by
  obtain ⟨x,y,p,q,⟨c,r⟩,t⟩ := nearWitness F gate root h _ (joint i (d+3))
  obtain ⟨w,s⟩ := least x y t
  have l : ¬ w.length ≤ d+3 := fun m => ((safeIff F gate _ _ _).mp s).2 (r w m)
  exact peel i d w x y p q c s 0 (Or.inr (Nat.zero_le _)) (Or.inr (Nat.zero_le _))
    (by omega) (by omega)

theorem prescribed (precision : ℕ → ℕ) :
    live F gate root [] ↔ ∀ d, Exact (precision d) d := by
  refine ⟨fun h d => exactNear h _ _,?_⟩
  intro h
  apply (liveRoot F gate root).mpr
  intro d
  obtain ⟨x,y,⟨u,rfl⟩,⟨v,rfl⟩,_,_,_,w,l,s⟩ := h d
  exact ⟨u,v,w,l,s⟩

theorem obstruction :
    finiteResponses F gate P ↔ ∃ i d, ¬ Exact i d := by
  constructor
  · intro f
    by_contra h
    exact (nonfinite F gate root).mp ((prescribed id).mpr
      (fun d => Classical.byContradiction (fun k => h ⟨_,d,k⟩))) f
  rintro ⟨i,d,h⟩
  exact Classical.byContradiction (fun k => h (exactNear ((nonfinite F gate root).mpr k) i d))
end Depth16
#print axioms Depth16.force
#print axioms Depth16.colorNet
#print axioms Depth16.joint
#print axioms Depth16.least
#print axioms Depth16.nextAge
#print axioms Depth16.asymmetric
#print axioms Depth16.peel
#print axioms Depth16.exactNear
#print axioms Depth16.prescribed
#print axioms Depth16.obstruction
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``Depth16.force, ``Depth16.colorNet, ``Depth16.joint, ``Depth16.least, ``Depth16.nextAge, ``Depth16.asymmetric, ``Depth16.peel, ``Depth16.exactNear, ``Depth16.prescribed, ``Depth16.obstruction]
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
