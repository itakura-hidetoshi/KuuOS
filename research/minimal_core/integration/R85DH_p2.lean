import DHBarrier
open R85DA R85DB R85DC R85DD R85DE R85DF R85DG R85DH
namespace DHScale
structure State where
  a : Nat
  b : Nat
  c : Nat
  k : Nat
def root : State := ⟨1,1,1,0⟩
def mass (x : State) := x.a+x.b+x.c
def good (x : State) := 0 < mass x ∧ mass x ≤ 24*x.a ∧ mass x ≤ 24*x.b ∧ mass x ≤ 24*x.c ∧ x.k ≤ 3
def update (a b c k : Nat) : State :=
  let m := a+b+c
  ⟨21*a+m,21*b+m,21*c+m,k⟩
def step (out : State → Bool) (x : State) (bit : Bool) :=
  if out x then
    if bit then update x.a (2*x.b) (3*x.c) 0
    else update (3*x.a) (2*x.b) x.c 0
  else update x.a x.b x.c (x.k+1)
variable (out : State → Bool)
theorem goodReach (force : ∀ x : State, x.k = 3 → out x = true)
    (x : State) (p : Here (step out) root x) : good x := by
  obtain ⟨w,rfl⟩ := p
  suffices h : ∀ y, good y → good (w.foldl (step out) y) from h root (by unfold good mass root; simp)
  induction w with
  | nil => exact fun _ a => a
  | cons b w ih =>
    intro y g
    apply ih
    have t := force y
    unfold step
    unfold good mass at g
    split
    · split <;> simp only [good,mass,update] <;> omega
    · rename_i off
      have ne : y.k ≠ 3 := fun h => off (t h)
      simp only [good,mass,update]
      omega

def below (u v : Nat) (x y : State) :=
  u*x.a ≤ v*y.a ∧ u*x.b ≤ v*y.b ∧ u*x.c ≤ v*y.c
theorem monotone (u v : Nat) (x y : State) (h : below u v x y)
    (e : out x = out y) (b : Bool) :
    below u v (step out x b) (step out y b) := by
  unfold below at *
  unfold step
  rw [e]
  cases out y <;> cases b <;>
    simp [update,Nat.mul_add,Nat.mul_left_comm u 21,Nat.mul_left_comm v 21,
      Nat.mul_left_comm u 2,Nat.mul_left_comm v 2,Nat.mul_left_comm u 3,Nat.mul_left_comm v 3] <;> omega
def close (n : Nat) (x y : State) :=
  x.k = y.k ∧ ∃ s t : Nat, 0 < s ∧ 0 < t ∧
    below (n*s) ((n+1)*t) x y ∧ below (n*t) ((n+1)*s) y x
theorem stable (n : Nat) (x y : State) (h : close n x y)
    (e : out x = out y) (b : Bool) : close n (step out x b) (step out y b) := by
  obtain ⟨k,s,t,p,q,f,g⟩ := h
  refine ⟨?_,s,t,p,q,monotone out _ _ _ _ f e b,monotone out _ _ _ _ g e.symm b⟩
  unfold step
  rw [e]
  
  cases out y <;> cases b <;> simp [update,k]

def bin (n a m : Nat) := 24*n*a/m
theorem upper (n a m : Nat) (p : 0 < m) (h : a ≤ m) : bin n a m < 24*n+1 := by
  apply (Nat.div_lt_iff_lt_mul p).mpr
  rw [Nat.add_mul,Nat.one_mul]
  have := Nat.mul_le_mul_left (24*n) h
  omega
theorem ratio (n a b m l : Nat) (p : 0 < m) (q : 0 < l) (g : l ≤ 24*b)
    (e : bin n a m = bin n b l) : n*l*a ≤ (n+1)*m*b := by
  have f : 24*n*a < (bin n b l+1)*m := (Nat.div_lt_iff_lt_mul p).mp (by change bin n a m < _; omega)
  have t := Nat.div_mul_le_self (24*n*b) l
  change bin n b l*l ≤ _ at t
  have z := Nat.mul_lt_mul_of_pos_right f q
  rw [Nat.mul_right_comm (bin n b l+1) m l,Nat.add_mul,Nat.one_mul] at z
  have j := Nat.mul_le_mul_right m (Nat.add_le_add t g)
  have d := Nat.lt_of_lt_of_le z j
  have r : 24*n*a*l = 24*(n*l*a) := by simp only [Nat.mul_assoc,Nat.mul_comm a l]
  have s : (24*n*b+24*b)*m = 24*((n+1)*m*b) := by
    simp only [Nat.add_mul,Nat.one_mul,Nat.mul_add,Nat.mul_assoc,Nat.mul_comm b m]
  rw [r,s] at d
  omega

