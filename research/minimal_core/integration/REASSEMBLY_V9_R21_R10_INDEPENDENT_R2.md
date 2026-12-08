# R21 R10 independent R2 — representation boundary correction

R1 run 48049257951 FAILURE at independent_organization; retained failure head 991a7746192c29ead32b4b1d569ff1b1073ca0c4. The failed sequential product has the same Git blob bb1f2002d8cd5668ae25607e63f126f8c5226a46 as Sandbox. Full job log (4,690 lines) checked; no further phases executed in R1.

Source inspection: ObservationContext.to_dict uses dataclasses.asdict and retains tuple targets/weights, while JSON deserialization produces lists. R1 mixed live Python object equality with stored JSON equality. R2 reproduces this distinction at each of 16 stages and requires full canonical serialized byte equality plus unchanged independent coordinate checks. Any canonical mismatch is retained as a diagnostic and fails certification. No application runtime or Sandbox candidate changes. R1 code, workflow and failure bytes remain unchanged.

Re-evaluate the failed product bytes, all original independent checks (103 evidence members, 24 product roots, native regeneration, 32 lifecycle decisions, 52 additional refusals), and normal/optimized output equality. R2 is a candidate until actual success and permanent receipt. No extension of authority or weakening of evidence.
