class Phraze < Formula
  desc "Generate random passphrases"
  homepage "https://sts10.github.io/2023/10/24/phraze-passphrase-generator.html"
  version "0.3.23" # used in test and must be updated per release
  url "https://github.com/sts10/phraze/archive/refs/tags/v#{version}.tar.gz"
  sha256 "57e4f686a3fdd914642d2794aaa73cc43782268cb6159c617573ddce8aac4994"
  license "MPL-2.0"

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # Check that binary exists and is executable
    assert_path_exists bin/"phrase"
    assert_predicate bin/"phraze", :executable?, "phraze binary should be executable"

    # Check version
    assert_equal "phraze #{version}", shell_output("#{bin}/phraze --version").strip

    # Check verbose generation returns expected entropy, printing output for reference
    result=shell_output("#{bin}/phraze --verbose --list l --words 5 2>&1")
    ohai result.to_s
    assert_match /70.51 bits of entropy/, result
    assert_match /5 words/, result
  end
end
