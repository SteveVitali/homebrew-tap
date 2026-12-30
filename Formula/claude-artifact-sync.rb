# Homebrew formula for claude-artifact-sync.
# Install from the tap: brew install SteveVitali/tap/claude-artifact-sync
# url/sha256 are filled in for each tagged release; see RELEASING.md.
class ClaudeArtifactSync < Formula
  include Language::Python::Shebang

  desc "Private copy of your Claude artifacts in each of your Claude accounts"
  homepage "https://github.com/SteveVitali/claude-artifact-sync"
  url "https://github.com/SteveVitali/claude-artifact-sync/archive/refs/tags/v0.1.2.tar.gz"
  sha256 "21de4bd0950736464ef28e27276d6253f87d6ca76bf69a316ba038518a0ca61b"
  license "MIT"
  head "https://github.com/SteveVitali/claude-artifact-sync.git", branch: "main"

  depends_on "python@3.14"

  def install
    rewrite_shebang detected_python_shebang, "bin/claude-artifact-sync"
    bin.install "bin/claude-artifact-sync"
  end

  def caveats
    <<~EOS
      Choose the accounts that should share artifacts:
        claude-artifact-sync accounts
        claude-artifact-sync setup <account> <account>
      The Chrome extension that opens the right copy:
        https://github.com/SteveVitali/claude-artifact-sync#install
    EOS
  end

  test do
    assert_match "claude-artifact-sync #{version}", shell_output("#{bin}/claude-artifact-sync --version")
    ENV["HOME"] = testpath
    (testpath/".claude").mkpath
    (testpath/".claude.json").write '{"oauthAccount":{"organizationUuid":"a","emailAddress":"a@example.com"}}'
    (testpath/".claude-acme").mkpath
    (testpath/".claude-acme/.claude.json").write '{"oauthAccount":{"organizationUuid":"b","emailAddress":"b@example.com"}}'
    system bin/"claude-artifact-sync", "setup", "default", "acme"
    assert_path_exists testpath/".claude/skills/claude-artifact-sync/SKILL.md"
  end
end
