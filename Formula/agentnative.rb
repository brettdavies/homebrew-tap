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
      url "https://github.com/brettdavies/agentnative-cli/releases/download/v0.8.0/agentnative-aarch64-apple-darwin.tar.gz"
      sha256 "07e3a6ddbd669b914ba192cec661a8b7fbb05c1924550ad3acfa51c849746eb3"
    end
    on_intel do
      url "https://github.com/brettdavies/agentnative-cli/releases/download/v0.8.0/agentnative-x86_64-apple-darwin.tar.gz"
      sha256 "d6bd8b05b1f5182ab98782f0d26c09968f56847d23e42d0196316462822cec2a"
    end
  end

  # Static musl builds: they run against any glibc and link nothing from
  # Homebrew.
  on_linux do
    on_arm do
      url "https://github.com/brettdavies/agentnative-cli/releases/download/v0.8.0/agentnative-aarch64-unknown-linux-musl.tar.gz"
      sha256 "d2001925ab0ce556c81ebcb1acb06fcc5fb8c0bfbd4353b3fa90cbd9294bdcef"
    end
    on_intel do
      url "https://github.com/brettdavies/agentnative-cli/releases/download/v0.8.0/agentnative-x86_64-unknown-linux-musl.tar.gz"
      sha256 "267abc2de2d6ed64a515f9c66e320b36b666b0527da5ef9e523ffc6d0bd963c8"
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
