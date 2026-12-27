import K5Five
import K12Site
namespace Kuu.F112.Physical

open CategoryTheory
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 8192
set_option maxHeartbeats 96000000
noncomputable section

variable {D E : Type} [Category.{0} D] [Category.{0} E]

section LocalThirteenCellQuotient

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

def k13Left (R : NativeK5StructuralThirteenCell p U V) : Nat := by
  induction R with
  | core _ => exact 0
  | squareExchange _ => exact 1
  | symm _ ih => exact ih
  | trans _ _ ih1 _ => exact ih1 + 1
  | twelveVerticalLeft _ _ ih => exact ih
  | twelveVerticalRight _ _ ih => exact ih
  | twelveSymmRespect _ ih => exact ih
  | elevenVerticalLeft _ _ ih => exact ih
  | elevenVerticalRight _ _ ih => exact ih
  | elevenSymmRespect _ ih => exact ih
  | tenVerticalLeft _ _ ih => exact ih
  | tenVerticalRight _ _ ih => exact ih
  | tenSymmRespect _ ih => exact ih
  | nineVerticalLeft _ _ ih => exact ih
  | nineVerticalRight _ _ ih => exact ih
  | nineSymmRespect _ ih => exact ih
  | eightVerticalLeft _ _ ih => exact ih
  | eightVerticalRight _ _ ih => exact ih
  | eightInverseRespect _ ih => exact ih


open R85CE R85CFSite KanshoK4 K6Site K7Site K8Site
open KUOS.Architecture.DependentOriginationEtaV126 (observe)
variable (env : KanshoK3.Env)

theorem k13Brackets (i : NativeK5StructuralThirteenCell p U U) :
    NativeK5StructuralThirteenCell.trans (.trans i i) i ≠
      NativeK5StructuralThirteenCell.trans i (.trans i i) := by
  intro eq
  have bad := congrArg k13Left eq
  change k13Left i + 1 + 1 = k13Left i + 1 at bad
  omega

theorem k13StrictBarrier {C : Type} [Category.{0} C] (o : C)
    (i : NativeK5StructuralThirteenCell p U U) (code : NativeK5StructuralThirteenCell p U U → (o ⟶ o))
    (mul : ∀ a0 b0, code (.trans a0 b0) = code a0 ≫ code b0) :
    ¬ Function.Injective code := by
  intro faithful
  apply k13Brackets i
  apply faithful
  simp only [mul,Category.assoc]

-- Keep each proof tree intact. Compose ordered logs by concatenation.
section Logs
variable (T : Type) (r0 : Polygon)
def k13Act (l : List T) :
    K12Site.topPoint (List T) env r0 ⟶ K12Site.topPoint (List T) env r0 :=
  fun _ x0 => x0.map (fun ys => ys ++ l)

def k13Obs := observe (generatedJ env r0) (K12Site.space (List T) env r0)
    (Set.univ : Set (Paths env r0))

theorem k13Product (l m0 : List T) :
    (k13Obs env T r0).map (k13Act env T r0 (l ++ m0)) =
      (k13Obs env T r0).map (k13Act env T r0 l) ≫
      (k13Obs env T r0).map (k13Act env T r0 m0) := by
  rw [← Functor.map_comp]
  apply congrArg (k13Obs env T r0).map
  funext key input
  cases input with
  | none => rfl
  | some ys => exact congrArg some (List.append_assoc ys l m0).symm

theorem k13Faith (path : Paths env r0) :
    Function.Injective (fun l => (k13Obs env T r0).map (k13Act env T r0 l)) := by
  apply K11Site.retain env r0 (K12Site.space (List T) env r0)
    (a := K12Site.topPoint (List T) env r0) (b := K12Site.topPoint (List T) env r0)
    (k13Act env T r0) (K12Site.charted (List T) env r0)
  intro l m0 eq
  let key : K10Site.Key (demand env r0) (Set.univ : Set (Paths env r0)) :=
    ⟨(path,path),Or.inl rfl,Set.mem_univ _,Set.mem_univ _⟩
  have hh := congrArg (fun j : K12Site.topPoint (List T) env r0 ⟶
    K12Site.topPoint (List T) env r0 => j key (some [])) eq
  exact Option.some.inj hh
