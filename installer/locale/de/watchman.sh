# The watchman's verdict: findings and the actions they point at.
M_wm_inv_no_findings_one='Untersuchung «{slug}» hat kein findings.md — kein Ergebnis, kein Aufräumbericht ({n} Tag)'
M_wm_inv_no_findings_other='Untersuchung «{slug}» hat kein findings.md — kein Ergebnis, kein Aufräumbericht ({n} Tage)'
M_wm_act_inv_no_findings='/investigate oder fraim clean'
M_wm_inv_done='Untersuchung «{slug}» ist abgeschlossen und nicht archiviert'
M_wm_inv_stale_one='Untersuchung «{slug}» seit {n} Tag ohne Ergebnis offen'
M_wm_inv_stale_other='Untersuchung «{slug}» seit {n} Tagen ohne Ergebnis offen'
M_wm_inv_active='Untersuchung «{slug}» läuft'

M_wm_git_missing='git ist nicht installiert — es gibt keine Sicherungspunkte'
M_wm_act_install_git='installiere git'
M_wm_git_no_repo='es gibt kein Repository — es gibt keine Sicherungspunkte'

M_wm_remote_none='es gibt keine entfernte Kopie — das Projekt liegt nur auf diesem Rechner'
M_wm_remote_never='eine Adresse für die Kopie ist gesetzt, aber dorthin ist noch nie etwas gegangen'
M_wm_remote_unpushed_one='{n} Sicherungspunkt ist nicht in der entfernten Kopie'
M_wm_remote_unpushed_other='{n} Sicherungspunkte sind nicht in der entfernten Kopie'

M_wm_busy='ein {op} ist nicht abgeschlossen, ungelöste Dateien: {n}'
M_wm_act_busy='auflösen, dann fraim commit'
M_wm_markers='Konfliktmarker sind geblieben in:{files}'
M_wm_detached='auf keinem Branch — neue Sicherungspunkte gehen beim nächsten Wechsel verloren'
M_wm_branch='Branch {branch}: {n} eigene Commits, {m} hinter {trunk}'
M_wm_trunk_behind_one='die Kopie von {branch} auf dem Host hat {n} Commit, der hier fehlt'
M_wm_unreviewed_one='{n} Merge brachte Entscheidungen beider Seiten, die niemand verglichen hat'
M_wm_trunk_behind_other='die Kopie von {branch} auf dem Host hat {n} Commits, die hier fehlen'
M_wm_unreviewed_other='{n} Merges brachten Entscheidungen beider Seiten, die niemand verglichen hat'

M_wm_dirty_one='{n} Datei des Fundaments und von ai/ seit dem letzten Sicherungspunkt geändert'
M_wm_dirty_other='{n} Dateien des Fundaments und von ai/ seit dem letzten Sicherungspunkt geändert'

M_wm_worktrees_one='{n} paralleler Checkout: {names}'
M_wm_worktrees_other='{n} parallele Checkouts: {names}'

M_wm_queue_one='{n} offene Aufgabe auf dem Board'
M_wm_queue_other='{n} offene Aufgaben auf dem Board'

M_wm_shape_no_block='(kein Block)'
M_wm_shape_old_tasks='altes-Format'
M_wm_shape='das Fundament hinkt dem Standard hinterher:{missing}'

M_wm_no_arch='es gibt kein ARCHITECTURE.md — das Fundament ist nicht gelegt'
M_wm_stubs_one='das Skelett ist angelegt, aber nicht ausgefüllt: {n} Datei —{files}'
M_wm_stubs_other='das Skelett ist angelegt, aber nicht ausgefüllt: {n} Dateien —{files}'
M_wm_act_bootstrap='/bootstrap oder /onboard'
M_wm_arch_lag_one='{n} Code-Commit seit der letzten Aktualisierung von ARCHITECTURE.md'
M_wm_arch_lag_other='{n} Code-Commits seit der letzten Aktualisierung von ARCHITECTURE.md'
M_wm_lessons_lag_one='{n} Code-Commit seit dem letzten neuen Eintrag in CONVENTIONS.md — keine Fallstricke festgehalten'
M_wm_lessons_lag_other='{n} Code-Commits seit dem letzten neuen Eintrag in CONVENTIONS.md — keine Fallstricke festgehalten'

M_wm_update='eine neue fraim-Version auf dem Host ({rev})'

M_wm_language_one='{n} Fundament-Fragment nicht auf Englisch: {files}'
M_wm_language_other='{n} Fundament-Fragmente nicht auf Englisch: {files}'
M_wm_act_language='/prune — ins Englische übersetzen'

M_wm_all_clean='{name} — alles in Ordnung'
