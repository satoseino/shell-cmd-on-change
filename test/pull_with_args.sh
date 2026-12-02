#!/usr/bin/env bash
# shellcheck disable=SC2154

load "test_helper/bats-support/load"
load "test_helper/bats-assert/load"

# `git pull` with arguments writes a reflog message like `pull --ff-only origin main: Fast-forward`.
setup_file() {
  git init -b main "$BATS_FILE_TMPDIR/remote"
  printf "line 1\n" >"$BATS_FILE_TMPDIR/remote/1.txt"
  git -C "$BATS_FILE_TMPDIR/remote" add .
  git -C "$BATS_FILE_TMPDIR/remote" commit -m "initial commit"

  git clone "$BATS_FILE_TMPDIR/remote" "$BATS_FILE_TMPDIR/local"

  printf "line 1\nline 2\n" >"$BATS_FILE_TMPDIR/remote/1.txt"
  git -C "$BATS_FILE_TMPDIR/remote" add .
  git -C "$BATS_FILE_TMPDIR/remote" commit -m "second commit"

  git -C "$BATS_FILE_TMPDIR/local" pull --ff-only origin main
}

setup() {
  cd "$BATS_FILE_TMPDIR/local" || return 1
}

reflog_names_pull_with_args() { #@test
  run git reflog -1 --format="%gs" HEAD

  assert_output --regexp "^pull --ff-only origin main: "
}

watched_file_changed_after_pull_with_args() { #@test
  run bash "$SCRIPT" -P1.txt "echo hello"

  assert_success
  assert_output --partial "hello"
}
