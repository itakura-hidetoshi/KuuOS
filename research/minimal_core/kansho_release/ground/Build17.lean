import Fork17

/-! From local geometric obligations to both original-gate goals.
No unbounded-word hypotheses in the data. Copyright Hidetoshi Itakura. -/
open R85DA R85DB R85DC R85DD R85DE R85DF R85DG R85DH DHScale Close16
open Fork17
namespace Build17
set_option autoImplicit false
set_option maxHeartbeats 2000000

variable {P I : Type} [MetricSpace P]

def chain (f : I → P → P) (ord : P → P → Prop) (l u : P) : P → List I → Prop
  | x, [] => ord u x
  | x, i::is => ord (f i l) x ∧ chain f ord l u (f i u) is

def band (t : ℝ) := 0 ≤ t ∧ t ≤ 3/10

structure Data (P I : Type) [MetricSpace P] where
  f : I → P → P
  inj : ∀ i, Function.Injective (f i)
  separate : ∀ i j, i ≠ j → ∀ x y, f i x ≠ f j y
  shrink : ∀ i x y, dist (f i x) (f i y) ≤ (19/20:ℝ)*dist x y
  cont : ∀ i, Continuous (f i)
  ord : P → P → Prop
  direct : ∀ i x y, ord x y → ord (f i x) (f i y)
  l : P
  u : P
  first : List I
  second : List I
  left : chain f ord l u l first
  right : chain f ord l u l second
  apart : ∀ i ∈ first, ∀ j ∈ second, i ≠ j
  score : P → ℝ
  regular : Continuous score
  increasing : ∀ x y, ord x y → score x < score y
  crosses : score l < 0 ∧ 0 < score u
  slope : P → P → ℝ
  base : ∀ x y, x ≠ y → score x = 0 → score y = 0 → band (slope x y)
  curved : ∀ x y z, x ≠ y → x ≠ z → y ≠ z →
    score x = 0 → score y = 0 → score z = 0 → slope x y ≠ slope x z
  transform : I → P → ℝ → ℝ
  transport : ∀ i x y, x ≠ y → band (slope (f i x) (f i y)) →
    slope x y = transform i x (slope (f i x) (f i y))
  cone : ∀ i x t, band t → band (transform i x t)
  strict : ∀ i x a b, band a → band b → a ≠ b → transform i x a ≠ transform i x b
  contract : ∀ i x a b, band a → band b →
    |transform i x a - transform i x b| ≤ 1/2 * |a-b|
  represents : DHScale.State → P → Prop
  block : I → Query
  test : Query
  access : ∃ x y s t, represents s x ∧ represents t y ∧ Here (step gate) root s ∧
    Here (step gate) root t ∧ ord x l ∧ ord u y ∧ dist x y ≤ 4
  simulate : ∀ i s x, represents s x →
    represents ((block i).foldl (step gate) s) (f i x)
  observe : ∀ s x, represents s x → (0 ≤ score x ↔ obs (step gate) gate s test = true)

variable (A : Data P I)

noncomputable def value : List I → P → ℝ
  | [] => A.score
  | i::w => fun x => value w (A.f i x)

def query : List I → Query
  | [] => A.test
  | i::w => A.block i ++ query w

def region (x : P) := ∃ s, Here (step gate) root s ∧ A.represents s x
def cut (w : List I) := value A w A.l < 0 ∧ 0 < value A w A.u

theorem regular (w : List I) : Continuous (value A w) := by
  induction w with
  | nil => exact A.regular
  | cons i w ih => exact ih.comp (A.cont i)

theorem increasing (w : List I) (x y : P) (o : A.ord x y) : value A w x < value A w y := by
  induction w generalizing x y with
  | nil => exact A.increasing _ _ o
  | cons i w ih => exact ih _ _ (A.direct i _ _ o)

theorem along (w : List I) (h : 0 < value A w A.u) (is : List I)
    (x : P) (e : chain A.f A.ord A.l A.u x is) (v : value A w x ≤ 0) :
    ∃ i ∈ is, cut A (i::w) := by
  induction is generalizing x with
  | nil => exact (not_lt_of_ge v (h.trans (increasing A w _ _ e))).elim
  | cons i is ih =>
    rw [chain] at e
    by_cases k : 0 < value A w (A.f i A.u)
    · exact ⟨i,List.mem_cons_self,lt_of_lt_of_le (increasing A w _ _ e.1) v,k⟩
    obtain ⟨j,p,c⟩ := ih _ e.2 (le_of_not_gt k)
    exact ⟨j,List.mem_cons_of_mem _ p,c⟩

