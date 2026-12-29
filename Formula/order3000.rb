# typed: false
# frozen_string_literal: true
#
# This is a TEMPLATE. The five `__…__` tokens below are substituted by
# `apps/order3000/cli/scripts/release.sh` on every release:
#
#   0.18.8              ← `version` field of apps/order3000/cli/package.json
#   09b24cd11a54bd69e08d7e7390de60ff6fc3a819a344f4841e1da5ea56462bcb     ← sha256 of order3000-darwin-arm64.tar.gz
#   835f356774c3fcee2981344415e6562e727345bb3653549fa162200329b31fd2       ← sha256 of order3000-darwin-x64.tar.gz
#   c87613548b92faef3b0ee5a8b51ca69aaffe59e50c00de15f51a9718c0cc3ba1      ← sha256 of order3000-linux-arm64.tar.gz
#   7dd56e2bedbde5700f6a689dfb8c2107908635dfc8b96b1d77d4443abafb0a6a        ← sha256 of order3000-linux-x64.tar.gz
#
# The substituted file is committed to `github.com/order3000/homebrew-tap`.
# Hand-edits to this template are overwritten on every release; the
# rendered formula in the tap repo carries the real values.
class Order3000 < Formula
  desc "Agent-friendly command-line interface for the order3000 platform"
  homepage "https://github.com/order3000/cli"
  version "0.18.8"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/order3000/cli/releases/download/v#{version}/order3000-darwin-arm64.tar.gz"
      sha256 "09b24cd11a54bd69e08d7e7390de60ff6fc3a819a344f4841e1da5ea56462bcb"
    end
    on_intel do
      url "https://github.com/order3000/cli/releases/download/v#{version}/order3000-darwin-x64.tar.gz"
      sha256 "835f356774c3fcee2981344415e6562e727345bb3653549fa162200329b31fd2"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/order3000/cli/releases/download/v#{version}/order3000-linux-arm64.tar.gz"
      sha256 "c87613548b92faef3b0ee5a8b51ca69aaffe59e50c00de15f51a9718c0cc3ba1"
    end
    on_intel do
      url "https://github.com/order3000/cli/releases/download/v#{version}/order3000-linux-x64.tar.gz"
      sha256 "7dd56e2bedbde5700f6a689dfb8c2107908635dfc8b96b1d77d4443abafb0a6a"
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
