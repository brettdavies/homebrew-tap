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
      url "https://github.com/brettdavies/agentnative-cli/releases/download/v0.9.0/agentnative-aarch64-apple-darwin.tar.gz"
      sha256 "93be3947e0be803c57e7b7a243d497d238dfe8584560619dc6e23aa580a698f5"
    end
    on_intel do
      url "https://github.com/brettdavies/agentnative-cli/releases/download/v0.9.0/agentnative-x86_64-apple-darwin.tar.gz"
      sha256 "3aa924157b89fec844e2b34a5bbee6a5bb203d46d866b0a8b4f9ca145668c379"
    end
  end

  # Static musl builds: they run against any glibc and link nothing from
  # Homebrew.
  on_linux do
    on_arm do
      url "https://github.com/brettdavies/agentnative-cli/releases/download/v0.9.0/agentnative-aarch64-unknown-linux-musl.tar.gz"
      sha256 "9dbc347e3154dbe41f1dabf7f19e23b1ba1ab492dcf9d390008aa7a1b26858ba"
    end
    on_intel do
      url "https://github.com/brettdavies/agentnative-cli/releases/download/v0.9.0/agentnative-x86_64-unknown-linux-musl.tar.gz"
      sha256 "a3a0d127473ead727eeec5a36f75a71c9893f52db9d084c8e549a9bc51024952"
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
