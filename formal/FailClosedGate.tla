\* SPDX-FileCopyrightText: 2026 TITAN Capital Forensics LLC
\*
\* SPDX-License-Identifier: Apache-2.0
------------------------- MODULE FailClosedGate -------------------------
(*
 * Scoped finite-state formal model of verify_titan_ed25519_workpaper_hash.
 * Proves fail-closed safety invariants under exhaustive TLC model checking:
 *   1. FailClosedVerified: verified = TRUE only when digest format, payload
 *      SHA-256 equality, canonical Ed25519 scalar (S < L), and signature
 *      verification ALL hold.
 *   2. TamperNeverVerified: any payload mismatch or invalid/non-canonical
 *      signature guarantees verified = FALSE and verdict /= VERIFIED.
 *)
EXTENDS Naturals

VARIABLES
    phase,
    hashValid,
    payloadMatch,
    sigSupplied,
    sigCanonical,
    sigValid,
    verified,
    verdict

vars == <<phase, hashValid, payloadMatch, sigSupplied, sigCanonical, sigValid, verified, verdict>>

Phases == {"INIT", "HASH_CHECKED", "SIG_CHECKED", "DONE"}
Verdicts == {"PENDING", "INPUT_REJECTED", "TAMPER_DETECTED", "UNVERIFIED_DIGEST_ONLY", "VERIFIED"}

TypeInvariant ==
    /\ phase \in Phases
    /\ hashValid \in BOOLEAN
    /\ payloadMatch \in BOOLEAN
    /\ sigSupplied \in BOOLEAN
    /\ sigCanonical \in BOOLEAN
    /\ sigValid \in BOOLEAN
    /\ verified \in BOOLEAN
    /\ verdict \in Verdicts

Init ==
    /\ phase = "INIT"
    /\ hashValid \in BOOLEAN
    /\ payloadMatch \in BOOLEAN
    /\ sigSupplied \in BOOLEAN
    /\ sigCanonical \in BOOLEAN
    /\ sigValid \in BOOLEAN
    /\ verified = FALSE
    /\ verdict = "PENDING"

CheckHash ==
    /\ phase = "INIT"
    /\ IF ~hashValid THEN
           (phase' = "DONE" /\ verified' = FALSE /\ verdict' = "INPUT_REJECTED")
       ELSE IF ~payloadMatch THEN
           (phase' = "DONE" /\ verified' = FALSE /\ verdict' = "TAMPER_DETECTED")
       ELSE
           (phase' = "HASH_CHECKED" /\ verified' = FALSE /\ verdict' = "PENDING")
    /\ UNCHANGED <<hashValid, payloadMatch, sigSupplied, sigCanonical, sigValid>>

CheckSignature ==
    /\ phase = "HASH_CHECKED"
    /\ IF ~sigSupplied THEN
           (phase' = "DONE" /\ verified' = FALSE /\ verdict' = "UNVERIFIED_DIGEST_ONLY")
       ELSE IF sigCanonical /\ sigValid THEN
           (phase' = "SIG_CHECKED" /\ verified' = TRUE /\ verdict' = "VERIFIED")
       ELSE
           (phase' = "DONE" /\ verified' = FALSE /\ verdict' = "TAMPER_DETECTED")
    /\ UNCHANGED <<hashValid, payloadMatch, sigSupplied, sigCanonical, sigValid>>

FinalizeVerified ==
    /\ phase = "SIG_CHECKED"
    /\ phase' = "DONE"
    /\ UNCHANGED <<hashValid, payloadMatch, sigSupplied, sigCanonical, sigValid, verified, verdict>>

StutterDone ==
    /\ phase = "DONE"
    /\ UNCHANGED vars

Next ==
    \/ CheckHash
    \/ CheckSignature
    \/ FinalizeVerified
    \/ StutterDone

Spec == Init /\ [][Next]_vars

FailClosedVerified ==
    (verified \/ verdict = "VERIFIED") =>
        (hashValid /\ payloadMatch /\ sigSupplied /\ sigCanonical /\ sigValid)

TamperNeverVerified ==
    (~payloadMatch \/ (sigSupplied /\ (~sigCanonical \/ ~sigValid))) =>
        (~verified /\ verdict /= "VERIFIED")

=========================================================================
