import Close16

/-! An infinite-response criterion by two disjoint inverse choices.
All geometry is explicit data. No assumption of live, of a crossing at
each depth, of an infinite language or of a separating sequence.
Copyright Hidetoshi Itakura. -/
open R85DA R85DB R85DC R85DD R85DE R85DF R85DG R85DH DHScale Close16
open Filter Topology
namespace Fork17
set_option autoImplicit false
set_option maxHeartbeats 3000000

structure System (P I : Type) [MetricSpace P] where
  r : P → Prop
  f : I → P → P
  keep : ∀ i x, r x → r (f i x)
  inj : ∀ i, Function.Injective (f i)
  disjoint : ∀ i j, i ≠ j → ∀ x y, f i x ≠ f j y
  shrink : ∀ i x y, dist (f i x) (f i y) ≤ (19/20:ℝ)*dist x y
  v : List I → P → ℝ
  cont : ∀ w, Continuous (v w)
  cons : ∀ i w x, v (i::w) x = v w (f i x)
  cut : List I → Prop
  seed : cut []
  ends : ∀ w, cut w → ∃ x y, r x ∧ r y ∧ v w x < 0 ∧ 0 < v w y ∧ dist x y ≤ 4
  fork : ∀ w, cut w → ∃ i j, i ≠ j ∧ cut (i::w) ∧ cut (j::w)
  gap : P → P → P → ℝ
  curved : ∀ x y z, x ≠ y → x ≠ z → y ≠ z →
    v [] x = 0 → v [] y = 0 → v [] z = 0 → 0 < gap x y z ∧ gap x y z ≤ 1
  pull : ∀ i w x y z, x ≠ y → x ≠ z → y ≠ z →
    v (i::w) x = 0 → v (i::w) y = 0 → v (i::w) z = 0 →
    0 < gap x y z ∧ gap x y z ≤ (1/2:ℝ)*gap (f i x) (f i y) (f i z)

variable {P I : Type} [MetricSpace P] (A : System P I)

def agrees (u w : List I) :=
  ∀ x, A.r x → (0 ≤ A.v u x ↔ 0 ≤ A.v w x)

def border (w : List I) (x : P) :=
  ∀ v, agrees A w v → A.v v x = 0

