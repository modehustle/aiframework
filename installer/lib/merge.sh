#!/bin/sh
# merge.sh — branches: merging the foundation by entry, and the verbs that bring a branch
# up to date, land it, and make somebody look at what two branches decided.
#
# Who creates a branch is not our business: a terminal, Orca, a harness, a cloud session.
# So nothing here keeps a list of branches or asks to be told about one — git is the
# register. And a merge may be made by any of them too, so the part that matters most, the
# foundation merging cleanly, is not a verb: it is a git merge driver, and git calls it
# whoever runs the merge, the rebase, the revert or the stash pop.
#
# The verbs at the end (branches, sync, land, review) are run by the agent on the human's
# word, and speak to the agent: in English, like the rest of what it reads.

# --- the merge driver -------------------------------------------------------
# DECISIONS.md takes every new entry at the top, the lessons take theirs at the bottom of
# one section. Two branches that each wrote one therefore always conflict, although the
# entries have nothing to do with each other. Git merges lines; this merges entries:
#   · an entry added on either side is kept; new decisions go in by date, newest on top;
#   · an entry one side removed and the other did not touch is removed (superseded);
#   · an entry changed on one side takes that change; changed on both, its text alone goes
#     through git's own merge and may conflict — inside that entry, with ordinary markers;
#   · anything else (removed here and edited there, a heading twice in one file, a file
#     without the expected section) is not decided here: status 3, and git's text merge runs.
# Line endings and spacing are our side's.
#
# merge_file BASE OURS THEIRS PATH [MARKER-SIZE] — writes the result into OURS.
# Status: 0 clean, 1 conflict with markers, 3 nothing was written.
merge_file() {
    case ${4##*/} in
        DECISIONS.md)     _mf_mode=dated ;;
        decisions_log.md) _mf_mode=top ;;
        CONVENTIONS.md)   _mf_mode=lessons ;;
        *) return 3 ;;
    esac
    _mf_dir=$(mktemp -d) || return 3
    _mf_rc=0
    MF_O=$1 MF_A=$2 MF_B=$3 MF_DIR=$_mf_dir MF_SIZE=${5:-7} MF_MODE=$_mf_mode LC_ALL=C \
    awk "$FND_FENCE"'
        function parse(side, file,   l, r, n, blank, where, c, key) {
            # where: 0 — before the entries, 1 — in them, 2 — after them (lessons only)
            n = 0; blank = 0; where = 0; FC = ""; seen = (mode != "lessons")
            while ((r = (getline l < file)) > 0) {
                if (l ~ /\r$/) { if (side == "a" && !NL) crlf = 1; sub(/\r$/, "", l) }
                if (side == "a") NL++
                c = fenced(l)
                if (!c && mode == "lessons") {
                    if (where < 2 && seen && l ~ /^##? /) { where = 2; gap[side, n] = blank; blank = 0 }
                    if (!seen && l == "## Known Pitfalls / Lessons") seen = 1
                }
                if (!c && seen && where < 2 && l ~ (mode == "lessons" ? "^- " : "^## ")) {
                    gap[side, n] = blank; blank = 0
                    key = l
                    if ((side, key) in at) bad = 1
                    n++; at[side, key] = n; K[side, n] = key; T[side, n] = l; where = 1
                    continue
                }
                if (l ~ /^[ \t]*$/) { blank++; continue }
                if (where == 2) { post[side] = post[side] pad(blank, post[side] != "") l "\n" }
                else if (n == 0) { T[side, 0] = T[side, 0] pad(blank, 1) (T[side, 0] != "" ? "\n" : "") l }
                else T[side, n] = T[side, n] "\n" pad(blank, 1) l
                blank = 0
            }
            if (r < 0 || !seen) bad = 1
            close(file)
            if (where < 2) gap[side, n] = blank
            N[side] = n
        }
        function pad(k, on,   s) { s = ""; if (on) while (k-- > 0) s = s "\n"; return s }
        function put(f, s) { printf "%s", (s == "" ? "" : s "\n") > f; close(f) }
        # Three-way merge of one text.
        function three(o, a, b,   cmd, l, s, n, rc) {
            if (a == b || b == o) return a
            if (a == o) return b
            put(dir "/o", o); put(dir "/a", a); put(dir "/b", b)
            cmd = "cd \"$MF_DIR\" && git merge-file -p --marker-size=\"$MF_SIZE\" -L \"this side\" -L before -L \"the other side\" a o b > r 2>/dev/null; echo $? > rc"
            system(cmd)
            rc = 255; getline rc < (dir "/rc"); close(dir "/rc")
            if (rc + 0 > 127) { bad = 1; return a }
            if (rc + 0 > 0) conflict = 1
            s = ""; n = 0
            while ((getline l < (dir "/r")) > 0) s = (n++ ? s "\n" : "") l
            close(dir "/r")
            return s
        }
        function date(k) { return k ~ /^## [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]/ ? substr(k, 4, 10) : "" }
        function insert(p, k,   i) { for (i = M; i >= p; i--) R[i + 1] = R[i]; R[p] = k; M++ }
        function out(s) { if (crlf) gsub(/\n/, "\r\n", s); printf "%s", s > res }
        BEGIN {
            mode = ENVIRON["MF_MODE"]; dir = ENVIRON["MF_DIR"]; res = dir "/result"
            parse("o", ENVIRON["MF_O"]); parse("a", ENVIRON["MF_A"]); parse("b", ENVIRON["MF_B"])
            if (bad) exit 3

            for (s = 1; s <= 3; s++) {
                side = substr("abo", s, 1)
                for (i = 1; i <= N[side]; i++) {
                    k = K[side, i]
                    if (k in done) continue
                    done[k] = 1
                    ia = (("a", k) in at); ib = (("b", k) in at); io = (("o", k) in at)
                    ta = ia ? T["a", at["a", k]] : ""; tb = ib ? T["b", at["b", k]] : ""
                    to = io ? T["o", at["o", k]] : ""
                    if (ia && ib) text[k] = three(to, ta, tb)
                    else if (!io) text[k] = ia ? ta : tb
                    else if (ia || ib) { if ((ia ? ta : tb) != to) exit 3 }
                }
            }
            pre = three(T["o", 0], T["a", 0], T["b", 0])
            sub(/\n$/, "", post["o"]); sub(/\n$/, "", post["a"]); sub(/\n$/, "", post["b"])
            tail = three(post["o"], post["a"], post["b"])
            if (bad) exit 3

            M = 0
            for (i = 1; i <= N["a"]; i++) if (K["a", i] in text) R[++M] = K["a", i]
            if (mode == "lessons") {
                for (j = 1; j <= N["b"]; j++) {
                    k = K["b", j]
                    if (!(k in text) || (("a", k) in at)) continue
                    p = M + 1
                    for (q = j - 1; q >= 1 && p == M + 1; q--)
                        for (i = 1; i <= M; i++) if (R[i] == K["b", q]) { p = i + 1; break }
                    insert(p, k)
                }
            } else {
                for (j = N["b"]; j >= 1; j--) {
                    k = K["b", j]
                    if (!(k in text) || (("a", k) in at)) continue
                    p = 1
                    if (mode == "dated" && date(k) != "")
                        for (p = 1; p <= M; p++) if (date(R[p]) <= date(k)) break
                    insert(p, k)
                }
            }

            # Spacing: an entry keeps the gap it had, unless it stood last in its file, where
            # the gap was the end of the file and not a separator.
            least = (mode == "lessons") ? 0 : 1
            end = gap["a", N["a"]]
            g = N["a"] ? gap["a", 0] : least; if (g < least) g = least
            if (pre != "") out(pre "\n" (M ? pad(g, 1) : ""))
            for (i = 1; i <= M; i++) {
                k = R[i]; side = (("a", k) in at) ? "a" : "b"; q = at[side, k]
                g = (q == N[side]) ? least : gap[side, q]; if (g < least) g = least
                out(text[k] "\n" (i < M ? pad(g, 1) : ""))
            }
            if (tail != "") out(pad(end ? end : 1, 1) tail "\n")
            else out(pad(end, 1))
            close(res)
            exit (conflict ? 1 : 0)
        }' </dev/null || _mf_rc=$?
    if [ "$_mf_rc" -le 1 ] && [ -f "$_mf_dir/result" ]; then
        cat "$_mf_dir/result" > "$2" || _mf_rc=3
    else
        _mf_rc=3
    fi
    rm -rf "$_mf_dir"
    return "$_mf_rc"
}

# The driver as git runs it. A git started by a desktop program may not find fraim on its
# PATH, and a driver that fails leaves our side in the file with no markers at all: the
# other branch's entries are gone for whoever saves it. So the path is absolute, and when
# the program is missing or declines, git's own text merge writes ordinary markers.
merge_driver_command() {
    # The copy that is running, not whatever `fraim` the PATH finds: that one may be older and
    # know nothing of merge-file.
    _md_bin=$(fraim_root)/installer/bin/fraim
    _md_bin=$(printf '%s' "$_md_bin" | sed "s/'/'\\\\''/g")
    printf "'%s' merge-file %%O %%A %%B %%P %%L; r=\$?; [ \$r -le 1 ] && exit \$r; git merge-file --marker-size=%%L -L 'this side' -L before -L 'the other side' %%A %%O %%B\n" "$_md_bin"
}

# Once per machine, in the human's own git config: one line covers every project, every
# clone and every worktree, whoever makes them. A project names the driver in its
# .gitattributes; where it is not configured, git merges those files as plain text.
merge_driver_install() {
    _mi_cmd=$(merge_driver_command)
    [ "$(git config --global merge.fraim.driver 2>/dev/null)" = "$_mi_cmd" ] && return 0
    # Only the command, no merge.fraim.name: a driver that has a name and no command makes git
    # refuse the merge altogether. To take it out: git config --global --remove-section merge.fraim
    git config --global merge.fraim.driver "$_mi_cmd" 2>/dev/null
}
merge_driver_ready() { [ -n "$(git config merge.fraim.driver 2>/dev/null)" ]; }

MERGE_FILES='/DECISIONS.md /CONVENTIONS.md /ai/archive/decisions_log.md'

merge_attributes_missing() {
    for _ma_f in $MERGE_FILES; do
        grep -qE "^/?${_ma_f#/}[[:space:]].*merge" "$1/.gitattributes" 2>/dev/null || printf '%s\n' "$_ma_f"
    done
}

# Adds the lines a project lacks; a line it already has for one of the files is its own choice.
merge_attributes_install() {
    _mt_miss=$(merge_attributes_missing "$1")
    [ -n "$_mt_miss" ] || return 1
    {
        [ ! -s "$1/.gitattributes" ] || printf '\n'
        printf '# fraim — merged entry by entry (git config merge.fraim.driver, set by fraim init)\n'
        printf '%s\n' "$_mt_miss" | sed 's/$/ merge=fraim/'
    } >> "$1/.gitattributes"
}

# --- where the repository stands ----------------------------------------------
# The trunk: the project's setting, then what the host calls its default branch, then the
# usual names. Empty when nothing answers — then nothing is compared with it.
br_trunk() {
    _bt=$(config_get trunk "$1")
    [ -n "$_bt" ] || _bt=$(git -C "$1" symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null | sed 's#^origin/##')
    if [ -z "$_bt" ]; then
        for _bt_n in main master trunk; do
            if br_has "$1" "refs/heads/$_bt_n"; then _bt=$_bt_n; break; fi
        done
    fi
    printf '%s\n' "$_bt"
}
br_has() { git -C "$1" rev-parse -q --verify "$2^{commit}" >/dev/null 2>&1; }
br_current() { git -C "$1" symbolic-ref -q --short HEAD 2>/dev/null || true; }
br_contains() { git -C "$1" merge-base --is-ancestor "$3" "$2" 2>/dev/null; }   # REPO WHOLE PART
br_count() { git -C "$1" rev-list --count "$2" 2>/dev/null || printf '0\n'; }

# The operation git is in the middle of, by its own name, or nothing.
br_busy() {
    _bb=$(cd "$1" && cd "$(git rev-parse --git-dir 2>/dev/null)" 2>/dev/null && pwd -P) || return 0
    if [ -d "$_bb/rebase-merge" ] || [ -d "$_bb/rebase-apply" ]; then printf 'rebase\n'
    elif [ -f "$_bb/MERGE_HEAD" ]; then printf 'merge\n'
    elif [ -f "$_bb/CHERRY_PICK_HEAD" ]; then printf 'cherry-pick\n'
    elif [ -f "$_bb/REVERT_HEAD" ]; then printf 'revert\n'
    fi
}
br_unresolved() { git -C "$1" -c core.quotePath=false diff --name-only --diff-filter=U 2>/dev/null | sort -u; }

# Both marks, at the start of a line: a lone ======= is an underlined heading in markdown.
merge_has_markers() { grep -q '^<<<<<<< ' "$1" 2>/dev/null && grep -q '^>>>>>>> ' "$1" 2>/dev/null; }

# Before a verb writes into a foundation file, and before a save point is made.
merge_refuse_markers() {
    ! merge_has_markers "$1" ||
        die "refused: ${1##*/} holds an unresolved merge conflict (<<<<<<< … >>>>>>>). Resolve it first; nothing was written."
}
merge_commit_guard() {
    _cg_root=$1; shift
    _cg_op=$(br_busy "$_cg_root")
    _cg_left=$(br_unresolved "$_cg_root" | while IFS= read -r _cg_f; do
        for _cg_p in "$@"; do
            case $_cg_f in ("$_cg_p"|"$_cg_p"/*) continue 2 ;; esac
            [ "$_cg_p" != . ] || continue 2
        done
        printf '  %s\n' "$_cg_f"
    done)
    [ -z "$_cg_left" ] || die "refused: a $_cg_op is not finished, and these files are still in conflict:
$_cg_left
  Resolve them and name them in the same fraim commit. Nothing was committed."
    # While a merge is being finished git commits the whole index, so all of it is looked at.
    case $_cg_op in merge|cherry-pick) set -- . ;; esac
    _cg_bad=$(lang_pending_diff "$_cg_root" "$@" | awk '
        function show() { if (a && b) print "  " f; a = b = 0 }
        /^\+\+\+ / { show(); f = substr($0, 5); sub(/^b\//, "", f); next }
        /^\+<<<<<<< / { a = 1 } /^\+>>>>>>> / { b = 1 }
        END { show() }')
    [ -z "$_cg_bad" ] || die "refused: conflict markers (<<<<<<< … >>>>>>>) are still in:
$_cg_bad
  Keep what both sides meant, remove the markers, then call fraim commit again. Nothing was committed."
}

# --- what two branches decided ------------------------------------------------
# Entries that merge cleanly can still contradict each other: «sessions live in sqlite» and
# «sessions live in Postgres» are two entries, and no tool will object. The old textual
# conflict at least made somebody look at both. So the looking is asked for on purpose.
merge_headings() { git -C "$1" show "$2:./DECISIONS.md" 2>/dev/null | tr -d '\r' | fnd_heads | grep '^## ' | sort -u; }

# The decisions REV has and BASE does not.
merge_new_decisions() {
    _nd=$(mktemp -d) || return 0
    merge_headings "$1" "$2" > "$_nd/base" || :
    merge_headings "$1" "$3" > "$_nd/rev" || :
    LC_ALL=C sort -o "$_nd/base" "$_nd/base"; LC_ALL=C sort -o "$_nd/rev" "$_nd/rev"
    LC_ALL=C comm -13 "$_nd/base" "$_nd/rev" | sed 's/^## //'
    rm -rf "$_nd"
}

# Prints both lists when both sides of a merge decided something; status 1 when not.
merge_compare() {
    _mc_b=$(git -C "$1" merge-base "$2" "$3" 2>/dev/null) || return 1
    _mc_1=$(merge_new_decisions "$1" "$_mc_b" "$2"); _mc_2=$(merge_new_decisions "$1" "$_mc_b" "$3")
    [ -n "$_mc_1" ] && [ -n "$_mc_2" ] || return 1
    printf '  decided on %s:\n' "$4"; printf '%s\n' "$_mc_1" | sed 's/^/    · /'
    printf '  decided on %s:\n' "$5"; printf '%s\n' "$_mc_2" | sed 's/^/    · /'
}
merge_compare_hint() {
    printf '  Read both lists in full (fraim find). If two entries contradict each other, ask the human\n'
    printf '  which one stands and record it: fraim decide "…" --supersedes "<the one that fell>".\n'
}

# Merges nobody has compared: made outside fraim (ours carry the trailer and print the lists
# on the spot), after the project took on merging by entry, and after the last review here.
# The review mark is local to the clone — reviewing is an act, not a fact about the code.
merge_unreviewed() {
    _mu_from=$(git -C "$1" config fraim.reviewed 2>/dev/null || true)
    { [ -n "$_mu_from" ] && br_contains "$1" HEAD "$_mu_from"; } ||
        _mu_from=$(git -C "$1" log --format=%H --reverse -S'merge=fraim' -- .gitattributes 2>/dev/null | head -1)
    [ -n "$_mu_from" ] || return 0
    git -C "$1" rev-list --merges --max-count=50 "$_mu_from..HEAD" 2>/dev/null | while read -r _mu_m; do
        git -C "$1" log -1 --format=%B "$_mu_m" | grep -q '^fraim: ' && continue
        merge_compare "$1" "$_mu_m^1" "$_mu_m^2" a b >/dev/null && printf '%s\n' "$_mu_m"
    done
    return 0
}

verb_review() {
    verb_is_git "$1" || die "there is no git repository here."
    case ${2:-} in
        --done)
            git -C "$1" config fraim.reviewed "$(git -C "$1" rev-parse HEAD)" || die "could not write the mark into the repository's git config."
            ok "reviewed up to $(git -C "$1" rev-parse --short HEAD)"; return 0 ;;
        '') ;;
        *) die "usage: fraim review [--done]" ;;
    esac
    _rv=$(merge_unreviewed "$1")
    [ -n "$_rv" ] || { ok "no merge brought decisions from both sides unseen"; return 0; }
    printf '%s\n' "$_rv" | while read -r _rv_m; do
        say "$(git -C "$1" log -1 --format='%h %ad %s' --date=short "$_rv_m")"
        merge_compare "$1" "$_rv_m^1" "$_rv_m^2" "the first side" "the merged branch"
    done
    merge_compare_hint
    say "  Done comparing → fraim review --done"
}

# --- an undone merge ------------------------------------------------------------
# Git remembers a merge even after it was undone: merging the same branch again brings only
# what is new on it, and merging the trunk into that branch removes the branch's own work —
# both without a word. Prints the undo on WHERE that took out work of BRANCH.
merge_undone() {
    _un_root=$1; _un_where=$2; _un_branch=$3
    git -C "$_un_root" log --max-count=200 --format=%H --grep='^This reverts commit ' "$_un_where" 2>/dev/null |
    while read -r _un_r; do
        br_contains "$_un_root" "$_un_branch" "$_un_r" && continue
        _un_m=$(git -C "$_un_root" log -1 --format=%B "$_un_r" | sed -n 's/^This reverts commit \([0-9a-f]\{7,64\}\).*/\1/p' | head -1)
        [ -n "$_un_m" ] && br_has "$_un_root" "$_un_m^2" || continue
        br_contains "$_un_root" "$_un_branch" "$_un_m^2" || continue
        [ -z "$(git -C "$_un_root" log --max-count=1 --format=%h --grep="^This reverts commit $_un_r" "$_un_where")" ] || continue
        printf '%s\n' "$_un_r"
    done
}

# A counter-commit that carries our trailer, so it can be undone by the same verb.
merge_revert() {
    _rr_root=$1; _rr_ref=$2; _rr_m=
    br_has "$_rr_root" "$_rr_ref^2" && _rr_m='-m 1'
    if ! git -C "$_rr_root" revert --no-edit $_rr_m "$_rr_ref" >/dev/null 2>&1; then
        git -C "$_rr_root" revert --abort >/dev/null 2>&1 || :
        return 1
    fi
    git -C "$_rr_root" commit -q --amend --only --no-verify -m "$(git -C "$_rr_root" log -1 --format=%B)" \
        -m "fraim: $(fraim_version)" >/dev/null 2>&1 || :
}

# --- helpers of the verbs ---------------------------------------------------------
# Never hangs on a password: the agent runs this, and nobody is there to type one.
br_fetch() {
    [ -n "$(git -C "$1" remote get-url origin 2>/dev/null)" ] || return 0
    _bf_ssh=${GIT_SSH_COMMAND:-$(git -C "$1" config core.sshCommand 2>/dev/null || true)}
    GIT_TERMINAL_PROMPT=0 GIT_SSH_COMMAND=${_bf_ssh:-ssh -oBatchMode=yes -oConnectTimeout=10} \
        git -C "$1" fetch -q origin >/dev/null 2>&1 ||
        warn "the remote copy did not answer — working from what was fetched earlier"
}
br_dirty() { git -C "$1" status --porcelain --untracked-files=no 2>/dev/null; }

# One merge into the checkout at TREE, with our trailer. Status 1: stopped, by conflict
# (the merge is left open) or by git itself (MG_OUT says why).
MG_OUT=
merge_into() {
    MG_OUT=$(git -C "$1" merge --no-ff -m "$3" -m "fraim: $(fraim_version)" "$2" 2>&1)
}

# The project's check on one commit, in a throwaway checkout. Prints none, cannot or the
# exit code; the output goes to OUT.
merge_check_at() {
    _ck_cmd=$(config_get build_check "$1")
    [ -n "$_ck_cmd" ] || { printf 'none\n'; return 0; }
    # Said first: a project's whole test suite can take minutes, and silence reads as a hang.
    say "  checking the result: $_ck_cmd" >&2
    _ck_pre=$(git -C "$1" rev-parse --show-prefix 2>/dev/null)
    _ck_rc=0
    ( cd "$2/$_ck_pre" 2>/dev/null && sh -c "$_ck_cmd" ) </dev/null > "$3" 2>&1 || _ck_rc=$?
    printf '%s\n' "$_ck_rc"
}

# --- fraim branches -----------------------------------------------------------------
# Every branch with work the trunk does not have, whoever made it; the fleet's own build
# branches are the conductor's and are left out.
br_open() {
    git -C "$1" for-each-ref --sort=-committerdate --format='%(refname)' refs/heads refs/remotes/origin |
    while read -r _bo; do
        case $_bo in
            "refs/heads/$2"|"refs/remotes/origin/$2"|refs/remotes/origin/HEAD|refs/heads/fraim/build-*) continue ;;
            refs/remotes/origin/*)
                br_has "$1" "refs/heads/${_bo#refs/remotes/origin/}" && continue
                printf '%s\n' "${_bo#refs/remotes/}" ;;
            *) printf '%s\n' "${_bo#refs/heads/}" ;;
        esac
    done
}
br_ref() { if br_has "$1" "refs/heads/$2"; then printf 'refs/heads/%s\n' "$2"; else printf 'refs/remotes/%s\n' "$2"; fi; }

verb_branches() {
    _root=$1
    verb_is_git "$_root" || die "there is no git repository here."
    _trunk=$(br_trunk "$_root"); _tref="refs/heads/$_trunk"
    { [ -n "$_trunk" ] && br_has "$_root" "$_tref"; } || die "no trunk branch found. Name it: fraim config set trunk NAME"
    br_fetch "$_root"
    _here=$(br_current "$_root"); _merged=0; _open=0
    say "trunk: $_trunk · you are on: ${_here:-no branch (detached)}"
    _ttree=$(git -C "$_root" rev-parse "$_tref^{tree}")
    _list=$(br_open "$_root" "$_trunk")
    _bl_ifs=$IFS; IFS='
'
    for _b in $_list; do
        IFS=$_bl_ifs
        _r=$(br_ref "$_root" "$_b")
        if br_contains "$_root" "$_tref" "$_r"; then _merged=$((_merged + 1)); continue; fi
        _open=$((_open + 1))
        say ""
        say "$_b — $(br_count "$_root" "$_tref..$_r") commits of its own, $(br_count "$_root" "$_r..$_tref") behind, last $(git -C "$_root" log -1 --format=%cr "$_r")"
        say "  last: $(git -C "$_root" log -1 --format=%s "$_r")"
        _w=$(dispatch_branch_tree "$_root" "$_b")
        if [ -n "$_w" ]; then
            _d=$(git -C "$_w" status --porcelain 2>/dev/null | grep -c . || true)
            if [ "$_d" -gt 0 ]; then say "  checkout: $_w — UNSAVED files: $_d"; else say "  checkout: $_w"; fi
        fi
        _mt_rc=0; _mt=$(git -C "$_root" -c core.quotePath=false merge-tree --write-tree --name-only --no-messages "$_tref" "$_r" 2>/dev/null) || _mt_rc=$?
        case $_mt_rc in
            0) [ "$_mt" = "$_ttree" ] && say "  nothing new: its changes are already in $_trunk" ;;
            1) say "  conflicts with $_trunk: $(printf '%s\n' "$_mt" | sed 1d | grep . | sort -u | paste -s -d ' ' -)" ;;
        esac
        [ -z "$(merge_undone "$_root" "$_tref" "$_r")" ] || say "  it was landed once and undone: fraim sync on the branch brings that work back"
    done
    IFS=$_bl_ifs
    say ""
    say "open: $_open · already in $_trunk: $_merged"
}

# --- fraim sync -----------------------------------------------------------------------
# The current branch takes in what happened without it: its own copy on the host (a cloud
# session or another machine pushed there), then the trunk. Merges, never rebases: history
# somebody may already have is not rewritten (the same rule as undo).
verb_sync() {
    _root=$1
    verb_is_git "$_root" || die "there is no git repository here."
    _op=$(br_busy "$_root")
    [ -z "$_op" ] || die "a $_op is not finished here. Resolve the files and call fraim commit, or drop it: git $_op --abort"
    _cur=$(br_current "$_root")
    [ -n "$_cur" ] || die "not on a branch. Give this work a name first: git switch -c NAME"
    _d=$(br_dirty "$_root")
    [ -z "$_d" ] || die "there are unsaved changes; save them first (fraim commit):
$_d"
    _trunk=$(br_trunk "$_root")
    br_fetch "$_root"
    _did=0
    for _src in "refs/remotes/origin/$_cur" "refs/remotes/origin/$_trunk" "refs/heads/$_trunk"; do
        [ -n "$_trunk" ] || case $_src in */"$_cur") ;; *) continue ;; esac
        [ "$_src" != "refs/heads/$_cur" ] && br_has "$_root" "$_src" || continue
        br_contains "$_root" HEAD "$_src" && continue
        sync_one "$_root" "$_src" "$_cur"
        _did=1
    done
    if [ "$_did" = 0 ]; then ok "$_cur is up to date"; else ok "$_cur now has everything"; fi
}

