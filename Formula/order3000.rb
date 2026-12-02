# typed: false
# frozen_string_literal: true
#
# This is a TEMPLATE. The five `__…__` tokens below are substituted by
# `apps/order3000/cli/scripts/release.sh` on every release:
#
#   0.17.3              ← `version` field of apps/order3000/cli/package.json
#   bcc68a3b6305cd0b02d7fb1bca6b878b68bd802eaf8560cf9eaace09dd7b9059     ← sha256 of order3000-darwin-arm64.tar.gz
#   b7a5507b4f8758fe97e38938b73cfd91d839b87ecaaa4b3c75026cb6b2364974       ← sha256 of order3000-darwin-x64.tar.gz
#   a6ff4e1022a7b451acdcfe467f5cace459e2ffdd0cec6713e43fdb2f2bbf9cfa      ← sha256 of order3000-linux-arm64.tar.gz
#   1a35c58d8e7f5234f7a0517b901d920ea86662e7388ad926cf3931d94a8acbec        ← sha256 of order3000-linux-x64.tar.gz
#
# The substituted file is committed to `github.com/order3000/homebrew-tap`.
# Hand-edits to this template are overwritten on every release; the
# rendered formula in the tap repo carries the real values.
class Order3000 < Formula
  desc "Agent-friendly command-line interface for the order3000 platform"
  homepage "https://github.com/order3000/cli"
  version "0.17.3"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/order3000/cli/releases/download/v#{version}/order3000-darwin-arm64.tar.gz"
      sha256 "bcc68a3b6305cd0b02d7fb1bca6b878b68bd802eaf8560cf9eaace09dd7b9059"
    end
    on_intel do
      url "https://github.com/order3000/cli/releases/download/v#{version}/order3000-darwin-x64.tar.gz"
      sha256 "b7a5507b4f8758fe97e38938b73cfd91d839b87ecaaa4b3c75026cb6b2364974"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/order3000/cli/releases/download/v#{version}/order3000-linux-arm64.tar.gz"
      sha256 "a6ff4e1022a7b451acdcfe467f5cace459e2ffdd0cec6713e43fdb2f2bbf9cfa"
    end
    on_intel do
      url "https://github.com/order3000/cli/releases/download/v#{version}/order3000-linux-x64.tar.gz"
      sha256 "1a35c58d8e7f5234f7a0517b901d920ea86662e7388ad926cf3931d94a8acbec"
    end
  end

  def install
    # The Bun-compiled standalone embeds the Bun runtime, which prints
    # `warn: CPU lacks AVX support, strange crashes may occur. Reinstall
    # Bun or use *-baseline build:` to stderr on every invocation when
    # the host CPU lacks AVX. The advice in that warning ("use *-baseline
    # build") is a dead end: the official `bun-darwin-x64-baseline` /
    # `bun-linux-x64-baseline` runtimes ALSO emit the same warning, and
    # `bun build --compile --target=*-baseline` produces a binary that
    # warns identically. Treat the warning as non-actionable Bun noise
    # and filter the two lines (warning + URL) at the wrapper level so
    # `order3000 …` looks like any other CLI.
    #
    # The wrapper preserves stdout, exit code, signal handling, and
    # argv quoting; it only mutates stderr by dropping the two known
    # AVX lines.
    libexec.install "order3000" => "order3000-bin"
    (bin/"order3000").write <<~SH
      #!/bin/bash
      exec "#{libexec}/order3000-bin" "$@" \\
        2> >(grep -v -E '^warn: CPU lacks AVX support|^  https://github\\.com/oven-sh/bun/releases/download/.*-baseline\\.zip' >&2)
    SH
    chmod 0755, bin/"order3000"
  end

  test do
    # The version check also exercises the wrapper — if the wrapper is
    # broken, this test fails before we ship the formula.
    assert_match version.to_s, shell_output("#{bin}/order3000 --version")
  end
end
