// Copyright (C) 2026 Toit contributors.
// Use of this source code is governed by a Zero-Clause BSD license that can
// be found in the tests/TESTS_LICENSE file.

import expect show *
import semver show *

main:
  test-with
  test-large-identifiers
  test-underscore

test-with:
  version := SemanticVersion 1 2 3
  expect-equals "1.2.3-rc.1" (version.with --pre-release=["rc", 1]).stringify
  expect-equals "1.2.3+b" (version.with --build-metadata=["b"]).stringify

  version = SemanticVersion.parse "1.2.3-rc.1+b"
  expect-equals "1.2.4-rc.1+b" (version.with --patch=4).stringify
  expect-equals "1.2.3+b" (version.with --pre-release=[]).stringify
  expect-equals "1.2.3-rc.1" (version.with --build-metadata=[]).stringify

  // A version 0.0.0 can only exist if it was accepted.
  version = SemanticVersion 0 --accept-version-core-zero
  expect-equals "0.0.0-a" (version.with --pre-release=["a"]).stringify
  // It can't be created from another version.
  expect-throw "Version-core are all zero.": (SemanticVersion 1).with --major=0

test-large-identifiers:
  // The specification doesn't limit the size of numeric identifiers.
  small := "1.0.0-9"
  medium := "1.0.0-99999999999999999998"
  large := "1.0.0-99999999999999999999"
  expect (is-valid large)
  expect-equals -1 (compare small large)
  expect-equals 1 (compare large medium)
  expect-equals 0 (compare large large)
  expect-equals -1 (compare large "1.0.0-a")
  expect-equals 0
      compare "1.0.0-007" "1.0.0-7" --accept-leading-zeros
  expect-equals 0
      compare "1.0.0-00" "1.0.0-0" --accept-leading-zeros
  expect-equals -1
      (SemanticVersion 1 --pre-releases=[9]).compare-to (SemanticVersion 1 --pre-releases=["10"])

test-underscore:
  expect-not (is-valid "1_0.0.0")
  expect-not (is-valid "1.0.0_1")
