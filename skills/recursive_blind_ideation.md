# Recursive Blind Ideation

Develop a project theme (for example "I want to build an app like X") into a proposal document by applying the Blind Ideation skill recursively, as a tree. Each node is one blind ideation run; the ideas selected at a node become the themes of its child nodes; branches stop when an idea is concrete enough; every leaf then gets a validation discussion; and the finished tree compiles into a proposal.

This skill builds on Blind Ideation (sealed generation and evaluation, interpretation memo, counterargument round) and runs under the same Gemini rules (dedicated side chat Geminiと会話, Flash-Lite only, turn and token caps, safety rules in the Gemini connector doc).

## When this applies

- The user wants a project or app proposal grown from a theme through structured, branching ideation, ending in a proposal document.
- A single brainstorm on one theme uses Blind Ideation directly. Ordinary Gemini conversation uses the Gemini Conversation skill.

## Tree and node lifecycle

- One node = one blind ideation run under Blind Ideation v2: interpretation memo, sealed generation, reveal and compare, sealed evaluation, protected unique-ideas list.
- The root node's theme is the user's project theme. A child node's theme is a selected parent idea plus the node's question (for example "features of <concept>", then "details of <feature>").
- Keep one tree file per project as the source of truth, updated after every node: node id, parent, theme, both sealed lists, sealed evaluations, selections, leaf judgements with reasons, discussion verdicts, and rejected ideas with their reasons. A run can stop and resume from this file.

## Selection authority

- Major branches — the root concept selection and anything that changes the project's direction — are selected by the user.
- Detail-level selections are shortlisted by muse from the sealed evaluations and presented to the user in one batch for approval or replacement. Do not stop the user at every node.
- Leaf judgements (below) are shown at the same batch-approval points and can be overridden there ("split this further" / "stop here").

## Termination — the concreteness test

A selected idea becomes a leaf when all three checks pass:

1. It can be stated in one sentence as a single implementable unit (a feature, a screen, a mechanism).
2. Splitting it further would produce only "how to build" implementation details, not new "what to build" choices.
3. It can go directly into a validation discussion: its necessity, premises and cost can be argued as it stands.

muse judges the checks, with the reason for each judgement recorded in the tree file. Safety rails exist only as emergency brakes, not as the primary rule: maximum depth 5, maximum 12 nodes per project. Say so when a rail is what stopped a branch.

## Leaf validation discussion

- A leaf gets a discussion, not more ideation, in counterargument-round format: the strongest objection, a premise check, missing perspectives, and a verdict for each leaf — pass, revise, or reject.
- Only leaves that pass enter the proposal as features. Rejected leaves stay in the tree record with their reasons.

## Proposal compilation

When every branch has terminated and every leaf has been discussed, compile the proposal from the tree file:

- Overview: the selected concept and why it won.
- Features: the passed leaves, each with its rationale and discussion outcome.
- Rejected ideas and the reasons they were cut (this record is a strength of the method — keep it).
- Open issues: anything left unresolved by the counterargument rounds.
- Suggested next steps.

Save the proposal under ~/workspace/your_files/ and attach it with the summary.

## Budget honesty

- Each node costs roughly 2–4 Gemini bridge calls. At every batch approval, report the running counts (nodes done, bridge calls used) so the user can see the cost of expanding further before approving it.

## Available connectors

- [Gemini](~/workspace/custom-connectors/custom.gemini/CONNECTOR.md) for the bridge script, the model limits and the agreed conversation rules.

- Use `muse.connector_search` to find other connectors and `muse.skill_search` to find related skills.
