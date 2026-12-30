import DHFive
import DHDescent
open CategoryTheory CategoryTheory.Limits Opposite Kuu.F112.Physical R85DA R85DC R85DD R85DE R85DG R85DH
namespace R85DI
noncomputable section
set_option maxRecDepth 8192
set_option maxHeartbeats 6000000
set_option backward.isDefEq.respectTransparency false
universe u v a b c d
section
variable {C : Type a} {D : Type b} [Category.{c} C] [Category.{d} D] (F : C ⥤ D)

def Generates := ∀ Z : D, ∃ A : C, ∃ q : F.obj A ⟶ Z, Epi q
def Relations (D : Type b) [Category.{d} D] :=
  ∀ {A Z : D} (q : A ⟶ Z), Epi q → ∃ (P : D) (r s : P ⟶ A)
    (h : r ≫ q = s ≫ q), Nonempty (IsColimit (Cofork.ofπ q h))

theorem resolveAll (gen : Generates F) (reg : Relations D) (Z : D) : Resolved F Z := by
  obtain ⟨A,q,eq⟩ := gen Z
  obtain ⟨P,r,s,h,l⟩ := reg q eq
  obtain ⟨T,e,ee⟩ := gen P
  exact ⟨A,T,P,r,s,q,h,e,ee,l⟩

theorem fromIso (iso : ∀ Z, ∃ A, Nonempty (F.obj A ≅ Z)) : Generates F := by
  intro Z
  obtain ⟨A,⟨i⟩⟩ := iso Z
  exact ⟨A,i.hom,inferInstance⟩
end
variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
  {B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}}
  {x : K} {ι : Type v} {U : ι → K} (f : ∀ i, U i ⟶ x)
  [B.IsPrestack J] [HasColimitsOfShape WalkingParallelPair (B.obj ⟨op x⟩)]
  [PreservesColimitsOfShape WalkingParallelPair (B.toDescentData f)]

include J in
theorem generatedCover (h : Sieve.ofArrows _ f ∈ J x)
    (gen : Generates (B.toDescentData f)) (reg : Relations (B.DescentData f)) :
    (B.toDescentData f).IsEquivalence :=
  effectiveCover J f h (resolveAll _ gen reg)

include J in
theorem generationIff (h : Sieve.ofArrows _ f ∈ J x) (reg : Relations (B.DescentData f)) :
    Generates (B.toDescentData f) ↔ ∀ Z, ∃ A, Nonempty ((B.toDescentData f).obj A ≅ Z) :=
  ⟨fun gen Z => arbitraryCover J f h Z (resolveAll _ gen reg Z),fromIso _⟩
end
noncomputable section
section
universe uD vD uE vE

variable {D : Type uD} [Category.{vD} D]
variable {E : Type uE} [Category.{vE} E]





variable {p : Polygon} {a b : D} {x y : E} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
variable {r s : KuuNativeF45Tree.DepthRotationRoute p first last}
variable {f g : NativeF55StructuralComparison p r s}
variable {alpha beta : NativeK5StructuralFourCell p f g}
variable {w z : NativeK5StructuralFiveCell p alpha beta}
variable {u v : NativeK5StructuralSixCell p w z}
variable {h k : NativeK5StructuralSevenCell p u v}
variable {e d : NativeK5StructuralEightCell p h k}
variable {q t : NativeK5StructuralNineCell p e d}
variable {P Q : NativeK5StructuralTenCell p q t}
variable {H K : NativeK5StructuralElevenCell p P Q}
variable {U V : NativeK5StructuralTwelveCell p H K}


variable (W : NativeK5StructuralThirteenCell p U V)


def between (Z : NativeK5FifteenFourteenFiber W) :=
  ∃ i j : Nat, 0 < i ∧ 0 < j ∧ Z = returns W (i+j)

theorem indecomposable (n : Nat) : ¬ between W (returns W (n+1)) ↔ n = 0 := by
  constructor
  · intro h
    by_contra k
    exact h ⟨n,1,by omega,by decide,rfl⟩
  · rintro rfl ⟨i,j,a,b,h⟩
    have e := distinctReturn W h
    omega

theorem primitivePoint (Z : NativeK5FifteenFourteenFiber W)
    (h : ∃ n, Z = returns W (n+1)) :
    ¬ between W Z ↔ Z = reflectTwice W (nativeK5FifteenCriticalLeft W) := by
  obtain ⟨n,rfl⟩ := h
  rw [indecomposable]
  change n = 0 ↔ returns W (n+1) = returns W 1
  rw [(distinctReturn W).eq_iff]
  omega

theorem observationObstruction (choose : NativeK5FifteenFourteenFiber W → Prop)
    (same : ∀ n : Nat, choose (returns W (n+1)) ↔ choose (returns W 1))
    (somePoint : ∃ n : Nat, choose (returns W (n+1))) :
    ∃ X Y, choose X ∧ choose Y ∧ X ≠ Y := by
  obtain ⟨n,h⟩ := somePoint
  have k := (same n).mp h
  exact ⟨_,_,k,(same 1).mpr k,fun e => (by decide : (1:Nat) ≠ 1+1) (distinctReturn W e)⟩
end
end
end R85DI

#print axioms R85DI.resolveAll
#print axioms R85DI.fromIso
#print axioms R85DI.generatedCover
#print axioms R85DI.generationIff
#print axioms R85DI.indecomposable
#print axioms R85DI.primitivePoint
#print axioms R85DI.observationObstruction
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DI.resolveAll, ``R85DI.fromIso, ``R85DI.generatedCover, ``R85DI.generationIff, ``R85DI.indecomposable, ``R85DI.primitivePoint, ``R85DI.observationObstruction]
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
    IO.FS.writeFile "../da-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"