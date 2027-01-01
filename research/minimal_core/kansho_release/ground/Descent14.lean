import KUOS.Architecture.DependentOriginationEtaV139
import Action13
namespace KuuAction14
open KUOS.Architecture.DependentOriginationEtaV139
open KUOS.Architecture.DependentOriginationEtaV138
open KUOS.Architecture.DependentOriginationEtaV137
open KUOS.Architecture.DependentOriginationEtaV136
open KUOS.Architecture.DependentOriginationEtaV135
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
variable {X A : Type} (view : X → Link) (ok : X → A → Prop)
def admissible (p : Panels (fun _ => A)) :=
  ∀ f c (h : c ∈ starAt f), ∀ x, view x = c → ok x (p f c h)

theorem glue (p : Panels (fun _ => A)) (h : compatiblePanels (A := fun _ => A) p)
    (u : admissible view ok p) :
    ∃! a : Link → A, panelsOf (A := fun _ => A) a = p ∧ ∀ x, ok x (a (view x)) := by
  obtain ⟨a,m,k⟩ := (starDescent (A := fun _ => A) p).mp h
  refine ⟨a,⟨m,?_⟩,fun b e => k b e.1⟩
  rw [← m] at u
  intro x
  exact u (tailFace (view x)) (view x) (starUnion (view x)).1 x rfl

theorem commonIff :
    (∀ c, ∃ a, ∀ x, view x = c → ok x a) ↔
    ∃ p : Panels (fun _ => A), compatiblePanels (A := fun _ => A) p ∧ admissible view ok p := by
  rw [← Action13.factor view ok]
  constructor
  · rintro ⟨a,h⟩
    refine ⟨panelsOf (A := fun _ => A) a,fun _ _ _ _ _ => rfl,?_⟩
    intro f c m x e
    change ok x (a c)
    rw [← e]
    exact h x
  rintro ⟨p,h,u⟩
  obtain ⟨a,⟨_,k⟩,_⟩ := glue view ok p h u
  exact ⟨a,k⟩

theorem localFailure (a : Link → A) :
    (¬ ∀ c, ∀ x, view x = c → ok x (a c)) ↔
      ∃ f c, ∃ h : c ∈ starAt f, ¬ ∀ x, view x = c →
        ok x (panelsOf (A := fun _ => A) a f c h) :=
  obstructionDescent (A := fun _ => A) a (fun c b => ∀ x, view x = c → ok x b)

theorem overlap (p : Panels (fun _ => A)) (u : admissible view ok p)
    (unique : ∀ c (a b : A), (∀ x, view x = c → ok x a) →
      (∀ x, view x = c → ok x b) → a = b) : compatiblePanels (A := fun _ => A) p :=
  fun f g c h k => unique c _ _ (u f c h) (u g c k)
end KuuAction14
#print axioms KuuAction14.glue
#print axioms KuuAction14.commonIff
#print axioms KuuAction14.localFailure
#print axioms KuuAction14.overlap
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``KuuAction14.glue, ``KuuAction14.commonIff, ``KuuAction14.localFailure, ``KuuAction14.overlap]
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