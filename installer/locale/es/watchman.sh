# The watchman's verdict: findings and the actions they point at.
M_wm_inv_no_findings_one='la investigación «{slug}» no tiene findings.md — ni desenlace ni informe de limpieza ({n} día)'
M_wm_inv_no_findings_other='la investigación «{slug}» no tiene findings.md — ni desenlace ni informe de limpieza ({n} días)'
M_wm_act_inv_no_findings='/investigate o fraim clean'
M_wm_inv_done='la investigación «{slug}» está terminada y sin archivar'
M_wm_inv_stale_one='la investigación «{slug}» lleva {n} día abierta sin desenlace'
M_wm_inv_stale_other='la investigación «{slug}» lleva {n} días abierta sin desenlace'
M_wm_inv_active='investigación «{slug}» en curso'

M_wm_git_missing='git no está instalado — no hay puntos de guardado'
M_wm_act_install_git='instala git'
M_wm_git_no_repo='no hay repositorio — no hay puntos de guardado'

M_wm_remote_none='no hay copia remota — el proyecto solo vive en esta máquina'
M_wm_remote_never='hay una dirección de copia, pero nunca se envió nada allí'
M_wm_remote_unpushed_one='{n} punto de guardado no ha llegado a la copia remota'
M_wm_remote_unpushed_other='{n} puntos de guardado no han llegado a la copia remota'

M_wm_busy='hay un {op} sin terminar, archivos sin resolver: {n}'
M_wm_act_busy='resolver y luego fraim commit'
M_wm_markers='quedaron marcas de conflicto en:{files}'
M_wm_detached='no estás en ninguna rama: los nuevos puntos de guardado se perderán al cambiar'
M_wm_branch='rama {branch}: {n} commits propios, {m} por detrás de {trunk}'
M_wm_trunk_behind_one='la copia de {branch} en el host tiene {n} commit que no está aquí'
M_wm_unreviewed_one='{n} fusión trajo decisiones de ambos lados que nadie comparó'
M_wm_trunk_behind_other='la copia de {branch} en el host tiene {n} commits que no están aquí'
M_wm_unreviewed_other='{n} fusiones trajeron decisiones de ambos lados que nadie comparó'

M_wm_dirty_one='{n} archivo de los cimientos y de ai/ cambió desde el último punto de guardado'
M_wm_dirty_other='{n} archivos de los cimientos y de ai/ cambiaron desde el último punto de guardado'

M_wm_worktrees_one='{n} checkout en paralelo: {names}'
M_wm_worktrees_other='{n} checkouts en paralelo: {names}'

M_wm_queue_one='{n} tarea abierta en el tablero'
M_wm_queue_other='{n} tareas abiertas en el tablero'

M_wm_shape_no_block='(sin bloque)'
M_wm_shape_old_tasks='formato-antiguo'
M_wm_shape='los cimientos están por detrás del estándar:{missing}'

M_wm_no_arch='no hay ARCHITECTURE.md — los cimientos no están puestos'
M_wm_stubs_one='el esqueleto está creado pero sin rellenar: {n} archivo —{files}'
M_wm_stubs_other='el esqueleto está creado pero sin rellenar: {n} archivos —{files}'
M_wm_act_bootstrap='/bootstrap o /onboard'
M_wm_arch_lag_one='{n} commit de código desde la última actualización de ARCHITECTURE.md'
M_wm_arch_lag_other='{n} commits de código desde la última actualización de ARCHITECTURE.md'
M_wm_lessons_lag_one='{n} commit de código desde la última entrada en CONVENTIONS.md — no se anotó ninguna trampa'
M_wm_lessons_lag_other='{n} commits de código desde la última entrada en CONVENTIONS.md — no se anotó ninguna trampa'

M_wm_update='hay una versión nueva de fraim en el host ({rev})'

M_wm_language_one='{n} fragmento de los cimientos no está en inglés: {files}'
M_wm_language_other='{n} fragmentos de los cimientos no están en inglés: {files}'
M_wm_act_language='/prune — traducir al inglés'

M_wm_all_clean='{name} — todo en orden'