sync_one() {
    _so_root=$1; _so_src=$2; _so_cur=$3
    _so_name=${_so_src#refs/heads/}; _so_name=${_so_name#refs/remotes/}
    _so_n=$(br_count "$_so_root" "HEAD..$_so_src"); _so_old=$(git -C "$_so_root" rev-parse HEAD)
    if br_contains "$_so_root" "$_so_src" HEAD; then
        _so_o=$(git -C "$_so_root" merge --ff-only -q "$_so_src" 2>&1) || die "git refused to move $_so_cur to $_so_name:
$_so_o"
        ok "$_so_name → $_so_cur: $_so_n commits, nothing of its own to merge"
        return 0
    fi
    _so_undone=$(merge_undone "$_so_root" "$_so_src" HEAD)
    if ! merge_into "$_so_root" "$_so_src" "merge: $_so_name into $_so_cur"; then
        _so_u=$(br_unresolved "$_so_root")
        [ -n "$_so_u" ] || { git -C "$_so_root" merge --abort >/dev/null 2>&1 || :; die "git refused the merge, nothing changed:
$MG_OUT"; }
        warn "$_so_name → $_so_cur stopped on a conflict. The merge is open in this checkout; these files need you:"
        printf '%s\n' "$_so_u" | sed 's/^/    /'
        merge_compare "$_so_root" "$_so_old" "$_so_src" "$_so_cur" "$_so_name" && merge_compare_hint
        say "  Keep what both sides meant. Compatible edits (two rows of a table) — keep both, no question."
        say "  Edits that exclude each other — ask the human in plain words which one stands."
        say "  Then: fraim commit merge \"$_so_name into $_so_cur\" <the resolved files>, and fraim sync again."
        say "  To drop it instead: git merge --abort"
        for _so_r in $_so_undone; do
            say "  After that: fraim undo $(git -C "$_so_root" rev-parse --short "$_so_r") — this branch was landed and undone, and the merge took its work out."
        done
        exit 1
    fi
    ok "$_so_name → $_so_cur: $_so_n commits merged"
    merge_compare "$_so_root" "$_so_old" "$_so_src" "$_so_cur" "$_so_name" && merge_compare_hint
    for _so_r in $_so_undone; do
        if merge_revert "$_so_root" "$_so_r"; then
            ok "this branch was landed and undone on $_so_name; its work is brought back here"
        else
            warn "this branch was landed and undone on $_so_name, and its work could not be brought back by itself: git revert $_so_r"
        fi
    done
    return 0
}

# --- fraim land ------------------------------------------------------------------------
# Branches into the trunk, one at a time. Each is merged in a throwaway checkout first, the
# project's check runs on exactly that result, and only then does the trunk move to it: the
# trunk is never in a state nobody checked. A branch that does not fit is left as it was,
# and the next one goes on. Nothing is sent to the host, and no branch is deleted: both
# belong to whoever owns them.
LAND_TMP=
land_cleanup() {
    [ -n "$LAND_TMP" ] || return 0
    git -C "$_root" worktree remove --force "$LAND_TMP" >/dev/null 2>&1 || rm -rf "$LAND_TMP"
    git -C "$_root" worktree prune >/dev/null 2>&1 || :
    LAND_TMP=
}
land_checkout() {
    LAND_TMP=$(mktemp -d) && rmdir "$LAND_TMP" &&
        git -C "$_root" worktree add -q --detach "$LAND_TMP" "$1" >/dev/null 2>&1
}
# The trunk moves from where it was read to NEW, or not at all.
land_advance() {
    if [ -n "$_ttree" ]; then git -C "$_ttree" merge --ff-only -q "$1" >/dev/null 2>&1
    else git -C "$_root" update-ref "refs/heads/$_trunk" "$1" "$(git -C "$_root" rev-parse "refs/heads/$_trunk")" 2>/dev/null; fi
}
land_verdict() {
    case $1 in
        none)   say "  not checked: the project has no check command (fraim config set build_check \"…\")" ;;
        0)      say "  the project's check passed" ;;
        *)      warn "the project's check failed (exit $1):"; tail -15 "$2" | sed 's/^/    /'; return 1 ;;
    esac
}

