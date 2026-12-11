class Phraze < Formula
  desc "Generate random passphrases"
  homepage "https://sts10.github.io/2023/10/24/phraze-passphrase-generator.html"
  license "MPL-2.0"

  on_macos do
    on_arm do
      url "https://github.com/sts10/phraze/releases/download/v0.3.28/phraze-aarch64-apple-darwin.tar.xz"
      sha256 "2e3649c51a9f4590f13cf62b07fd187ef8a79122ac0838fd08cc21fc56bba542"
    end
    on_intel do
      url "https://github.com/sts10/phraze/releases/download/v0.3.28/phraze-x86_64-apple-darwin.tar.xz"
      sha256 "ede4536e4c1ae957a209ac93a3f9acb3a232507e01a28b332bf420a3d4373896"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sts10/phraze/releases/download/v0.3.28/phraze-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "986a42a9bb97670a4280c7cfcc1ed95a5ded4f90cbaf9b7c7863f03576d0ee86"
    end
    on_intel do
      url "https://github.com/sts10/phraze/releases/download/v0.3.28/phraze-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "0f8af4935d5d0e4721c0cc795d337464bc056e6bd2e11bd864fc26ce8668ff35"
    end
  end

  def install
    bin.install Dir["*/phraze"].first
  end

  test do
    # Check that binary exists and is executable
    assert_path_exists bin/"phraze"
    assert_predicate bin/"phraze", :executable?, "phraze binary should be executable"

    # Check version
    assert_equal "phraze #{version}", shell_output("#{bin}/phraze --version").strip

    # Check verbose generation returns expected entropy, printing output for reference
    result=shell_output("#{bin}/phraze --verbose --list l --words 5 2>&1")
    ohai result.to_s
    assert_match(/70.51 bits of entropy/, result)
    assert_match(/5 words/, result)
  end
end
