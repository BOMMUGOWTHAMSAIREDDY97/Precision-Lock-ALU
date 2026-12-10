# SKY130HD DRC Verification

Design: precision_lock_system_opt
Layout: OpenROAD 6_final.gds
Tool: KLayout 0.28.16

## Result

- Initial BEOL + OFFGRID run (`precision_lock_drc.lyrdb`, 166 categories): 0 DRC violation markers (PASS)
- Full FEOL + BEOL + OFFGRID run (`sky130hd_feol_enabled.lydrc` -> `precision_lock_feol_background.lyrdb`, 426 categories): 0 DRC violation markers (PASS, exit status 0)

## Rule coverage

- BEOL: Enabled
- OFFGRID: Enabled
- FEOL: Enabled (in `sky130hd_feol_enabled.lydrc`)

## Evidence

- precision_lock_drc.lyrdb / precision_lock_drc.log: Initial BEOL + OFFGRID DRC report and log
- precision_lock_feol_background.lyrdb / precision_lock_feol_background.log: Full FEOL + BEOL + OFFGRID DRC report and log
