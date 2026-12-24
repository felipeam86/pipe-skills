const where = {
  idea: ["No issue yet", "Idea"],
  advice: ["No issue yet", "Getting an opinion"],
  walkthrough: ["No issue yet", "Reading a walkthrough"],
  interview: ["No issue yet", "Being interviewed"],
  draft: ["No issue yet", "Draft shown to you"],
  waiting: ["Todo", "Waiting"],
  backlog: ["Backlog", "Judged not worth it"],
  building: ["In Progress", "Building in steps"],
  replanning: ["In Progress", "Rewriting the plan"],
  reviewing: ["In Progress", "Under review"],
  selfReview: ["In Progress", "Under review"],
  stuck: ["In Progress", "Review paused"],
  unresolved: ["In Review", "Unmerged, authorization unconfirmed"],
  gate: ["In Review", "At the merge gate"],
  done: ["Done", "Merged and closed"],
  closed: ["Done", "Closed, the code already does it"],
  canceled: ["Canceled", "Canceled"],
  skipped: ["Todo", "Skipped, verdict in autopilot report"],
};
export const state = (v) => {
  if (v.sub === "stuck" && v.warned) return ["In Progress", "Warned the review is not clean"];
  if (v.sub === "verdicts") return [v.status, "Verdicts shown to you"];
  return where[v.sub];
};

const phase = {
  idea: "talk", advice: "talk", walkthrough: "talk", interview: "talk", draft: "specify",
  waiting: "specify", backlog: "specify", skipped: "specify",
  building: "build", replanning: "build", stuck: "build",
  reviewing: "review", selfReview: "review", gate: "review", unresolved: "review", done: "ship",
  verdicts: "sweep", closed: "sweep", canceled: "sweep",
};
export const group = (v) => phase[v.sub];
export const colors = { talk: "purple", specify: "blue", build: "orange", review: "yellow", ship: "teal", sweep: "tan" };
export const title = "One piece of work, from idea to merge";

const labels = {
  YouAskForAdvice: "you ask for an opinion (/advise)",
  YouAskForAWalkthrough: "you ask for a walkthrough (/walkthrough)",
  YouAskForAnInterview: "you ask for an interview (/interview)",
  YouRunDefine: "you run /define",
  YouGiveTheGoToFile: "you give the go, the agent files the issue",
  YouRunImplement: "you run /implement",
  AutopilotTakesIt: "/autopilot takes a named ID or labeled Todo, /assess says current",
  AutopilotSkipsAStaleIssue: "/autopilot skips it, /assess says not current",
  AutopilotJudgesItNotWorthIt: "autopilot judges it not worth its cost",
  YouMoveItBackToTodo: "you move it back to Todo",
  ADiscoveryChangesThePlan: "a discovery changes the plan",
  TheIssueIsRewritten: "the issue is rewritten (/final-state)",
  ReviewWithFreshAgent: "a fresh agent reviews the commit [when available]",
  ReviewInSession: "the same session reviews it [otherwise]",
  TheReviewFindsWorkToFix: "a finding is worth another round",
  TheFindingsComeBackInOneArea: "findings come back in one area, the agent changes its method",
  TheReviewIsClean: "no finding is worth another round",
  TheReviewDoesNotConverge: "three review rounds pass or the method needs your input",
  YouAnswerAndTheWorkContinues: "the agent asks you and continues after your answer",
  YouRunShipAndGiveTheGo: "you run /ship and give the go",
  AutopilotLosesAuthorization: "/autopilot cannot confirm project and label",
  AutopilotShipsIt: "/autopilot confirms authorization and ships it",
  TheAgentWarnsTheReviewIsNotClean: "you run /ship",
  YouGiveTheGoAnyway: "you give the go anyway",
  YouRunAssessOrSweep: "you run /assess or /sweep",
  YouApproveCurrentOrDrifted: "you approve current or drifted",
  YouApproveDone: "you approve done",
  YouApproveSupersededOrObsolete: "you approve superseded or obsolete",
  YouRejectTheVerdict: "you reject it",
  Finished: null,
};
export const step = (action) => labels[action];
