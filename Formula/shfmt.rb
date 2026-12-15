class Shfmt < Formula
  desc "Autoformat shell script source code"
  homepage "https://github.com/mvdan/sh"
  url "https://github.com/mvdan/sh/archive/refs/tags/v3.15.0.tar.gz"
  sha256 "ca93e26f8270722b2185245238e32a83a605334f51f3f76384d7e3cb19410f35"
  license "BSD-3-Clause"
  compatibility_version 1
  head "https://github.com/mvdan/sh.git", branch: "master"

  bottle do
    root_url "https://github.com/lurepheonix/homebrew-intel/releases/download/shfmt-3.15.0"
    sha256 cellar: :any_skip_relocation, sequoia: "842320aa46e4196e5fc228a6a2716984771f66f83be20554e4bc8d0c61eb4a9a"
  end

  # brew-bottle-farm: external go 1.27.4 (build-deps.conf). Requires toolchain go on PATH.
  # depends_on "go" => :build  # disabled — see patches/README.md
  env :std  # passthrough env so toolchain go is visible (superenv would scrub PATH)
  depends_on "lurepheonix/intel/scdoc" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    inreplace "cmd/shfmt/main.go", "version = mod.Version", "version = \"#{version}\""
    system "go", "build", *std_go_args(ldflags: "-extldflags=-static"), "./cmd/shfmt"
    man1.mkpath
    system "scdoc < ./cmd/shfmt/shfmt.1.scd > #{man1}/shfmt.1"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/shfmt --version")

    (testpath/"test").write "\t\techo foo"
    system bin/"shfmt", testpath/"test"
  end
end
