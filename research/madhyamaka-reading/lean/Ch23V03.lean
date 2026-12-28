import Lean
namespace Madhyamaka.Ch23V03

structure Claims where
  positive : Prop
  negative : Prop

def NeitherEstablished (c : Claims) : Prop :=
  ¬ c.positive ∧ ¬ c.negative

theorem transferWithBridges (self effect : Claims)
    (h : NeitherEstablished self)
    (posBridge : effect.positive → self.positive)
    (negBridge : effect.negative → self.negative) :
    NeitherEstablished effect :=
  ⟨fun e => h.1 (posBridge e), fun e => h.2 (negBridge e)⟩

def noCertificates : Claims := ⟨False, False⟩
def positiveCertificate : Claims := ⟨True, False⟩
def negativeCertificate : Claims := ⟨False, True⟩

theorem positiveBridgeAloneInsufficient :
    NeitherEstablished noCertificates ∧
    (negativeCertificate.positive → noCertificates.positive) ∧
    ¬ NeitherEstablished negativeCertificate := by
  exact ⟨⟨id, id⟩, id, fun h => h.2 True.intro⟩

theorem negativeBridgeAloneInsufficient :
    NeitherEstablished noCertificates ∧
    (positiveCertificate.negative → noCertificates.negative) ∧
    ¬ NeitherEstablished positiveCertificate := by
  exact ⟨⟨id, id⟩, id, fun h => h.1 True.intro⟩

structure Episode where
  occurrence : Bool
  process : Nat
  report : Bool
  selfClaims : Claims

def conventionalAttribution (e : Episode) (process : Nat) : Prop :=
  e.occurrence = true ∧ e.process = process

def e₁ : Episode := ⟨true, 1, true, noCertificates⟩
def e₂ : Episode := ⟨true, 2, true, noCertificates⟩
def e₃ : Episode := ⟨false, 1, true, noCertificates⟩

theorem occurrenceWithoutSelfCertificates :
    NeitherEstablished e₁.selfClaims ∧ e₁.occurrence = true :=
  ⟨⟨id, id⟩, rfl⟩

theorem attributionWithoutSelfCertificates :
    NeitherEstablished e₁.selfClaims ∧ conventionalAttribution e₁ 1 :=
  ⟨⟨id, id⟩, ⟨rfl, rfl⟩⟩

theorem sameReportDifferentAttribution :
    e₁.report = e₂.report ∧ conventionalAttribution e₁ 1 ∧
      ¬ conventionalAttribution e₂ 1 := by
  exact ⟨rfl, ⟨rfl, rfl⟩, fun h => by cases h.2⟩

theorem sameCertificateStateDifferentOccurrence :
    NeitherEstablished e₁.selfClaims ∧ NeitherEstablished e₃.selfClaims ∧
    e₁.occurrence ≠ e₃.occurrence :=
  ⟨⟨id, id⟩, ⟨id, id⟩, by decide⟩

theorem bothEstablishmentsMayFail :
    ¬ noCertificates.positive ∧ ¬ noCertificates.negative :=
  ⟨id, id⟩

/-- Records of acquired evidence are separate from propositions about
establishability. No completeness of the observation log is assumed. -/
structure EvidenceLog where
  positiveSeen : Bool
  negativeSeen : Bool

def emptyLog : EvidenceLog := ⟨false, false⟩

def Sound (log : EvidenceLog) (claims : Claims) : Prop :=
  (log.positiveSeen = true → claims.positive) ∧
  (log.negativeSeen = true → claims.negative)

theorem unseenPositiveStillEstablishable :
    emptyLog.positiveSeen = false ∧
    Sound emptyLog positiveCertificate ∧ positiveCertificate.positive :=
  ⟨rfl, ⟨fun _ => True.intro, fun h => Bool.noConfusion h⟩, True.intro⟩

theorem unseenNegativeStillEstablishable :
    emptyLog.negativeSeen = false ∧
    Sound emptyLog negativeCertificate ∧ negativeCertificate.negative :=
  ⟨rfl, ⟨fun h => Bool.noConfusion h, fun _ => True.intro⟩, True.intro⟩

theorem negativeReceiptNeedsSoundness (log : EvidenceLog) (claims : Claims)
    (h : Sound log claims) (receipt : log.negativeSeen = true) :
    claims.negative := h.2 receipt

end Madhyamaka.Ch23V03

#eval Lean.versionString
#print axioms Madhyamaka.Ch23V03.transferWithBridges
#print axioms Madhyamaka.Ch23V03.positiveBridgeAloneInsufficient
#print axioms Madhyamaka.Ch23V03.negativeBridgeAloneInsufficient
#print axioms Madhyamaka.Ch23V03.occurrenceWithoutSelfCertificates
#print axioms Madhyamaka.Ch23V03.attributionWithoutSelfCertificates
#print axioms Madhyamaka.Ch23V03.sameReportDifferentAttribution
#print axioms Madhyamaka.Ch23V03.sameCertificateStateDifferentOccurrence
#print axioms Madhyamaka.Ch23V03.bothEstablishmentsMayFail
#print axioms Madhyamaka.Ch23V03.unseenPositiveStillEstablishable
#print axioms Madhyamaka.Ch23V03.unseenNegativeStillEstablishable
#print axioms Madhyamaka.Ch23V03.negativeReceiptNeedsSoundness
