# The watchman's verdict: findings and the actions they point at.
M_wm_inv_no_findings_one='l'\''enquête « {slug} » n'\''a pas de findings.md — ni issue ni rapport de rangement ({n} jour)'
M_wm_inv_no_findings_other='l'\''enquête « {slug} » n'\''a pas de findings.md — ni issue ni rapport de rangement ({n} jours)'
M_wm_act_inv_no_findings='/investigate ou fraim clean'
M_wm_inv_done='l'\''enquête « {slug} » est terminée et non archivée'
M_wm_inv_stale_one='l'\''enquête « {slug} » est ouverte depuis {n} jour sans issue'
M_wm_inv_stale_other='l'\''enquête « {slug} » est ouverte depuis {n} jours sans issue'
M_wm_inv_active='enquête « {slug} » en cours'

M_wm_git_missing='git n'\''est pas installé — pas de points de sauvegarde'
M_wm_act_install_git='installez git'
M_wm_git_no_repo='pas de dépôt — pas de points de sauvegarde'

M_wm_remote_none='pas de copie distante — le projet n'\''existe que sur cette machine'
M_wm_remote_never='une adresse de copie est définie, mais rien n'\''y est jamais parti'
M_wm_remote_unpushed_one='{n} point de sauvegarde n'\''est pas parti vers la copie distante'
M_wm_remote_unpushed_other='{n} points de sauvegarde ne sont pas partis vers la copie distante'

M_wm_busy='un {op} n'\''est pas terminé, fichiers non résolus : {n}'
M_wm_act_busy='résoudre, puis fraim commit'
M_wm_markers='des marqueurs de conflit sont restés dans :{files}'
M_wm_detached='hors de toute branche : les nouveaux points de sauvegarde seront perdus au prochain changement'
M_wm_branch='branche {branch} : {n} commits propres, {m} de retard sur {trunk}'
M_wm_trunk_behind_one='la copie de {branch} sur l'\''hôte a {n} commit absent ici'
M_wm_unreviewed_one='{n} fusion a apporté des décisions des deux côtés que personne n'\''a comparées'
M_wm_trunk_behind_other='la copie de {branch} sur l'\''hôte a {n} commits absents ici'
M_wm_unreviewed_other='{n} fusions ont apporté des décisions des deux côtés que personne n'\''a comparées'

M_wm_dirty_one='{n} fichier du socle et de ai/ modifié depuis le dernier point de sauvegarde'
M_wm_dirty_other='{n} fichiers du socle et de ai/ modifiés depuis le dernier point de sauvegarde'

M_wm_worktrees_one='{n} checkout parallèle : {names}'
M_wm_worktrees_other='{n} checkouts parallèles : {names}'

M_wm_queue_one='{n} tâche ouverte sur le tableau'
M_wm_queue_other='{n} tâches ouvertes sur le tableau'

M_wm_shape_no_block='(pas de bloc)'
M_wm_shape_old_tasks='ancien-format'
M_wm_shape='le socle est en retard sur le standard :{missing}'

M_wm_no_arch='pas d'\''ARCHITECTURE.md — le socle n'\''est pas posé'
M_wm_stubs_one='le squelette est posé mais pas rempli : {n} fichier —{files}'
M_wm_stubs_other='le squelette est posé mais pas rempli : {n} fichiers —{files}'
M_wm_act_bootstrap='/bootstrap ou /onboard'
M_wm_arch_lag_one='{n} commit de code depuis la dernière mise à jour d'\''ARCHITECTURE.md'
M_wm_arch_lag_other='{n} commits de code depuis la dernière mise à jour d'\''ARCHITECTURE.md'
M_wm_lessons_lag_one='{n} commit de code depuis la dernière entrée dans CONVENTIONS.md — aucun piège n'\''a été noté'
M_wm_lessons_lag_other='{n} commits de code depuis la dernière entrée dans CONVENTIONS.md — aucun piège n'\''a été noté'

M_wm_update='nouvelle version de fraim sur l'\''hôte ({rev})'

M_wm_language_one='{n} fragment du socle n'\''est pas en anglais : {files}'
M_wm_language_other='{n} fragments du socle ne sont pas en anglais : {files}'
M_wm_act_language='/prune — traduire en anglais'

M_wm_all_clean='{name} — tout est en ordre'
