class Oha < Formula
  desc "Read selected text aloud and dictate by voice, fully on-device"
  homepage "https://github.com/prasanth263/oha"
  url "https://github.com/prasanth263/oha/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "47a466f561aa29f69b5989dbd1996b129428a7f976c155f085fb9de3e0980597"
  license "MIT"
  head "https://github.com/prasanth263/oha.git", branch: "main"

  depends_on xcode: ["16.0", :build]
  depends_on arch: :arm64
  depends_on macos: :sequoia

  def install
    # SwiftPM's own sandbox cannot nest inside Homebrew's build sandbox.
    ENV["SWIFT_BUILD_FLAGS"] = "--disable-sandbox"
    system "./build.sh"
    prefix.install "Oha.app"
    (bin/"oha").write <<~SH
      #!/bin/bash
      exec open "#{opt_prefix}/Oha.app" "$@"
    SH
  end

  def caveats
    <<~EOS
      Start Oha with:
        oha

      A setup window opens on first launch. It asks for Accessibility
      and Microphone access, downloads the voice and speech models once
      (about 1.2 GB), and lets you choose your shortcut keys.

      Oha is built on your Mac and signed locally, so macOS asks for
      Accessibility access again after each upgrade.
    EOS
  end

  test do
    assert_path_exists prefix/"Oha.app/Contents/MacOS/Oha"
    assert_match "local.oha.readaloud", (prefix/"Oha.app/Contents/Info.plist").read
  end
end
