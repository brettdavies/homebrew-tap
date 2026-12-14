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
      url "https://github.com/brettdavies/agentnative-cli/releases/download/v0.9.1/agentnative-aarch64-apple-darwin.tar.gz"
      sha256 "b99c3db8bfef72e98abeb859112e4e4be5e94de3eaf58371fd5256dbd758b8ae"
    end
    on_intel do
      url "https://github.com/brettdavies/agentnative-cli/releases/download/v0.9.1/agentnative-x86_64-apple-darwin.tar.gz"
      sha256 "bce79e7ebb6a5dde162e21ff1dbd158527be147a53c96830aa840ee3e0af3e16"
    end
  end

  # Static musl builds: they run against any glibc and link nothing from
  # Homebrew.
  on_linux do
    on_arm do
      url "https://github.com/brettdavies/agentnative-cli/releases/download/v0.9.1/agentnative-aarch64-unknown-linux-musl.tar.gz"
      sha256 "8bffad83948d1a6f0d77e33a3c4bdafbf040a38df5b289ca981115fee7d0cf70"
    end
    on_intel do
      url "https://github.com/brettdavies/agentnative-cli/releases/download/v0.9.1/agentnative-x86_64-unknown-linux-musl.tar.gz"
      sha256 "35a2bf011416cbc081775931e6200a7412414b3f550c1a9cbb1b5a12676fa8ef"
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
