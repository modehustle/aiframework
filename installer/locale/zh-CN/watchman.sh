# The watchman's verdict: findings and the actions they point at.
M_wm_inv_no_findings_other='调查“{slug}”没有 findings.md 已 {n} 天——既无结论也无清理报告'
M_wm_act_inv_no_findings='/investigate 或 fraim clean'
M_wm_inv_done='调查“{slug}”已完成但尚未归档'
M_wm_inv_stale_other='调查“{slug}”已进行 {n} 天仍没有结论'
M_wm_inv_active='调查“{slug}”进行中'

M_wm_git_missing='未安装 git——没有保存点'
M_wm_act_install_git='安装 git'
M_wm_git_no_repo='没有仓库——没有保存点'

M_wm_remote_none='没有远程副本——项目只存在于这台机器上'
M_wm_remote_never='已设置副本地址——但从未推送过任何内容'
M_wm_remote_unpushed_other='{n} 个保存点尚未推送到远程副本'

M_wm_busy='有未完成的 {op}，未解决的文件：{n}'
M_wm_act_busy='解决后执行 fraim commit'
M_wm_markers='以下文件中残留冲突标记：{files}'
M_wm_detached='当前不在任何分支上——新的保存点会在下次切换时丢失'
M_wm_branch='分支 {branch}：自有提交 {n} 个，落后 {trunk} {m} 个'
M_wm_trunk_behind_other='远端的 {branch} 有 {n} 个这里没有的提交'
M_wm_unreviewed_other='{n} 次合并带来了双方的决定，但没有人比较过'

M_wm_dirty_other='基础文档和 ai/ 中有 {n} 个文件在上个保存点之后被改动'

M_wm_worktrees_other='{n} 个并行检出——{names}'

M_wm_queue_other='看板上有 {n} 个未关闭的任务'

M_wm_shape_no_block='(无区块)'
M_wm_shape_old_tasks='旧格式'
M_wm_shape='基础文档落后于标准——{missing}'

M_wm_no_arch='没有 ARCHITECTURE.md——基础文档尚未建立'
M_wm_stubs_other='骨架已布置但有 {n} 个文件尚未填写——{files}'
M_wm_act_bootstrap='/bootstrap 或 /onboard'
M_wm_arch_lag_other='ARCHITECTURE.md 上次更新后已有 {n} 次代码提交'
M_wm_lessons_lag_other='CONVENTIONS.md 上次新增条目后已有 {n} 次代码提交——没有记下任何坑'

M_wm_update='上游有新的 fraim 版本 {rev}'

M_wm_language_other='{n} 个基础文档片段不是英文——{files}'
M_wm_act_language='/prune——翻译成英文'

M_wm_all_clean='{name}——一切正常'
