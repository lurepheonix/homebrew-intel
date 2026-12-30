class Fontconfig < Formula
  desc "XML-based font configuration API for X Windows"
  # Use the release tarball, as the checksum of the auto-generated archive is not stable
  # ref: https://gitlab.freedesktop.org/freedesktop/freedesktop/-/work_items/4985
  homepage "https://wiki.freedesktop.org/Software/fontconfig/"
  url "https://gitlab.freedesktop.org/api/v4/projects/890/packages/generic/fontconfig/2.19.0/fontconfig-2.19.0.tar.xz"
  sha256 "726aa8ef573c08ae3a721ed537dea45070bd23f531b369a5b65034f4e3553227"
  license all_of: [
    "HPND-sell-variant",
    "Unicode-3.0",        # fc-case/CaseFolding.txt
    "MIT-Modern-Variant", # src/fcatomic.h, src/fcmutex.h
    "MIT",                # src/fcfoundry.h
    :public_domain,       # src/fcmd5.h, src/ftglue.[ch]
  ]
  compatibility_version 1
  head "https://gitlab.freedesktop.org/fontconfig/fontconfig.git", branch: "main"

  livecheck do
    url :head
    regex(/v?(\d+\.\d+\.(?:\d|[0-8]\d+))/i)
  end

  bottle do
    root_url "https://github.com/lurepheonix/homebrew-intel/releases/download/fontconfig-2.19.0"
    sha256 sequoia: "4039bc84652132d71413ad55720c1af25bebe1e17a0e3fda5efac8de63874f56"
  end

  depends_on "lurepheonix/intel/gettext" => :build
  # brew-bottle-farm: qualify intra-queue dep to the farm-bottled copy
  # (single-sourced per install; see patches/README.md).
  # depends_on "meson" => :build  # disabled — see patches/README.md
  depends_on "lurepheonix/intel/meson" => :build
  env :std  # passthrough env so farm bottled tools resolve their toolchain interpreter (superenv would scrub uv from PATH)
  depends_on "lurepheonix/intel/ninja" => :build
  depends_on "lurepheonix/intel/pkgconf" => :build
  # brew-bottle-farm: build .py codegen scripts need a working python3 on
  # PATH (bare python3 hits the asdf shim, which refuses without a slot
  # version); use the farm shim-keg (no upstream python dep).
  depends_on "lurepheonix/intel/python@3.15" => :build
  depends_on "lurepheonix/intel/freetype"

  uses_from_macos "gperf" => :build
  uses_from_macos "python" => :build
  uses_from_macos "expat"

  on_macos do
    depends_on "lurepheonix/intel/gettext"
  end

  deny_network_access!

  def install
    args = %W[
      --default-library=both
      --localstatedir=#{var}
      --sysconfdir=#{etc}
      -Ddoc=disabled
      -Dtests=disabled
      -Dtools=enabled
      -Dcache-build=disabled
      -Dadditional-fonts-dirs=no
    ]

    # Cannot use default dirs on macOS due to fc-cache recursing unnecessary directories
    # Issue ref: https://gitlab.freedesktop.org/fontconfig/fontconfig/-/work_items/547
    if OS.mac?
      font_dirs = %w[
        /System/Library/Fonts
        /Library/Fonts
        ~/Library/Fonts
      ]
      font_dirs << Dir["/System/Library/Assets{,V2}/com_apple_MobileAsset_Font*"].max

      args << "-Ddefault-fonts-dirs=#{font_dirs}"
    end

    system "meson", "setup", "build", *args, *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  post_install_steps do
    # Clear the caches instead of using `--force`, which adds a two second sleep
    remove "cache/fontconfig/*.cache-*", base: :var
    run "fc-cache", args: ["--verbose"], base: :bin
  end

  test do
    system bin/"fc-list"
  end
end