def code (n : Nat) (x : State) :=
  (x.k,bin n x.a (mass x),bin n x.b (mass x),bin n x.c (mass x))
theorem same (n : Nat) (x y : State) (p : good x) (q : good y)
    (e : code n x = code n y) : below (n*mass y) ((n+1)*mass x) x y := by
  simp only [code,Prod.mk.injEq] at e
  exact ⟨ratio n _ _ _ _ p.1 q.1 q.2.1 e.2.1,
    ratio n _ _ _ _ p.1 q.1 q.2.2.1 e.2.2.1,
    ratio n _ _ _ _ p.1 q.1 q.2.2.2.1 e.2.2.2⟩

theorem net (force : ∀ x : State, x.k = 3 → out x = true) (n : Nat) :
    Net (step out) root (close n) := by
  let P := Here (step out) root
  have aux (cs : List (Nat × Nat × Nat × Nat)) :
      ∃ xs : List State, ∀ x, P x → code n x ∈ cs → ∃ y ∈ xs, P y ∧ code n x = code n y := by
    induction cs with
    | nil => exact ⟨[],fun _ _ h => by simp at h⟩
    | cons c cs ih =>
      obtain ⟨xs,h⟩ := ih
      by_cases k : ∃ y, P y ∧ code n y = c
      · obtain ⟨y,p,e⟩ := k
        refine ⟨y::xs,?_⟩
        intro x g b
        rcases List.mem_cons.mp b with t|t
        · exact ⟨y,List.mem_cons_self,p,t.trans e.symm⟩
        obtain ⟨z,a,r,s⟩ := h x g t
        exact ⟨z,List.mem_cons_of_mem _ a,r,s⟩
      · refine ⟨xs,?_⟩
        intro x g b
        exact h x g ((List.mem_cons.mp b).resolve_left (fun t => k ⟨x,g,t⟩))
  let l := List.range (24*n+1)
  obtain ⟨xs,h⟩ := aux ((List.range 4).flatMap fun k => l.flatMap fun a =>
    l.flatMap fun b => l.map fun c => (k,a,b,c))
  refine ⟨xs,?_⟩
  intro x p
  have g := goodReach out force x p
  have m : x.k < 4 := Nat.lt_succ_of_le g.2.2.2.2
  obtain ⟨y,r,q,e⟩ := h x p (List.mem_flatMap.mpr ⟨x.k,List.mem_range.mpr m,
    List.mem_flatMap.mpr ⟨_,List.mem_range.mpr (upper n x.a _ g.1 (by unfold mass;omega)),
    List.mem_flatMap.mpr ⟨_,List.mem_range.mpr (upper n x.b _ g.1 (by unfold mass;omega)),
    List.mem_map.mpr ⟨_,List.mem_range.mpr (upper n x.c _ g.1 (by unfold mass;omega)),rfl⟩⟩⟩⟩)
  have f := goodReach out force y q
  exact ⟨y,r,q,congrArg Prod.fst e,mass y,mass x,f.1,g.1,same n x y g f e,same n y x f g e.symm⟩

theorem nearGate (force : ∀ x : State, x.k = 3 → out x = true)
    (skip : ∀ x : State, x.k ≠ 0 → out x = decide (x.k = 3))
    (h : live (step out) out root []) (n : Nat) :
    ∃ x y, Here (step out) root x ∧ Here (step out) root y ∧ close n x y ∧
      x.k = 0 ∧ y.k = 0 ∧ out x ≠ out y := by
  obtain ⟨x,y,p,q,r,d⟩ := crossing (step out) out root h _ (net out force n) (stable out n)
  have k := r.1
  have z : x.k = 0 := by
    apply Classical.byContradiction
    intro u
    apply d
    rw [skip x u,skip y (by omega),k]
  exact ⟨x,y,p,q,r,z,k.symm.trans z,d⟩
#print axioms goodReach
#print axioms monotone
#print axioms stable
#print axioms upper
#print axioms ratio
#print axioms same
#print axioms net
#print axioms nearGate
end DHScale
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``DHScale.goodReach, ``DHScale.monotone, ``DHScale.stable, ``DHScale.upper, ``DHScale.ratio, ``DHScale.same, ``DHScale.net, ``DHScale.nearGate]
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