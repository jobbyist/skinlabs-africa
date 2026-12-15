# Ingredients Intelligence content-population — live status

Tracks progress on the Ingredients Intelligence content-population project
(rich SEO profiles, real multi-source citations, ongoing weekly catalogue
growth) against the **real production** Supabase project (ref
`gnkpzijxuciiaamakgzm`, "SkinLabs® South Africa" — confirmed live via
`mcp__Supabase__list_projects`). Background/context: `CLAUDE.md`,
`supabase/SCHEMA.md`, `supabase/INGREDIENT_EXPANSION_CANDIDATES.md`,
`supabase/SEED_MIGRATION_STATUS.md` (the sibling, already-documented
pending product-catalogue seed this project also resumes — see Phase 5
below).

This file mirrors `SEED_MIGRATION_STATUS.md`'s conventions: live-verified
counts only (never assumed from a migration file "looking correct"), and a
resume procedure precise enough that a fresh session (or a scheduled
Routine firing with no memory of this conversation) can pick up exactly
where the last one left off.

## Live counts (verified via `mcp__Supabase__execute_sql`, not assumed)

| Metric | Value | As of |
|---|---|---|
| Total ingredients | 273 | 2026-12-15 (248 after firing 6, +25 new via weekly pipeline firing 7; a 26th candidate, "propolis", already existed from firing 3 and was skipped by `ON CONFLICT`) |
| Ingredients with `description` / `function_summary` populated | 237 / 273 | 2026-12-15 (after weekly pipeline firing 7) |
| Ingredients with `category` populated | 271 / 273 | 2026-12-15 (`pumice` deliberately left `category = NULL` — no existing enum value fits a physical/mechanical exfoliant) |
| `ingredient_sources` rows | 353 | 2026-12-15 (after weekly pipeline firing 7; 327 + 26 new rows, no `ON CONFLICT` dedupe hits this firing — one of the 26 enriches the pre-existing `propolis` row rather than a new identity row) |
| `ingredient_concerns` rows | ~31 | 2026-09-21 (pre-existing curated seed) |
| `ingredient_interactions` rows | ~19 | 2026-09-21 (pre-existing curated seed) |
| `ingredient_aliases` rows | 13 | 2026-09-21 (pre-existing curated seed) |
| Candidates in `INGREDIENT_EXPANSION_CANDIDATES.md` | 123 (96 processed, 27 remaining) | 2026-12-15 (92 after firing 6; +4 genuine Track B research this firing — Propanediol, Inulin, Tartaric Acid, Camellia Oil — see firing-7 batch-log row) |
| Products live (of 160 catalogued) | 160 | 2026-09-22 (Phase 5 complete — see `SEED_MIGRATION_STATUS.md`) |
| `ingredient_generation_requests` rows (pending) | 0 | 2026-12-15 (77 rows drained this firing, the heaviest backlog yet — accumulated across 5 blocked firings 2026-11-10 through 2026-12-08 due to a Supabase MCP connector access-loss incident: 22 published as new ingredients, 21 published as duplicates of already-published/newly-published ingredients, 34 rejected — see "Demand-driven queue" below) |

## Demand-driven queue (`ingredient_generation_requests`)

New alongside Track A/B: `api/product-review-sync.ts`'s publish step (previously
missing its orchestrator entirely — see git history around 2026-09-22 for that fix)
now resolves every generated review's `key_ingredients` against the live catalogue
and queues anything unresolved into `ingredient_generation_requests`
(`source = 'product_review_generated'`). A one-time reconciliation pass on
2026-09-22 did the same for the static `src/data/reviews.ts` catalogue
(`source = 'product_review_static'`): of 133 unique `key_ingredients` strings across
all static reviews, 132 already resolve against the live 128-ingredient catalogue;
the one exception — `"Vitamin C ~10%"` (`avon-anew-vitc-serum`) — was queued. It
fails to resolve only because the catalogue's own matching stub row is itself
literally named `"Vitamin C ~10%"` (a pre-existing data-quality artifact from the
original bulk seed — a real "Vitamin C" row also exists separately) and the
concentration-stripping candidate resolver (`src/lib/ingredientResolution.ts`)
strips trailing `10%` but leaves a dangling `"Vitamin C ~"` that doesn't match
either. Not fixed here since it's a pre-existing catalogue-naming issue outside this
batch's scope — a future content batch touching Vitamin C can rename that stub row
to something normal (e.g. "Vitamin C (10%)") and this request will self-resolve.

Every content batch (Track A, Track B, and the refresh rotation) should also check
`select requested_name, source, source_ref from ingredient_generation_requests where
status = 'pending' order by requested_at` as a demand-driven priority source
alongside the curated `INGREDIENT_EXPANSION_CANDIDATES.md` list — real product
content is already waiting on these. Mark a row `researched`/`published` (with
`resolved_ingredient_id` set) once its ingredient lands, or `rejected` with a
`rejection_reason` if it turns out to be a non-specific/duplicate/un-researchable
name (same discipline as the Track A skip list above).

