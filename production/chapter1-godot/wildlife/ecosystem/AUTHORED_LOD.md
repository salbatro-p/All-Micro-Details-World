# P05 authored LOD opt-in adapter
Runtime stays opt-in via --p05-authored-lod. The adapter now discovers sibling _lod1.glb and _lod2.glb resources regardless of batch, and only accepts single-mesh scenes with compatible skin, skeleton, surface count and mesh transforms. Missing or incompatible candidates retain LOD0; multiple-mesh scenes also retain LOD0 until a complete mapping exists. Thresholds remain 20/36m outgoing and 16/32m incoming, evaluated four times per second.
Native regression test_authored_lod.gd now loads all eight batch15 assets and checks actual near/middle/far mesh replacement, restoration, and preservation of skin/skeleton/AnimationPlayer references. No native test has been executed in this change. Batch16 has 18 base assets, no authored LOD siblings claimed. No visual quality, animation deformation, or frame-time approval is implied.
Catalog static snapshot: 291 archive entries, 271 playable; 166 archive skinned candidates, of which 156 are playable; 115 playable procedural candidates. Native all-asset audit now reports playable coverage separately from archive coverage. Candidate counts are not release-ready counts.

Batch17: six additional three-level GLB candidates committed. Native test now targets 14 candidates across batches15/17. Updated playable skinned count 162/271; procedural 109. No native test run in this change.

Batch18: eight additional three-level GLB candidates committed. Native regression test now targets 22 candidates across batches15/17/18. Playable 170/271 skinned candidates, 101 procedural. Native run pending.

Batch19: three additional three-level candidates. Native regression targets 25 candidates. Playable 173/271 skinned, 98 procedural. Native run pending.

Batch20: six additional three-level candidates. Native regression targets 31 candidates. Playable 179/271 skinned, 92 procedural. Native run pending.

Batch21: four nonmarine articulated candidates with three LOD levels each; 183/256 revised production target, 73 nonmarine pending, 15 marine deferred. Native regression targets 35 candidates. Native run pending.

Batch22: five nonmarine arthropod candidates with three LOD levels each; 188/256 revised production target, 68 nonmarine pending, 15 marine deferred. Native regression targets 40 candidates; native run pending.

Batch23: six remaining living nonmarine invertebrate candidates, 18 authored LOD files; 194/256 revised production target, 62 extinct nonmarine candidates pending, 15 marine deferred. Native regression targets 46 candidates; native run pending.

Batch24: four extinct terrestrial predator candidates, 12 authored LOD files; 198/256 revised production target, 58 extinct nonmarine candidates pending, 15 marine deferred. Native regression targets 50 candidates; native run pending.

Batch25: four extinct megaherbivore review candidates, 12 authored LOD files; 202/256 revised production target, 54 extinct nonmarine candidates pending, 15 marine deferred. Native regression targets 54 candidates; native run pending.

Batch26: eight extinct terrestrial megafauna candidates, 24 authored LOD files; 210/256 revised production target, 46 extinct nonmarine candidates pending, 15 marine deferred. Native regression targets 62 candidates; native run pending.

Batch27: four extinct terrestrial mammal candidates; 12 authored LOD files. 214/256 revised production target, 42 extinct nonmarine candidates pending, 15 marine deferred. Native regression targets 66 candidates; native run pending.

Batch28: three extinct terrestrial marsupial candidates; 9 authored LOD files. 217/256 revised production target, 39 nonmarine candidates pending, 15 marine deferred. Native regression targets 69 candidates; native run pending. Procoptodon has dedicated biped geometry and rig, alternating in-place gait candidates (no confirmed hopping reconstruction).

Batch29: three extinct terrestrial theropod candidates; 9 authored LOD files. 220/256 revised production target, 36 nonmarine candidates pending, 15 marine deferred. Native regression targets 72 candidates; native run pending. Dedicated horizontal biped rig; distinct skull, forelimb and tail proportions, illustrative raptor feathers and Carnotaurus horns. No scientific or visual approval implied.

