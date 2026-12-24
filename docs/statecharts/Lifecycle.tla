---- MODULE Lifecycle ----
\* The lifecycle of one piece of work through the pipe-skills pipeline.
\* status is the state of the issue in the tracker, sub is where the work is inside it.
VARIABLES status, sub, mode, defineGo, filed, reviewClean, warned, shipGo, merged, isFollowup, followups, versionBumped, verdictGo, verdictApplied
vars == <<status, sub, mode, defineGo, filed, reviewClean, warned, shipGo, merged, isFollowup, followups, versionBumped, verdictGo, verdictApplied>>
rest == <<mode, defineGo, filed, reviewClean, warned, shipGo, merged, isFollowup, followups, versionBumped, verdictGo, verdictApplied>>

Init ==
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
    /\ UNCHANGED <<mode, reviewClean, warned, shipGo, merged, isFollowup, followups, versionBumped, verdictGo, verdictApplied>>

YouRunImplement ==
    /\ sub \in {"waiting", "backlog", "skipped"} /\ Move("In Progress", "building")
    /\ mode' = "manual"
    /\ UNCHANGED <<defineGo, filed, reviewClean, warned, shipGo, merged, isFollowup, followups, versionBumped, verdictGo, verdictApplied>>

TheAutopilotTakesIt ==
    /\ sub \in {"waiting", "skipped"} /\ Move("In Progress", "building")
    /\ mode' = "auto"
    /\ UNCHANGED <<defineGo, filed, reviewClean, warned, shipGo, merged, isFollowup, followups, versionBumped, verdictGo, verdictApplied>>

\* The loop has no user to approve a verdict, so it changes nothing on a stale issue.
TheAutopilotSkipsAStaleIssue ==
    /\ sub = "waiting" /\ sub' = "skipped" /\ UNCHANGED status
    /\ UNCHANGED rest

TheSubagentJudgesItNotWorthIt ==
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

TheStepsAreCommitted ==
    /\ sub = "building" /\ Move("In Progress", "reviewing")
    /\ UNCHANGED rest

\* implement changes its own method, not the issue, before it adds more guards in one area. When it asks the user instead, that is TheReviewDoesNotConverge.
TheFindingsComeBackInOneArea ==
    /\ sub = "reviewing" /\ Move("In Progress", "building")
    /\ UNCHANGED rest

TheReviewFindsWorkToFix ==
    /\ sub = "reviewing" /\ Move("In Progress", "building")
    /\ UNCHANGED rest

TheReviewIsClean ==
    /\ sub = "reviewing" /\ Move("In Review", "gate")
    /\ reviewClean' = TRUE
    /\ UNCHANGED <<mode, defineGo, filed, warned, shipGo, merged, isFollowup, followups, versionBumped, verdictGo, verdictApplied>>

TheReviewDoesNotConverge ==
    /\ sub = "reviewing" /\ Move("In Progress", "stuck")
    /\ UNCHANGED rest

YouAnswerAndTheWorkContinues ==
    /\ sub = "stuck" /\ mode = "manual" /\ Move("In Progress", "building")
    /\ warned' = FALSE
    /\ UNCHANGED <<mode, defineGo, filed, reviewClean, shipGo, merged, isFollowup, followups, versionBumped, verdictGo, verdictApplied>>

\* ship files a follow-up only when the closed issue is not itself a follow-up.
Ship ==
    /\ Move("Done", "done")
    /\ merged' = TRUE
    /\ followups' \in (IF isFollowup THEN {FALSE} ELSE BOOLEAN)
    /\ UNCHANGED <<mode, defineGo, filed, reviewClean, warned, isFollowup, versionBumped, verdictGo, verdictApplied>>

YouRunShipAndGiveTheGo ==
    /\ sub = "gate" /\ mode = "manual" /\ shipGo' = TRUE /\ Ship

\* autopilot ships without a go, also when it stops after 3 rounds.
TheSubagentShipsIt ==
    /\ sub \in {"gate", "stuck"} /\ mode = "auto" /\ Ship /\ UNCHANGED shipGo

ClaudeWarnsTheReviewIsNotClean ==
    /\ sub = "stuck" /\ mode = "manual" /\ ~warned /\ warned' = TRUE
    /\ UNCHANGED <<status, sub, mode, defineGo, filed, reviewClean, shipGo, merged, isFollowup, followups, versionBumped, verdictGo, verdictApplied>>

YouGiveTheGoAnyway ==
    /\ sub = "stuck" /\ warned /\ shipGo' = TRUE /\ Ship

\* assess and sweep report the verdicts, and nothing changes in the tracker before your go.
Resting == IF status = "Todo" THEN "waiting" ELSE "backlog"
noVerdict == <<mode, defineGo, filed, reviewClean, warned, shipGo, merged, isFollowup, followups, versionBumped>>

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
    /\ UNCHANGED <<verdictGo, verdictApplied>> /\ UNCHANGED noVerdict

Finished == sub \in {"done", "closed", "canceled"} /\ UNCHANGED vars

Next ==
    \/ YouAskForAdvice \/ YouAskForAWalkthrough \/ YouAskForAnInterview \/ YouRunDefine \/ YouGiveTheGoToFile
    \/ YouRunImplement \/ TheAutopilotTakesIt \/ TheAutopilotSkipsAStaleIssue \/ TheSubagentJudgesItNotWorthIt \/ YouMoveItBackToTodo
    \/ ADiscoveryChangesThePlan \/ TheIssueIsRewritten \/ TheStepsAreCommitted
    \/ TheReviewFindsWorkToFix \/ TheFindingsComeBackInOneArea \/ TheReviewIsClean \/ TheReviewDoesNotConverge \/ YouAnswerAndTheWorkContinues
    \/ YouRunShipAndGiveTheGo \/ TheSubagentShipsIt
    \/ ClaudeWarnsTheReviewIsNotClean \/ YouGiveTheGoAnyway
    \/ YouRunAssessOrSweep \/ YouApproveCurrentOrDrifted \/ YouApproveDone \/ YouApproveSupersededOrObsolete \/ YouRejectTheVerdict
    \/ Finished

Spec == Init /\ [][Next]_vars

\* Lifecycle-main.cfg keeps only the main path that you drive by hand, for the first chart of README.md.
MainPath == mode' /= "auto" /\ sub' \notin {"skipped", "verdicts", "backlog"} /\ ~warned'

NoMergeBeforeCleanReviewUnlessYouSawAWarningOrRanTheAutopilot == merged => (reviewClean \/ warned \/ mode = "auto")
NoMergeWithoutYourGo == merged => (shipGo \/ mode = "auto")
NoIssueBeforeYourGo == filed => defineGo
DoneOnlyAfterMergeOrAnApprovedDoneVerdict == status = "Done" => (merged \/ (sub = "closed" /\ verdictGo))
NoVerdictAppliedWithoutYourGo == verdictApplied => verdictGo
ASkippedIssueStaysInTodo == sub = "skipped" => status = "Todo"
FollowUpsOnlyFromShipAndNeverFromAFollowUp == followups => (merged /\ ~isFollowup)
NoVersionBumpOrRelease == ~versionBumped
====
