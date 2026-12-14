#!/usr/bin/env bash
# git-setup: read-only report on a folder before putting it under git, or on an existing repo.
# Usage: bash check.sh [FOLDER]   (default: current folder)
# Works on Linux and in Git Bash on Windows. Changes nothing.
set -u
dir="${1:-.}"
cd "$dir" 2>/dev/null || { echo "ERROR: cannot enter $dir"; exit 1; }
here="$(pwd)"
max=15   # lines shown per finding

echo "== Folder: $here"

# --- filesystem ---
os="$(uname -s)"
case "$os" in
  MINGW*|MSYS*|CYGWIN*) fstype="windows"; ;;
  *) fstype="$(findmnt -no FSTYPE -T . 2>/dev/null || stat -f -c %T . 2>/dev/null)" ;;
esac
case "$fstype" in
  ntfs|ntfs3|fuseblk|windows) ntfs=yes ;;
  *) ntfs=no ;;
esac
echo "filesystem:         $fstype (NTFS rules apply: $ntfs)"
case "$here" in /run/media/*) echo "WARN: automounter path (/run/media): not a fixed mount; path may change" ;; esac

# --- git-annex: this folder or any parent ---
d="$here"; annex=""
while :; do
  if [[ -d $d/.git/annex ]]; then annex="$d"; break; fi
  [[ $d == / || $d == "${d%/*}" || -z $d ]] && break
  d="${d%/*}"; [[ -z $d ]] && d=/
done
if [[ -n $annex ]]; then echo "STOP: inside a git-annex repo: $annex"; else echo "git-annex:          not inside an annex"; fi

# --- git state ---
top="$(git rev-parse --show-toplevel 2>/dev/null)"
if [[ -z $top ]]; then
  echo "git:                not a repo"
elif [[ $top != "$here" && $(cd "$top" && pwd) != "$here" ]]; then
  echo "WARN: inside another git repo: $top"
  rel="${here#"$top"/}"
  if git -C "$top" check-ignore -q "$rel"; then echo "      (this folder is ignored there: OK for a nested repo)"; else echo "      (NOT ignored there: the parent would track this folder)"; fi
else
  echo "git:                repo, branch $(git branch --show-current), $(git rev-list --count HEAD 2>/dev/null || echo 0) commits, $(git status --porcelain | wc -l | tr -d ' ') uncommitted"
  echo "remotes:            $(git remote | tr '\n' ' ')"
  for k in core.autocrlf core.fileMode core.ignorecase core.symlinks; do
    printf '  %-17s %s\n' "$k" "$(git config --local --get "$k" || echo '(unset)')"
  done
  crlf="$(git ls-files --eol 2>/dev/null | grep -c 'i/crlf')"
  echo "  files stored with CRLF in the index: $crlf"
fi
parent_top="$(git -C .. rev-parse --show-toplevel 2>/dev/null)"
[[ -z $top && -n $parent_top ]] && echo "WARN: parent folder is in git repo $parent_top"

# --- rule files ---
for f in .gitignore .gitattributes CLAUDE.md; do
  if [[ -f $f ]]; then echo "$f: present"; else echo "$f: missing"; fi
done
if [[ -f .gitignore ]]; then
  for p in _files .claude/settings.local.json .env; do grep -qxF "$p" .gitignore || echo "  .gitignore lacks: $p"; done
fi
[[ -f .gitattributes ]] && ! grep -q 'eol=lf' .gitattributes && echo "  .gitattributes has no eol=lf rule"

# --- file scan ---
# In a repo: tracked + untracked-not-ignored files (what git would see). Otherwise: find,
# skipping .git, node_modules, _files and nested repos.
if [[ -n $top && $(cd "$top" && pwd) == "$here" ]]; then
  list="$(git ls-files -co --exclude-standard | sed 's|^|./|')"
  scope="files git sees (ignored files skipped)"
else
  list="$(find . -mindepth 1 \( -name .git -o -name node_modules -o -name _files \) -prune -o \( -type d -exec test -e '{}/.git' \; -prune -print \) -o -print 2>/dev/null)"
  scope="all entries (nested repos listed, not entered)"
fi
total="$(printf '%s\n' "$list" | grep -c .)"
echo
echo "== Scan: $total, $scope"

show() { # title, lines
  local n; n="$(printf '%s' "$2" | grep -c .)"
  [[ $n -eq 0 ]] && return
  echo "$1: $n"; printf '%s\n' "$2" | head -$max | sed 's/^/  /'
  [[ $n -gt $max ]] && echo "  ... $((n - max)) more"
}
nested="$(printf '%s\n' "$list" | while IFS= read -r f; do [[ -n $f && -d $f && -e $f/.git && $f != . ]] && echo "$f"; done)"
show "Nested git repos (not scanned)" "$nested"
show "Large files (>10 MB)" "$(printf '%s\n' "$list" | while IFS= read -r f; do [[ -f $f && ! -L $f ]] && printf '%s\t%s\n' "$(stat -c %s "$f")" "$f"; done | awk -F'\t' '$1 > 10485760' | sort -rn | awk -F'\t' '{printf "%.0f MB\t%s\n", $1/1048576, $2}')"
show "Secret-like files" "$(printf '%s\n' "$list" | grep -Ei '/(\.env(\..*)?|.*\.pem|.*\.key|.*\.pfx|.*\.p12|id_rsa.*|id_ed25519.*|credentials.*|secrets?\..*|\.netrc)$')"
show "Symlinks" "$(printf '%s\n' "$list" | while IFS= read -r f; do [[ -n $f && -L $f ]] && echo "$f"; done)"
if [[ $ntfs == yes ]] || [[ ${GIT_SETUP_CHECK_WINDOWS:-} == 1 ]]; then
  show "Windows-unsafe names" "$(printf '%s\n' "$list" | awk -F/ '{n=$NF; if (n ~ /[:?*"<>|\\]/ || n ~ /[. ]$/ || toupper(n) ~ /^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(\..*)?$/) print}')"
  show "Case collisions (shown lowercased)" "$(printf '%s\n' "$list" | tr '[:upper:]' '[:lower:]' | sort | uniq -d)"
  show "Long paths (>240 chars incl. folder)" "$(printf '%s\n' "$list" | awk -v p="$here" 'length(p)+length($0) > 240')"
fi
echo "== End"