end Logs

theorem k13Real (path : Paths env p) :
    Function.Injective (fun i : NativeK5StructuralThirteenCell p U V =>
      (k13Obs env (NativeK5StructuralThirteenCell p U V) p).map (k13Act env (NativeK5StructuralThirteenCell p U V) p [i])) := by
  intro i j eq
  have same : [i] = [j] := k13Faith env (NativeK5StructuralThirteenCell p U V) p path eq
  exact (List.cons.inj same).1

section Descent
variable {I : Type} (patch : I → Region (Paths env p)) (ok : I → Prop)
variable (site : Sieve.ofArrows _ (arrow patch ok) ∈ topology (demand env p)
  (Set.univ : Set (Paths env p)))
include site
theorem k13Descent
    (piece : ∀ i c, localAt (demand env p) patch ok i c → NativeK5StructuralThirteenCell p U V) :
    (∃! whole : Coord (demand env p) → NativeK5StructuralThirteenCell p U V,
      ∀ i c (hc : localAt (demand env p) patch ok i c), whole c = piece i c hc) ↔
    ∀ i j c (hi : localAt (demand env p) patch ok i c)
      (hj : localAt (demand env p) patch ok j c), piece i c hi = piece j c hj :=
  K11Site.glueIff (demand env p) patch ok (fun _ => NativeK5StructuralThirteenCell p U V) site piece

theorem k13GlueComp {W : NativeK5StructuralTwelveCell p H K}
    (left : ∀ i c, localAt (demand env p) patch ok i c → NativeK5StructuralThirteenCell p U V)
    (right : ∀ i c, localAt (demand env p) patch ok i c → NativeK5StructuralThirteenCell p V W)
    (hl : ∀ i j c hi hj, left i c hi = left j c hj)
    (hr : ∀ i j c hi hj, right i c hi = right j c hj) :
    ∃! whole : Coord (demand env p) → NativeK5StructuralThirteenCell p U W,
      ∀ i c (hc : localAt (demand env p) patch ok i c),
        whole c = .trans (left i c hc) (right i c hc) := by
  obtain ⟨L,hL,_⟩ := (k13Descent env patch ok site left).mpr hl
  obtain ⟨R,hR,_⟩ := (k13Descent env patch ok site right).mpr hr
  obtain ⟨_,_,uniq⟩ := (k13Descent env patch ok site
    (fun i c hc => NativeK5StructuralThirteenCell.trans (left i c hc) (right i c hc))).mpr
      (by intro i j c hi hj; rw [hl i j c hi hj,hr i j c hi hj])
  have gl : ∀ i c (hc : localAt (demand env p) patch ok i c),
      NativeK5StructuralThirteenCell.trans (L c) (R c) = .trans (left i c hc) (right i c hc) := by
    intro i c hc
    rw [hL i c hc,hR i c hc]
  exact ⟨fun c => .trans (L c) (R c),gl,fun other ho => (uniq other ho).trans
    (uniq (fun c => .trans (L c) (R c)) gl).symm⟩
end Descent
end LocalThirteenCellQuotient
end
end Kuu.F112.Physical

#print axioms Kuu.F112.Physical.k13Brackets
#print axioms Kuu.F112.Physical.k13StrictBarrier
#print axioms Kuu.F112.Physical.k13Product
#print axioms Kuu.F112.Physical.k13Faith
#print axioms Kuu.F112.Physical.k13Real
#print axioms Kuu.F112.Physical.k13Descent
#print axioms Kuu.F112.Physical.k13GlueComp