verb_land() {
    _root=$1; shift
    verb_is_git "$_root" || die "there is no git repository here."
    _pr=0; _names=
    for _a in "$@"; do
        case $_a in
            --pr) _pr=1 ;;
            -*) die "unknown flag: $_a. Usage: fraim land [--pr] [BRANCH…]" ;;
            *) _names="$_names$_a
" ;;
        esac
    done
    _trunk=$(br_trunk "$_root")
    { [ -n "$_trunk" ] && br_has "$_root" "refs/heads/$_trunk"; } || die "no trunk branch found. Name it: fraim config set trunk NAME"
    _cur=$(br_current "$_root")
    if [ -z "$_names" ]; then
        [ -n "$_cur" ] || die "not on a branch. Name the branches: fraim land BRANCH…"
        [ "$_cur" != "$_trunk" ] || die "you are on $_trunk. Name the branches to land: fraim land BRANCH… (the list — fraim branches)"
        _names=$_cur
    fi
    _out=$(mktemp) || die "could not create a temporary file."
    trap 'land_cleanup; rm -f "$_out"; fnd_unlock' EXIT
    trap 'exit 130' INT TERM HUP
    br_fetch "$_root"

    if [ "$_pr" = 1 ]; then
        [ "$_names" = "$_cur" ] || die "--pr prepares the branch you are on: fraim land --pr"
        land_pr
        return 0
    fi

    _ttree=$(dispatch_branch_tree "$_root" "$_trunk")
    if [ -n "$_ttree" ]; then
        _op=$(br_busy "$_ttree"); [ -z "$_op" ] || die "a $_op is not finished in the checkout of $_trunk ($_ttree)."
        _d=$(br_dirty "$_ttree")
        [ -z "$_d" ] || die "the checkout of $_trunk ($_ttree) has unsaved changes; save them first:
