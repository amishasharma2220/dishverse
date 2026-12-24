# Verification and review policy

From the master specification and the Phase 2.3 and 2.4 decisions. The master specification holds the full definitions.

## Recipe statuses

| Status | Meaning |
|---|---|
| Draft | Written, not yet checked against sources |
| Source verified | Every characteristic claim the recipe relies on is Verified with at least two independent credible sources and no exception (D-058) |
| Editorial reviewed | Instructions, quantities, timings, units, food safety and originality of wording reviewed against the editorial checklist |
| Kitchen tested | Someone has actually cooked this version from the page, and it worked |

- A recipe's status is derived from recorded verification events. It is never set by hand.
- Cultural review, source verification and kitchen testing are separate processes.
- Only Editorial reviewed or higher goes live in version 1.
- A recipe is never labelled Kitchen tested unless it has really been cooked. Cross-checking sources does not prove a recipe works.

## Recipe versions

- Recipe versions are immutable.
- A material change to ingredients, quantities, servings, temperatures, times or instructions creates a new version.
- A new version starts at Draft and must be verified, reviewed and tested afresh. It never inherits the verification status, editorial review, kitchen test or cultural review of the version it replaces.
- Non-material metadata corrections are allowed in place and recorded in an audit log.

## Claim status

- A claim's evidence status (verified, single-source, disputed, unsupported) and historical status (established, widely held, contested, unsupported) are assigned by an editor with a written rationale and the evidence attached.
- Source counts inform that judgement but never set the status automatically.
- Independence is assessed per claim: sources that repeat one original account count once for that claim.
- Single-source claims and claims with a documented exception can be shown as labelled facts, but they never give a recipe Source verified (D-058).

## When evidence changes (D-059)

- If evidence that an approval rested on changes, the claim and its characteristics lose their approval, every version relying on the claim loses Source verified automatically, and live recipes leave the site until they are verified, reviewed and published again.
- Changes that count: a source removed or moved to another claim, a changed stance or independence group, a changed page reference or paraphrase, a contradicting, qualifying or legend source added, an exception added or removed, a cited source weakened (lower credibility, no longer read in full, marked no use, replaced or restricted), a cited source that now points to a different document (title, author, publisher, URL, DOI, ISBN, archive or interview reference, type or publication date changed), or the claim's statement, subject or evidence status edited. This includes anything found while re-reading a source.
- Only clerical corrections are exempt: the same letters and digits with only case, spacing or punctuation changed (for example "p.12" to "p. 12"). A new retrieval date, a stronger source and new supporting evidence for a sound claim also need no fresh review.
- Each automatic step is recorded as automatic, with no editor named.

## Cultural review

- Recorded separately from the recipe status, as: not reviewed, reviewed by a community member, or reviewed by a subject expert.
- Each review records the reviewer, their relationship to the cuisine and the date, and needs their consent to be credited.
- Dishverse never claims a review that did not happen. An author's own background does not count as a review of their own work.
- A recipe of a regional variant goes live only while the variant's latest cultural review endorses it (endorsed, or endorsed with changes). A later review that does not endorse the variant withdraws its recipes automatically (D-060).

## Allergens and comparisons

- Allergen status is contains, does not contain, or unknown. Allergen-free status is never inferred.
- A composite ingredient without a declared composition has unknown allergen status.
- Ingredient comparisons use three states: exact match, related, different.

## Saving and publishing

Validation rules distinguish what blocks saving a draft from what blocks publishing or raising a status. Most checks block only publishing.
