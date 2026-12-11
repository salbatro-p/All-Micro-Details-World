extends RefCounted
## Owner-directed playable roster. Source catalog and assets remain intact.
const EXCLUDED=["desmodus_rotundus","gyps_fulvus","passer_domesticus","anas_platyrhynchos","cygnus_olor","phoenicopterus_roseus","pavo_cristatus","ara_macao","psittacus_erithacus","gallus_gallus","bombus_terrestris","danaus_plexippus","vanessa_cardui","locusta_migratoria","lucanus_cervus","scarabaeus_sacer","aedes_aegypti","drosophila_melanogaster","ectopistes_migratorius","conuropsis_carolinensis"]
const PREDATORY_FLYERS=["aquila_chrysaetos","haliaeetus_leucocephalus","falco_peregrinus","bubo_bubo","tyto_alba","harpia_harpyja","corvus_corax","pica_pica","ciconia_ciconia","quetzalcoatlus_northropi","pteranodon_longiceps","anhanguera_blittersdorffi","meganeura_monyi","mantis_religiosa"]
const NON_PREDATORY_EXCEPTIONS=["columba_livia","apis_mellifera"]
const PLAYABLE_COUNT:=271
static func allows(id: String) -> bool:
	return id not in EXCLUDED
