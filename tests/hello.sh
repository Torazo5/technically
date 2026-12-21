#!/bin/sh
set -eu

root=$(CDPATH='' cd -- "${0%/*}/.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf "$fixture"' EXIT
hello="$root/scripts/hello.sh"

# A temp HOME with its own Git settings. No real accounts are touched.
HOME="$fixture/home"
XDG_CONFIG_HOME="$fixture/home/.config"
GIT_CONFIG_NOSYSTEM=1
STUB="$fixture/stub"
export HOME XDG_CONFIG_HOME GIT_CONFIG_NOSYSTEM STUB
unset GIT_CONFIG_GLOBAL GIT_DIR GIT_WORK_TREE 2>/dev/null || true
mkdir -p "$HOME" "$STUB" "$fixture/bin" "$fixture/remote/tester"
dest="$HOME/Projects/hello-technically"

expect_fail() {
  code=$1
  shift
  if "$@" >"$fixture/out" 2>"$fixture/err"; then
    printf 'Should have failed with %s: %s\n' "$code" "$*" >&2
    exit 1
  fi
  grep -Fxq "$code" "$fixture/err" || {
    printf 'Expected %s, got: %s\n' "$code" "$(cat "$fixture/err")" >&2
    exit 1
  }
}

# Pushes to GitHub land in a local bare repo instead.
git init -q --bare "$fixture/remote/tester/hello-technically.git"
git config --global url."$fixture/remote/".insteadOf https://github.com/

# Stub gh: the repo's visibility lives in $STUB/visibility once it exists.
cat > "$fixture/bin/gh" <<'EOF'
#!/bin/sh
printf '%s\n' "$*" >> "$STUB/gh.log"
case "$1 $2" in
  'api user') printf '%s\n' tester ;;
  'auth status') exit 0 ;;
  'repo view')
    [ "$3" = tester/hello-technically ] && [ -f "$STUB/visibility" ] || exit 1
    cat "$STUB/visibility" ;;
  'repo create')
    [ "$3" = hello-technically ] && [ "$4" = --private ] || exit 1
    printf '%s\n' PRIVATE > "$STUB/visibility"
    git remote add origin https://github.com/tester/hello-technically.git || exit 1
    git push -q -u origin main ;;
  *) exit 1 ;;
esac
EOF
# Stub vercel: stdout is the deployment URL, stderr reports the production alias.
cat > "$fixture/bin/vercel" <<'EOF'
#!/bin/sh
printf '%s\n' "$*" >> "$STUB/vercel.log"
case "$*" in
  'deploy --prod --yes')
    printf '%s\n' 'Vercel CLI 50.0.0' 'Deploying tester/hello-technically' >&2
    printf '%s\n' 'https://hello-technically-a1b2c3-tester.vercel.app'
    printf '%s\n' '✅  Production: https://hello-technically-a1b2c3-tester.vercel.app [3s]' >&2
    if [ ! -f "$STUB/no-alias" ]; then
      printf '%s\n' '🔗  Aliased: https://hello-technically.vercel.app [3s]' >&2
    fi ;;
  whoami) printf '%s\n' tester ;;
  *) exit 1 ;;
esac
EOF
chmod +x "$fixture/bin/gh" "$fixture/bin/vercel"
PATH="$fixture/bin:$PATH"
export PATH

expect_fail ERR_ARGS "$hello"
expect_fail ERR_ARGS "$hello" deploy
expect_fail ERR_ARGS "$hello" create extra
expect_fail ERR_HELLO_MISSING "$hello" save
expect_fail ERR_HELLO_MISSING "$hello" launch

# create needs a Git identity for the first commit.
expect_fail ERR_GIT_IDENTITY "$hello" create
git config --global user.name 'Test Person'
git config --global user.email '1+tester@users.noreply.github.com'

# create makes the folder, the page and the first commit.
[ "$("$hello" create)" = "$dest" ]
cmp -s "$dest/index.html" "$root/template-hello/index.html"
grep -Fxq .vercel/ "$dest/.gitignore"
[ "$(git -C "$dest" log --format=%s)" = 'My first save point' ]
[ "$(git -C "$dest" branch --show-current)" = main ]
[ -z "$(git -C "$dest" status --porcelain)" ]
[ -n "$(find "$dest" -prune -perm 0700)" ] || { printf '%s\n' 'The folder is not owner-only' >&2; exit 1; }

# Re-running create is safe and makes no second commit.
[ "$("$hello" create)" = "$dest" ]
[ "$(git -C "$dest" rev-list --count HEAD)" -eq 1 ]

