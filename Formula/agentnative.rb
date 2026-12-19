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
      url "https://github.com/brettdavies/agentnative-cli/releases/download/v0.9.3/agentnative-aarch64-apple-darwin.tar.gz"
      sha256 "29f12d4149540ad323089097a1b51cbff584c030b10d7f73ba6ac73c5c6379f4"
    end
    on_intel do
      url "https://github.com/brettdavies/agentnative-cli/releases/download/v0.9.3/agentnative-x86_64-apple-darwin.tar.gz"
      sha256 "14c7a25bab82202ec9c78552a561148adbe5c28121a5baf52c2c31b7efacb8cd"
    end
  end

  # Static musl builds: they run against any glibc and link nothing from
  # Homebrew.
  on_linux do
    on_arm do
      url "https://github.com/brettdavies/agentnative-cli/releases/download/v0.9.3/agentnative-aarch64-unknown-linux-musl.tar.gz"
      sha256 "3903a453b0147370678e130626654ac77a6f5b823e26917a6dfcd5a232301dea"
    end
    on_intel do
      url "https://github.com/brettdavies/agentnative-cli/releases/download/v0.9.3/agentnative-x86_64-unknown-linux-musl.tar.gz"
      sha256 "5823b61b10ce6fc047975957d14ac3f52c493d2ac67e974873d61b8eda0827e2"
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
