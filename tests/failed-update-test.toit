// Copyright (C) 2026 Toit contributors.
// Use of this source code is governed by a Zero-Clause BSD license that can
// be found in the tests/TESTS_LICENSE file.

import expect show *
import host.file
import lockfile

import .utils

/**
Tests that a lock doesn't become stale if some updates of its mtime fail.
*/
main:
  with-tmp-dir "/tmp/lockfile-test": | dir/string |
    lock-path := "$dir/lock"
    lock := lockfile.Lock lock-path --update-interval=(Duration --ms=10)

    lock.do:
      // Updates fail while the lock isn't there.
      file.rename lock-path "$dir/moved"
      sleep --ms=100
      file.rename "$dir/moved" lock-path

      old := Time.epoch --s=1_000_000_000
      file.update-time lock-path --modification=old
      with-timeout --ms=5_000:
        while (file.stat lock-path)[file.ST-MTIME] == old: sleep --ms=10

    expect-not (file.is-directory lock-path)
