class Phraze < Formula
  desc "Generate random passphrases"
  homepage "https://sts10.github.io/2023/10/24/phraze-passphrase-generator.html"
  url "https://github.com/sts10/phraze/archive/refs/tags/v0.3.23.tar.gz"
  sha256 "57e4f686a3fdd914642d2794aaa73cc43782268cb6159c617573ddce8aac4994"
  license "MPL-2.0"
  version "0.3.23"  # used in test and must be updated per release

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do

    # Check that binary exists and is executable

    assert_predicate bin/"phraze", :exist?, "phraze binary should exist"
    assert_predicate bin/"phraze", :executable?, "phraze binary should be executable"

    # Check version

    assert_equal "phraze #{version}", shell_output("#{bin}/phraze --version", 0).strip

    # Check verbose generation returns expected entropy, printing output for reference

    result=shell_output("#{bin}/phraze --verbose --list l --words 5 2>&1", 0)
    ohai "#{result}"
    assert_match /70.51 bits of entropy/, result
    assert_match /5 words/, result

  end
end
