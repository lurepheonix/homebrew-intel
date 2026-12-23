class Starship < Formula
  desc "Cross-shell prompt for astronauts"
  homepage "https://starship.rs/"
  url "https://github.com/starship/starship/archive/refs/tags/v1.28.1.tar.gz"
  sha256 "5594f98715739cd399f5ffccedafe1ae3b159985d8bcd6cbc73ccf7e1b2c2c34"
  license "ISC"
  head "https://github.com/starship/starship.git", branch: "main"

  bottle do
    root_url "https://github.com/lurepheonix/homebrew-intel/releases/download/starship-1.28.1"
    sha256 cellar: :any_skip_relocation, sequoia: "bc0b0d5fe155dd8514d741ccfb336a6cd64f7904e045a294112b3ab219856f9d"
  end

  depends_on "lurepheonix/intel/cmake" => :build
  depends_on "lurepheonix/intel/pkgconf" => :build
  # brew-bottle-farm: external rustup 1.100.1 (build-deps.conf). Requires $CARGO_HOME on PATH.
  # depends_on "rust" => :build  # disabled — see patches/README.md
  env :std  # passthrough env so toolchain cargo is visible (superenv would scrub PATH)

  on_linux do
    depends_on "dbus"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"starship", "completions")
  end

  test do
    ENV["STARSHIP_CONFIG"] = ""
    assert_equal "[1;32m❯[0m ", shell_output("#{bin}/starship module character")
  end
end
