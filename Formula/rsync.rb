class Rsync < Formula
  desc "Utility that provides fast incremental file transfer"
  homepage "https://rsync.samba.org/"
  url "https://github.com/RsyncProject/rsync/releases/download/v3.5.3/rsync-3.5.3.tar.gz"
  mirror "https://rsync.samba.org/ftp/rsync/rsync-3.5.3.tar.gz"
  sha256 "5e7bf581746e89bceb8f07ee0737e8e507ce8502a939354a24da1411c4dc8446"
  license "GPL-3.0-or-later"
  compatibility_version 1

  bottle do
    root_url "https://github.com/lurepheonix/homebrew-intel/releases/download/rsync-3.5.3"
    sha256 cellar: :any, sequoia: "20cfee04aadf943bb15a0f272a2086ca145f15ef86edac7d0fd2c68f484f3169"
  end

  depends_on "lurepheonix/intel/libidn2"
  depends_on "lurepheonix/intel/lz4"
  depends_on "lurepheonix/intel/openssl@4"
  depends_on "lurepheonix/intel/popt"
  depends_on "lurepheonix/intel/xxhash"
  depends_on "lurepheonix/intel/zstd"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    args = %W[
      --with-rsyncd-conf=#{etc}/rsyncd.conf
      --with-included-popt=no
      --with-included-zlib=no
      --with-rrsync=yes
      --enable-ipv6
    ]

    system "./configure", *args, *std_configure_args
    system "make"
    system "make", "install"
  end

  test do
    mkdir "a"
    mkdir "b"

    ["foo\n", "bar\n", "baz\n"].each.with_index(1) do |s, index|
      (testpath/"a/#{index}.txt").write s
    end

    system bin/"rsync", "-artv", testpath/"a/", testpath/"b/"

    (1..3).each do |i|
      assert_equal (testpath/"a/#{i}.txt").read, (testpath/"b/#{i}.txt").read
    end
  end
end
