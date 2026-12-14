class Oha < Formula
  desc "Select text on your Mac, tap right Command, hear it read aloud"
  homepage "https://github.com/prasanth263/oha"
  url "https://github.com/prasanth263/oha/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "aca238885746fe8b1120c0b2fd849baa40f9fc387bcd5439c3d1e894027e841c"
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

      On first launch, allow Oha under
        System Settings > Privacy & Security > Accessibility
      It then downloads the Kokoro voice model once (about 770 MB).

      Oha is built on your Mac and signed locally, so macOS asks for
      Accessibility access again after each upgrade.
    EOS
  end

  test do
    assert_path_exists prefix/"Oha.app/Contents/MacOS/Oha"
    assert_match "local.oha.readaloud", (prefix/"Oha.app/Contents/Info.plist").read
  end
end
