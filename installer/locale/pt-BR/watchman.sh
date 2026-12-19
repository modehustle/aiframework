# The watchman's verdict: findings and the actions they point at.
M_wm_inv_no_findings_one='a investigação «{slug}» não tem findings.md — nem desfecho, nem relatório de arrumação ({n} dia)'
M_wm_inv_no_findings_other='a investigação «{slug}» não tem findings.md — nem desfecho, nem relatório de arrumação ({n} dias)'
M_wm_act_inv_no_findings='/investigate ou fraim clean'
M_wm_inv_done='a investigação «{slug}» terminou e não foi arquivada'
M_wm_inv_stale_one='a investigação «{slug}» está aberta há {n} dia sem desfecho'
M_wm_inv_stale_other='a investigação «{slug}» está aberta há {n} dias sem desfecho'
M_wm_inv_active='investigação «{slug}» em andamento'

M_wm_git_missing='o git não está instalado — não há pontos de salvamento'
M_wm_act_install_git='instale o git'
M_wm_git_no_repo='não há repositório — não há pontos de salvamento'

M_wm_remote_none='não há cópia remota — o projeto existe só nesta máquina'
M_wm_remote_never='há um endereço de cópia definido, mas nada foi enviado para lá ainda'
M_wm_remote_unpushed_one='{n} ponto de salvamento não foi para a cópia remota'
M_wm_remote_unpushed_other='{n} pontos de salvamento não foram para a cópia remota'

M_wm_busy='há um {op} não concluído, arquivos não resolvidos: {n}'
M_wm_act_busy='resolva e depois fraim commit'
M_wm_markers='restaram marcas de conflito em:{files}'
M_wm_detached='fora de uma branch: novos pontos de salvamento se perdem na próxima troca'
M_wm_branch='branch {branch}: {n} commits próprios, {m} atrás de {trunk}'
M_wm_trunk_behind_one='a cópia de {branch} no host tem {n} commit que não está aqui'
M_wm_unreviewed_one='{n} mesclagem trouxe decisões dos dois lados que ninguém comparou'
M_wm_trunk_behind_other='a cópia de {branch} no host tem {n} commits que não estão aqui'
M_wm_unreviewed_other='{n} mesclagens trouxeram decisões dos dois lados que ninguém comparou'

M_wm_dirty_one='{n} arquivo da fundação e de ai/ mudou desde o último ponto de salvamento'
M_wm_dirty_other='{n} arquivos da fundação e de ai/ mudaram desde o último ponto de salvamento'

M_wm_worktrees_one='{n} checkout paralelo: {names}'
M_wm_worktrees_other='{n} checkouts paralelos: {names}'

M_wm_queue_one='{n} tarefa aberta no quadro'
M_wm_queue_other='{n} tarefas abertas no quadro'

M_wm_shape_no_block='(sem bloco)'
M_wm_shape_old_tasks='formato-antigo'
M_wm_shape='a fundação está atrás do padrão:{missing}'

M_wm_no_arch='não há ARCHITECTURE.md — a fundação não foi lançada'
M_wm_stubs_one='o esqueleto foi montado, mas não preenchido: {n} arquivo —{files}'
M_wm_stubs_other='o esqueleto foi montado, mas não preenchido: {n} arquivos —{files}'
M_wm_act_bootstrap='/bootstrap ou /onboard'
M_wm_arch_lag_one='{n} commit de código desde a última atualização de ARCHITECTURE.md'
M_wm_arch_lag_other='{n} commits de código desde a última atualização de ARCHITECTURE.md'
M_wm_lessons_lag_one='{n} commit de código desde a última entrada em CONVENTIONS.md — nenhuma armadilha foi registrada'
M_wm_lessons_lag_other='{n} commits de código desde a última entrada em CONVENTIONS.md — nenhuma armadilha foi registrada'

M_wm_update='nova versão do fraim no host ({rev})'

M_wm_language_one='{n} trecho da fundação não está em inglês: {files}'
M_wm_language_other='{n} trechos da fundação não estão em inglês: {files}'
M_wm_act_language='/prune — traduzir para o inglês'

M_wm_all_clean='{name} — tudo limpo'