theorem fork (w : List I) (c : cut A w) : ∃ i j, i ≠ j ∧ cut A (i::w) ∧ cut A (j::w) := by
  obtain ⟨i,p,a⟩ := along A w c.2 _ _ A.left c.1.le
  obtain ⟨j,q,b⟩ := along A w c.2 _ _ A.right c.1.le
  exact ⟨i,j,A.apart i p j q,a,b⟩

theorem inBand (w : List I) (x y : P) (n : x ≠ y) (a : value A w x = 0)
    (b : value A w y = 0) : band (A.slope x y) := by
  induction w generalizing x y with
  | nil => exact A.base x y n a b
  | cons i w ih =>
    have k := ih _ _ ((A.inj i).ne n) a b
    rw [A.transport i x y n k]
    exact A.cone _ _ _ k

theorem noLine (w : List I) (x y z : P) (n : x ≠ y) (m : x ≠ z) (p : y ≠ z)
    (a : value A w x = 0) (b : value A w y = 0) (c : value A w z = 0) :
    A.slope x y ≠ A.slope x z := by
  induction w generalizing x y z with
  | nil => exact A.curved x y z n m p a b c
  | cons i w ih =>
    have u := inBand A w _ _ ((A.inj i).ne n) a b
    have v := inBand A w _ _ ((A.inj i).ne m) a c
    rw [A.transport i x y n u,A.transport i x z m v]
    exact A.strict _ _ _ _ u v (ih _ _ _ ((A.inj i).ne n) ((A.inj i).ne m) ((A.inj i).ne p) a b c)

theorem keep (i : I) (x : P) (r : region A x) : region A (A.f i x) := by
  obtain ⟨s,⟨t,rfl⟩,e⟩ := r
  exact ⟨_,⟨t++A.block i,by simp [List.foldl_append]⟩,A.simulate i _ _ e⟩

theorem observe (w : List I) (s : DHScale.State) (x : P) (r : A.represents s x) :
    0 ≤ value A w x ↔ obs (step gate) gate s (query A w) = true := by
  induction w generalizing x s with
  | nil => exact A.observe s x r
  | cons i w ih =>
    rw [query,value]
    change _ ↔ gate ((A.block i ++ query A w).foldl (step gate) s) = true
    rw [List.foldl_append]
    exact ih _ _ (A.simulate i s x r)

noncomputable def build : System P I where
  r := region A
  f := A.f
  keep := keep A
  inj := A.inj
  disjoint := A.separate
  shrink := A.shrink
  v := value A
  cont := regular A
  cons := by intros; rfl
  cut := cut A
  seed := A.crosses
  ends := by
    intro w c
    obtain ⟨x,y,s,t,a,b,h,k,l,u,d⟩ := A.access
    exact ⟨x,y,⟨s,h,a⟩,⟨t,k,b⟩,(increasing A w _ _ l).trans c.1,c.2.trans (increasing A w _ _ u),d⟩
  fork := fork A
  gap := fun x y z => |A.slope x y - A.slope x z|
  curved := by
    intro x y z n m p a b c
    refine ⟨abs_pos.mpr (sub_ne_zero.mpr (A.curved x y z n m p a b c)),?_⟩
    obtain ⟨s,t⟩ := A.base x y n a b
    obtain ⟨u,v⟩ := A.base x z m a c
    apply abs_le.mpr
    constructor <;> linarith
  pull := by
    intro i w x y z n m p a b c
    refine ⟨abs_pos.mpr (sub_ne_zero.mpr (noLine A _ x y z n m p a b c)),?_⟩
    have u := inBand A w _ _ ((A.inj i).ne n) a b
    have v := inBand A w _ _ ((A.inj i).ne m) a c
    rw [A.transport i x y n u,A.transport i x z m v]
    exact A.contract _ _ _ _ u v

include A in
theorem original [CompactSpace P] :
    live (step gate) gate root [] ∧ ¬ finiteResponses (step gate) gate (Here (step gate) root) := by
  have h : Realizes (build A) (query A) := by
    intro x r
    obtain ⟨s,p,u⟩ := r
    exact ⟨s,p,fun w => observe A w s x u⟩
  exact ⟨liveNil _ _ h,infinite _ _ h⟩
end Build17
#print axioms Build17.regular
#print axioms Build17.increasing
#print axioms Build17.along
#print axioms Build17.fork
#print axioms Build17.inBand
#print axioms Build17.noLine
#print axioms Build17.keep
#print axioms Build17.observe
#print axioms Build17.original
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``Build17.regular, ``Build17.increasing, ``Build17.along, ``Build17.fork, ``Build17.inBand, ``Build17.noLine, ``Build17.keep, ``Build17.observe, ``Build17.original]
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