$_d"
    fi
    if br_has "$_root" "refs/remotes/origin/$_trunk" && ! br_contains "$_root" "refs/heads/$_trunk" "refs/remotes/origin/$_trunk"; then
        br_contains "$_root" "refs/remotes/origin/$_trunk" "refs/heads/$_trunk" ||
            die "$_trunk here and on the host went different ways. First, in the checkout of $_trunk: fraim sync"
        land_advance "refs/remotes/origin/$_trunk" || die "could not move $_trunk to its copy on the host."
        ok "$_trunk brought up to its copy on the host"
    fi

    _landed=0; _left=0
    _ld_ifs=$IFS; IFS='
'
    for _b in $_names; do
        IFS=$_ld_ifs
        say ""
        say "$_b"
        if land_one "$_b"; then _landed=$((_landed + 1)); else _left=$((_left + 1)); fi
        land_cleanup
    done
    IFS=$_ld_ifs
    say ""
    say "landed in $_trunk: $_landed · left as they were: $_left"
    if [ "$_landed" -gt 0 ] && [ -n "$(git -C "$_root" remote get-url origin 2>/dev/null)" ]; then
        dim "  nothing was sent to the host: fraim publish, on the human's word"
    fi
    [ "$_left" -eq 0 ]
}

land_one() {
    _lo_b=$1; _lo_t="refs/heads/$_trunk"
    br_has "$_root" "$(br_ref "$_root" "$_lo_b")" ||
        { ! br_has "$_root" "refs/remotes/origin/$_lo_b" || _lo_b="origin/$_lo_b"; }
    _lo_r=$(br_ref "$_root" "$_lo_b")
    br_has "$_root" "$_lo_r" || { warn "there is no such branch"; return 1; }
    [ "$_lo_b" != "$_trunk" ] || { warn "this is the trunk itself"; return 1; }

    _lo_w=$(dispatch_branch_tree "$_root" "$_lo_b")
    if [ -n "$_lo_w" ]; then
        _lo_op=$(br_busy "$_lo_w"); [ -z "$_lo_op" ] || { warn "a $_lo_op is not finished in its checkout: $_lo_w"; return 1; }
        _lo_d=$(git -C "$_lo_w" status --porcelain 2>/dev/null)
        if [ -n "$_lo_d" ]; then
            warn "its checkout has unsaved work, which a merge would leave behind ($_lo_w):"
            printf '%s\n' "$_lo_d" | head -10 | sed 's/^/    /'
            return 1
        fi
    fi
    # The copy on the host may have moved on: a cloud session works there.
    _lo_h="refs/remotes/origin/$_lo_b"
    if br_has "$_root" "$_lo_h" && ! br_contains "$_root" "$_lo_r" "$_lo_h"; then
        if br_contains "$_root" "$_lo_h" "$_lo_r"; then
            say "  its copy on the host is ahead by $(br_count "$_root" "$_lo_r..$_lo_h") commits — landing that one"; _lo_r=$_lo_h
        else
            warn "the branch here and its copy on the host went different ways: fraim sync on the branch first"; return 1
        fi
    fi
    if br_contains "$_root" "$_lo_t" "$_lo_r"; then ok "already in $_trunk"; return 0; fi
    if [ -n "$(merge_undone "$_root" "$_lo_t" "$_lo_r")" ]; then
        warn "it was landed once and undone; a second merge would silently bring only the newer commits. On the branch: fraim sync — it brings that work back — then land again"
        return 1
    fi

    _lo_old=$(git -C "$_root" rev-parse "$_lo_t")
    land_checkout "$_lo_t" || { warn "could not make a temporary checkout"; return 1; }
    if ! merge_into "$LAND_TMP" "$_lo_r" "merge: $_lo_b into $_trunk"; then
        _lo_u=$(br_unresolved "$LAND_TMP")
        if [ -n "$_lo_u" ]; then
            warn "conflicts with $_trunk in:"; printf '%s\n' "$_lo_u" | sed 's/^/    /'
            say "  Resolve them on the branch: fraim sync there, then land again"
        else
            warn "git refused the merge:"; printf '%s\n' "$MG_OUT" | sed 's/^/    /'
        fi
        return 1
    fi
    _lo_new=$(git -C "$LAND_TMP" rev-parse HEAD)
    if [ "$(git -C "$_root" rev-parse "$_lo_new^{tree}")" = "$(git -C "$_root" rev-parse "$_lo_old^{tree}")" ]; then
        ok "nothing new: its changes are already in $_trunk"; return 0
    fi
    land_verdict "$(merge_check_at "$_root" "$LAND_TMP" "$_out")" "$_out" || { say "  $_trunk was not touched"; return 1; }
    land_advance "$_lo_new" || { warn "$_trunk moved or its checkout got in the way; nothing was landed — try again"; return 1; }
    ok "landed in $_trunk · take it back: fraim undo $(git -C "$_root" rev-parse --short "$_lo_new")"
    merge_compare "$_root" "$_lo_old" "$_lo_r" "$_trunk" "$_lo_b" && merge_compare_hint
    return 0
}

