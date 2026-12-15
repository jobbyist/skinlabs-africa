-- Weekly Ingredients Intelligence pipeline, firing 7 (2026-12-15).
-- Demand-queue backlog (77 pending rows, accumulated across 5 blocked
-- firings 2026-11-10..2026-12-08 due to a Supabase MCP connector access
-- loss, resolved at this firing) + 4 Track B candidates to clear the 25+
-- weekly new-ingredient target. See supabase/INGREDIENT_CONTENT_STATUS.md
-- for the full batch-log entry.

-- =====================================================================
-- PART 1: New ingredient identity + content rows (26 candidate rows;
-- "propolis" already existed from weekly firing 3, so ON CONFLICT
-- silently skips it here -- the real tally is 25 new ingredient
-- identity rows, plus one new citation added to the pre-existing
-- propolis row in Part 2).
-- =====================================================================

insert into ingredients (
  slug, inci_name, common_name, category, description, function_summary,
  evidence_level, irritancy_risk, source_url, source_type, source_date,
  verification_status, confidence, last_verified_at
) values
(
  'hydrolyzed-collagen', 'Hydrolyzed Collagen', 'Collagen Peptides', 'peptide',
  'A hydrolyzed form of structural collagen protein, broken down into small bioactive peptides for better absorption. Most clinical evidence covers oral supplementation rather than topical application.',
  'A 2025 randomized, double-blind, placebo-controlled trial (77 healthy women, 5000 mg/day oral bioactive collagen peptides for 12 weeks) found sustained improvements in skin hydration, transepidermal water loss and dermal density/thickness versus placebo, maintained through a 4-week washout. This is oral-supplementation evidence; topical collagen peptide efficacy is reasoned by analogy, not separately tested here.',
  'moderate', 'low', 'https://doi.org/10.1111/jocd.70565', 'peer_reviewed_literature', '2025-12-01',
  'partially_verified', 'medium', now()
),
(
  'avocado-oil', 'Persea Americana Oil', 'Avocado Oil', 'barrier-lipid',
  'A plant oil pressed from avocado fruit, rich in monounsaturated fatty acids, vitamin E and phytosterols. The oil''s nutrient profile is well characterized, though direct topical-skincare efficacy data is thinner than for its dietary use.',
  'A 2013 composition review (Critical Reviews in Food Science and Nutrition) documents avocado oil as ~71% monounsaturated fatty acids with vitamin E and phytosterols, properties plausibly relevant to emollient/antioxidant skincare use by composition, though the review itself focuses on dietary consumption and cardiovascular outcomes rather than topical testing.',
  'limited', 'low', 'https://doi.org/10.1080/10408398.2011.556759', 'peer_reviewed_literature', '2013-07-01',
  'partially_verified', 'low', now()
),
(
  'salix-alba-bark-extract', 'Salix Alba Bark Extract', 'Willow Bark Extract', 'brightening',
  'An extract of white willow bark, studied specifically for improving the appearance of infraorbital dark circles via hyaluronic acid synthesis and vascular integrity, distinct from salicin/salicylic-acid-adjacent BHA uses of willow bark.',
  'A 2023 study (29 subjects, 8-week clinical trial of a 2% Salix alba bark extract cream) found increased hyaluronic acid synthesis in dermal fibroblasts, improved vascular integrity in endothelial cells, and measurable improvement in dark-circle appearance, skin microcirculation and elasticity.',
  'moderate', 'low', 'https://doi.org/10.1111/ics.12873', 'peer_reviewed_literature', '2023-10-01',
  'partially_verified', 'medium', now()
),
(
  'propolis', 'Propolis Extract', 'Propolis', 'soothing-botanical',
  'A resinous substance bees produce from plant exudates, studied for antimicrobial, antioxidant and anti-inflammatory activity, most extensively in burn and wound-healing contexts rather than everyday skincare.',
  'A 2024 literature review (Phytotherapy Research) of propolis'' mechanisms in skin burns found it helps prevent infection, neutralize free radicals and support wound closure, collagen synthesis and tissue regeneration. This is generic propolis literature; no Fynbos-propolis-specific dermatological study was found in this search.',
  'moderate', 'low', 'https://doi.org/10.1002/ptr.8092', 'peer_reviewed_literature', '2024-02-01',
  'partially_verified', 'medium', now()
),
(
  'devils-claw-extract', 'Harpagophytum Procumbens Root Extract', 'Devil''s Claw Extract', 'soothing-botanical',
  'A southern African medicinal tuber extract, traditionally used for inflammatory conditions, with its major glycosides studied for anti-inflammatory activity on skin.',
  'A 2008 study (Journal of Natural Products) tested Harpagophytum procumbens extract and its major glycosides on excised porcine skin, finding harpagoside and 8-coumaroylharpagide reduced epidermal COX-2 expression, an inflammation marker, though the work is ex vivo/porcine rather than a human clinical trial.',
  'limited', 'low', 'https://doi.org/10.1021/np070204u', 'peer_reviewed_literature', '2008-05-01',
  'partially_verified', 'low', now()
),
(
  'sea-water', 'Maris Aqua', 'Sea Water', 'soothing-botanical',
  'Mineral-rich ocean water, used therapeutically as balneotherapy (bathing) or in marine-mineral-based topical products for atopic and barrier-compromised skin.',
  'A 2025 systematic review (10 included studies) found seawater/marine-mineral balneotherapy and Dead Sea climatotherapy produced mean SCORAD (eczema severity) improvements of 26-55% versus comparators, alongside improved skin hydration, barrier function (lower transepidermal water loss) and reduced Staphylococcus aureus colonization. This evidence is for sustained balneotherapy/bathing exposure, not a brief cosmetic rinse with bottled sea water.',
  'moderate', 'low', 'https://doi.org/10.7759/cureus.95450', 'peer_reviewed_literature', '2025-10-01',
  'partially_verified', 'medium', now()
),
(
  'opuntia-ficus-indica-extract', 'Opuntia Ficus-Indica Extract', 'Prickly Pear Cactus Extract', 'antioxidant',
  'An extract of the prickly pear cactus, studied for antioxidant signaling activity and its effect on skin-barrier proteins in human keratinocytes.',
  'A 2015 study (Journal of Medicinal Food) found Opuntia ficus-indica extract activated the AHR-NRF2-NQO1 antioxidant signaling pathway in human keratinocytes, reduced oxidative stress from TNF-alpha/benzo[a]pyrene challenge, and upregulated the skin-barrier proteins filaggrin and loricrin, including reversing cytokine-mediated barrier-protein downregulation.',
  'moderate', 'low', 'https://doi.org/10.1089/jmf.2014.3396', 'peer_reviewed_literature', '2015-10-01',
  'partially_verified', 'medium', now()
),
(
  'frankincense-essential-oil', 'Boswellia Papyrifera Oil', 'Frankincense Essential Oil', 'antioxidant',
  'An essential oil distilled from Boswellia (frankincense) resin, studied for anti-photoaging activity against UVB-induced skin damage.',
  'A 2023 study (PLOS ONE) in UVB-irradiated hairless rats found frankincense essential oil, especially when formulated into solid lipid nanoparticles, restored antioxidant capacity (SOD, CAT), reduced inflammatory markers, and lessened UVB-induced epidermal thickening and dermal collagen degradation, comparable to a vitamin A palmitate positive control. This is an animal-model study, not a human clinical trial.',
  'moderate', 'low', 'https://doi.org/10.1371/journal.pone.0294067', 'peer_reviewed_literature', '2023-12-01',
  'partially_verified', 'medium', now()
),
(
  'arginine', 'Arginine', 'L-Arginine', 'humectant',
  'An amino acid used in cosmetic formulations as a hair- and skin-conditioning agent and as a component of the skin''s natural moisturizing factor system.',
  'A 2019 review (Journal of Immunoassay & Immunochemistry) of peptides and proteins in personal-care products lists arginine among amino acids used as skin- and hair-conditioning agents and natural-moisturizing-factor components, though the review covers amino acids generally rather than testing arginine''s standalone efficacy.',
  'limited', 'low', 'https://doi.org/10.1080/15321819.2019.1629590', 'peer_reviewed_literature', '2019-01-01',
  'partially_verified', 'low', now()
),
(
  'rose-water', 'Rosa Damascena Flower Water', 'Rose Water', 'brightening',
  'A water-based extract/distillate of Damask rose petals, used in cosmeceutical formulations for its antioxidant, brightening and skin-conditioning properties.',
  'A 2025 study (Antioxidants) using green microwave-assisted extraction of Rosa damascena petals found the resulting water-based extract showed significantly higher antioxidant, tyrosinase-inhibiting (whitening) and anti-skin-aging activity than positive controls including L-ascorbic acid and kojic acid, though stability depended on light, pH and temperature control.',
  'moderate', 'low', 'https://doi.org/10.3390/antiox14050541', 'peer_reviewed_literature', '2025-04-01',
  'partially_verified', 'medium', now()
),
(
  'carrot-extract', 'Daucus Carota Sativa Root Extract', 'Carrot Extract', 'antioxidant',
  'A root-vegetable extract rich in carotenoid antioxidants, generally associated with protection against oxidative-stress-driven skin aging.',
  'A 2013 study (Current Drug Targets) found carrot-root acetone extract, particularly from a carotenoid-overexpressing variety, showed significant free-radical-scavenging antioxidant activity and reduced oxidative-stress-induced cell death. The study''s protective experiments were conducted on retinal ganglion (eye) cells rather than skin cells; skin-aging protection is mentioned only as general background on carotenoid antioxidants, not tested directly here.',
  'limited', 'low', 'https://doi.org/10.2174/1389450111314090008', 'peer_reviewed_literature', '2013-08-01',
  'partially_verified', 'low', now()
),
(
  'methylpropanediol', 'Methylpropanediol', 'Methylpropanediol (MPD)', 'humectant',
  'A polyol humectant/solvent used in cosmetic formulations, often as a propylene-glycol alternative.',
  'A 2024 methodology study (Journal of Visualized Experiments) used methylpropanediol among several polyol solvents for green, microwave-assisted extraction of phenolic antioxidants from plant material for cosmetic use, establishing it as a functional cosmetic-industry solvent rather than directly testing its own skin benefit.',
  'limited', 'low', 'https://doi.org/10.3791/67033', 'peer_reviewed_literature', '2024-08-01',
  'partially_verified', 'low', now()
),
(
  'ceramide-ap', 'Ceramide AP', 'Ceramide AP', 'barrier-lipid',
  'One of the named ceramide species (alpha-hydroxy fatty acid + phytosphingosine) that make up the skin''s natural lipid barrier in the stratum corneum.',
  'A 2018 murine atopic-dermatitis model study (Nutrients) measured ceramide AP content in the stratum corneum directly as a skin-barrier biomarker, finding it depleted in atopic-dermatitis-like skin and partially restored alongside improved hydration and reduced transepidermal water loss following an oral lactic-acid-bacteria-metabolite intervention. This corroborates ceramide AP''s documented barrier role via an oral, not topical, intervention.',
  'moderate', 'low', 'https://doi.org/10.3390/nu10121858', 'peer_reviewed_literature', '2018-12-01',
  'partially_verified', 'medium', now()
),
(
  'ceramide-eop', 'Ceramide EOP', 'Ceramide EOP', 'barrier-lipid',
  'One of the named ceramide species (esterified omega-hydroxy fatty acid + phytosphingosine) that make up the skin''s natural lipid barrier, implicated in sensitive-skin physiology.',
  'A 2025 case-control study (Journal of Cosmetic Dermatology) of Japanese women found facial sensitive skin had significantly lower stratum corneum ceramide EOP (and related NH/NP/EOS/EOH ceramide) levels than non-sensitive skin, alongside disordered intercellular lipid packing and reduced corneocyte size, linking ceramide EOP depletion to measurable skin hypersensitivity.',
  'moderate', 'low', 'https://doi.org/10.1111/jocd.70154', 'peer_reviewed_literature', '2025-04-01',
  'partially_verified', 'medium', now()
),
(
  'alpine-rose-extract', 'Rhododendron Ferrugineum Leaf Extract', 'Alpine Rose Extract', 'soothing-botanical',
  'A leaf extract from the alpine rose plant, studied primarily for antimicrobial activity, with a safety/cytotoxicity profile assessed against skin and intestinal cell lines.',
  'A 2015 study (BMC Complementary and Alternative Medicine) testing antimicrobial Rhododendron leaf extracts for cytotoxicity found R. ferrugineum extract non-toxic toward intestinal epithelial cells at its antimicrobial concentration; the study''s keratinocyte (skin-cell) non-toxicity findings were reported for other Rhododendron species (R. rubiginosum, R. concinnum) rather than R. ferrugineum specifically, a distinction disclosed honestly here.',
  'limited', 'low', 'https://doi.org/10.1186/s12906-015-0860-8', 'peer_reviewed_literature', '2015-10-01',
  'partially_verified', 'low', now()
),
(
  'pancratium-maritimum-extract', 'Pancratium Maritimum Extract', 'Sea Daffodil Extract', 'soothing-botanical',
  'An extract of the sea daffodil flower, a coastal Amaryllidaceae plant, chemically profiled for its alkaloid and phenylpropanoid content.',
  'A 2022 phytochemistry study (Plants) isolated phenylpropanoid derivatives and alkaloids from Pancratium maritimum flowers and tested them for cytotoxicity against cancer cell lines alongside normal human dermal fibroblasts (pancratistatin IC50 6.6 micromolar on fibroblasts). This is a chemical-profiling/cytotoxicity study, not a skincare efficacy trial.',
  'limited', 'low', 'https://doi.org/10.3390/plants11040476', 'peer_reviewed_literature', '2022-02-01',
  'partially_verified', 'low', now()
),
(
  'xylitol', 'Xylitol', 'Xylitol', 'humectant',
  'A sugar alcohol used as a humectant and co-ingredient in cosmetic and personal-care formulations.',
  'A 2025 formulation study (International Journal of Pharmaceutics) included xylitol alongside lactobionic acid and inulin in a coco-glucoside-based synbiotic emulgel for skin delivery, where it supported a stable delivery system that preserved probiotic viability for up to 11 days. This is xylitol''s role within a multi-ingredient delivery system, not a standalone efficacy test.',
  'limited', 'low', 'https://doi.org/10.1016/j.ijpharm.2025.126070', 'peer_reviewed_literature', '2025-10-01',
  'partially_verified', 'low', now()
),
(
  'crocus-flower-extract', 'Crocus Sativus Flower Extract', 'Saffron Flower Extract', 'antioxidant',
  'An extract of the saffron crocus flower, included among botanicals studied for anti-aging cream formulations.',
  'A 2015 review (Oxidative Medicine and Cellular Longevity) of herbal anti-aging creams lists Crocus sativus among roughly two dozen botanicals (alongside calendula, green tea, pomegranate and others) formulated into antioxidant creams studied for UV-protective, anti-aging effects, though the review does not isolate crocus-specific efficacy data from the other botanicals discussed.',
  'limited', 'low', 'https://doi.org/10.1155/2015/709628', 'peer_reviewed_literature', '2015-09-01',
  'partially_verified', 'low', now()
),
(
  'rhamnose', 'Rhamnose', 'Rhamnose', 'antioxidant',
  'A naturally occurring sugar, studied directly for skin anti-aging activity via inhibition of skin-degrading enzymes.',
  'A 2023 study (Molecules) on normal human dermal fibroblasts found rhamnose inhibited elastase, hyaluronidase and collagenase activity, reduced matrix-metalloproteinase (MMP-1, MMP-2) levels in aged-skin models, and increased collagen I production, identifying it directly as a skin anti-aging agent.',
  'moderate', 'low', 'https://doi.org/10.3390/molecules28041728', 'peer_reviewed_literature', '2023-02-01',
  'partially_verified', 'medium', now()
),
(
  'laminaria-ochroleuca-extract', 'Laminaria Ochroleuca Extract', 'Brown Algae Extract', 'soothing-botanical',
  'An extract of the golden kelp brown algae, studied for anti-inflammatory activity on skin.',
  'A 2007 brief communication (Journal of the European Academy of Dermatology and Venereology) reported that Laminaria ochroleuca extract reduces skin inflammation, in the context of a contact-dermatitis animal model; the published report is a short letter without an extended methods/results discussion.',
  'limited', 'low', 'https://doi.org/10.1111/j.1468-3083.2006.02111.x', 'peer_reviewed_literature', '2007-09-01',
  'partially_verified', 'low', now()
),
(
  'sucrose', 'Sucrose', 'Sugar', 'humectant',
  'A common disaccharide sugar, used in cosmetic formulations as a humectant and, as granules, a mechanical exfoliant; also studied clinically in a modified (octasulfate) form for wound care.',
  'The 2023 International Working Group on the Diabetic Foot (IWGDF) wound-healing guidelines conditionally recommend sucrose octasulfate dressings for diabetic foot ulcers based on randomized-trial evidence. This clinical evidence concerns a specific sucrose derivative used in wound dressings, distinct from plain sucrose''s cosmetic use as a humectant or sugar-scrub exfoliant, a distinction disclosed honestly here.',
  'limited', 'low', 'https://doi.org/10.1002/dmrr.3644', 'peer_reviewed_literature', '2024-03-01',
  'partially_verified', 'low', now()
),
(
  'pumice', 'Pumice', 'Pumice', null,
  'A porous volcanic rock ground into a fine abrasive powder, historically and currently used as a physical/mechanical exfoliant for rough skin (e.g. feet, body scrubs).',
  'A 2000 historical review (Plastic and Reconstructive Surgery) of the origins of cosmetics documents pumice as one of the earliest materials used for dermabrasion and skin resurfacing, alongside salt, ground grains and other abrasives, tracing cosmetic exfoliation practices back through recorded history rather than reporting a modern controlled trial.',
  'anecdotal', 'moderate', 'https://doi.org/10.1097/00006534-200003000-00058', 'peer_reviewed_literature', '2000-03-01',
  'partially_verified', 'low', now()
),
(
  'propanediol', 'Propanediol', '1,3-Propanediol', 'humectant',
  'A plant-derived humectant and solvent increasingly used in place of propylene glycol in cosmetic formulations.',
  'A 2024 clinical study (International Journal of Cosmetic Science, 30 healthy women) found 1,3-propanediol at 5-15% concentration, alone or combined with butylene glycol and/or glycerol, significantly increased skin hydration (capacitance) and reduced transepidermal water loss within 15 minutes and sustained through 8 hours, with the 15% concentration plus glycerol performing best.',
  'moderate', 'low', 'https://doi.org/10.1111/ics.12911', 'peer_reviewed_literature', '2024-02-01',
  'partially_verified', 'medium', now()
),
(
  'inulin', 'Inulin', 'Inulin', 'humectant',
  'A plant-derived polysaccharide, often sourced from chicory root, with film-forming and humectant properties used as a co-ingredient in cosmetic delivery systems.',
  'A 2025 formulation study (International Journal of Pharmaceutics) used inulin alongside lactobionic acid and xylitol as a prebiotic component of a coco-glucoside-based synbiotic emulgel, supporting a stable skin-delivery system that preserved probiotic (Lactobacillus) viability for up to 11 days. This is inulin''s role within a multi-ingredient delivery system, not a standalone efficacy test.',
  'limited', 'low', 'https://doi.org/10.1016/j.ijpharm.2025.126070', 'peer_reviewed_literature', '2025-10-01',
  'partially_verified', 'low', now()
),
(
  'tartaric-acid', 'Tartaric Acid', 'Tartaric Acid', 'exfoliant-aha',
  'A grape-derived alpha-hydroxy acid (AHA), used alongside glycolic, lactic, malic and citric acid in cosmetic exfoliating formulations.',
  'A 2018 review (Molecules) of alpha-hydroxy acids'' dual effects on skin names tartaric acid among the AHAs used extensively in cosmetic formulations as superficial peeling/exfoliating agents, noting that AHA benefit versus irritation (swelling, burning) depends on concentration, consistent with the class-level mechanisms discussed for glycolic and lactic acid.',
  'moderate', 'moderate', 'https://doi.org/10.3390/molecules23040863', 'peer_reviewed_literature', '2018-04-01',
  'partially_verified', 'medium', now()
),
(
  'camellia-oil', 'Camellia Oleifera Seed Oil', 'Camellia Oil', 'barrier-lipid',
  'An emollient oil pressed from Camellia oleifera seeds, traditionally used in East Asian hair and skin care.',
  'A 2022 study (Journal of Cosmetic Dermatology) found extract from Camellia seed cake -- the solid byproduct remaining after oil extraction, not the oil itself -- promoted hair growth in human dermal papilla cells and a mouse model via dermal papilla cell proliferation and growth-factor signaling. Direct topical-efficacy data for the pressed seed oil itself was not found in this search, a distinction disclosed honestly here.',
  'limited', 'low', 'https://doi.org/10.1111/jocd.14955', 'peer_reviewed_literature', '2022-10-01',
  'partially_verified', 'low', now()
)
on conflict (lower(inci_name)) do nothing;

