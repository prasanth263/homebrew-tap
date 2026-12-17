class Oha < Formula
  desc "Read selected text aloud and dictate by voice, fully on-device"
  homepage "https://github.com/prasanth263/oha"
  url "https://github.com/prasanth263/oha/archive/refs/tags/v0.3.1.tar.gz"
  sha256 "e36923154581672200ba987e5b2ec0253a35ce5631fc1c3b1eb802de3658519d"
  license "MIT"
  head "https://github.com/prasanth263/oha.git", branch: "main"

  depends_on arch: :arm64
  depends_on macos: :sequoia

  # Rewriting the bundled framework's install name would break the app's signature.
  preserve_rpath

  def install
    # SwiftPM's own sandbox cannot nest inside Homebrew's build sandbox.
    ENV["SWIFT_BUILD_FLAGS"] = "--disable-sandbox"
    # Homebrew offers the Command Line Tools SDK even when Xcode's compiler is active; the two must match.
    if MacOS.active_developer_dir != MacOS::CLT::PKG_PATH && (sdk = MacOS::Xcode.sdk_path)
      ENV["SDKROOT"] = sdk
    end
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

      Spoken summaries are optional and off by default. Turning them on
      downloads another 2.5 GB model.

      Oha is built on your Mac and signed locally, so macOS asks for
      Accessibility access again after each upgrade.
    EOS
  end

  test do
    assert_path_exists prefix/"Oha.app/Contents/MacOS/Oha"
    assert_match "local.oha.readaloud", (prefix/"Oha.app/Contents/Info.plist").read
    system "codesign", "--verify", "--deep", "--strict", prefix/"Oha.app"
    # Exits at once when the app is not running; fails if a bundled framework cannot load.
    system prefix/"Oha.app/Contents/MacOS/Oha", "--announce", "test"
  end
end
