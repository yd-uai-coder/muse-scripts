# Blind Ideation

Generate ideas with Gemini without anchoring: both sides produce their lists blind, like writing on flip cards and revealing them on "se-no". Anchoring comes from generating while seeing the other side's ideas, not from clock simultaneity, so informational independence is enough.

Version 2 (revised 2026-11-26, adopted by the user): the sealed-envelope core is unchanged, but v2 adds guards for the two holes Gemini independently identified in a blind second run on anchoring countermeasures themselves — theme-wording framing (prompt anchoring) before generation, and homogenisation after the reveal. That run's record is at ~/workspace/your_files/blind-ideation-anchoring-2026-11-26.md. The structure is now: double blind (generation AND evaluation are both sealed) plus post-reveal guards.

Amendment (2026-11-26, from the user's consultation with muse after the v2 runs): two additions — an interpretation memo before every run, and a counterargument round after the narrowing converges. Both are specified below.

Amendment 2 (2026-11-26, user instruction after the AI-adoption run): persona assignments are part of the interpretation memo. The user wants the assignments specified in advance and open to discussion before the run starts, because which viewpoints are assigned is itself an interesting design choice.

## When this applies

- The user wants muse and Gemini to brainstorm the same theme and compare results, rather than one side reacting to the other's ideas.
- For ordinary Gemini conversation or a review of an existing draft, use the Gemini Conversation skill instead. Blind ideation runs inside the same rules (dedicated side chat Geminiと会話, Flash-Lite only, turn and token caps, safety rules in the Gemini connector doc).

## Procedure

### Before anything — the interpretation memo (every run)

Before the frame is fixed, muse presents an interpretation memo to the user and starts only after the user approves or corrects it. The memo has three parts:

- **Theme**: the user's own words, verbatim.
- **muse's interpretation**: the background and premises muse intends to convey to Gemini, written separately from the theme so the user can see exactly what muse added. This is where misreadings are caught before they reach Gemini.
- **Format and length**: number of ideas, format constraints, round trips, and the counterargument round (on or off — default on, because the user may forget to specify).
- **Persona assignments** (when personas / thinking frames will be used): the proposed assignment for each side — muse's and Gemini's — written into the memo so the user can review, discuss, and change them before the run. Disclosure rule: the user sees both assignments; each AI side is told only its own. muse's persona is never sent to Gemini, and Gemini is not told what muse's frame is.

There is no standing "keep this vague" field: leaving part of the background deliberately open is not always wanted, so the user points it out from the memo when it applies.

### Before generation — framing guards

1. **Fix the frame first.** Theme, number of ideas, and format constraints (length, viewpoint, must-include conditions) are agreed with the user before anything is generated. The theme text is the only shared input; it is the question, not an answer, so it may be shared openly.
2. **Keep the theme minimal and neutral, and paraphrase it privately.** Theme wording itself anchors (framing effect), so write the theme as a short, neutral statement, ideally written by the user. Before generating, each side restates the theme in its own words, and that paraphrase is NOT shared with the other side — it is a private step to loosen the original wording's grip.
3. **Optionally assign different personas / thinking frames in advance.** When extra diversity is wanted, give each side a different persona or thinking framework before generation. The assignments are proposed in the interpretation memo and approved by the user first (Amendment 2); they are not disclosed to the other AI side — Gemini receives only its own assignment, and muse's stays in his sealed file.

### Generation — the sealed blind (core, unchanged from v1)

4. **muse writes and seals his list first.** Before any Gemini call, muse generates his own idea list from the theme alone and saves it to a file (under the run's working files). Once saved, the list is fixed: no edits after seeing Gemini's output. The save order is provable from the file timestamp and the bridge audit log.
5. **Ask Gemini blind.** Through the Gemini bridge, send only the theme and the format constraints — never muse's list, not even a hint of its direction. Gemini generates its list without knowing muse's exists.

### Reveal — compare, then evaluate blind again

6. **Reveal both and compare.** Present the two lists side by side and organise them into: common points (independently reached by both — strong candidates), differences (a gap in viewpoint), and unique ideas from each side. This comparison is mechanical organisation, not evaluation.
7. **Seal the evaluations before discussing (double blind).** The reveal itself creates a second anchoring risk: the first evaluation spoken aloud pulls the other side. So before any open discussion, each side independently writes its own shortlist / pick and reasons and seals it — muse saves his evaluation to a file before asking Gemini for its evaluation through the bridge — and only then are the evaluations revealed to each other.
8. **Protect the unique ideas.** Keep each side's unique ideas on a protected list until the end of the narrowing. Do not let them be merged away early into the common ideas.

### Narrow down together

9. **Open discussion last.** From here the process is open: muse and Gemini may react to both lists and both sealed evaluations, combine, and refine, within the remaining Gemini conversation turns. Evaluation criteria and the final pick stay with the user.
10. **Counterargument round (default on, per the memo).** AI discussion converges too smoothly: agreement in the open phase is weak evidence, because both sides have seen each other's reasoning. So after the narrowing converges and before the result is finalised, run exactly one counterargument round. Each side raises the single strongest counterargument to the consensus — premise checks ("what is this discussion assuming?") and missing perspectives first, ahead of direct opposition. An objection counts only if it names concrete conditions under which the consensus breaks; performed dissent without a break condition is theatre and does not count. Every objection receives a verdict — adopt and revise the consensus, reject it with a counter, or leave it to the user's judgement — and once the verdicts are given the round is over: no re-rebuttals. If the memo sets the round off, skip this step.

## Post-reveal toolbox — differentiation and verification only

These Gemini-proposed tools are powerful but destructive if used too early, so they are restricted to a deliberate differentiation round after the reveal, or to verification of a near-final idea. Never use them in the initial generation.

- **Negative prompting (forbid similarity to already-listed ideas).** Banned during initial generation: independently converged common points are the strongest signal in the whole method, and forbidding similarity would destroy that signal. Use only in a post-reveal differentiation round whose explicit purpose is to explore the space away from the common core.
- **Critical reinterpretation (blind-spot / reverse analysis).** Analyse a revealed idea's blind spots and its reverse to provoke counter-ideas, in the differentiation or verification phase.
- **Abstraction lift.** Raise a concrete revealed idea to its abstract concept, then break it back down into different concrete forms, in the differentiation or verification phase.

## Honest limits to state when proposing this

- The theme wording still frames the question. The private paraphrase (step 2) mitigates this but cannot remove it — same as a facilitator reading the theme aloud.
- muse performs the comparison step, so his taste can enter there; offer to hand the organised comparison to the user without muse's ranking when they want it clean.
- True parallel generation (a subagent querying Gemini while muse drafts) is possible but unnecessary: independence of inputs, not simultaneity, is what prevents anchoring.
- Even with every guard in place, the final integration is a human judgement, and the user's own subjective bias at that stage cannot be eliminated (Gemini's closing reservation in the v2 run).

## Report

- Deliver both sealed lists verbatim, the common/difference/unique organisation, the sealed evaluations, and how the narrowing landed. Save the full record under ~/workspace/your_files/ and attach it.
- State that muse's list was sealed before the Gemini call, in one line.
- Note which v2 guards were used in the run (private paraphrase, persona assignment, sealed evaluation, protected list, any toolbox tools).
- Note whether the counterargument round ran, the objections raised, and their verdicts.

## Available connectors

- [Gemini](~/workspace/custom-connectors/custom.gemini/CONNECTOR.md) for the bridge script, the model limits and the agreed conversation rules.

- Use `muse.skill_search` to find other connectors and `muse.skill_search` to find related skills.
