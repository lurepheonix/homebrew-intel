class Pandoc < Formula
  desc "Swiss-army knife of markup format conversion"
  homepage "https://pandoc.org/"
  url "https://github.com/jgm/pandoc/archive/refs/tags/3.15.tar.gz"
  sha256 "c41e209961b9efa4323996253178e2f649920c780539de7f4625db49c31cbb50"
  license "GPL-2.0-or-later"
  compatibility_version 11
  head "https://github.com/jgm/pandoc.git", branch: "main"

  bottle do
    root_url "https://github.com/lurepheonix/homebrew-intel/releases/download/pandoc-3.15"
    sha256 cellar: :any_skip_relocation, sequoia: "3f0225e63ca9053604a1b6e675153ac40ac0b8000cb50092bfe10b015491f1e7"
  end

  # brew-bottle-farm: external cabal-install 3.18.2.0 (build-deps.conf). Requires toolchain cabal on PATH.
  # depends_on "cabal-install" => :build  # disabled — see patches/README.md
  # brew-bottle-farm: external ghc 9.14.2 (build-deps.conf). Requires toolchain ghc on PATH.
  # depends_on "ghc" => :build  # disabled — see patches/README.md
  env :std  # passthrough env so toolchain ghc/cabal are visible (superenv would scrub PATH)
  depends_on "lurepheonix/intel/gmp"

  uses_from_macos "unzip" => :build # for cabal install
  uses_from_macos "libffi"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    # Disable bundled zlib
    inreplace "cabal.project", "flags: +bundled-c-zlib", "flags: -bundled-c-zlib"

    system "cabal", "v2-configure", "--constraint=pandoc +http"
    system "cabal", "v2-update"
    system "cabal", "v2-install", "--only-download", *std_cabal_v2_args, "pandoc-cli"
  end

  def install
    system "cabal", "v2-install", *std_cabal_v2_args, "pandoc-cli"
    generate_completions_from_executable(bin/"pandoc", "--bash-completion",
                                         shells: [:bash], shell_parameter_format: :none)
    man1.install "pandoc-cli/man/pandoc.1"
  end

  test do
    input_markdown = <<~MARKDOWN
      # Homebrew

      A package manager for humans. Cats should take a look at Tigerbrew.
    MARKDOWN
    expected_html = <<~HTML
      <h1 id="homebrew">Homebrew</h1>
      <p>A package manager for humans. Cats should take a look at
      Tigerbrew.</p>
    HTML
    assert_equal expected_html, pipe_output("#{bin}/pandoc -f markdown -t html5", input_markdown, 0)
  end
end
