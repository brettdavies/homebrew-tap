# Canonical version: 2026.11.03 (rust)
#
# The four archive names are what `update-formula.yml` reads to detect this
# form, download, verify, and re-pin on each release. Keep the `url` line
# directly above its `sha256` line.
#
# macOS 15 is the oldest macOS the tap supports, so `on_macos` opens by
# declaring it, in the formula form `:sequoia`. At the top level the same line
# would refuse every Linux install.
class Agentnative < Formula
  desc "Linter that checks CLI tools for agent-readiness principles"
  homepage "https://anc.dev"
  license any_of: ["MIT", "Apache-2.0"]

  head do
    url "https://github.com/brettdavies/agentnative-cli.git", branch: "main"

    depends_on "rust" => :build
  end

  on_macos do
    depends_on macos: :sequoia
    on_arm do
      url "https://github.com/brettdavies/agentnative-cli/releases/download/v0.9.4/agentnative-aarch64-apple-darwin.tar.gz"
      sha256 "2e4b45e90b33dbf03ddf7a52049ff0fd5dad5ef5164be1c9b7400a9bfe2c3a83"
    end
    on_intel do
      url "https://github.com/brettdavies/agentnative-cli/releases/download/v0.9.4/agentnative-x86_64-apple-darwin.tar.gz"
      sha256 "525cfebd7e350f1c446594d43b05c2ee3b76d420040561c2be8fb9376198bde2"
    end
  end

  # Static musl builds: they run against any glibc and link nothing from
  # Homebrew.
  on_linux do
    on_arm do
      url "https://github.com/brettdavies/agentnative-cli/releases/download/v0.9.4/agentnative-aarch64-unknown-linux-musl.tar.gz"
      sha256 "c7e6d8c7fd0b15a914f8480f5737aeda3d1b936dba751e778955c3caa57ef28b"
    end
    on_intel do
      url "https://github.com/brettdavies/agentnative-cli/releases/download/v0.9.4/agentnative-x86_64-unknown-linux-musl.tar.gz"
      sha256 "cc60aee439d4b87310a4b55b486fbd21140297db3cd43833a147a2abe2cba5c2"
    end
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args
    else
      bin.install "anc"
    end
    generate_completions_from_executable(bin/"anc", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/anc --version")
    assert_match "anc", shell_output("#{bin}/anc audit --help")
  end
end
