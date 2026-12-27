import DGLive
open R85DA R85DB R85DC R85DD R85DE R85DF R85DG
namespace R85DH
variable {X : Type} (step : X → Bool → X) (out : X → Bool) (start : X)

def Shadow (x y : X) (w : Query) :=
  (∀ v : Query, v.length < w.length → obs step out x v = obs step out y v) ∧
    obs step out x w = obs step out y w

theorem transport (x y x' y' : X) (w : Query)
    (a : Shadow step out x x' w) (b : Shadow step out y y' w)
    (h : Safe step out x y w) : Safe step out x' y' w := by
  obtain ⟨k,g⟩ := (safeIff step out x y w).mp h
  apply (safeIff step out x' y' w).mpr
  exact ⟨fun v l => (a.1 v l).symm.trans ((k v l).trans (b.1 v l)),
    fun e => g (a.2.trans (e.trans b.2.symm))⟩

def CanGrow (P : X → X → Query → Prop) :=
  ∀ x y w, P x y w → Safe step out x y w →
    ∃ u v : Query, ∃ b : Bool,
      let a := u.foldl step start
      let c := v.foldl step start
      out a = out c ∧ Shadow step out x (step a b) w ∧
      Shadow step out y (step c b) w ∧
      (∀ t : Query, t.length < w.length →
        obs step out (step a (!b)) t = obs step out (step c (!b)) t) ∧
      P a c (b::w)

theorem extendByTest (P : X → X → Query → Prop) (g : CanGrow step out start P)
    (n : Nat) (x y : X) (w : Query) (p : P x y w) (h : Safe step out x y w) :
    ∃ r : Query, r.length = n+1 ∧ realizes step out start (r.reverse ++ w) := by
  induction n generalizing x y w with
  | zero =>
    obtain ⟨u,v,b,e,a,c,d,_⟩ := g x y w p h
    exact ⟨[b],rfl,u,v,activeLift step out _ _ b w e (transport step out x y _ _ w a c h) d⟩
  | succ n ih =>
    obtain ⟨u,v,b,e,a,c,d,k⟩ := g x y w p h
    have l := activeLift step out _ _ b w e (transport step out x y _ _ w a c h) d
    obtain ⟨r,z,t⟩ := ih _ _ _ k l
    exact ⟨b::r,by simp [z],by simpa only [List.reverse_cons,List.append_assoc,List.singleton_append] using t⟩

theorem testRoot (P : X → X → Query → Prop) (g : CanGrow step out start P)
    (x y : X) (p : P x y []) (h : Safe step out x y []) :
    live step out start [] := by
  intro n
  obtain ⟨r,z,k⟩ := extendByTest step out start P g n x y [] p h
  exact ⟨r,by omega,k⟩

theorem biggest (P : Query → Prop)
    (real : ∀ w, P w → realizes step out start w)
    (more : ∀ w, P w → ∃ b, P (b::w)) (w : Query) (p : P w) :
    live step out start w := by
  intro n
  induction n generalizing w with
  | zero => exact ⟨[],Nat.le_refl _,real w p⟩
  | succ n ih =>
    obtain ⟨b,h⟩ := more w p
    obtain ⟨r,l,e⟩ := ih _ h
    exact ⟨b::r,Nat.succ_le_succ l,by simpa only [List.reverse_cons,List.append_assoc,List.singleton_append] using e⟩

theorem rootCertificate :
    live step out start [] ↔ ∃ P : Query → Prop, P [] ∧
      (∀ w, P w → realizes step out start w) ∧ (∀ w, P w → ∃ b, P (b::w)) := by
  exact ⟨fun h => ⟨live step out start,h,witness step out start,limitBranch step out start⟩,
    fun ⟨P,h,r,m⟩ => biggest step out start P r m [] h⟩

theorem unboundedWords (P : Query → Prop) (h : P [])
    (m : ∀ w, P w → ∃ b, P (b::w)) (n : Nat) : ∃ w, P w ∧ w.length = n := by
  induction n with
  | zero => exact ⟨[],h,rfl⟩
  | succ n ih =>
    obtain ⟨w,p,l⟩ := ih
    obtain ⟨b,g⟩ := m w p
    exact ⟨b::w,g,by simp [l]⟩

theorem bits26 {A : Type} (read : X → Query → Bool) (decode : A → Query → Bool)
    (P : X → Prop) (xs : List A) (t : Tree X) (ok : Certified read P t)
    (covers : ∀ x, P x → ∃ a ∈ xs, ∀ q, decode a q = read x q)
    (count : 33554432 < leaves t) (bits : Nat) (cap : xs.length ≤ 2^bits) :
    26 ≤ bits := by
  have b := treeBound read decode P xs t ok covers
  apply Classical.byContradiction
  intro n
  have h : (2:Nat)^bits ≤ 2^25 := Nat.pow_le_pow_right (by decide) (by omega)
  omega


#print axioms transport
#print axioms extendByTest
#print axioms testRoot
#print axioms biggest
#print axioms rootCertificate
#print axioms unboundedWords
#print axioms bits26
end R85DH
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DH.transport, ``R85DH.extendByTest, ``R85DH.testRoot, ``R85DH.biggest, ``R85DH.rootCertificate, ``R85DH.unboundedWords, ``R85DH.bits26]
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