theorem approx (n : ℕ) (w : List I) (c : A.cut w) :
    ∃ x y, A.r x ∧ A.r y ∧ A.v w x < 0 ∧ 0 < A.v w y ∧ dist x y ≤ (19/20:ℝ)^n*4 := by
  induction n generalizing w with
  | zero => simpa using A.ends w c
  | succ n ih =>
    obtain ⟨i,_,_,a,_⟩ := A.fork w c
    obtain ⟨x,y,p,q,u,v,e⟩ := ih _ a
    rw [A.cons] at u v
    refine ⟨_,_,A.keep i x p,A.keep i y q,u,v,?_⟩
    exact (A.shrink i x y).trans (by rw [pow_succ',mul_assoc]; gcongr)

theorem point [CompactSpace P] (w : List I) (c : A.cut w) :
    ∃ x, border A w x := by
  choose x y p q neg pos close using fun n => approx A n w c
  obtain ⟨a,_,φ,h,t⟩ := isCompact_univ.tendsto_subseq (fun n => Set.mem_univ (x n))
  have b : Tendsto (fun n => (19/20:ℝ)^n*4) atTop (𝓝 0) := by
    simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one
      (show (0:ℝ) ≤ 19/20 by norm_num) (by norm_num)).mul_const (4:ℝ)
  have k : Tendsto (y ∘ φ) atTop (𝓝 a) := by
    apply Metric.tendsto_nhds.mpr
    intro ε e
    have r := half_pos e
    filter_upwards [Metric.tendsto_nhds.mp t _ r,
      (b.comp h.tendsto_atTop).eventually (gt_mem_nhds r)] with n u v
    refine (dist_triangle _ (x (φ n)) _).trans_lt ?_
    have j : dist (y (φ n)) (x (φ n)) < ε/2 := by
      rw [dist_comm]
      exact lt_of_le_of_lt (close _) v
    exact (add_lt_add j u).trans_eq (add_halves ε)
  refine ⟨a,?_⟩
  intro v g
  have l := ((A.cont v).tendsto a).comp t
  have r := ((A.cont v).tendsto a).comp k
  apply le_antisymm
  · apply le_of_tendsto l
    exact Eventually.of_forall fun n =>
      (show A.v v (x (φ n)) < 0 from lt_of_not_ge (fun m => (not_le_of_gt (neg _)) ((g _ (p (φ n))).mpr m))).le
  apply ge_of_tendsto r
  exact Eventually.of_forall fun n => (g _ (q (φ n))).mp (pos _).le

theorem forward (w : List I) (i : I) (x : P) (b : border A (i::w) x) :
    border A w (A.f i x) := by
  intro v g
  rw [← A.cons]
  apply b
  intro z r
  rw [A.cons,A.cons]
  exact g _ (A.keep i z r)

theorem pair [CompactSpace P] (w : List I) (c : A.cut w) :
    ∃ x y, x ≠ y ∧ border A w x ∧ border A w y := by
  obtain ⟨i,j,n,p,q⟩ := A.fork w c
  obtain ⟨x,h⟩ := point A _ p
  obtain ⟨y,k⟩ := point A _ q
  exact ⟨_,_,A.disjoint i j n x y,forward A w i _ h,forward A w j _ k⟩

theorem triple [CompactSpace P] (w : List I) (c : A.cut w) :
    ∃ x y z, x ≠ y ∧ x ≠ z ∧ y ≠ z ∧ border A w x ∧ border A w y ∧ border A w z := by
  obtain ⟨i,j,n,p,q⟩ := A.fork w c
  obtain ⟨x,y,d,h,k⟩ := pair A _ p
  obtain ⟨z,l⟩ := point A _ q
  exact ⟨_,_,_,(A.inj i).ne d,A.disjoint i j n x z,A.disjoint i j n y z,
    forward A w i _ h,forward A w i _ k,forward A w j _ l⟩

theorem flat (w : List I) (x y z : P) (p : x ≠ y) (q : x ≠ z) (r : y ≠ z)
    (a : A.v w x = 0) (b : A.v w y = 0) (c : A.v w z = 0) :
    0 < A.gap x y z ∧ A.gap x y z ≤ (1/2:ℝ)^w.length := by
  induction w generalizing x y z with
  | nil => simpa using A.curved x y z p q r a b c
  | cons i w ih =>
    obtain ⟨u,v⟩ := A.pull i w x y z p q r a b c
    rw [A.cons] at a b c
    have k := (ih _ _ _ ((A.inj i).ne p) ((A.inj i).ne q) ((A.inj i).ne r) a b c).2
    refine ⟨u,v.trans ?_⟩
    rw [List.length_cons,pow_succ']
    exact mul_le_mul_of_nonneg_left k (by norm_num)

theorem bounded [CompactSpace P] (w : List I) (c : A.cut w) :
    ∃ n : ℕ, ∀ v, agrees A w v → v.length < n := by
  obtain ⟨x,y,z,p,q,r,a,b,d⟩ := triple A w c
  have k (v : List I) (g : agrees A w v) :=
    flat A v x y z p q r (a v g) (b v g) (d v g)
  have pos := (k w (fun _ _ => Iff.rfl)).1
  have t := tendsto_pow_atTop_nhds_zero_of_lt_one
    (show (0:ℝ) ≤ 1/2 by norm_num) (by norm_num)
  obtain ⟨n,h⟩ := eventually_atTop.1 (t.eventually (gt_mem_nhds pos))
  exact ⟨n,fun v g => lt_of_not_ge fun u => (not_lt_of_ge (k v g).2) (h v.length u)⟩

theorem deep (n : ℕ) : ∃ w, A.cut w ∧ w.length = n := by
  induction n with
  | zero => exact ⟨[],A.seed,rfl⟩
  | succ n ih =>
    obtain ⟨w,c,h⟩ := ih
    obtain ⟨i,_,_,p,_⟩ := A.fork w c
    exact ⟨i::w,p,by simp [h]⟩

theorem noFinite [CompactSpace P] {B : Type} [Fintype B] (f : List I → B)
    (g : ∀ w v, f w = f v → agrees A w v) : False := by
  classical
  have bound (i : B) : ∃ n : ℕ, ∀ v, A.cut v → f v = i → v.length < n := by
    by_cases h : ∃ w, A.cut w ∧ f w = i
    · obtain ⟨w,c,k⟩ := h
      obtain ⟨n,e⟩ := bounded A w c
      exact ⟨n,fun v _ p => e v (g w v (k.trans p.symm))⟩
    exact ⟨0,fun v c p => (h ⟨v,c,p⟩).elim⟩
  choose n h using bound
  obtain ⟨w,c,l⟩ := deep A (Finset.univ.sup n)
  have m : n (f w) ≤ Finset.univ.sup n := Finset.le_sup (Finset.mem_univ _)
  exact (not_lt_of_ge (l.symm ▸ m : n (f w) ≤ w.length)) (h _ w c rfl)

def Realizes (query : List I → Query) :=
  ∀ x, A.r x → ∃ y, Here (step gate) root y ∧
    ∀ w, (0 ≤ A.v w x ↔ obs (step gate) gate y (query w) = true)

theorem infinite [CompactSpace P] (query : List I → Query) (h : Realizes A query) :
    ¬ finiteResponses (step gate) gate (Here (step gate) root) := by
  classical
  rintro ⟨xs,t⟩
  let B := ↥(xs.toFinset)
  let f : List I → B → Bool := fun w i => obs (step gate) gate i.val (query w)
  apply noFinite A f
  intro w v e x p
  obtain ⟨y,r,u⟩ := h x p
  obtain ⟨z,m,_,a⟩ := t y r
  have k : obs (step gate) gate y (query w) = obs (step gate) gate y (query v) :=
    (a _).trans ((congrFun e ⟨z,List.mem_toFinset.mpr m⟩).trans (a _).symm)
  rw [u w,u v,k]

theorem liveNil [CompactSpace P] (query : List I → Query) (h : Realizes A query) :
    live (step gate) gate root [] :=
  (nonfinite _ _ _).mpr (infinite A query h)
end Fork17
#print axioms Fork17.approx
#print axioms Fork17.point
#print axioms Fork17.forward
#print axioms Fork17.pair
#print axioms Fork17.triple
#print axioms Fork17.flat
#print axioms Fork17.bounded
#print axioms Fork17.deep
#print axioms Fork17.noFinite
#print axioms Fork17.infinite
#print axioms Fork17.liveNil
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``Fork17.approx, ``Fork17.point, ``Fork17.forward, ``Fork17.pair, ``Fork17.triple, ``Fork17.flat, ``Fork17.bounded, ``Fork17.deep, ``Fork17.noFinite, ``Fork17.infinite, ``Fork17.liveNil]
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