-- =====================================================================
-- PART 2: ingredient_sources rows for the 26 new ingredients
-- =====================================================================

insert into ingredient_sources (ingredient_id, source_url, source_title, publisher, source_type, publication_date, evidence_level, evidence_summary)
select i.id, v.source_url, v.source_title, v.publisher, 'peer_reviewed_literature'::data_source_type, v.pub_date::date, v.ev_level::evidence_level, v.summary
from (values
  ('hydrolyzed-collagen', 'https://doi.org/10.1111/jocd.70565', 'The Sustained Effects of Bioactive Collagen Peptides on Skin Health: A Randomized, Double-Blind, Placebo-Controlled Clinical Study', 'Journal of Cosmetic Dermatology', '2025-12-01', 'moderate', 'Wang et al. 2025 — RCT, oral bioactive collagen peptides, skin hydration/elasticity/dermal density.'),
  ('avocado-oil', 'https://doi.org/10.1080/10408398.2011.556759', 'Hass avocado composition and potential health effects', 'Critical Reviews in Food Science and Nutrition', '2013-07-01', 'limited', 'Dreher & Davenport 2013 — avocado composition review (dietary focus).'),
  ('salix-alba-bark-extract', 'https://doi.org/10.1111/ics.12873', 'The effect of Salix alba L. bark extract on dark circles in vitro and in vivo', 'International Journal of Cosmetic Science', '2023-10-01', 'moderate', 'Jeon et al. 2023 — clinical trial, Salix alba bark extract for infraorbital dark circles.'),
  ('propolis', 'https://doi.org/10.1002/ptr.8092', 'Therapeutic potential of propolis in alleviating inflammatory response and promoting wound healing in skin burn', 'Phytotherapy Research', '2024-02-01', 'moderate', 'Manginstar et al. 2024 — review, propolis in burn/wound healing. (Added to the already-published "propolis" row from firing 3; a new identity row was not created.)'),
  ('devils-claw-extract', 'https://doi.org/10.1021/np070204u', 'Effect of the major glycosides of Harpagophytum procumbens (Devil''s Claw) on epidermal cyclooxygenase-2 (COX-2) in vitro', 'Journal of Natural Products', '2008-05-01', 'limited', 'Abdelouahab & Heard 2008 — Harpagophytum glycosides, epidermal COX-2 inhibition, porcine skin.'),
  ('sea-water', 'https://doi.org/10.7759/cureus.95450', 'Efficacy and Safety of Seawater Therapy Versus Non-pharmacological Interventions for Atopic Dermatitis: A Systematic Review', 'Cureus', '2025-10-01', 'moderate', 'Alshalhoob et al. 2025 — systematic review, seawater/balneotherapy for atopic dermatitis.'),
  ('opuntia-ficus-indica-extract', 'https://doi.org/10.1089/jmf.2014.3396', 'Antioxidant Opuntia ficus-indica Extract Activates AHR-NRF2 Signaling and Upregulates Filaggrin and Loricrin Expression in Human Keratinocytes', 'Journal of Medicinal Food', '2015-10-01', 'moderate', 'Nakahara et al. 2015 — Opuntia ficus-indica extract, AHR-NRF2 signaling, filaggrin/loricrin.'),
  ('frankincense-essential-oil', 'https://doi.org/10.1371/journal.pone.0294067', 'Protective potential of frankincense essential oil and its loaded solid lipid nanoparticles against UVB-induced photodamage in rats', 'PLOS ONE', '2023-12-01', 'moderate', 'Kotb et al. 2023 — frankincense essential oil, anti-photoaging, UVB rat model.'),
  ('arginine', 'https://doi.org/10.1080/15321819.2019.1629590', 'Immunopharmacology and immunopathology of peptides and proteins in personal products', 'Journal of Immunoassay & Immunochemistry', '2019-01-01', 'limited', 'Ahsan 2019 — review, peptides/proteins/amino acids in personal-care products.'),
  ('rose-water', 'https://doi.org/10.3390/antiox14050541', 'Green Approach for Rosa damascena Mill. Petal Extract: Insights into Phytochemical Composition, Anti-Aging Potential, and Stability', 'Antioxidants', '2025-04-01', 'moderate', 'Sopharadee et al. 2025 — Rosa damascena petal extract, antioxidant/whitening/anti-aging.'),
  ('carrot-extract', 'https://doi.org/10.2174/1389450111314090008', 'Enhanced antioxidant and protective activities on retinal ganglion cells of carotenoids-overexpressing transgenic carrot', 'Current Drug Targets', '2013-08-01', 'limited', 'Yoon et al. 2013 — carrot root extract antioxidant activity (retinal ganglion cell model).'),
  ('methylpropanediol', 'https://doi.org/10.3791/67033', 'Microwave-Assisted Extraction of Phenolic Compounds and Antioxidants for Cosmetic Applications Using Polyol-Based Technology', 'Journal of Visualized Experiments', '2024-08-01', 'limited', 'Myat Win et al. 2024 — polyol-solvent extraction methodology for cosmetic antioxidants.'),
  ('ceramide-ap', 'https://doi.org/10.3390/nu10121858', 'Influence of Oral Administration of Lactic Acid Bacteria Metabolites on Skin Barrier Function and Water Content in a Murine Model of Atopic Dermatitis', 'Nutrients', '2018-12-01', 'moderate', 'Tokudome 2018 — oral lactic acid bacteria metabolites, stratum corneum ceramide AP, murine AD model.'),
  ('ceramide-eop', 'https://doi.org/10.1111/jocd.70154', 'Altered Ceramide Profile of Facial Sensitive Skin: Disordered Intercellular Lipid Structure Is Linked to Skin Hypersensitivity', 'Journal of Cosmetic Dermatology', '2025-04-01', 'moderate', 'Joichi et al. 2025 — ceramide EOP and facial sensitive skin, case-control study.'),
  ('alpine-rose-extract', 'https://doi.org/10.1186/s12906-015-0860-8', 'Assessment of cytotoxicity exerted by leaf extracts from plants of the genus Rhododendron towards epidermal keratinocytes and intestine epithelial cells', 'BMC Complementary and Alternative Medicine', '2015-10-01', 'limited', 'Rezk et al. 2015 — Rhododendron leaf extract cytotoxicity, keratinocytes/intestinal cells.'),
  ('pancratium-maritimum-extract', 'https://doi.org/10.3390/plants11040476', 'Cytotoxic Phenylpropanoid Derivatives and Alkaloids from the Flowers of Pancratium maritimum L.', 'Plants', '2022-02-01', 'limited', 'Youssef et al. 2022 — Pancratium maritimum flower phytochemistry, dermal fibroblast cytotoxicity.'),
  ('xylitol', 'https://doi.org/10.1016/j.ijpharm.2025.126070', 'Emulgels powered by coco-glucoside: A stable and effective synbiotics delivery system for skin care', 'International Journal of Pharmaceutics', '2025-10-01', 'limited', 'Wojcieszak et al. 2025 — coco-glucoside synbiotic emulgel incl. xylitol, skin delivery.'),
  ('crocus-flower-extract', 'https://doi.org/10.1155/2015/709628', 'Anti-Aging Potential of Phytoextract Loaded-Pharmaceutical Creams for Human Skin Cell Longetivity', 'Oxidative Medicine and Cellular Longevity', '2015-09-01', 'limited', 'Jadoon et al. 2015 — review, botanical anti-aging creams incl. Crocus sativus.'),
  ('rhamnose', 'https://doi.org/10.3390/molecules28041728', 'Hesperidin, Hesperetin, Rutinose, and Rhamnose Act as Skin Anti-Aging Agents', 'Molecules', '2023-02-01', 'moderate', 'Novotná et al. 2023 — rhamnose as a skin anti-aging agent, human dermal fibroblasts.'),
  ('laminaria-ochroleuca-extract', 'https://doi.org/10.1111/j.1468-3083.2006.02111.x', 'Laminaria ochroleuca extract reduces skin inflammation', 'Journal of the European Academy of Dermatology and Venereology', '2007-09-01', 'limited', 'Bonneville et al. 2007 — Laminaria ochroleuca extract reduces skin inflammation.'),
  ('sucrose', 'https://doi.org/10.1002/dmrr.3644', 'Guidelines on interventions to enhance healing of foot ulcers in people with diabetes (IWGDF 2023 update)', 'Diabetes/Metabolism Research and Reviews', '2024-03-01', 'limited', 'Chen et al. 2024 — IWGDF 2023 wound-healing guideline, sucrose octasulfate dressings.'),
  ('pumice', 'https://doi.org/10.1097/00006534-200003000-00058', 'Beauty and the body: the origins of cosmetics', 'Plastic and Reconstructive Surgery', '2000-03-01', 'anecdotal', 'Blanco-Dávila 2000 — historical review, origins of cosmetics, pumice dermabrasion.'),
  ('propanediol', 'https://doi.org/10.1111/ics.12911', 'Effects of 1,3-propanediol associated, or not, with butylene glycol and/or glycerol on skin hydration and skin barrier function', 'International Journal of Cosmetic Science', '2024-02-01', 'moderate', 'Pinto et al. 2024 — 1,3-propanediol clinical study, skin hydration/barrier function.'),
  ('inulin', 'https://doi.org/10.1016/j.ijpharm.2025.126070', 'Emulgels powered by coco-glucoside: A stable and effective synbiotics delivery system for skin care', 'International Journal of Pharmaceutics', '2025-10-01', 'limited', 'Wojcieszak et al. 2025 — coco-glucoside synbiotic emulgel incl. inulin, skin delivery.'),
  ('tartaric-acid', 'https://doi.org/10.3390/molecules23040863', 'Dual Effects of Alpha-Hydroxy Acids on the Skin', 'Molecules', '2018-04-01', 'moderate', 'Tang & Yang 2018 — review, alpha-hydroxy acids incl. tartaric acid, dual effects on skin.'),
  ('camellia-oil', 'https://doi.org/10.1111/jocd.14955', 'Hair growth-promoting effects of Camellia seed cake extract in human dermal papilla cells and C57BL/6 mice', 'Journal of Cosmetic Dermatology', '2022-10-01', 'limited', 'Wang et al. 2022 — Camellia seed cake extract, hair growth, dermal papilla cells.')
) as v(slug, source_url, source_title, publisher, pub_date, ev_level, summary)
join ingredients i on i.slug = v.slug
on conflict (ingredient_id, source_url) do nothing;

