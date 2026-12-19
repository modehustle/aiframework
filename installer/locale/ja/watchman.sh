# The watchman's verdict: findings and the actions they point at.
M_wm_inv_no_findings_other='調査「{slug}」に findings.md がありません。結論もクリーンアップの報告もありません ({n} 日)'
M_wm_act_inv_no_findings='/investigate または fraim clean'
M_wm_inv_done='調査「{slug}」は完了していますが、アーカイブされていません'
M_wm_inv_stale_other='調査「{slug}」は結論のないまま {n} 日間開いています'
M_wm_inv_active='調査「{slug}」は進行中です'

M_wm_git_missing='git がインストールされていません。セーブポイントがありません'
M_wm_act_install_git='git をインストールしてください'
M_wm_git_no_repo='リポジトリがありません。セーブポイントがありません'

M_wm_remote_none='リモートのコピーがありません。プロジェクトはこのマシンにしかありません'
M_wm_remote_never='コピーのアドレスは設定されていますが、まだ何も送られていません'
M_wm_remote_unpushed_other='リモートのコピーに送られていないセーブポイントが {n} 個あります'

M_wm_busy='{op} が完了していません。未解決のファイル: {n}'
M_wm_act_busy='解決してから fraim commit'
M_wm_markers='衝突マーカーが残っています:{files}'
M_wm_detached='どのブランチ上でもありません。新しい保存ポイントは次の切り替えで失われます'
M_wm_branch='ブランチ {branch}: 独自のコミット {n}、{trunk} より {m} 遅れ'
M_wm_trunk_behind_other='ホスト上の {branch} に、ここにないコミットが {n} 件あります'
M_wm_unreviewed_other='両側の決定を含み、誰も比較していないマージが {n} 件あります'

M_wm_dirty_other='最後のセーブポイント以降に、基盤と ai/ のファイルが {n} 個変更されています'

M_wm_worktrees_other='並列のチェックアウト {n} 個: {names}'

M_wm_queue_other='ボード上の未完了のタスク {n} 件'

M_wm_shape_no_block='(ブロックなし)'
M_wm_shape_old_tasks='旧形式'
M_wm_shape='基盤が標準に追いついていません:{missing}'

M_wm_no_arch='ARCHITECTURE.md がありません。基盤が築かれていません'
M_wm_stubs_other='雛形は作成済みですが未記入です。ファイル {n} 個:{files}'
M_wm_act_bootstrap='/bootstrap または /onboard'
M_wm_arch_lag_other='ARCHITECTURE.md の最後の更新以降、コードのコミットが {n} 件あります'
M_wm_lessons_lag_other='CONVENTIONS.md への最後の追記以降、コードのコミットが {n} 件あります。落とし穴が記録されていません'

M_wm_update='ホストに fraim の新しいバージョンがあります ({rev})'

M_wm_language_other='英語でない基盤の断片が {n} 個あります: {files}'
M_wm_act_language='/prune: 英語に翻訳する'

M_wm_all_clean='{name}: 問題なし'
