class FastFloat < Formula
  desc "Fast and exact implementation of the C++ from_chars functions for number types"
  homepage "https://fastfloat.github.io/fast_float/"
  url "https://github.com/fastfloat/fast_float/archive/refs/tags/v9.0.0.tar.gz"
  sha256 "cfba46a91942ccf9261a442f3e07b7b3e08f59cf50cbcaeff2c442732f2441d7"
  license "Apache-2.0"
  compatibility_version 2
  head "https://github.com/fastfloat/fast_float.git", branch: "main"

  bottle do
    root_url "https://github.com/lurepheonix/homebrew-intel/releases/download/fast_float-9.0.0"
    sha256 cellar: :any_skip_relocation, sequoia: "94ae8843290927b131ca2a4e53ecf849a4303d5fc57145fb998ed84b8b9a9174"
  end

  depends_on "lurepheonix/intel/cmake" => :build

  conflicts_with "thors-anvil", because: "thors-anvil ships its own copy of fast_float"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test-fast-float.cc").write <<~CPP
      #include "fast_float/fast_float.h"
      #include <iostream>

      int main() {
          const std::string input =  "3.1416 xyz ";
          double result;
          auto answer = fast_float::from_chars(input.data(), input.data()+input.size(), result);
          if(answer.ec != std::errc()) { std::cerr << "parsing failure\\n"; return EXIT_FAILURE; }
          std::cout << "parsed the number " << result << std::endl;
          return EXIT_SUCCESS;
      }
    CPP

    ENV.append_to_cflags "-I#{include}"

    system "make", "test-fast-float"
    output = shell_output("./test-fast-float")

    assert_match "parsed the number", output
    refute_match "parsing failure", output
  end
end
