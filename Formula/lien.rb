class Lien < Formula
  desc "Local gateway from OpenAI and Anthropic APIs to ACP coding agents"
  homepage "https://github.com/nmasella/Lien-AI"
  url "https://github.com/nmasella/Lien-AI/releases/download/v0.1.0-alpha.2/lien-0.1.0-alpha.2-macos-universal.tar.gz"
  version "0.1.0-alpha.2"
  sha256 "78c9e671c2a83f2d2ddbc1c236138ed39a0867b761f72d208626c31b64e706d5"
  license "MIT"

  depends_on :macos

  def install
    bin.install "lien"
    doc.install "LICENSE", "THIRD_PARTY_NOTICES.md"
  end

  test do
    assert_equal "lien #{version}", shell_output("#{bin}/lien --version").strip
    ENV["LIEN_CONFIG_DIR"] = testpath.to_s
    (testpath/"lien.toml").write "# empty test configuration\n"
    assert_match "configuration valid", shell_output("#{bin}/lien config validate")
  end
end
