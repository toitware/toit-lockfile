// Copyright (C) 2026 Toit contributors.
// Use of this source code is governed by a Zero-Clause BSD license that can
// be found in the tests/TESTS_LICENSE file.

import expect show *
import host.directory
import host.file
import lockfile

import .utils

/**
Tests that an abandoned lock is stale, even if its mtime is in the future.
That happens if the clock was wrong when the lock was taken.
*/
main:
  with-tmp-dir "/tmp/lockfile-test": | dir/string |
    lock-path := "$dir/lock"
    directory.mkdir lock-path
    file.update-time lock-path --modification=(Time.now + (Duration --h=1))

    lock := lockfile.Lock lock-path --stale-duration=(Duration --ms=50)
    with-timeout --ms=5_000:
      expect-throw "LOCK_STALE": lock.do: unreachable
