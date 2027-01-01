class Lien < Formula
  desc "Local gateway from OpenAI and Anthropic APIs to ACP coding agents"
  homepage "https://github.com/nmasella/homebrew-lien"
  url "https://github.com/nmasella/homebrew-lien/releases/download/v0.1.0-alpha.1/lien-0.1.0-alpha.1-macos-universal.tar.gz"
  version "0.1.0-alpha.1"
  sha256 "80c4d7e4eb6416d64cf34294fb00b2f8e68375ff6b5e7885dbc4b1754fd53e88"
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