# A folder that isn't ours is never touched.
mv "$dest" "$fixture/ours"
mkdir -p "$dest"
printf '%s\n' 'my notes' > "$dest/notes.txt"
expect_fail ERR_HELLO_EXISTS "$hello" create
[ "$(cat "$dest/notes.txt")" = 'my notes' ]
[ ! -e "$dest/index.html" ]
rm -rf "$dest"
mkdir -p "$dest"
printf '%s\n' '<p>someone else</p>' > "$dest/index.html"
expect_fail ERR_HELLO_EXISTS "$hello" create
expect_fail ERR_HELLO_MISSING "$hello" save
rm -rf "$dest"
mv "$fixture/ours" "$dest"

# save creates a private repo and pushes the first commit.
[ "$("$hello" save)" = https://github.com/tester/hello-technically ]
grep -Fxq 'repo create hello-technically --private --source . --remote origin --push' "$STUB/gh.log"
[ "$(git -C "$fixture/remote/tester/hello-technically.git" log --format=%s main)" = 'My first save point' ]

# Re-running save only pushes, and new commits reach GitHub.
printf '%s\n' '<!-- edit -->' >> "$dest/index.html"
git -C "$dest" commit -qam 'Second save point'
[ "$("$hello" save)" = https://github.com/tester/hello-technically ]
[ "$(grep -c '^repo create' "$STUB/gh.log")" -eq 1 ]
[ "$(git -C "$fixture/remote/tester/hello-technically.git" rev-list --count main)" -eq 2 ]

# A public repo is refused before anything is pushed.
printf '%s\n' '<!-- public -->' >> "$dest/index.html"
git -C "$dest" commit -qam 'Third save point'
printf '%s\n' PUBLIC > "$STUB/visibility"
expect_fail ERR_REPO_PRIVATE "$hello" save
[ "$(git -C "$fixture/remote/tester/hello-technically.git" rev-list --count main)" -eq 2 ]
# Also when the repo exists from an earlier try but the folder has no remote yet.
git -C "$dest" remote remove origin
expect_fail ERR_REPO_PRIVATE "$hello" save
[ -z "$(git -C "$dest" config --get remote.origin.url || true)" ]
printf '%s\n' PRIVATE > "$STUB/visibility"
"$hello" save >/dev/null
[ "$(git -C "$fixture/remote/tester/hello-technically.git" rev-list --count main)" -eq 3 ]

# A remote that points elsewhere is refused.
git -C "$dest" remote set-url origin https://github.com/someone/else.git
expect_fail ERR_HELLO_REMOTE "$hello" save
git -C "$dest" remote set-url origin https://github.com/tester/hello-technically.git

# launch prints only the production URL, and falls back to the deployment URL.
[ "$("$hello" launch 2>"$fixture/err")" = https://hello-technically.vercel.app ]
[ ! -s "$fixture/err" ]
grep -Fxq 'deploy --prod --yes' "$STUB/vercel.log"
touch "$STUB/no-alias"
[ "$("$hello" launch)" = https://hello-technically-a1b2c3-tester.vercel.app ]
printf '%s\n' '#!/bin/sh' 'exit 1' > "$fixture/bin/vercel"
expect_fail ERR_DEPLOY "$hello" launch

# doctor reports tools, sign-ins, the hello page and projects, and always exits 0.
TECHNICALLY_HOME="$fixture/technically"
export TECHNICALLY_HOME
mkdir -p "$HOME/Projects/budget-app"
"$root/scripts/doctor.sh" > "$fixture/doctor"
grep -Fxq 'gh signed-in' "$fixture/doctor"
grep -Fxq 'vercel sign-in-needed' "$fixture/doctor"
grep -Fxq 'hello missing' "$fixture/doctor"
grep -Fxq 'project budget-app' "$fixture/doctor"
if grep -Fq 'project hello-technically' "$fixture/doctor"; then exit 1; fi
# Stub curl so the reachability check stays offline.
cat > "$fixture/bin/curl" <<'EOF'
#!/bin/sh
[ -f "$STUB/up" ]
EOF
chmod +x "$fixture/bin/curl"
"$root/scripts/state.sh" set hello https://hello-technically.vercel.app
"$root/scripts/doctor.sh" | grep -Fxq 'hello unreachable'
touch "$STUB/up"
"$root/scripts/doctor.sh" | grep -Fxq 'hello reachable'
"$root/scripts/state.sh" set hello 'https://bad.example/"; rm -rf /'
"$root/scripts/doctor.sh" | grep -Fxq 'hello missing'
printf '%s\n' 'hello tests passed'