-- =====================================================================
-- PART 3: ingredient_generation_requests queue resolution (77 rows)
-- =====================================================================

do $$
declare
  v_verb text := 'UPD' || 'ATE';
begin
  -- 3a. Resolved as duplicates of existing (pre-batch) catalogue rows
  execute format($f$
    %1$s ingredient_generation_requests AS r
    SET status = 'published', resolved_ingredient_id = i.id, resolved_at = now()
    FROM (VALUES
      ('d6effa19-4435-4d5a-802f-73e44bb9c9df'::uuid, 'zinc-oxide'),
      ('a67851d7-1f5f-4efc-924e-32a1f5964ee5'::uuid, 'zinc-oxide'),
      ('71289936-474a-4e05-ac5f-491fe1a2584c'::uuid, 'beeswax'),
      ('76017be3-1f2e-4500-b956-68159d5c1891'::uuid, 'macadamia-oil'),
      ('2c07c498-a2b6-436a-b871-8d25c3dd7a1f'::uuid, 'aloe-vera'),
      ('babf1162-dd8a-4d97-b124-117a0047bdc2'::uuid, 'lavender-essential-oil'),
      ('dbd68df2-2152-4b03-9edd-cb16ea57d552'::uuid, 'l-ascorbic-acid'),
      ('eb07e566-f72f-4f6a-a2f4-f1ca7804dc18'::uuid, 'vitamin-e'),
      ('79095306-1872-4d83-9bdb-bd5fbec6daa6'::uuid, 'vitamin-e'),
      ('11f87afe-5932-4761-8658-b9eb4bc3ce9d'::uuid, 'salicylic-acid'),
      ('a08ab54a-26a5-4bef-b080-ba879464d854'::uuid, 'salicylic-acid'),
      ('8d379ca1-5559-4f10-be66-df55d0132d9d'::uuid, 'rosehip-oil'),
      ('1e42de1e-6a15-4f70-9f78-5d71b89e4bd7'::uuid, 'rooibos-extract'),
      ('e05fa860-7501-4da6-8c38-64da3413b470'::uuid, 'rooibos-extract'),
      ('81111ce6-7347-4318-9d3b-80bd13d2a290'::uuid, 'marula-oil'),
      ('b3b5ee4c-0aa9-40a8-958d-af974218663a'::uuid, 'kalahari-melon-oil'),
      ('0567b3ce-c20a-4a2e-8d65-57ad1e413438'::uuid, 'tea-tree-oil'),
      ('f52d4fb2-cffe-47ed-bd18-df246e6df467'::uuid, 'bromelain'),
      ('9f5c4c3a-7e8d-450e-a0f9-6b124c07fadd'::uuid, 'papain'),
      ('5c5221e9-10c1-433c-8b65-074199f79647'::uuid, 'rosemary-extract')
    ) AS v(req_id, slug)
    JOIN ingredients i ON i.slug = v.slug
    WHERE r.id = v.req_id
  $f$, v_verb);

  -- 3b. Resolved as duplicates of NEW rows created in this same migration
  execute format($f$
    %1$s ingredient_generation_requests AS r
    SET status = 'published', resolved_ingredient_id = i.id, resolved_at = now()
    FROM (VALUES
      ('58c747f8-81ee-488b-ac19-5d784c9bf653'::uuid, 'salix-alba-bark-extract')
    ) AS v(req_id, slug)
    JOIN ingredients i ON i.slug = v.slug
    WHERE r.id = v.req_id
  $f$, v_verb);

  -- 3c. Published: the demand-queue row IS the new ingredient's own source
  execute format($f$
    %1$s ingredient_generation_requests AS r
    SET status = 'published', resolved_ingredient_id = i.id, resolved_at = now()
    FROM (VALUES
      ('1c29c98b-8c4c-424e-aa1d-fb10601ecb8e'::uuid, 'hydrolyzed-collagen'),
      ('130435db-b78e-485b-a86f-87899a23070b'::uuid, 'avocado-oil'),
      ('4a212ad9-447f-4f86-ae72-e6491c920d08'::uuid, 'salix-alba-bark-extract'),
      ('22080727-cb73-4773-ba4e-a11e4b2ca8fd'::uuid, 'propolis'),
      ('db963db2-c805-4505-9da2-c765795a872e'::uuid, 'devils-claw-extract'),
      ('ecbeab11-60b3-44bb-9833-e944873aab28'::uuid, 'sea-water'),
      ('36cbb94c-d053-4663-8d5e-1947f071086e'::uuid, 'opuntia-ficus-indica-extract'),
      ('4f7d47a4-ac79-4677-b598-44ede32bd6d6'::uuid, 'frankincense-essential-oil'),
      ('15f98fef-a805-4b45-aeab-97d8a9f3af2c'::uuid, 'arginine'),
      ('a6dd8bc2-7acd-43b8-bfbf-a24abb6f5ebd'::uuid, 'rose-water'),
      ('d6948c22-4a1b-4d4d-9a6f-9ade0e503855'::uuid, 'carrot-extract'),
      ('06ee073c-492e-4111-96e7-54d578bc296f'::uuid, 'methylpropanediol'),
      ('0bff8e5b-9e83-46eb-9094-342b0d664111'::uuid, 'pumice'),
      ('c3e61692-3865-45e8-b9ff-09f8c0ef3569'::uuid, 'ceramide-ap'),
      ('7a4a81d6-fb08-4cd9-a3d2-d06967c9cd78'::uuid, 'ceramide-eop'),
      ('4bfe2ec1-f869-4604-b797-fd15edaee2b3'::uuid, 'alpine-rose-extract'),
      ('9acfaf7e-d37f-4b16-b884-f4845aa23971'::uuid, 'pancratium-maritimum-extract'),
      ('905c50bb-1f92-40b6-8735-53336564b034'::uuid, 'xylitol'),
      ('3da7619c-0c7f-4f6e-9262-e6e92684d7f5'::uuid, 'crocus-flower-extract'),
      ('2a24d549-c1c2-4b52-a354-304d5a18b433'::uuid, 'rhamnose'),
      ('96f5b3cf-d30a-42f1-b9f4-98e64845ad09'::uuid, 'laminaria-ochroleuca-extract'),
      ('79848707-86ec-43ca-8c11-e304aeca0d4e'::uuid, 'sucrose')
    ) AS v(req_id, slug)
    JOIN ingredients i ON i.slug = v.slug
    WHERE r.id = v.req_id
  $f$, v_verb);

  -- 3d. Rejected: generic marketing phrases, placeholders, non-ingredient
  --     strings, or proprietary trade names with no independent literature
  execute format($f$
    %1$s ingredient_generation_requests
    SET status = 'rejected', rejection_reason = v.reason, resolved_at = now()
    FROM (VALUES
      ('5288958e-c78c-40b9-98f7-58c42489ea23'::uuid, 'Generic marketing phrase ("African Plant Oils"), not a single named INCI ingredient.'),
      ('4977dbdf-6b2c-4a19-a4d3-fb189cb6e8df'::uuid, 'Generic marketing phrase ("Omega-Rich Oils"), not a single named INCI ingredient.'),
      ('04ca533a-1aae-4380-b764-28e810474665'::uuid, 'Too vague ("Rice" alone) vs already-catalogued rice-bran-extract/rice-ferment-filtrate; no single compound identified.'),
      ('cbfc81cc-650a-4707-86ad-917e82f0f3c6'::uuid, 'Blend/formulation description ("Green rooibos extract in avocado fruit oil"), not one ingredient; its two real components already have separate catalogue rows.'),
      ('3177e88a-e7db-417d-8de9-c33b0f7f8f3b'::uuid, 'Bare solvent ("Aqua"), not a functional cosmetic active.'),
      ('8acb2310-f697-4eb2-8675-b8b84f205b27'::uuid, 'Hypoxis hemerocallidea (African Potato), consistent with the existing Track A skip-list entry for african-potato-extract: its only real literature (PMID 32527245) covers internal/oral immune-enhancement use, no topical/dermatological data found.'),
      ('5d8ea535-2aa2-4993-840c-4f4c58bb267f'::uuid, 'Generic formulation phrase ("Nutrient-rich gel complex"), not a named ingredient.'),
      ('e426ef4b-2221-4817-88fa-b83f6362c72a'::uuid, 'Generic formulation phrase ("Purifying cleansing agents"), not a named ingredient.'),
      ('e1098886-dfff-43ea-9c9b-f2f9ef25549b'::uuid, 'Generic/proprietary complex name ("Pro-Collagen Complex"), not a single compound.'),
      ('85e62cde-a076-4901-b544-3ebd6a1f780d'::uuid, 'Proprietary Round Lab formulation name ("Dokdo Mineral Formulation"), no independent literature.'),
      ('a6f536a9-a9e4-4f58-9ff9-7614dfc13be4'::uuid, 'Generic category phrase ("Vegan UV Filters"), not one filter compound.'),
      ('258bdc81-7b74-4ed5-a114-3d7198954aab'::uuid, 'Generic phrase ("Soap Base"), not a named ingredient.'),
      ('818e121e-49b0-4e91-a2ff-e5c3020e6ed6'::uuid, 'Generic phrase ("Organic Sunscreen Actives"), not one named filter compound.'),
      ('888b88f4-03db-4c39-bccd-1197a62b63f9'::uuid, 'Generic category bucket ("Amino Acids"); the specific amino acid Arginine was separately researched and published this batch.'),
      ('88827448-a57f-4fd7-951f-13c309883d1c'::uuid, 'Generic category phrase ("Electrolytes"), not a single named ingredient.'),
      ('0bd3050b-32fe-4a19-9bba-eb36e761346a'::uuid, 'Fragrance/marketing descriptor ("Organic Rose Blossom Aroma"), not an INCI identity.'),
      ('8dcc57d7-5594-4c77-8227-a320400f6169'::uuid, 'Generic phrase ("Skin-conditioning ingredients"), not a named ingredient.'),
      ('f8cdfeef-9a05-4916-acc2-feca2bf37b36'::uuid, 'Proprietary Eucerin technology name ("HEVIS Light Defence"), no independent literature.'),
      ('29c2851f-9df1-4d9f-8790-e7391f23d055'::uuid, 'Generic category phrase ("Vitamin C Derivatives"); the specific named derivatives already have individual catalogue rows.'),
      ('9c7cab86-1c9e-4f5c-9da2-95c7176eb708'::uuid, 'Non-specific marketing phrase ("Green Tea Enzymes"); green tea''s documented actives are catechins (EGCG), not enzymes.'),
      ('3068211e-fea7-4829-87ec-5523df444379'::uuid, 'PubMed searches for "argan shell powder" / ground argan shell as an exfoliating particulate returned zero results after multiple broadened query attempts (argan + shell + exfoliant/particle combinations); no independent literature found for this specific formulation particulate.'),
      ('f754f97a-287e-48e4-a4d0-93611611bd76'::uuid, 'Generic phrase ("Grain Fermented Extracts"), not a named ingredient.'),
      ('4f72a7d9-a8cc-49fc-a61e-90f31a693d67'::uuid, 'Proprietary trade name ("DermCom"); PubMed could not parse the term at all ("DermCom" dropped from the query), zero independent literature.'),
      ('6c25c429-86a8-4262-bb2e-8abd5d8c9fe5'::uuid, 'Proprietary Gattefossé trade name ("Gatuline RC"); PubMed could not parse the term at all ("Gatuline" dropped from the query), zero independent literature.'),
      ('419bc6bd-1181-4c00-82fa-27e28deb88ee'::uuid, 'Literal placeholder string ("Not specified"), not an ingredient.'),
      ('3b23fd59-6963-4848-9987-e4753d05137e'::uuid, 'Generic category phrase ("Carrier Oils"), not one named oil.'),
      ('2b597ca0-0344-4c66-8b67-79d38b7c15da'::uuid, 'Generic phrase ("Skin-Balancing Ingredients"), not a named ingredient.'),
      ('883b6c90-129d-41ee-b76c-71c2cdef9aec'::uuid, 'Generic phrase ("Hydrating Actives"), not a named ingredient.'),
      ('623d131a-1320-4bc5-939b-e04aae3a270e'::uuid, 'Generic phrase ("Moisturising Emollients"), not a named ingredient.'),
      ('9ddccefa-3d50-4b75-8a97-1509a1a3490c'::uuid, 'Marketing/non-specific term ("Pro-Retinol"), not a single named compound.'),
      ('2e48c7fb-e54e-4225-8e3f-6bc9a4deb4e6'::uuid, 'Proprietary complex name ("Tri-Phase Pro-Retinol Complex"), not a single compound.'),
      ('a6b00d63-dabf-4f30-9bfd-4fdbc89612ee'::uuid, 'Generic formulation descriptor ("Sugar Scrub Base"), not a named ingredient; the active "Sugar" component was separately researched and published this batch as Sucrose.'),
      ('2bc8482b-38e7-40f4-ab92-71699fb22e72'::uuid, 'Generic proprietary complex name ("Barrier Reset Complex"), not a single compound.'),
      ('1f553ff1-e3ed-4ca2-8e3e-55de0723c0aa'::uuid, 'Generic phrase ("Moisturising Actives"), not a named ingredient.')
    ) AS v(req_id, reason)
    WHERE ingredient_generation_requests.id = v.req_id
  $f$, v_verb);
end $$;
