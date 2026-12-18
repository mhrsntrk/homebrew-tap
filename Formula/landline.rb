# frozen_string_literal: true

# Template for the mhrsntrk/homebrew-tap formula. This file does not live in
# the tap itself; the release workflow renders a formula from it by replacing
# the double-underscore placeholders below with the version and the checksums
# the release actually published: VERSION, SHA ARM, SHA X86, SHA LINUX ARM,
# SHA LINUX X86, and BOTTLE BLOCK.
#
# Those names are written without their underscores on purpose. The render
# step asserts that no placeholder survives, and a comment that spells one out
# literally would either be rewritten into nonsense or trip that assertion,
# depending on which placeholder it names. This comment cost a release once.
#
# BOTTLE BLOCK is emptied on the first pass and filled in later by the
# bottle-publish job, which runs `brew bottle --merge --write` against the
# formula already in the tap.
#
# The bottle block is not decoration. Without a bottle Homebrew treats this as
# a source build, even though `install` only copies an already-compiled binary,
# and it then refuses to proceed on any machine whose Command Line Tools are
# out of date. A bottle installs with no developer tools at all, and unlike a
# cask it carries no Gatekeeper quarantine, which matters while these binaries
# are still unsigned.
class Landline < Formula
  desc "Terminal on your iPhone, over your own tailnet"
  homepage "https://github.com/mhrsntrk/landline"
  version "0.6.0"
  license "MIT"

  bottle do
    root_url "https://github.com/mhrsntrk/landline/releases/download/v0.6.0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b8a3f7ed5b2266b9c6b9a48161fe471efe66d1707b9ce943a766f36095d15c2b"
    sha256 cellar: :any_skip_relocation, sequoia:       "020d85386650026d6e25eb95b4d7a0296f089e7f46f0d20b90284636248513a8"
  end


  on_macos do
    on_arm do
      url "https://github.com/mhrsntrk/landline/releases/download/v0.6.0/landlined-aarch64-apple-darwin"
      sha256 "ddec44ee14156111d7b5ac80e9144bdaaa1a12511519d1ca249ce528e384e20c"
    end

    on_intel do
      url "https://github.com/mhrsntrk/landline/releases/download/v0.6.0/landlined-x86_64-apple-darwin"
      sha256 "09551615a4dac8c70ceed8405cd4ecbbe00bb407fe0b74a07d7a97f200af487e"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/mhrsntrk/landline/releases/download/v0.6.0/landlined-aarch64-unknown-linux-gnu"
      sha256 "1c5fbd8f26a1b9823694373815db7d665ce2fa47932a3116dc7c027d8826965d"
    end

    on_intel do
      url "https://github.com/mhrsntrk/landline/releases/download/v0.6.0/landlined-x86_64-unknown-linux-gnu"
      sha256 "4394af73defa2ce50000872908e864559ccd47a6c892e00f02a731eb5eaf9ff0"
    end
  end

  def install
    # Upstream ships one bare binary per platform (no archive), named after
    # its target triple. Install whichever one on_macos/on_arm/on_intel
    # resolved to as `landlined`.
    bin.install Dir["landlined-*"].first => "landlined"
  end

  # `caveats` is a method, not a DSL call. Written as `caveats <<~EOS`
  # Homebrew raises "undefined method 'caveats'" at install time, which
  # only shows up when someone actually installs the formula.
  def caveats
    <<~EOS
      Start the daemon, allow your tailnet login and turn on tailscale serve:

        landlined install

      Then get the address to type into the iOS app, or what to fix first:

        landlined doctor
    EOS
  end

  test do
    system "#{bin}/landlined", "--help"
  end
end
