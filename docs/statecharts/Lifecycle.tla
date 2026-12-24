---- MODULE Lifecycle ----
\* The lifecycle of one piece of work through the pipe-skills pipeline.
\* status is the state of the issue in the tracker, sub is where the work is inside it.
VARIABLES scope, status, sub, mode, defineGo, filed, reviewClean, warned, shipGo, merged, isFollowup, followups, versionBumped, verdictGo, verdictApplied
vars == <<scope, status, sub, mode, defineGo, filed, reviewClean, warned, shipGo, merged, isFollowup, followups, versionBumped, verdictGo, verdictApplied>>
rest == <<scope, mode, defineGo, filed, reviewClean, warned, shipGo, merged, isFollowup, followups, versionBumped, verdictGo, verdictApplied>>

\* Frozen per issue. "otherIDs" includes labeled issues omitted from an explicit list.
Authorized == scope \in {"named", "labeled"}

Init ==
    /\ scope \in {"named", "otherIDs", "labeled", "unlabeled"}
    /\ status = "none" /\ sub = "idea" /\ mode = "none"
    /\ defineGo = FALSE /\ filed = FALSE /\ reviewClean = FALSE
    /\ warned = FALSE /\ shipGo = FALSE /\ merged = FALSE /\ followups = FALSE
    /\ isFollowup \in BOOLEAN
    /\ versionBumped = FALSE
    /\ verdictGo = FALSE /\ verdictApplied = FALSE

Move(st, s) == status' = st /\ sub' = s

YouAskForAdvice ==
    /\ sub = "idea" /\ Move("none", "advice")
    /\ UNCHANGED rest

YouAskForAWalkthrough ==
    /\ sub \in {"idea", "advice"} /\ Move("none", "walkthrough")
    /\ UNCHANGED rest

YouAskForAnInterview ==
    /\ sub \in {"idea", "advice", "walkthrough"} /\ Move("none", "interview")
    /\ UNCHANGED rest

YouRunDefine ==
    /\ sub \in {"idea", "advice", "walkthrough", "interview"} /\ Move("none", "draft")
    /\ UNCHANGED rest

YouGiveTheGoToFile ==
    /\ sub = "draft" /\ Move("Todo", "waiting")
    /\ defineGo' = TRUE /\ filed' = TRUE
    /\ UNCHANGED <<scope, mode, reviewClean, warned, shipGo, merged, isFollowup, followups, versionBumped, verdictGo, verdictApplied>>

YouRunImplement ==
    /\ sub \in {"waiting", "backlog", "skipped"} /\ Move("In Progress", "building")
    /\ mode' = "manual"
    /\ UNCHANGED <<scope, defineGo, filed, reviewClean, warned, shipGo, merged, isFollowup, followups, versionBumped, verdictGo, verdictApplied>>

AutopilotTakesIt ==
    /\ Authorized
    /\ sub \in {"waiting", "skipped"} /\ Move("In Progress", "building")
    /\ mode' = "auto"
    /\ UNCHANGED <<scope, defineGo, filed, reviewClean, warned, shipGo, merged, isFollowup, followups, versionBumped, verdictGo, verdictApplied>>

\* Autopilot has no user to approve a verdict, so it changes nothing on a stale issue.
AutopilotSkipsAStaleIssue ==
    /\ Authorized
    /\ sub = "waiting" /\ sub' = "skipped" /\ UNCHANGED status
    /\ UNCHANGED rest

AutopilotJudgesItNotWorthIt ==
    /\ Authorized
    /\ sub \in {"waiting", "skipped"} /\ Move("Backlog", "backlog")
    /\ UNCHANGED rest

YouMoveItBackToTodo ==
    /\ sub = "backlog" /\ Move("Todo", "waiting")
    /\ UNCHANGED rest

ADiscoveryChangesThePlan ==
    /\ sub = "building" /\ Move("In Progress", "replanning")
    /\ UNCHANGED rest

TheIssueIsRewritten ==
    /\ sub = "replanning" /\ Move("In Progress", "building")
    /\ UNCHANGED rest

ReviewWithFreshAgent ==
    /\ sub = "building" /\ Move("In Progress", "reviewing")
    /\ UNCHANGED rest

ReviewInSession ==
    /\ sub = "building" /\ Move("In Progress", "selfReview")
    /\ UNCHANGED rest

UnderReview == sub \in {"reviewing", "selfReview"}

TheFindingsComeBackInOneArea ==
    /\ UnderReview /\ Move("In Progress", "building")
    /\ UNCHANGED rest

TheReviewFindsWorkToFix ==
    /\ UnderReview /\ Move("In Progress", "building")
    /\ UNCHANGED rest

TheReviewIsClean ==
    /\ UnderReview /\ Move("In Review", "gate")
    /\ reviewClean' = TRUE
    /\ UNCHANGED <<scope, mode, defineGo, filed, warned, shipGo, merged, isFollowup, followups, versionBumped, verdictGo, verdictApplied>>

TheReviewDoesNotConverge ==
    /\ UnderReview /\ Move("In Progress", "stuck")
    /\ UNCHANGED rest

YouAnswerAndTheWorkContinues ==
    /\ sub = "stuck" /\ mode = "manual" /\ Move("In Progress", "building")
    /\ warned' = FALSE
    /\ UNCHANGED <<scope, mode, defineGo, filed, reviewClean, shipGo, merged, isFollowup, followups, versionBumped, verdictGo, verdictApplied>>