Batch30: three extinct terrestrial theropod candidates; 9 authored LOD files. 223/256 revised production target, 33 nonmarine candidates pending, 15 marine deferred. Native regression targets 75 candidates; native run pending. Static checks additionally cover binary buffer bounds and normalized animation quaternions. Shared theropod rig with species-specific proportions, illustrative pigment/feather geometry and differentiated clip timing.

Batch31: three extinct terrestrial theropod review candidates; 9 authored LOD files. 226/256 revised production target, 30 nonmarine candidates pending, 15 marine deferred. Native regression targets 78 candidates; native run pending. Distinct cranial ornament, forelimb morphology, body proportions and illustrative pigments. Static GLB checks passed; no visual or scientific approval implied.

Batch32: Spinosaurus, Baryonyx and Giganotosaurus review candidates; 9 authored LOD files. 229/256 revised production target, 27 nonmarine candidates pending, 15 marine deferred. Native regression targets 81 candidates; native run pending. Added species-specific sail, tail and claw geometry and persistent GLB validation of accessor bounds, normals and animation key times. No native or visual approval implied.

Batch33: four ceratopsian review candidates; 12 authored LOD files. 233/256 revised production target, 23 nonmarine candidates pending, 15 marine deferred. Native regression targets 85 candidates; native run pending. Dedicated quadruped geometry with rigid frill, horn/boss variants, articulated beak and tail, distinct proportions and illustrative pigment. Static checks passed; no visual/scientific approval implied.

Batch34: six sauropod review candidates; 18 authored LOD files. 239/256 revised production target, 17 nonmarine candidates pending, 15 marine deferred. Native regression targets 91 candidates; native run pending. Dedicated long-neck quadruped generator with 12 neck and 15 tail joints, distinct proportions and illustrative pigments, slow gait candidates. Static checks passed; bounded-chunk GLB JSON verification fixes large-rig stack overflow. No visual/scientific approval implied.

Batch35: four thyreophoran review candidates; 12 authored LOD files. 243/256 revised production target, 13 nonmarine candidates pending, 15 marine deferred (per prior scope ledger). Native regression targets 95 candidates; native run pending. Distinct plates, spikes, osteoderms, clubs and short-neck rigs; structural GLB checks passed. No visual or scientific approval implied.

Batch36: four ornithopod review candidates; 12 authored LOD files. 247/256 revised production target, 9 nonmarine candidates pending, 15 marine deferred (per prior scope ledger). Native regression targets 99 candidates; native run pending. Distinct crest, bill, thumb spikes, articulated fore/hind motion and 25 key samples per clip. Structural GLB, serialized skin/index and LOD extent checks passed. No visual/scientific approval implied.

Batch37: three pterosaur review candidates; 9 authored LOD files. 250/256 revised production ledger target (scope reconciliation still required), 6 pending per prior ledger; 15 marine deferred. Native regression targets 102 candidates; native run pending. Dedicated articulated membrane wings, 18 motion clips including flight and landing, 33 samples per channel. Structural GLB and serialized skin/index/LOD extent checks passed. No runtime flight or visual approval implied.

Batch38: three extinct flightless bird review candidates, 9 authored LOD files. 253/256 revised production target; 3 nonmarine pending, 15 marine deferred. Native regression targets 105 candidates; native run pending. Static GLB, skin, key and LOD extent validation passed. No visual, scientific or gameplay approval implied.

Batch39: final three nonmarine review candidates, 9 authored LOD files. Catalog scope reconciled: 266/291 archive declared hero paths; 256/271 owner-roster declared hero paths; 236/236 nonmarine; 20 previously produced marine and 15 marine deferred. 256/256 revised target is declared asset coverage only. Native regression targets 108 candidates; native run pending. Static GLB, skin, key and LOD checks passed. No visual, scientific, gameplay or release approval implied.
