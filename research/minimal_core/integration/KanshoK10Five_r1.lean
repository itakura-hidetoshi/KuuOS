import K9Routes
import Mathlib.Data.Fintype.EquivFin
namespace Kuu.F112.Physical

open CategoryTheory
set_option autoImplicit false
open KanshoK4 KanshoK5
set_option maxRecDepth 8192
set_option maxHeartbeats 4000000
noncomputable section

universe uD vD uE vE
variable {D : Type uD} [Category.{vD} D]
variable {E : Type uE} [Category.{vE} E]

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



open KanshoK3 (Walk Step)
variable (env : KanshoK3.Env)


variable (allow : NativeK5StructuralThirteenCell p U V → Prop) (l : List Step)
abbrev k10Fiber := {R : NativeK5StructuralThirteenCell p U V //
  allow R ∧ (R,l) ∈ k9Lift env R}

theorem k10Admits (R : NativeK5StructuralThirteenCell p U V) :
    (allow R ∧ (R,l) ∈ k9Lift env R) ↔
    (allow R ∧ l ∈ k8Branches env p (k8Plan R)) := by
  rw [k9Exact]
  exact ⟨fun h0 => ⟨h0.1,h0.2.2⟩,fun h0 => ⟨h0.1,rfl,h0.2⟩⟩

theorem k10Live (i : k10Fiber env allow l) (pos : 0 < k5Occurrences i.val) :
    (eligible p l ∧ up env l = true) ∧ l.length = 3 * k5Occurrences i.val :=
  k9Valid env i.val pos l i.property.2

def k10Fits (slots : Nat) :=
  ∃ enc : k10Fiber env allow l → Fin slots,
    ∃ dec : Fin slots → Option (NativeK5StructuralThirteenCell p U V),
      ∀ i, dec (enc i) = some i.val

theorem k10Lower [Fintype (k10Fiber env allow l)] (slots : Nat)
    (ok : k10Fits env allow l slots) : Fintype.card (k10Fiber env allow l) ≤ slots := by
  obtain ⟨enc,dec,hd⟩ := ok
  have inj : Function.Injective enc := by
    intro i j eq
    exact Subtype.ext (Option.some.inj ((hd i).symm.trans ((congrArg dec eq).trans (hd j))))
  have lower := Fintype.card_le_of_injective enc inj
  rw [Fintype.card_fin] at lower
  exact lower

theorem k10Sharp [Fintype (k10Fiber env allow l)] (slots : Nat) :
    k10Fits env allow l slots ↔ Fintype.card (k10Fiber env allow l) ≤ slots := by
  refine ⟨k10Lower env allow l slots,?_⟩
  intro bound
  let N := Fintype.card (k10Fiber env allow l)
  let index := Fintype.equivFin (k10Fiber env allow l)
  let enc : k10Fiber env allow l → Fin slots :=
    fun i => ⟨(index i).val,Nat.lt_of_lt_of_le (index i).isLt bound⟩
  let dec : Fin slots → Option (NativeK5StructuralThirteenCell p U V) :=
    fun j => if t0 : j.val < N then some (index.symm ⟨j.val,t0⟩).val else none
  refine ⟨enc,dec,?_⟩
  intro i
  have small : (enc i).val < N := (index i).isLt
  unfold dec
  rw [dif_pos small]
  change some (index.symm (index i)).val = some i.val
  rw [index.symm_apply_apply]

theorem k10Bits [Fintype (k10Fiber env allow l)] (bits : Nat) :
    k10Fits env allow l (2^bits) ↔ Fintype.card (k10Fiber env allow l) ≤ 2^bits :=
  k10Sharp env allow l _

theorem k10Restore [Fintype (k10Fiber env allow l)] (i : k10Fiber env allow l) :
    let idx := Fintype.equivFin (k10Fiber env allow l)
    (idx.symm (idx i)).val = i.val ∧
      k8Plan (idx.symm (idx i)).val = k8Plan i.val ∧
      ((idx.symm (idx i)).val,l) ∈ k9Lift env i.val := by
  dsimp only
  rw [Equiv.symm_apply_apply]
  exact ⟨rfl,rfl,i.property.2⟩

theorem k10NoUniform (large : ∀ n : Nat, ∃ sub : NativeK5StructuralThirteenCell p U V → Prop,
    ∃ inst : Fintype (k10Fiber env sub l), n < @Fintype.card _ inst) :
    ¬ ∃ n, ∀ sub : NativeK5StructuralThirteenCell p U V → Prop, k10Fits env sub l n := by
  rintro ⟨n,ok⟩
  obtain ⟨sub,inst,lt⟩ := large n
  letI := inst
  exact Nat.not_lt_of_ge (k10Lower env sub l n (ok sub)) lt
end LocalThirteenCellQuotient
end
end Kuu.F112.Physical
#print axioms Kuu.F112.Physical.k10Admits
#print axioms Kuu.F112.Physical.k10Live
#print axioms Kuu.F112.Physical.k10Lower
#print axioms Kuu.F112.Physical.k10Sharp
#print axioms Kuu.F112.Physical.k10Bits
#print axioms Kuu.F112.Physical.k10Restore
#print axioms Kuu.F112.Physical.k10NoUniform