\* ship files a follow-up only when the closed issue is not itself a follow-up.
Ship ==
    /\ Move("Done", "done")
    /\ merged' = TRUE
    /\ followups' \in (IF isFollowup THEN {FALSE} ELSE BOOLEAN)
    /\ UNCHANGED <<scope, mode, defineGo, filed, reviewClean, warned, isFollowup, versionBumped, verdictGo, verdictApplied>>

YouRunShipAndGiveTheGo ==
    /\ sub = "gate" /\ mode = "manual" /\ shipGo' = TRUE /\ Ship

AutopilotLosesAuthorization ==
    /\ sub \in {"gate", "stuck"} /\ mode = "auto" /\ scope = "labeled"
    /\ Move("In Review", "unresolved") /\ UNCHANGED rest

AutopilotShipsIt ==
    /\ Authorized
    /\ sub \in {"gate", "stuck"} /\ mode = "auto" /\ Ship /\ UNCHANGED shipGo

TheAgentWarnsTheReviewIsNotClean ==
    /\ sub = "stuck" /\ mode = "manual" /\ ~warned /\ warned' = TRUE
    /\ UNCHANGED <<scope, status, sub, mode, defineGo, filed, reviewClean, shipGo, merged, isFollowup, followups, versionBumped, verdictGo, verdictApplied>>

YouGiveTheGoAnyway ==
    /\ sub = "stuck" /\ warned /\ shipGo' = TRUE /\ Ship

\* assess and sweep report the verdicts, and nothing changes in the tracker before your go.
Resting == IF status = "Todo" THEN "waiting" ELSE "backlog"
noVerdict == <<scope, mode, defineGo, filed, reviewClean, warned, shipGo, merged, isFollowup, followups, versionBumped>>

YouRunAssessOrSweep ==
    /\ sub \in {"waiting", "backlog", "skipped"} /\ sub' = "verdicts" /\ UNCHANGED status
    /\ verdictGo' = FALSE /\ verdictApplied' = FALSE
    /\ UNCHANGED noVerdict

YouApproveCurrentOrDrifted ==
    /\ sub = "verdicts" /\ sub' = Resting /\ UNCHANGED status
    /\ verdictGo' = TRUE /\ verdictApplied' = TRUE
    /\ UNCHANGED noVerdict

YouApproveDone ==
    /\ sub = "verdicts" /\ Move("Done", "closed")
    /\ verdictGo' = TRUE /\ verdictApplied' = TRUE
    /\ UNCHANGED noVerdict

YouApproveSupersededOrObsolete ==
    /\ sub = "verdicts" /\ Move("Canceled", "canceled")
    /\ verdictGo' = TRUE /\ verdictApplied' = TRUE
    /\ UNCHANGED noVerdict

YouRejectTheVerdict ==
    /\ sub = "verdicts" /\ sub' = Resting /\ UNCHANGED status
    /\ UNCHANGED <<scope, verdictGo, verdictApplied>> /\ UNCHANGED noVerdict

Finished == sub \in {"done", "closed", "canceled", "unresolved"} /\ UNCHANGED vars

Next ==
    \/ YouAskForAdvice \/ YouAskForAWalkthrough \/ YouAskForAnInterview \/ YouRunDefine \/ YouGiveTheGoToFile
    \/ YouRunImplement \/ AutopilotTakesIt \/ AutopilotSkipsAStaleIssue \/ AutopilotJudgesItNotWorthIt \/ YouMoveItBackToTodo
    \/ ADiscoveryChangesThePlan \/ TheIssueIsRewritten \/ ReviewWithFreshAgent \/ ReviewInSession
    \/ TheReviewFindsWorkToFix \/ TheFindingsComeBackInOneArea \/ TheReviewIsClean \/ TheReviewDoesNotConverge \/ YouAnswerAndTheWorkContinues
    \/ YouRunShipAndGiveTheGo \/ AutopilotShipsIt \/ AutopilotLosesAuthorization
    \/ TheAgentWarnsTheReviewIsNotClean \/ YouGiveTheGoAnyway
    \/ YouRunAssessOrSweep \/ YouApproveCurrentOrDrifted \/ YouApproveDone \/ YouApproveSupersededOrObsolete \/ YouRejectTheVerdict
    \/ Finished

Spec == Init /\ [][Next]_vars

\* Lifecycle-main.cfg keeps only the main path that you drive by hand, for the first chart of README.md.
MainPath == mode' /= "auto" /\ sub' \notin {"skipped", "verdicts", "backlog"} /\ ~warned'

OnlyAuthorizedWorkRunsOnAutopilot == (mode = "auto" \/ sub \in {"skipped", "backlog"}) => Authorized
NoMergeBeforeCleanReviewUnlessYouSawAWarningOrRanAutopilot == merged => (reviewClean \/ warned \/ mode = "auto")
NoMergeWithoutYourGo == merged => (shipGo \/ mode = "auto")
NoIssueBeforeYourGo == filed => defineGo
DoneOnlyAfterMergeOrAnApprovedDoneVerdict == status = "Done" => (merged \/ (sub = "closed" /\ verdictGo))
NoVerdictAppliedWithoutYourGo == verdictApplied => verdictGo
ASkippedIssueStaysInTodo == sub = "skipped" => status = "Todo"
FollowUpsOnlyFromShipAndNeverFromAFollowUp == followups => (merged /\ ~isFollowup)
NoVersionBumpOrRelease == ~versionBumped
====
