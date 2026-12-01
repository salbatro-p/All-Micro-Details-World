# ASAG material exemplar — QUARTZ / الكوارتز / Kuvars
Chapter I · MIN-001 display index · canonical proposed ID MIN_QUARTZ. Design v0.5, not runtime. [ASAG system](ASAG_SYSTEM.md) · [Interactive preview](../../previews/asag-quartz.html) · [Arabic record](DISCUSSIONS_AR.md).
![Quartz page concept](../../assets/reference/design/quartz-sheet.svg)
## 1. Overview
A common solid crystalline oxide mineral, SiO₂. Natural crystal image on dark background, formula at right; Mohs 7/10, density about 2.65 g/cm³; solid crystalline, very common. Scientific classification: oxide (silica; framework structure also described in silicate mineralogy). Note from Anfa: “I thought they were just transparent stones. But my father wrote that some secrets of modern technology begin with these crystals.” Proposed in-game note, not historical quotation. Same mineral from early survival to advanced civilization. 
## 2. Eight tabs
Overview; Geology; Identification; Properties; Extraction; Processing; Inventions; Discoveries. Basic and expanded views. 
## 3. Geological occurrence and generation
![Geological section](../../assets/reference/design/quartz-geology.svg)
Hydrothermal quartz veins in fractures; granite containing quartz, feldspar, mica; quartz-rich sands in some beach/river/sedimentary settings; crystal cavities/geodes (not every cavity quartz). Generate island geological fields → rocks → deposits and veins, not uniform random spawn. ASAG gives clues about host rocks and likely environments, not exact coordinates initially. Quartz-rich sand is mixture, not automatically pure silica. Identify by hardness, vitreous luster, form, streak, fracture; distinguish visually similar minerals with observations, do not infer purity from appearance. Extraction uses in-game collection of loose samples, later suitable mining tools; process yields depend on deposit/quality, dust and hazards. No real prospecting guarantee.
## 4. Varieties
![Six mineral variety illustrations](../../assets/reference/design/quartz-varieties.svg)
Rock crystal (clear), amethyst (purple), rose quartz (pink), smoky quartz (brown/gray), citrine (yellow), milky quartz (white). Color from impurities, defects/color centers, inclusions depending on variety; not a magic power. Natural colors interpreted in original Arcane-inspired painterly palette. Illustrations are schematic, not specimen photographs or 3D assets.
## 5. Scientific properties (ordinary alpha-quartz; approximate values)
| Property | Value |
|---|---|
| Chemical formula | SiO₂ |
| Molar mass | 60.08 g/mol |
| Crystal system | trigonal |
| Mohs hardness | 7 |
| Density | approximately 2650 kg/m³ (2.65 g/cm³) |
| Luster | vitreous |
| Streak | white |
| Cleavage | poor/rare, no prominent cleavage |
| Fracture | typically conchoidal |
| Electrical behavior | insulating under ordinary conditions |
| Piezoelectricity | present, orientation dependent |
| Transparency | varies by specimen |
Pure SiO₂ mass fractions from molar masses: silicon ~46.74%, oxygen ~53.26%; 1000 g contains ~467.4 g Si and ~532.6 g O chemically bound. Interactive calculator range 100–10,000 g step 100, display constituent mass m×0.4674 and m×0.5326 (one decimal). This is theoretical composition, not free elemental yield, extraction efficiency or a chemical procedure. Values do not apply to mixed ore without measured purity. 
## 6. Technology dependencies
![Technology tree](../../assets/reference/design/quartz-tech-tree.svg)
Three illustrative branches (not linear mandatory dependencies):
- Glass: silica feedstock → glassware/windows, suitable optical lenses → optical systems. Each product requires appropriate composition and process; ordinary window glass is not automatically precision optical glass.
- Crystal: controlled-quality quartz crystals → resonators → quartz clocks, sensors and timing circuits (separate applications, not one mandatory chain).
- Silicon: industrial refining/purification → suitable silicon wafers → solar cells or semiconductors; separate routes and stringent purity/manufacturing requirements. Not simply melting quartz or directly crafting processors. Each branch needs other materials, machines, energy and process controls.
### Soda-lime glass example (educational manufacturing flow)
Silica sand (SiO₂-rich), soda ash (Na₂CO₃), limestone (CaCO₃); industrial batches can also include dolomite/cullet and other constituents. Steps in game: prepare and purify feedstocks → mix → melt in appropriate industrial furnace → shape → controlled cooling/annealing → quality inspection. Required furnace, temperature control, forming/processing tools, power and ventilation. No real-world operating recipe, quantities, setpoints or guaranteed product. Link inventory outputs to quality and other uses.
## 7. Piezoelectric discovery
![Piezoelectric demonstration](../../assets/reference/design/quartz-piezo.svg)
Mechanical stress applied to a suitably oriented quartz crystal changes electrical polarization; electric field causes small mechanical strain (direct and converse piezoelectric effect). Schematic electrodes, opposing force arrows, small signal gauge, relative 0–100% slider; illustrative animation not calibrated voltage, force, strain or practical circuit design. Charge depends on orientation, geometry and applied stress; static charge may decay in a real measurement circuit. Common watch crystal oscillator frequency 32,768 Hz; applications include resonators, clocks, sensors and timing. Quartz does not supply unlimited electrical power; requires energy and appropriate circuit. No magic crystals.
## 8. Knowledge progression (page-specific illustrative mapping)
| Unlock tier | Knowledge/application |
|---|---|
| Stone Age | identify, collect samples, hardness |
| Agricultural Age | appropriate sand filtration applications; not sufficient for water disinfection |
| Metallurgical Age | material and ore separation, properties |
| Industrial Age | suitable glass, ceramics and industrial materials |
| Electrical Age | piezoelectric study, measurement tools |
| Automation Age | oscillators, sensors, timing circuits after prerequisites |
| Advanced Science | silicon purification, solar cells, semiconductor infrastructure |
Page selector exposes cumulative previous tiers; display locked entries and why. This seven-stage page view omits mechanical tier as Quartz-specific grouping, not a replacement for nine civilization ages. Actual unlocks via evidence/dependencies, not selector. 
## 9. Hazards
Respirable crystalline silica dust from mining, cutting and crushing can harm lungs; model dust exposure, ventilation and protective equipment in-game. Don't infer a real-world safety guarantee from game. Appropriate industrial protection and source review needed.
## 10. Data example
See [data/asag/materials/quartz.json](../../data/asag/materials/quartz.json). Proposed schema; stable ID, names, formula, category, density, hardness, piezo, discovery observation, hosts, evidence, sources, hazards, relations, asset IDs/illustration paths. Additional purity/processing/source and 3D asset registry records needed for production. Data not yet integrated into game. 
## 11. Scientific source links (stable replacements for chat-only citations)
- Mineralogical Magazine review, Götze et al. (2021): https://www.cambridge.org/core/journals/mineralogical-magazine/article/mineralogy-and-mineral-chemistry-of-quartz-a-review/68D0E3F05734D0E1B25F6A9A267B12EF
- Mineral identification: https://keys.lucidcentral.org/keys/v4/key-to-minerals/key/key_to_minerals/Media/Html/minerals/silicate/quartz.htm
- Corning glass overview: https://www.corning.com/worldwide/en/innovation/materials-science/glass/how-glass-made.html
- Pilkington raw materials: https://www.pilkington.com/en-gb/united-kingdom/knowledge-hub-selection/architectural-and-technical-glass-knowledge-hub/learn-about-glass-technology/the-float-process/raw-materials
- OSHA crystalline silica: https://www.osha.gov/silica-crystalline/background-info
- Additional review needed before production on quartz oscillator frequency, piezo coefficient/geometry, industrial silicon route, phase conditions, localization. Chat did not provide durable original URLs for every cited detail; do not falsely claim all sources rechecked.

## v0.8 Hybrid application
[Approved Hybrid](ASAG_HYBRID_APPROVED.md) governs this exemplar. Index visible from start, progressive detail and applications. Maintain separate knowledge/evidence for identification, glass processing, piezoelectricity and silicon applications. Foundational experiments required only once per reviewed gate, automate compatible tasks after mastery. Quality and diagnostics application-specific. Existing Quartz values and preview preserved; exact unlock predicates and grade thresholds pending.

## QA source check v0.8.1
Quartz review and phase/density distinction rechecked: https://www.cambridge.org/core/journals/mineralogical-magazine/article/mineralogy-and-mineral-chemistry-of-quartz-a-review/68D0E3F05734D0E1B25F6A9A267B12EF ; review of properties and applications: https://www.sciencedirect.com/science/article/pii/S0892687522002102 ; silica dust hazard: https://www.osha.gov/silica-crystalline/background-info . Ordinary alpha-quartz: trigonal, ~2.65 g/cm³, Mohs 7, SiO₂; composition percentages rounded. No claim of full scientific validation of all future inventions. The branch diagram now explicitly distinguishes independent applications.