# A pull request merges on the host, where our driver does not run. So the branch goes there
# already holding the trunk: then there is nothing left to conflict.
land_pr() {
    [ "$_cur" != "$_trunk" ] || die "you are on $_trunk; a pull request is made from a branch."
    _op=$(br_busy "$_root"); [ -z "$_op" ] || die "a $_op is not finished here."
    _d=$(br_dirty "$_root"); [ -z "$_d" ] || die "there are unsaved changes; save them first (fraim commit):
$_d"
    _lp_t="refs/remotes/origin/$_trunk"; br_has "$_root" "$_lp_t" || _lp_t="refs/heads/$_trunk"
    br_contains "$_root" HEAD "$_lp_t" || die "$_cur does not have the latest $_trunk; the host would see conflicts. First: fraim sync"
    [ "$(br_count "$_root" "$_lp_t..HEAD")" -gt 0 ] || die "$_cur has nothing $_trunk does not."
    land_checkout HEAD || die "could not make a temporary checkout."
    land_verdict "$(merge_check_at "$_root" "$LAND_TMP" "$_out")" "$_out" || die "the pull request is not ready."
    ok "$_cur holds the latest $_trunk and is ready for a pull request: $(br_count "$_root" "$_lp_t..HEAD") commits"
    git -C "$_root" log --no-merges --format='    · %s' "$_lp_t..HEAD" | head -20
    say "  On the human's word: fraim publish (sends the branch), then open the request —"
    say "  on GitHub: gh pr create --base $_trunk --head $_cur"
    say "  If $_trunk moves before it is merged, fraim sync and fraim publish again."
}
