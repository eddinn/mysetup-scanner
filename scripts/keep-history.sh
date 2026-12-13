#!/bin/sh
# MySetup: keep this computer's report history in a Git repository of your own.
#
#   sh keep-history.sh [--scanner FILE] REPOSITORY [-- SCANNER-OPTIONS]
#
# It runs the MySetup scan (mysetup-scan.sh beside this file, or the script or app named with --scanner), checks that it
# gave a whole report, and when the report differs from the one last committed, writes it to report.txt in REPOSITORY and
# commits that file alone. An unchanged computer makes no commit and leaves report.txt as it is. The commit is signed when
# the repository's Git signs commits (git config commit.gpgsign true). Nothing is sent anywhere, and nothing else is
# changed: publishing the repository is up to you. The steps, cron included, are in the README ("Keep your own history").
#
# Exit status: 0 committed or unchanged; 1 the scan or the commit failed (report.txt keeps the last whole report); 2 wrong
# use or a repository that is not ready.

set -u

usage() {
    printf '%s\n' \
        'Keeps this computer'"'"'s MySetup report history in a Git repository of your own.' \
        '' \
        'Usage: sh keep-history.sh [--scanner FILE] REPOSITORY [-- SCANNER-OPTIONS]' \
        '' \
        '  --scanner FILE  The scan to run: mysetup-scan.sh (the default, beside this file) or the app, mysetup-scan.' \
        '' \
        'It commits REPOSITORY/report.txt when the report changed, and nothing when it did not.'
}

fail() {
    printf 'keep-history: %s\n' "$2" >&2
    exit "$1"
}

here=$(unset CDPATH; cd "$(dirname "$0")" && pwd)
scanner=$here/mysetup-scan.sh
repository=''
while [ $# -gt 0 ]; do
    case $1 in
        --scanner)
            [ $# -ge 2 ] || { usage >&2; exit 2; }
            scanner=$2
            shift 2
            ;;
        --help | -h) usage; exit 0 ;;
        --) shift; break ;;
        -*) usage >&2; exit 2 ;;
        *)
            [ -z "$repository" ] || { usage >&2; exit 2; }
            repository=$1
            shift
            ;;
    esac
done
[ -n "$repository" ] || { usage >&2; exit 2; }

command -v git >/dev/null 2>&1 || fail 2 'Git is not installed.'
[ -f "$scanner" ] || fail 2 "There is no scan at $scanner."
not_ready="$repository is not a Git repository of its own. Make it one first: git init \"$repository\""
top=$(unset CDPATH; cd "$repository" 2>/dev/null && pwd -P) || fail 2 "$not_ready"
# The folder itself, not the top of a repository it is in (a home folder kept in Git, say), where report.txt would go into
# that other repository and its commits.
cdup=$(git -C "$top" rev-parse --show-cdup) || fail 2 "$not_ready"
[ -z "$cdup" ] || fail 2 "$not_ready"
# Only a name and an email set on purpose: otherwise Git makes them up from this computer's user and host names, which a
# report never carries and a published history would.
for key in user.name user.email; do
    [ -n "$(git -C "$top" config "$key")" ] ||
        fail 2 "Git has no $key for $top. Set one, for example: git -C \"$top\" config $key \"...\""
done

raw=$top/.report.txt.$$.scan
new=$top/.report.txt.$$
errors=$top/.report.txt.$$.err
lock=$(git -C "$top" rev-parse --git-path keep-history.lock) || fail 1 'Git could not name its own folder.'
case $lock in
    /*) ;;
    *) lock=$top/$lock ;;
esac
# One run at a time: a run that is still going commits what changed, so this one is not needed. A lock older than an hour
# was left by a run that was cut off (a power cut, say) and is taken over. Two runs that take over the same old lock at the
# same moment can both go on; the worst then is that one fails on Git's own lock, says so, and the next run commits.
if ! mkdir "$lock" 2>/dev/null; then
    # No lock to wait for, so the folder could not be written: a Git folder made with sudo, say, or a full disk.
    [ -d "$lock" ] || fail 1 "Nothing can be written in Git's folder of $top, so report.txt is unchanged."
    [ -n "$(find "$lock" -prune -mmin +60 2>/dev/null)" ] || exit 0
    rmdir "$lock" 2>/dev/null
    mkdir "$lock" 2>/dev/null || exit 0
fi
trap 'rm -f "$raw" "$new" "$errors"; rmdir "$lock" 2>/dev/null' EXIT
trap 'exit 1' HUP INT TERM
# true, not the special builtin ":": a failed redirection of ":" ends a POSIX shell on the spot, with no message.
{ true >"$raw"; } 2>/dev/null || fail 1 "Nothing can be written in $top, so report.txt is unchanged."

case $scanner in
    */*) ;;
    *) scanner=./$scanner ;; # A bare name would be looked for on PATH, not here.
esac
case $scanner in
    *.sh) set -- sh "$scanner" "$@" ;;
    *) set -- "$scanner" --cli "$@" ;;
esac
# No input, so the app never asks whether to send; its notes are kept for a failure only, so a quiet day prints nothing.
if ! "$@" >"$raw" 2>"$errors" </dev/null; then
    cat "$errors" >&2
    fail 1 'The scan failed, so report.txt is unchanged.'
fi
# The report alone, from its first line to its last (docs/report-format.md: a reader ignores anything around it, as the
# notes a script may print beside it), with LF line endings.
tr -d '\r' <"$raw" |
    awk '!found && $0 == "mysetup-report 1" { found = 1 } found { print } found && $0 == "mysetup-report-end" { exit }' >"$new"
if [ "$(sed -n 1p "$new")" != 'mysetup-report 1' ] || [ "$(tail -n 1 "$new")" != 'mysetup-report-end' ]; then
    cat "$errors" >&2
    fail 1 'The scan gave no whole report, so report.txt is unchanged.'
fi

if [ -f "$top/report.txt" ] && cmp -s "$new" "$top/report.txt"; then
    rm -f "$new"
else
    mv -f "$new" "$top/report.txt" || fail 1 "report.txt could not be written in $top."
fi
# report.txt goes into Git as written: a Git set to convert line endings (core.autocrlf) changes nothing and warns about nothing.
git -C "$top" -c core.autocrlf=false -c core.safecrlf=false add -- report.txt || fail 1 'Git could not add report.txt.'
# Against the last commit, not the file: a commit that failed (a signing key that was locked, say) is made next time.
if git -C "$top" rev-parse --verify --quiet HEAD >/dev/null; then
    git -C "$top" -c core.autocrlf=false -c core.safecrlf=false diff --cached --quiet HEAD -- report.txt && exit 0
    fields=$(git -C "$top" -c core.autocrlf=false -c core.safecrlf=false diff --cached --no-color -U0 HEAD -- report.txt |
        sed -n 's/^[-+]\([a-z][a-z0-9_.]*\)=.*/\1/p' | LC_ALL=C sort -u | awk '{ printf "%s%s", (NR > 1 ? ", " : ""), $0 }')
    set -- -m "MySetup report of $(date +%Y-%m-%d)" -m "Changed: $fields"
else
    set -- -m 'First MySetup report'
fi
git -C "$top" -c core.autocrlf=false -c core.safecrlf=false commit -q "$@" -- report.txt ||
    fail 1 'Git could not commit report.txt; it is added, and the next run tries again.'
git -C "$top" log -1 --format='keep-history: committed "%s".' | cat