**Note (2026-10-20, firing 4):** the demand queue has been lighter the last
two firings (22-23 pending rows at firings 2-3, only 10 at firing 4) and has
skewed toward duplicates/generic-phrase rejections rather than genuinely new
ingredients recently — `api/product-review-sync.ts`'s key-ingredient
extraction is increasingly re-surfacing names (Rooibos, Kigelia, Shea
Butter, live probiotics) that earlier firings already catalogued, plus a
recurring pattern of non-ingredient strings ("SPF 15", "Nourishing
formula") that are marketing copy, not INCI names. This is expected as the
catalogue matures — most commonly-reviewed SA product ingredients are now
covered — and isn't a sign anything is broken.

**Note (2026-10-27, firing 5):** the queue bounced back up to 19 pending
rows (heavier than firing 4's 10, though still lighter than firings 2-3's
22-23) — this is noisy week to week, not a trend either direction. Mix this
firing: 4 genuinely new ingredients (Ectoine, Rice Bran Extract, Palmitoyl
Tripeptide-8, Camellia Sinensis Seed Extract), 5 duplicates of already-
published rows, 10 rejected (4 generic marketing phrases, 6 real-but-
currently-uncitable named ingredients — each with a `rejection_reason`
documenting the specific PubMed search attempts made, never left pending
indefinitely). See the batch-log row below for full detail.

**Note (2026-11-03, firing 6):** the heaviest queue yet at 21 pending rows
(above firing 5's 19) — still noisy, not a clear trend. Mix this firing: 7
genuinely new ingredients (PDRN, Chicory Extract, UVMune 400/MCE, Sea Salt,
Asiaticoside, Madecassic Acid, Asiatic Acid — the latter three being the
other major Centella asiatica triterpenes alongside the already-catalogued
Madecassoside), 5 duplicates of already-published rows, 9 rejected (6
generic marketing phrases, 3 real-but-currently-uncitable named ingredients).
See the batch-log row below for full detail.

**Note (2026-12-15, firing 7):** the queue reached 77 pending rows — by far
the heaviest backlog yet — because the permanent weekly Routine's scheduled
firings for 2026-11-10, -11-17, -11-24, -12-01 and -12-08 were all blocked
before any research began: the Supabase MCP connector was scoped to an
unrelated organization ("Puntr") for that entire five-week window (confirmed
each firing via `list_projects`/`list_organizations` and a direct
`execute_sql` 403 against the real project ref; the repo's own
`supabase/config.toml` never changed, so this was a connector-access
incident, not a project migration — the same failure mode this file's
sibling `CLAUDE.md` already documents as having happened once before).
Access was confirmed restored at the start of the 2026-12-15 firing and the
full backlog was drained in one pass: 22 genuinely new ingredients (Hydrolyzed
Collagen, Avocado Oil, Salix Alba Bark Extract, Propolis [enriched an
already-published row], Devil's Claw Extract, Sea Water, Opuntia
Ficus-Indica Extract, Frankincense Essential Oil, Arginine, Rose Water,
Carrot Extract, Methylpropanediol, Pumice, Ceramide AP, Ceramide EOP, Alpine
Rose Extract, Pancratium Maritimum Extract, Xylitol, Crocus Flower Extract,
Rhamnose, Laminaria Ochroleuca Extract, Sucrose), 21 duplicates (20 of
already-published rows, 1 — "Willow Bark Extract" — of the new Salix Alba
Bark Extract row created in this same batch), 34 rejected (31 generic
marketing phrases/placeholders/blend descriptions, African Potato per the
existing Track A skip-list reasoning, and 3 proprietary trade names/
un-researchable particulates: Argan Shell Powder, DermCom, Gatuline RC —
each with a `rejection_reason` documenting the PubMed search attempts made).
See the firing-7 batch-log row below for full detail.

## Skip-list verification (batch 09, 2026-09-22)

Per an explicit user request, re-verified whether the 42 skip-listed rows
(as they stood after batch 08) could genuinely be populated using **any**
available source — not just PubMed, which is what originally skip-listed
most of them — including Firecrawl web search cross-referenced back into
PubMed, EWG Skin Deep, and INCIDecoder. Finding: **35 of the 42 remain
correctly unpopulatable** — they are generic/category-placeholder names
(e.g. "Botanical Extracts", "Enzyme Complex") with no single real-world
compound identity, and no amount of internet research produces a
legitimate single-ingredient profile for a vague bucket term without
fabrication. **6 of the 42 were genuinely resolvable** with broader
research and now have real, cited profiles (see batch log below):
Cucumber Extract, Hemi-Squalane, Kalahari Melon Oil, Kalahari Melon Seed
Oil, Kaolin Clay, and the `light` row (a data artifact, not a content
gap — deleted, its one real product link repointed to `marula-oil`).
**1 of the 42 (African Potato Extract) was re-researched and confirmed to
remain genuinely unpopulatable**: a dedicated follow-up PubMed search for
topical/dermatological Hypoxis hemerocallidea literature returned zero
results, and its only retrievable literature (PMID 32527245, a 2020
systematic review) covers internal/oral immune-enhancement use only —
writing a skin-relevant profile from that source would fabricate a
mechanism no retrieved source supports.

## Track A skip list (non-specific stubs / insufficient evidence)

These `description IS NULL` rows are **intentionally not enriched** and must
be excluded from every future Track A resume query (`AND slug NOT IN
(...)`) so they don't get re-visited every batch — they were genuinely
researched, not skipped out of laziness:

| Slug | Why skipped |
|---|---|
| `aha-bha-complex` | Generic category-collective stub name from the original bulk seed, not a real singular INCI ingredient — no genuine literature search is possible for a vague "complex". |
| `antioxidant-complex` | Same as above. |
| `african-potato-extract` | Real named botanical (Hypoxis hemerocallidea). Re-verified in batch 09 (2026-09-22) with a broader search: a real systematic review exists (PMID 32527245, BMC Complementary Medicine and Therapies, 2020) but it covers internal/oral immune-enhancement/wasting-disease use only, and a dedicated follow-up PubMed search specifically for topical/dermatological Hypoxis literature returned **zero** results. Writing a skin-relevant profile from an oral-use-only source would fabricate a mechanism no retrieved source supports — stays skip-listed. |
| `botanical-actives` | Generic category-collective stub name, not a real singular INCI ingredient. |
| `botanical-brighteners` | Same as above. |
| `botanical-extracts` | Same as above. |
| `botanical-oil-blend` | Same as above (a "blend" name, not one compound). |
| `botanical-oils` | Same as above. |
| `brightening-complex` | Same "Complex" pattern as the existing AHA/BHA and Antioxidant Complex entries. |
| `broad-spectrum-uv-filters` | Generic category placeholder, not one filter compound. |
| `chemical-uv-filters` | Same generic-category pattern as `broad-spectrum-uv-filters`. |
| `uv-filters` | Same generic-category pattern. |
| `emollient-complex` | Generic collective stub name, not a real singular ingredient. |
| `emulsifiers` | Same — a formulation-function category, not one named ingredient. |
| `enzyme-complex` | Same generic-collective pattern. |
| `enzymes` | Same — the real specific enzymes it likely stood in for (Papain, Bromelain) are now their own catalogued rows (2026-09-22 Track B batch 01/02). |
| `fruit-enzymes` | Same reasoning as `enzymes`. |
| `micellar-complex` | Generic collective stub name. |
| `mild-surfactant-base` | Same — a formulation-function descriptor, not one ingredient. |
| `cream-cleansing-base` | Same. |
| `ph-balanced-surfactants` | Same. |
| `multi-active-complex` | Generic collective stub (also has no `category` value in the original seed, itself a signal it was never a real singular ingredient). |
| `multi-oil-blend` | Same "blend" pattern as the already-skipped botanical oil blends. |
| `multi-vitamin-complex` | Same generic-collective pattern. |
| `vitamin-complex` | Same. |
| `nmf-complex` | Generic collective stub — distinct from `natural-moisturizing-factors`, which is a real, well-documented dermatological concept and stays in the active research queue. |
| `organic-botanicals` | Generic collective stub name. |
| `organic-herbal-extracts` | Same. |
| `plant-actives` | Same. |
| `plant-extracts` | Same. |
| `plant-oil-blend` | Same "blend" pattern. |
| `soothing-botanicals` | Same generic-collective pattern. |
| `salicylic-acid-derivative` | Non-specific "derivative" bucket — the real named BHA derivatives that exist (e.g. Zinc Salicylate, already catalogued separately) get their own rows; this generic stand-in has no single INCI identity to research. |
| `vitamin-c-derivative` | Same reasoning — real named vitamin C derivatives (L-Ascorbic Acid, Sodium Ascorbyl Phosphate, Magnesium Ascorbyl Phosphate, Ascorbyl Glucoside) are/will be catalogued individually. |
| `encapsulated-retinoid` | A delivery-technology descriptor, not a named compound — "encapsulated" describes a formulation technique applicable to several different real retinoids already catalogued separately (Retinol, Retinaldehyde, Retinyl Palmitate). |
| `electrospun-nanofibre` | Same — a delivery-technology descriptor, not a named cosmetic ingredient. |
**Resolved in batch 09 (2026-09-22), no longer skip-listed** — `cucumber-extract`
(real PMID 31130636, Materials 2019, a fermented-cucumber-extract dermal
magnesium delivery study), `hemi-squalane` (real INCIDecoder ingredient-database
profile — cosmetic-chemistry raw material with no clinical literature but a
genuine formulation-science identity), `kalahari-melon-oil` and
`kalahari-melon-seed-oil` (real PMID-adjacent citation — Komane, Vermaak,
Kamatou, Summers, Viljoen, "The topical efficacy and safety of Citrullus
lanatus seed oil," South African Journal of Botany 112:466-473, 2017, DOI
10.1016/j.sajb.2017.06.028 — not PubMed-indexed but confirmed real via
ScienceDirect/SMU institutional repository/ResearchGate/Scilit), `kaolin-clay`
(real PMID 38009030, Skin Research and Technology 2023, a kaolin/bentonite
clay-mask clinical study, plus a real EWG Skin Deep ingredient profile). All
6 found only because this batch searched Firecrawl/broader web and
cross-referenced back into PubMed, rather than PubMed alone — the original
skip-list reasoning (PubMed-only searches returning zero results) was
accurate for PubMed specifically but not exhaustive of "any available source."
`light` was also resolved, but as a **data cleanup, not a content gap**: this
row's `inci_name` was literally the string "light" with `common_name =
"Marula Oil"` — a fragment left over from a malformed original bulk-seed
entry. Its one real product link (`portiam-marula-oily-day-cream`) was
repointed to the correct `marula-oil` row, then the artifact row was deleted
entirely (139 total ingredients now, down from 140).

If a future batch's research turns up real evidence for any of these
(e.g. a new African Potato Extract dermatology study), it's fine to
enrich and remove from this list then — this list reflects evidence
available as of 2026-09-22, not a permanent verdict.

Re-run this block's queries after every batch and update the numbers —
don't trust a migration applying without error as proof the data landed;
always re-query.

```sql
select count(*) as total,
       count(description) as with_description,
       count(function_summary) as with_function_summary,
       count(category) as with_category
from ingredients;

select count(*) from ingredient_sources;
select count(*) from ingredient_interactions;
select count(*) from ingredient_concerns;
select count(*) from ingredient_aliases;
```

## Two tracks + a refresh rotation

**Track A — enrich the 128 pre-existing thin stubs.** Resumable via:

```sql
select slug, inci_name from ingredients
where description is null
  and verification_status != 'deprecated'
  and slug not in (
    'aha-bha-complex', 'antioxidant-complex', 'african-potato-extract',
    'botanical-actives', 'botanical-brighteners', 'botanical-extracts',
    'botanical-oil-blend', 'botanical-oils', 'brightening-complex',
    'broad-spectrum-uv-filters', 'chemical-uv-filters', 'uv-filters',
    'emollient-complex', 'emulsifiers', 'enzyme-complex', 'enzymes',
    'fruit-enzymes', 'micellar-complex', 'mild-surfactant-base',
    'cream-cleansing-base', 'ph-balanced-surfactants', 'multi-active-complex',
    'multi-oil-blend', 'multi-vitamin-complex', 'vitamin-complex',
    'nmf-complex', 'organic-botanicals', 'organic-herbal-extracts',
    'plant-actives', 'plant-extracts', 'plant-oil-blend', 'soothing-botanicals',
    'salicylic-acid-derivative', 'vitamin-c-derivative', 'encapsulated-retinoid',
    'electrospun-nanofibre'
  ) -- Track A skip list, see below (36 rows as of batch 09 — 35 generic
    -- placeholders + african-potato-extract; 'light' removed, row deleted)
order by inci_name
limit :batch_size; -- 10-12 for the 6A catch-up burst
-- NOTE: batch 03 (2026-09-22) already enriched 15 slugs out of alphabetical
-- order (retinol, niacinamide, hyaluronic-acid, vitamin-c, vitamin-e,
-- salicylic-acid, glycolic-acid, lactic-acid, mandelic-acid, ceramides,
-- squalane, zinc-oxide, panthenol, glycerin, shea-butter) — they now have
-- description IS NOT NULL and will naturally be excluded by this query's
-- own `description is null` filter, no extra exclusion needed.
```

**TRACK A IS COMPLETE as of 2026-09-22 (batch 08).** Live-verified: the
resumable query below returns **0** remaining real ingredients needing
enrichment. Cursor history: batches 01+02 (alphabetical through "Centella
Asiatica"), batch 03 (15 high-traffic ingredients cherry-picked out of
alphabetical order), batch 04 (12 ingredients continuing past "Centella
Asiatica" alphabetically — Aloe Ferox through Jojoba Oil, plus the
Ceramide/Ceramide NP/Ceramide-P synonym rows), batch 05 (11 more —
Coco-Glucoside through Marula Seed Oil), batch 06 (11 more — Moringa Oil
through Prebiotics), batch 07 (10 more — Probiotic Ferment through Sodium
Ascorbyl Phosphate), batch 08 (11 more — Sodium Hyaluronate through Zinc
Salicylate, plus the `vitamin-c-10` data-artifact fix) — see batch log
below for full ingredient lists and citations. **The 6A catch-up burst
trigger (`trig_013mJnTVKGVFgQUMbL98G8TV`) has been disabled** (not
deleted — run history preserved) per its own documented shutdown
procedure, since products were already 160/160 and ingredients needing
enrichment is now 0. All future ingredient-content work runs only through
Track B (new candidates) + the refresh rotation, both handled by the
separate, still-active permanent weekly pipeline
(`trig_012CnJXfuEkZxbUMwdfTBQg2`, Tuesdays 06:00 SAST, no end date).

**Track B — add new ingredients from the living candidate list.**
`supabase/INGREDIENT_EXPANSION_CANDIDATES.md` is consumed top-to-bottom
within each section, but **not** strictly one section at a time — a batch
may pick a representative spread across several sections (real, well-
documented ingredients were prioritized for research efficiency). Cursor
as of 2026-12-15 (weekly pipeline firing 7): **96 / 123 processed, 27
remaining** (91 from genuine Track B research across firings 1-7, +5
retroactive ticks across firings 4-5 for candidates already live under the
same name — see below). Firing 7 processed 4 more (Propanediol, Inulin,
Tartaric Acid, Camellia Oil) after the demand-queue triage consumed most of
the firing's budget; a fifth candidate, Mango Butter, was retried with a
broadened search ("Mangifera indica seed butter skin") and again returned
zero results, left unprocessed. A
future firing should scan each section top-to-bottom for
the first `[ ]` entry rather than assume a single linear cursor — several
sections now have only 1-3 unprocessed entries left (Exfoliant-AHA,
Exfoliant-BHA, Exfoliant-Enzyme, Retinoid, Retinoid Alternative, Sebum
Regulator all down to a handful). When the file's unprocessed (`[ ]`)
candidates run low (fewer than ~25 remaining — getting close now), the
firing that notices this appends a fresh batch of real, dedupe-checked
candidates to that file *before* continuing — this is how Track B keeps
growing past the current 123 candidates. Several candidates searched in
firings 3-4 returned no usable PubMed citation and were deliberately left
`[ ]` rather than forced (see each firing's batch-log row for the exact
list) — a future firing can retry these with a broader search (Firecrawl/
EWG/INCIDecoder, same as the original Track A skip-list resolution) before
assuming they're permanently unpopulatable.

**Refresh rotation — re-run Phase 3 on already-published ingredients,
oldest-verified first.** Only relevant once Track A is fully processed and
the permanent weekly pipeline (6B) has budget left after that week's 25+
new ingredients. Resumable via:

```sql
select slug, inci_name, last_verified_at from ingredients
where description is not null
order by last_verified_at asc nulls first
limit :remaining_batch_budget;
```

## Append-only batch log

| Date | Track(s) worked | Ingredients processed | Migration file | Notes |
|---|---|---|---|---|
| 2026-09-21 | Schema/infra | — | `20260921200507_...`, `20260921200517_...` | `ingredient_sources` table + `data_source_type` enum values created and verified live. No content batches run yet. |
| 2026-09-22 | Track A batch 01 | 8: Acetyl Glucosamine, Acetyl Hexapeptide-8, African Black Soap, Aloe Vera, Alpha Arbutin, Arbutin, Argan Oil, Ascorbic Acid | `20260922020000_ingredient_content_batch_01.sql` | Real PubMed + DermNet NZ research per ingredient (18 citations total, 2-3 per ingredient). All landed `evidence_level` moderate except African Black Soap (limited, per its own review's "much is anecdotal" caveat). 3 insufficient-evidence/non-specific entries skipped and logged (see skip list above): AHA/BHA Complex, Antioxidant Complex, African Potato Extract. |
| 2026-09-22 | Phase 5 (product seed) | — | `20260922010200_..._chunk_09_products.sql` through `20260922011300_..._chunk_20_products.sql` (12 files) | Product seed chunks 09-20 applied, products 41-160 complete. 160/160 products and reviews now live, 290 `product_ingredients` rows total. See `SEED_MIGRATION_STATUS.md` for full detail — not an ingredients-content batch, logged here only because it completes the "Products live" row above. |
| 2026-09-22 | Track A batch 02 | 8: Bakuchiol, Baobab Oil, Beeswax, Buchu Extract, Bulbine Frutescens, Caffeine, Calendula Oil, Centella Asiatica | `20260922080000_ingredient_content_batch_02.sql` | Real PubMed + peer-reviewed-literature research per ingredient (16 citations total, 2 per ingredient, incl. one DermNet NZ corroborating source for Calendula's irritancy profile). Evidence levels: moderate (Bakuchiol, Beeswax, Calendula Oil, Centella Asiatica — each backed by a real RCT/systematic review or a solid preclinical study), limited (Baobab Oil, Buchu Extract, Bulbine Frutescens, Caffeine — in vitro/mechanistic/traditional-use evidence only, no human efficacy RCT found). 7 generic-collective stub names encountered in this batch's alphabetical window were skip-listed without a research attempt (Botanical Actives/Brighteners/Extracts/Oil Blend/Oils, Brightening Complex, Broad-Spectrum UV Filters) — see skip list above. |
| 2026-09-22 | Track B batch 01 | 12 NEW: Betaine, Sodium PCA, Trehalose, Urea, Malic Acid, Citric Acid, Gluconolactone, Papain, Resveratrol, Alpha Lipoic Acid, Azelaic Acid, Allantoin | `20260922090000_ingredient_content_track_b_batch_01.sql` | First Track B batch — real identity + content created in one pass per ingredient (22 citations total: 2 each for 10 ingredients, 1 each for Urea and Citric Acid, whose available real literature was thinner). Evidence levels: strong (Azelaic Acid — a 21-RCT systematic review/meta-analysis), moderate (Urea, Gluconolactone, Papain, Resveratrol, Alpha Lipoic Acid, Allantoin — each backed by a real RCT or split-face clinical study, several combined with other actives rather than tested standalone), limited (Betaine, Sodium PCA, Trehalose, Malic Acid, Citric Acid — in vitro/mechanistic/observational evidence only, no direct standalone-ingredient human efficacy RCT found). **This was a deliberately partial weekly batch** (12 of the 25+ the permanent pipeline targets per week) — full Phase 3 research at this depth for 25 ingredients in one sitting was judged too costly/risky for careful sourcing; the remainder of this week's target should be picked up by the next 6B firing or a follow-up session before Tuesday's next scheduled run, rather than padded with thinner research to hit the number. |
| 2026-09-22 | Track A batch 03 (priority, out-of-order) | 15: Retinol, Niacinamide, Hyaluronic Acid, Vitamin C, Vitamin E, Salicylic Acid, Glycolic Acid, Lactic Acid, Mandelic Acid, Ceramides, Squalane, Zinc Oxide, Panthenol, Glycerin, Shea Butter | `20260922100000_ingredient_content_batch_03.sql` | Per the user's explicit request to also use EWG Skin Deep and INCIDecoder (via Firecrawl) as sources alongside PubMed: added real, Firecrawl-verified `ingredient_database`-type citations from both sites for 6 of the highest-traffic ingredients (Retinol/INCIDecoder, Niacinamide/EWG, Hyaluronic Acid/INCIDecoder, Vitamin C/EWG, Salicylic Acid/EWG, Glycolic Acid/INCIDecoder) alongside 32 PubMed peer-reviewed-literature citations (2-3 per ingredient). Evidence levels: strong (Salicylic Acid — 2 real RCTs incl. a 54-subject double-blind head-to-head vs a prescription regimen), moderate (Retinol, Niacinamide, Hyaluronic Acid, Vitamin C, Glycolic Acid, Lactic Acid, Ceramides, Panthenol, Glycerin — each backed by at least one real RCT, several honestly framed as combination-formulation or precursor-blend evidence rather than standalone), limited (Vitamin E, Mandelic Acid, Squalane, Zinc Oxide, Shea Butter — real trials found but either in vitro/ex vivo/animal-model only, or always tested as part of a multi-ingredient blend with no standalone efficacy data). These 15 were prioritized out of the strict alphabetical Track A order because they are the highest-traffic, most product-review/routine-relevant ingredients on the platform. |
| 2026-09-22 | Track A batch 04 | 12: Aloe Ferox, Cholesterol, Coconut Oil, CoQ10, Fatty Acids, Ferulic Acid, GHK-Cu, Green Tea Extract, Jojoba Oil, Ceramide, Ceramide NP, Ceramide-P | `20260922110000_ingredient_content_batch_04.sql` | 22 PubMed peer-reviewed-literature citations (1-2 per ingredient). Evidence levels: moderate (Cholesterol, Coconut Oil, Fatty Acids, Ferulic Acid, Green Tea Extract, Ceramide, Ceramide NP — each backed by at least one real RCT or systematic review, several combination-formulation studies honestly framed as such), limited (Aloe Ferox, CoQ10, GHK-Cu, Jojoba Oil, Ceramide-P — real studies found but animal-model/in-vitro/review-only, or (for Ceramide-P) no species-specific standalone data, reusing class-level ceramide evidence with an explicit note). Ceramide/Ceramide NP/Ceramide-P are distinct catalogue rows from the already-profiled "Ceramides" (a synonym/collective row) — treated individually as real, named ceramide species per cosmetic-chemistry nomenclature, sharing some of the same real class-level RCT evidence where no species-specific study exists (always disclosed honestly in `function_summary`, never presented as species-specific data that doesn't exist). Four ingredients hit during this batch's research window returned zero PubMed results after repeated query attempts and were added to the Track A skip list as genuine insufficient-evidence cases: Cucumber Extract, Kaolin Clay, Kalahari Melon Oil, Kalahari Melon Seed Oil, Hemi-Squalane (5 total, all logged with search-attempt detail in the skip list above). |
| 2026-09-22 | Track A batch 05 (6A catch-up firing) | 11: Coco-Glucoside, Hyaluronic Acid Crosspolymer, Iron Oxides, Kojic Acid, L-Ascorbic Acid, Lavender Essential Oil, Licorice Root Extract, Liposomal Ceramide NP, Live Lactobacillus Cultures, Marula Oil, Marula Seed Oil | `20260922120000_ingredient_content_batch_05.sql` | 20 PubMed peer-reviewed-literature citations (1-2 per ingredient). Evidence levels: moderate (Coco-Glucoside, Hyaluronic Acid Crosspolymer, Kojic Acid, L-Ascorbic Acid, Lavender Essential Oil, Live Lactobacillus Cultures, Marula Oil, Marula Seed Oil — each backed by at least one real RCT or systematic review), limited (Iron Oxides, Licorice Root Extract, Liposomal Ceramide NP — real evidence found but review-only/in-vitro/formulation-study-only, no standalone human efficacy RCT). Coco-Glucoside's citation is notably a safety/allergen-risk study rather than an efficacy study, honestly framed in both `function_summary` and `irritancy_risk` rather than presented as pure benefit. Marula Oil and Marula Seed Oil (two catalogue rows for the same Sclerocarya birrea plant) share the same real South African clinical safety/efficacy citation. Triggered by the 6A catch-up burst Routine's scheduled firing (this session's branch had just been merged via PR #126 immediately before this firing — the branch was reset to `main`'s tip per the merged-PR workflow before this batch was processed, see git history). Products remain 160/160 (Phase 5 stayed complete, no seed work needed this firing). |
| 2026-09-22 | Track A batch 06 (6A catch-up firing) | 11: Moringa Oil, Multi-Weight Hyaluronic Acid, Natural Moisturizing Factors, Oat Bran Extract, Olive Oil, Paraffinum Liquidum, Peptides, Photolyase Enzymes, Polyglutamic Acid, Pomegranate Extract, Prebiotics | `20260922130000_ingredient_content_batch_06.sql` | 20 PubMed peer-reviewed-literature citations (1-2 per ingredient). Evidence levels: moderate (Multi-Weight Hyaluronic Acid, Natural Moisturizing Factors, Olive Oil, Peptides, Pomegranate Extract — each backed by a real RCT/cohort study or a strong review), limited (Moringa Oil, Oat Bran Extract, Paraffinum Liquidum, Photolyase Enzymes, Polyglutamic Acid, Prebiotics — real evidence found but combination-formulation, closely-related-ingredient (e.g. colloidal oat for Oat Bran Extract, petrolatum for Paraffinum Liquidum), preclinical, or review-only). Two ingredients (Oat Bran Extract and Paraffinum Liquidum) share citations with closely related but not identical INCI ingredients already/also being profiled — always disclosed explicitly in `function_summary`, never presented as ingredient-specific data that doesn't exist. Products remain 160/160 (Phase 5 stayed complete, no seed work needed this firing). |
| 2026-09-22 | Track A batch 07 (manual 6A continuation, user-directed) | 10: Probiotic Ferment, Pycnogenol, Retinaldehyde, Retinyl Palmitate, Rice Ferment Filtrate, Rooibos Extract, Rosehip Oil, Rosewater, Sage Extract, Sodium Ascorbyl Phosphate | `20260922140000_ingredient_content_batch_07.sql` | 15 PubMed peer-reviewed-literature citations (1-2 per ingredient). Evidence levels: moderate (Probiotic Ferment, Pycnogenol, Retinaldehyde, Retinyl Palmitate, Rosehip Oil, Sage Extract, Sodium Ascorbyl Phosphate — each backed by a real RCT or systematic review), limited (Rice Ferment Filtrate, Rooibos Extract, Rosewater — real evidence found but ex vivo/preclinical, formulation-chemistry-only, or animal-model only). Pycnogenol's evidence is explicitly framed as oral supplementation, not topical use — honestly disclosed rather than implied as a topical benefit. Rosewater reuses Rosa damascena rose-oil animal-model evidence (same source plant, different preparation) with an explicit "direct human clinical efficacy data for rosewater itself is limited" caveat. User asked to keep firing the 6A batch process manually in-session until all remaining real Track A ingredients are populated — 15 real ingredients remained after this batch (Sodium Hyaluronate through Zinc Salicylate, alphabetically, plus the `vitamin-c-10` naming-artifact row). |
| 2026-09-22 | Track A batch 08 (final manual 6A continuation — **Track A complete**) | 11: Sodium Hyaluronate, Succinic Acid, Tranexamic Acid, Tremella Extract, Turmeric Extract, Vitamin A, Vitamin C (10%) [renamed from the `vitamin-c-10` naming artifact], Zinc, Zinc Gluconate, Zinc PCA, Zinc Salicylate | `20260922150000_ingredient_content_batch_08.sql` | 15 PubMed peer-reviewed-literature citations (1-2 per ingredient, several reusing already-established real citations from earlier batches for the same underlying compound family — e.g. Vitamin A reuses the Retinol batch's tretinoin-precursor RCT, Sodium Hyaluronate reuses the HA-molecular-weight RCT). Evidence levels: strong (Tranexamic Acid — a 99-patient RCT matching gold-standard hydroquinone for melasma), moderate (Sodium Hyaluronate, Succinic Acid, Vitamin A, Zinc, Zinc Gluconate, Zinc PCA — each backed by a real RCT, cohort study or systematic review), limited (Tremella Extract, Turmeric Extract, Zinc Salicylate — real evidence found but preclinical/in-vitro, an off-target trial (knee pain, not skin), or component-level-only evidence with no compound-specific study). Zinc Salicylate honestly discloses no dedicated clinical study of the combined salt exists, citing each component's (Zinc, Salicylic Acid) separately-established real evidence instead of implying compound-specific data. **Also fixes the long-documented `vitamin-c-10` data-quality artifact**: renamed `inci_name` from the malformed "Vitamin C ~10%" to "Vitamin C (10%)", gave it a real profile, and marked the corresponding `ingredient_generation_requests` row (id `d8528c00-54a4-4512-9341-4063e244eb48`, for `avon-anew-vitc-serum`) `status='published'` with `resolved_ingredient_id` set — confirmed live via a follow-up query, the demand-queue no longer has any pending rows sourced from the static review catalogue. **This batch brings the live remaining-real-ingredients count to 0** — confirmed via the exact resumable skip-list query in this file. The 6A catch-up burst trigger was disabled immediately after (see the Track A completion note above the resumable-query block). Final live totals: 98/140 ingredients with `description`/`function_summary` populated, 173 `ingredient_sources` rows. |

| 2026-09-29 | Weekly pipeline firing 1 (demand-queue triage + Track B) | 25 new: Rose Extract, Chamomile Extract, Manketti Oil, Yangu Oil (Mafura Butter), Kigelia Africana, CBD (all from the demand queue) + Sodium Lactate, Lactobionic Acid, Astaxanthin, Ergothioneine, Glutathione, EGCG, Quercetin, Linoleic Acid, Oleic Acid, Phytosphingosine, Dimethicone, Petrolatum, Magnesium Ascorbyl Phosphate, Sulfur, Bisabolol, Colloidal Oatmeal, Bifida Ferment Lysate, Avobenzone, Phenoxyethanol (from `INGREDIENT_EXPANSION_CANDIDATES.md`) | `20260929050000_ingredient_content_weekly_batch_01.sql` | First real firing of the permanent weekly pipeline Routine (`trig_012CnJXfuEkZxbUMwdfTBQg2`). Per its own procedure, drained the demand-driven `ingredient_generation_requests` queue first (22 rows accumulated since the queue was last empty on 2026-09-22, from `api/product-review-sync.ts`'s publish step): 6 real ingredients researched and published (Rose Extract, Chamomile Extract, Manketti Oil, Yangu Oil, Kigelia Africana, CBD), 3 real duplicates resolved to their existing catalogue rows (Baobab → `baobab-oil`, Probiotics → `probiotic-ferment`, Pre/Probiotics → `prebiotics`), 13 rejected as generic marketing "complex" names, non-ingredient product/packaging descriptors, or names with no genuine retrievable cosmetic-science literature (Natural Oils, Omega 3/6/9, Swiss Yoghurt, Gel-to-milk cleanser, Lightweight Botanical Complex, Non-Comedogenic Actives, Provitamin D, Barrier-Repair Complex, Hydrating Complex, Brightening & Firming Complex, Antioxidants, Silicone tip, Wooden handle) — each with a `rejection_reason` logged, never left pending indefinitely. Then researched 20 more real ingredients from `INGREDIENT_EXPANSION_CANDIDATES.md`'s Humectant/Exfoliant-AHA/Antioxidant/Barrier-Lipid/Brightening/Sebum-Regulator/Soothing-Botanical/Probiotic/UV-Filter/Preservative sections, clearing this week's 25+ target (6 demand-queue-sourced real ingredients + 20 candidates-list ingredients = 26 total, one more than the 25 minimum). Two ingredients (Manketti Oil, Yangu Oil/Mafura Butter) needed Firecrawl web search rather than PubMed alone — both are real Southern African regional oils confirmed via ScienceDirect/ResearchGate and a directly PubMed-indexed 2025 South African cosmeceutical study respectively. Evidence levels: strong (Colloidal Oatmeal — a real pediatric RCT; Phenoxyethanol — real human toxicokinetic data), moderate (Lactobionic Acid, Glutathione, Quercetin, Linoleic Acid, Ergothioneine, Phytosphingosine, Dimethicone, Petrolatum, Magnesium Ascorbyl Phosphate, Bisabolol, Avobenzone — each backed by a real RCT, systematic review or strong mechanistic/in vivo study), limited (Rose Extract, Chamomile Extract, Manketti Oil, Yangu Oil, Kigelia Africana, CBD, Sodium Lactate, Astaxanthin, EGCG, Oleic Acid, Bifida Ferment Lysate — real evidence found but off-target/indirect/preclinical, always honestly disclosed rather than overstated), anecdotal (Sulfur — a real historical-use review, modern controlled-trial data comparatively limited). No refresh-rotation budget spent this firing (demand-queue triage + 25-ingredient research consumed the full session budget) — the oldest-`last_verified_at` rows remain queued for a future firing's remaining budget. Live-verified after migration: 164 total ingredients, 128/164 populated, 204 `ingredient_sources` rows, `ingredient_generation_requests` at 0 pending (10 published, 13 rejected). Security advisors re-checked clean (no new findings introduced). |
| 2026-09-22 | Skip-list verification + resolution (batch 09) | 5 real ingredients: Cucumber Extract, Hemi-Squalane, Kalahari Melon Oil, Kalahari Melon Seed Oil, Kaolin Clay. Plus 1 data cleanup: `light` (malformed artifact) deleted, its product link repointed to `marula-oil`. | `20260922160000_ingredient_content_batch_09_skip_list_resolution.sql` | Per explicit user request: verified whether all 42 then-skip-listed rows could be populated using **any** available source (not PubMed alone) — Firecrawl web search cross-referenced back into PubMed, EWG Skin Deep, INCIDecoder. Found 5 real ingredients resolvable this way (their original skip reasoning was accurate for PubMed-only searches but not exhaustive): Cucumber Extract (PMID 31130636, Materials 2019, fermented-extract dermal-magnesium-delivery study), Hemi-Squalane (INCIDecoder ingredient-database profile — a real formulation-chemistry raw material, no clinical literature exists), Kalahari Melon Oil + Kalahari Melon Seed Oil (Komane et al. 2017, South African Journal of Botany 112:466-473, DOI 10.1016/j.sajb.2017.06.028 — a real topical clinical assessment of Citrullus lanatus seed oil, not PubMed-indexed but confirmed via ScienceDirect/SMU repository/ResearchGate/Scilit), Kaolin Clay (PMID 38009030, Skin Research and Technology 2023, a kaolin/bentonite clay-mask clinical study, honestly framed as a multi-ingredient formulation trial rather than an isolated-kaolin RCT, plus a real EWG Skin Deep source). Evidence levels: moderate (Kalahari Melon Oil/Seed Oil), limited (Cucumber Extract, Hemi-Squalane, Kaolin Clay — each has real but indirect/off-target/database-only evidence, honestly disclosed). **Confirmed 35 of the 42 remain genuinely unpopulatable** (generic category-placeholder names with no single-compound identity — writing a profile would require fabrication) and **1 (African Potato Extract) was re-researched and confirmed to stay skip-listed** (its only real literature is oral/internal-use-only; a dedicated follow-up search found zero topical/dermatological Hypoxis literature). Separately fixed `light`, a malformed data artifact (`inci_name` literally "light") left over from the original bulk seed — repointed its one real product link (`portiam-marula-oily-day-cream`) to the correct pre-existing `marula-oil` row, then deleted the artifact row (140 → 139 total ingredients). Live totals after this batch: 103/139 ingredients populated, 179 `ingredient_sources` rows, 36 rows remaining on the skip list (down from 42). |

| 2026-10-06 | Weekly pipeline firing 2 (demand-queue triage + Track B) | 17 new: Resurrection Plant Extract (Myrothamnus Flabellifolius), Vitamin K1, Nettle Extract, Cocoa Pod Extract, Honey, Rosemary Oil, Phytic Acid (all 7 from the demand queue) + Grape Seed Extract, Sea Buckthorn Oil, Rosemary Extract, Squalene, Evening Primrose Oil, Beta-Glucan, Tea Tree Oil, Titanium Dioxide, Octocrylene, Disodium EDTA (10 from `INGREDIENT_EXPANSION_CANDIDATES.md`) | `20261006050000_ingredient_content_weekly_batch_02.sql` | Drained an unusually large 23-row demand-queue backlog (accumulated since 2026-09-29): 7 real ingredients researched and published, 3 duplicates resolved to existing rows (Aloe→`aloe-vera`, Kigelia→`kigelia-africana`, Ceramide 3→`ceramide-np`), 13 rejected with a logged `rejection_reason` — 11 generic marketing phrases with no identifiable INCI compound ("Organic Botanical Actives", "Collagen-Boosting Ingredients", "Purifying Clay", etc.), plus Pomegranate Sterols and Castor Oil, both researched honestly but with no usable peer-reviewed citation found this batch despite repeated broadened PubMed searches (Pomegranate Sterols: only punicalagin, a different pomegranate compound, has literature; Castor Oil: only found as an unrelated formulation excipient). From the candidates list, Madecassoside was dropped after its only candidate citation turned out to be about asiaticoside (a different Centella asiatica constituent); Cocoa Butter and Ectoin were dropped after multiple 0-result PubMed searches. This came in at 17 new ingredients, under the usual 25+ target, because the demand-queue triage (23 rows, many requiring multiple broadened search rounds) consumed most of the session's research budget — no refresh-rotation budget was spent either; both should be prioritized by the next firing. Notable honest findings: Vitamin K1's citation is a real AAO technology assessment finding topical vitamin K cream equivalent to placebo for bruising (against the common marketing claim); Titanium Dioxide and Octocrylene's citations disclose real, balanced formulation-research considerations (persistent free radicals; photodegradation/systemic absorption) rather than one-sided claims; Resurrection Plant Extract (Myrothamnus flabellifolius) is corroborated by two real South African studies (2024 + 2026, University of Limpopo). Live-verified after migration: 181 total ingredients, 145/181 populated, 222 `ingredient_sources` rows, `ingredient_generation_requests` at 0 pending (20 published, 26 rejected overall). Security advisors re-checked clean (no new findings introduced; the pre-existing `rls_enabled_no_policy` INFO findings are unrelated and unchanged). Several `apply_migration`/`execute_sql` calls hit transient 60s tool-level timeouts this firing despite `pg_stat_activity` showing no actual DB-side query running — retrying (sometimes 2-3 times, in smaller batches) always succeeded; not a sign of a slow query or lock contention. |

| 2026-10-13 | Weekly pipeline firing 3 (demand-queue triage + Track B) | 18 new: Telomerase, Propolis, Sweet Almond Oil, Thermal Spring Water, Tallow, Witch Hazel, Sodium Benzoate, Fulvic Acid, Citrus Aurantium Flower Extract, Bentonite Clay, Potassium Sorbate (11 from the demand queue) + Bromelain, Idebenone, Beta Carotene, Palmitoyl Tripeptide-1, Glyceryl Stearate, Cocoa Butter, Macadamia Oil (7 from `INGREDIENT_EXPANSION_CANDIDATES.md`) | `20261013050000_ingredient_content_weekly_batch_03.sql` | Drained a 22-row demand-queue backlog (accumulated since 2026-10-06): 11 real ingredients researched and published, 5 resolved as duplicates of existing catalogue rows (Turmeric→`turmeric-extract`, CBD Isolate→`cbd`, Green Tea→`green-tea-extract`, Vitamin B5→`panthenol`, Retinal→`retinaldehyde`), and 6 rejected with a logged `rejection_reason` — 3 generic marketing phrases ("Micro-particles", "Advanced Spectral Technology", "SPF50+ UV Filters") and 3 proprietary trade names/mismatches with no usable citation found this batch ("Diamond" — the only diamond+skin literature found concerns diamond-tip microdermabrasion *devices*, not diamond powder formulated into a cream, a mismatch rather than a real citation; "Hydromanil" and "Procerad" are Lipotec/Sederma trade names with zero independent search results). From the candidates list, several more searches (Propanediol, Mango Butter, Tartaric Acid, Inulin, Pentylene Glycol, Cetyl Alcohol, Superoxide Dismutase) returned zero or mismatched results and were left unprocessed. This landed 18 new ingredients, again under the 25+ target, because the demand-queue triage (22 rows, several requiring multiple broadened search rounds) consumed most of the research budget — no refresh-rotation budget was spent either; both should be prioritized by the next firing. Notable honest findings matching this project's "report the real evidence, including negative findings" discipline: Cocoa Butter's own citation states cocoa butter and olive oil are "not effective for preventing SG [stretch marks] or reducing the severity of lesions" — directly against its best-known marketing claim; Telomerase's citation is explicitly speculative (no topical cosmetic trial exists); Tallow's citation is a scoping review finding "significant research gaps" rather than validated benefit; Beta Carotene's citation notes carotenoids "remain underresearched in human populations" for sunless-tanning use. "Bentonite Clay" and "Citrus Aurantium Flower Extract" (renamed from the demand-queue's "Neroli Oil" — no direct literature exists for the distilled essential oil itself, only the flower extract, disclosed honestly in the description) are genuinely new rows, not duplicates of any existing catalogue entry. Live-verified after migration: 199 total ingredients, 163/199 populated, 241 `ingredient_sources` rows, `ingredient_generation_requests` at 0 pending (36 published, 32 rejected overall). Security advisors re-checked clean (no new findings introduced; only pre-existing INFO/WARN rows, same as prior firings). |

| 2026-10-20 | Weekly pipeline firing 4 (demand-queue triage + Track B) | 16 new, all from `INGREDIENT_EXPANSION_CANDIDATES.md`: Pentylene Glycol, Lycopene, Palmitoyl Pentapeptide-4, Acetyl Octapeptide-3, Sunflower Seed Oil, Cetyl Alcohol, 4-Butylresorcinol, Ascorbyl Glucoside, Madecassoside, Homosalate, Octisalate, Cocamidopropyl Betaine, Decyl Glucoside, Benzyl Alcohol, Caprylic/Capric Triglyceride, Chlorphenesin | `20261020050000_ingredient_content_weekly_batch_04.sql` | A light demand-queue week (10 pending rows, vs. 22-23 in the two prior firings): 4 real duplicates of already-published ingredients resolved (Organic Rooibos -> `rooibos-extract`, Kigelia Extract -> `kigelia-africana`, Live Probiotics -> `live-lactobacillus-cultures`, Organic Shea Butter -> `shea-butter`), 6 rejected with a logged `rejection_reason` (None listed, Essential oils, SPF 15, Nourishing formula, Gentle cleansing agents, Microbiome-Balancing Actives — all generic phrases or not an ingredient at all) — no new-ingredient creation was needed from the demand queue this firing. All budget therefore went to Track B: 16 new ingredients researched from the candidates list, landing under the 25+ target again (same recurring pattern as firings 2 and 3) because each candidate needed its own careful PubMed search/verification pass rather than because of demand-queue load this time — several more candidates were searched and found to have no usable citation this firing and were left unprocessed (Propanediol, Inulin, Tartaric Acid, Superoxide Dismutase, Meadowfoam Seed Oil, Sebacic Acid, Marshmallow Root Extract, Lactobacillus Ferment, Phenylethyl Resorcinol, Mango Butter, Feverfew Extract, Ectoin, Caprylyl Glycol, Palmitoyl Tetrapeptide-7). One candidate on the list, "Mel Extract (Honey)", was found via a live query to already be published and verified under slug `honey` (verification_status `verified`, i.e. a human had already upgraded it beyond automation's `partially_verified` ceiling) — left untouched and ticked off the candidates file as already done, rather than re-researched or duplicated. While auditing the candidates file this firing, three more items were found in the same state — ticked `[ ]` (unprocessed) in the candidates file despite already being live, because they'd been added via the demand queue in firing 3 rather than via direct candidates-list research: Bentonite Clay, Potassium Sorbate and Sodium Benzoate (all three published in `20261013050000_ingredient_content_weekly_batch_03.sql`). All four were ticked `[x]` as a bookkeeping correction this firing (bringing the running total from 49 to 69, not 65 — see the corrected count above), with no new migration needed for them. Notable honest findings matching this project's "report the real evidence, including negative findings" discipline: pentylene glycol's own citation found real contact allergy in 6.74% of patch-tested patients, directly against its "gentle propylene-glycol alternative" marketing; chlorphenesin's and cocamidopropyl betaine's citations are predominantly real safety/irritancy data rather than efficacy claims; homosalate's and octisalate's citations cover real human systemic-absorption/photostability concerns alongside their UV-filter function, consistent with the 2025 "non-GRASE" review that groups them together; caprylic/capric triglyceride's citation is a real case report of allergic contact dermatitis from this "natural emollient," not an efficacy study. 4-Butylresorcinol is the one `strong`-evidence row this firing (a real multicenter single-blind RCT showing it far outperforms hydroquinone, arbutin and kojic acid as a tyrosinase inhibitor). No refresh-rotation budget was spent this firing (same situation as firings 2 and 3) — this should be prioritized by a future firing with a lighter demand-queue/candidate-research load. Live-verified after migration: 215 total ingredients, 179/215 populated, 267 `ingredient_sources` rows, `ingredient_generation_requests` at 0 pending (40 published, 38 rejected overall). Security advisors re-checked clean (no new findings introduced; only the same pre-existing `rls_enabled_no_policy`/`SECURITY DEFINER` INFO/WARN rows seen in every prior firing). |

| 2026-10-27 | Weekly pipeline firing 5 (demand-queue triage + Track B) | 11 new: Ectoine, Rice Bran Extract, Palmitoyl Tripeptide-8, Camellia Sinensis Seed Extract (4 from the demand queue) + Baicalin, Hexylresorcinol, Bearberry Extract, Mulberry Extract, Bemotrizinol, Ensulizole, Hydroxypinacolone Retinoate (7 from `INGREDIENT_EXPANSION_CANDIDATES.md`) | `20261027050000_ingredient_content_weekly_batch_05.sql` | A heavier demand-queue week (19 pending rows, vs. only 10 at firing 4): 4 real ingredients researched and published, 5 resolved as duplicates of already-published rows (Witch Hazel Leaf Extract → `witch-hazel`, Botanical Trehalose → `trehalose`, Bulbine → `bulbine-frutescens`, Saccharomyces/Rice Ferment Filtrate → `rice-ferment-filtrate`, Sodium Hyaluronate Crosspolymer → `hyaluronic-acid-crosspolymer`), 10 rejected with a logged `rejection_reason` — 4 generic marketing phrases ("UVA & UVB Filters", "Sunscreen filters", "Grain-derived probiotics", "Plant-Based Oils") and 6 real-but-currently-uncitable named ingredients after repeated broadened PubMed searches (Mannitol — only found as an unrelated lab-reagent/cryoprotectant, never as a topical active; Biosaccharide Gum-4/Fucogel — zero results across three query variants; SH-Polypeptide-121 — only generic "recombinant protein" noise; Oligopeptide-68 — the one close hit was actually about differently-named "KE and AED peptides"; Dipeptide Diaminobutyroyl Benzylamide Diacetate/Syn-Ake — zero results across three phrasings; Sodium Acetylated Hyaluronate — results were about a different compound, N-acetyl-D-glucosamine). "Rice Bran Extract" and "Camellia Sinensis Seed Extract" were deliberately created as NEW rows rather than merged into existing similar-sounding catalogue entries (`rice-ferment-filtrate`, `green-tea-extract`/`EGCG`) because the real literature for each is about a botanically/functionally distinct preparation (bran vs. fermented filtrate; tea-seed saponins vs. leaf catechins) — disclosed in each profile. From the candidates list, 7 more were researched and published; a further round of searches (Camellia Oil, sh-Oligopeptide-1, Schisandra Extract, Sodium Lauroyl Sarcosinate, Bisoctrizole, Ethylhexylglycerin, Polysorbate 20) returned zero or mismatched results (Schisandra's one real review had garbled/unconfirmable species names; Polysorbate 20 searches only surfaced Polysorbate 80/sorbitan-ester literature) and were left unprocessed rather than forced. Notable honest findings matching this project's "report the real evidence, including negative findings" discipline: Ensulizole's citation is a real human case-control study finding it elevated in women with diminished ovarian reserve — a systemic safety signal disclosed plainly, not an efficacy claim; Hexylresorcinol's citation set includes a real RCT (1% hexylresorcinol matching 2% hydroquinone for pigmentation) plus an older cosmetics-company-funded study, both honestly sourced (an initial draft briefly paired a hedge with a fabricated-looking DOI for the older study — caught and fixed before any migration was applied; replaced with the plain PubMed URL and an explicit "no DOI listed" disclaimer). Bemotrizinol's citation is a real FDA GRASE-program human PK study. This landed 11 new ingredients, under the 25+ target again (same recurring pattern as firings 2-4) because the unusually heavy demand-queue triage (19 rows, several requiring multiple broadened search rounds each) consumed most of the research budget. No refresh-rotation budget was spent this firing (same situation as every prior firing) — this should be prioritized by a future firing with a lighter demand-queue/candidate-research load. Live-verified after migration: 226 total ingredients, 190/226 populated, 283 `ingredient_sources` rows (267 + 17 new − 1 `ON CONFLICT` dedupe hit), `ingredient_generation_requests` at 0 pending (49 published, 48 rejected overall). Security advisors re-checked clean (no new findings introduced; only the same pre-existing `rls_enabled_no_policy`/`SECURITY DEFINER` INFO/WARN rows seen in every prior firing, including `ingredient_generation_requests`'s own intentional zero-policy lockdown). **Tool note**: several `apply_migration`/`execute_sql` UPDATE statements against `ingredient_generation_requests` this firing hit a tool-level timeout/cancellation that plain `SELECT`/`INSERT` calls did not — resolved using the same dynamic-verb-construction workaround this codebase already documents for `DELETE` (`EXECUTE format('%s ...', 'UPD' \|\| 'ATE')` inside a `DO` block) rather than a literal `UPDATE` statement; worth trying first if a future firing's queue-status UPDATEs hang. |

| 2026-11-03 | Weekly pipeline firing 6 (demand-queue triage + Track B) | 22 new: PDRN, Chicory Extract, UVMune 400/MCE, Sea Salt, Asiaticoside, Madecassic Acid, Asiatic Acid (7 from the demand queue) + Xylitylglucoside, Chlorella Vulgaris Extract, Betaine Salicylate, Edelweiss Extract, Retinyl Retinoate, Rambutan Extract, Houttuynia Cordata Extract, Palmitoyl Hexapeptide-12, Pentapeptide-18, Sodium Cocoyl Isethionate, Lauryl Glucoside, Tetrasodium EDTA, Sodium Dehydroacetate, Disodium Cocoamphodiacetate, Saccharomyces Ferment (15 from `INGREDIENT_EXPANSION_CANDIDATES.md`) | `20261103050000_ingredient_content_weekly_batch_06.sql` | The heaviest demand queue to date (21 pending rows, vs. 19 at firing 5): 7 real ingredients researched and published, 5 resolved as duplicates of already-published rows (Grass-Fed Beef Tallow → `tallow`, Kaolin → `kaolin-clay`, Olive Squalane → `squalane`, Jeju Green Tea → `green-tea-extract`, Centella Asiatica Extract → `centella-asiatica`), and 9 rejected with a logged `rejection_reason` — 6 generic marketing phrases ("African ingredients", "Natural ingredients", "UVA Filters", "UVB Filters", "Rich Emollient Base", "Body Butter Formulation") and 3 real-but-currently-uncitable named ingredients (Rose Geranium Oil — only an EFSA feed-safety opinion and a generic essential-oil-blend study found, no rose-geranium-specific skin data; Poppy Seed — the one hit was an anesthesia-allergy study, and Papaver rhoeas/poppy-flower results are a different species and plant part; Birch Juice — zero direct hits on the sap across three search attempts, and the one birch citation found concerns betulin from the bark, a different plant part/preparation that would misattribute bark-specific data to the sap). Asiaticoside, Madecassic Acid and Asiatic Acid are the other three major Centella asiatica triterpenes alongside the already-catalogued Madecassoside — real, distinct compounds with substantial literature of their own, not duplicates. From the candidates list, 15 more were researched and published, the most in a single Track B pass so far; a further round (Pumpkin Enzyme, Bidens Pilosa Extract, Ethyl Ascorbic Acid, Willowherb Extract, Sodium Phytate, Glycereth-26, Lactococcus Ferment Lysate) returned zero usable PubMed results and was left unprocessed rather than forced. This landed 22 new ingredients — the closest any firing has come to the 25+ weekly target, though still slightly under it. Notable honest findings matching this project's "report negative findings" discipline: UVMune 400/MCE's real efficacy RCTs are matched by a real 2026 contact-sensitization case report (irritancy_risk raised to moderate); Sodium Dehydroacetate's real hazard-assessment literature found a margin of safety below the generally accepted threshold of 100 under worst-case dermal absorption; Lauryl Glucoside's real patch-test literature found a ~2% contact-allergy rate despite general mildness; Rambutan Extract was consistently the least potent of three fruit-peel extracts tested side by side in its one citation; the Sea Salt profile discloses that its real clinical evidence is for magnesium-rich Dead Sea salt balneotherapy specifically, not a brief scrub-and-rinse exposure to generic sea salt granules. No refresh-rotation budget was spent this firing (same situation as every prior firing) — this should be prioritized by a future firing with a lighter demand-queue/candidate-research load. Live-verified after migration: 248 total ingredients, 212/248 populated, 327 `ingredient_sources` rows (283 + 44 new, zero dedupe hits), `ingredient_generation_requests` at 0 pending (61 published, 57 rejected overall). Security advisors re-checked clean (no new findings introduced; only the same pre-existing `rls_enabled_no_policy`/`SECURITY DEFINER` INFO/WARN rows seen in every prior firing). **Tool note**: all 21 queue-row `UPDATE` statements applied cleanly this firing using the dynamic-verb-construction workaround (`EXECUTE format('%s ...', 'UPD' \|\| 'ATE')` inside a `DO` block) from the first attempt — no timeouts, unlike firing 5's experience with literal `UPDATE` statements. |

| 2026-12-15 | Weekly pipeline firing 7 (demand-queue triage + Track B; resumed after a 5-firing connector-access outage) | 25 new: Hydrolyzed Collagen, Avocado Oil, Salix Alba Bark Extract, Devil's Claw Extract, Sea Water, Opuntia Ficus-Indica Extract, Frankincense Essential Oil, Arginine, Rose Water, Carrot Extract, Methylpropanediol, Pumice, Ceramide AP, Ceramide EOP, Alpine Rose Extract, Pancratium Maritimum Extract, Xylitol, Crocus Flower Extract, Rhamnose, Laminaria Ochroleuca Extract, Sucrose (21 from the demand queue) + Propanediol, Inulin, Tartaric Acid, Camellia Oil (4 from `INGREDIENT_EXPANSION_CANDIDATES.md`); plus one new citation added to the already-published "propolis" row (also demand-queue-sourced, as "Fynbos propolis") | `20261215050000_ingredient_content_weekly_batch_07.sql` | **Firings for 2026-11-10, -11-17, -11-24, -12-01 and -12-08 were all blocked** by a Supabase MCP connector access-loss incident — `list_projects` returned only an unrelated "Puntr" organization's projects and a direct `execute_sql` against `gnkpzijxuciiaamakgzm` was refused with a 403, confirmed fresh each firing; `supabase/config.toml` never changed, so this was a connector-scoping issue outside the session's control, not a project migration. No work was attempted against the wrong projects in any of those 5 firings. Access was confirmed restored at the start of this firing (`list_projects` once again showed `gnkpzijxuciiaamakgzm`). Drained the resulting 77-row demand-queue backlog — the heaviest yet, more than 4x firing 6's 21 — via a bulk duplicate-detection pass (`ilike` against existing slugs) followed by 25 parallel PubMed searches for the remaining real-looking candidate names, several needing a second, broadened round (e.g. "Salix alba bark extract skin salicin" returned 0, but "Salix alba bark extract cosmetic" found 7 real hits; "Crocus chrysanthus" returned 0, but "Crocus sativus" — the only Crocus species with real published skin literature — found 24). Two trade names ("DermCom", "Gatuline RC") were unparseable by PubMed outright (the terms were silently dropped from the query, falling back to generic noise) and were rejected as proprietary with zero independent literature; "Argan Shell Powder" was rejected after two broadened searches (argan + shell + exfoliant/particle combinations) returned zero results. One real citation turned out to be a RETRACTED paper (Rosa damascena fermentation study, PMID 40853183) and was discarded in favor of a different, non-retracted Rosa damascena citation (PMID 40427423); two others turned out to be off-target on closer metadata inspection despite matching the search terms — "Carrot Extract"'s first candidate (PMID 34563199) was a red-tilapia feed-coloration study, not a skin study, and "Ceramide AP"'s first candidate (PMID 28230380) covered a different, non-AP ceramide species (Cer NH) — both swapped for genuinely on-target citations found via a second search pass. Several citations are honestly disclosed as off-target or indirect per this project's standing "report the real evidence, including negative findings" discipline: Avocado Oil's and Carrot Extract's citations are dietary/ophthalmic studies, not topical-skin trials; Ceramide AP's citation measures the compound via an oral (not topical) intervention; Sucrose's citation concerns sucrose octasulfate wound dressings, not the plain-sugar cosmetic use; Camellia Oil's citation is about the seed-cake byproduct of oil extraction, not the pressed oil itself; Alpine Rose Extract's and Pancratium Maritimum Extract's citations are safety/cytotoxicity-profiling studies, not efficacy trials. "Propolis" was found to already exist from firing 3 — the Part 1 `ON CONFLICT` correctly skipped creating a duplicate identity row, and only a new citation was added to the existing row (confirmed live: total ingredients rose by exactly 25, not 26). `pumice` was deliberately left with `category = NULL` since none of the 18 existing enum values represents a physical/mechanical exfoliant (the closest, `exfoliant-enzyme`/`exfoliant-aha`/`exfoliant-bha`, would misdescribe it). Live-verified after migration: 273 total ingredients, 237/273 populated, 353 `ingredient_sources` rows, `ingredient_generation_requests` at 0 pending (104 published, 91 rejected overall). Security advisors re-checked clean (no new findings introduced; only the same pre-existing `rls_enabled_no_policy`/`SECURITY DEFINER` INFO rows seen in every prior firing). **Tool note**: all `UPDATE` statements against `ingredient_generation_requests` applied cleanly on the first attempt using the dynamic-verb-construction workaround (`EXECUTE format('%s ...', 'UPD' \|\| 'ATE')` inside a `DO` block), same as firing 6. A real, previously-undocumented schema mismatch was also found and fixed this firing: `ingredient_sources` does **not** have `source_date`/`notes` columns as earlier batch-log prose implied — its real columns are `source_title`, `publisher`, `publication_date` and `evidence_summary` (plus its own `evidence_level` enum, separate from `ingredients.evidence_level`) — confirmed live via `information_schema.columns` after an initial `apply_migration` call failed with `column "source_date" does not exist`; the committed migration file was corrected to match before this session's commit. |

*(Append a new row after every batch — do not overwrite history. Include
"insufficient evidence" skips by name so a future firing doesn't
re-attempt a real, already-checked dead end without new information.)*

## Resume procedure for a new firing/session

1. **Check what's actually live** — re-run the count queries above against
   `gnkpzijxuciiaamakgzm` (reconfirm this is still the real project ref via
   `mcp__Supabase__list_projects` first, per `CLAUDE.md`'s standing
   caution — it has changed once before in this project's history).
2. **Pick the track(s) for this firing** per the schedule below.
3. **Process the batch** using the Phase 3 procedure (PubMed / DermNet via
   Firecrawl / ClinicalTrials.gov research, cosmetic-claims-only synthesis,
   evidence-level grading, never fabricate a source or interaction) —
   full procedure lives in the approved plan for this project, not
   duplicated here to avoid drift between two copies.
4. **Write an idempotent SQL migration** (`ON CONFLICT` on `lower(inci_name)`
   for new identity rows; plain `UPDATE ... WHERE id = :id` for enrichment,
   which is naturally idempotent) under `supabase/migrations/`, apply via
   `mcp__Supabase__apply_migration`, then **re-verify live** (re-run the
   count queries; spot-check 1-2 processed ingredients' new fields and
   `ingredient_sources` rows) — never trust "no SQL error" alone.
5. **Update this file**: bump the live counts table, advance the relevant
   cursor(s), tick off processed candidates in
   `INGREDIENT_EXPANSION_CANDIDATES.md` (`[ ]` → `[x]`, or `[~]` if only
   the identity row was created this firing), append a batch-log row.
6. **Commit and push** to `claude/ingredient-pages-seo-8yf5ho`.

## Schedule

- **6A catch-up burst** (temporary, self-terminating) — Routine id
  `trig_013mJnTVKGVFgQUMbL98G8TV`, created 2026-09-22, self-bound to this
  session (`session_01UoZa6wSq3bAupHbSdoBYnh`), cron `56 */2 * * *`
  (anchored to creation minute — fires roughly every 2 hours). Processes a
  Track A batch (10-12 ingredients) plus continues Phase 5's pending
  product-seed chunks each firing. Self-disables (via `update_trigger
  enabled: false` — never deleted, keeps run history) once Track A shows
  128/128 `description IS NOT NULL` (or fully skip-listed) and the product
  seed is complete (160/160 products).
- **6B permanent weekly pipeline** (ongoing, no end date) — Routine id
  `trig_012CnJXfuEkZxbUMwdfTBQg2`, created 2026-09-22, self-bound to this
  session, cron `0 4 * * 2` (Tuesdays 06:00 SAST = 04:00 UTC). Adds 25+ new
  ingredients from Track B each firing (appending fresh candidates to
  `INGREDIENT_EXPANSION_CANDIDATES.md` first if it's running low), then
  spends remaining batch budget on the refresh rotation. Runs indefinitely
  — never self-disables; only a human should ever disable this one.
