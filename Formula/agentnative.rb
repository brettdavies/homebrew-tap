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
      url "https://github.com/brettdavies/agentnative-cli/releases/download/v0.9.2/agentnative-aarch64-apple-darwin.tar.gz"
      sha256 "e9cc9695172a12710cd74a1080a0ed103ef10a8865dbafce3e347093d752ba4c"
    end
    on_intel do
      url "https://github.com/brettdavies/agentnative-cli/releases/download/v0.9.2/agentnative-x86_64-apple-darwin.tar.gz"
      sha256 "fe60af24286016f863d0b5fa3728075e56acd87fcfce5cd3adeaf132f253dcaf"
    end
  end

  # Static musl builds: they run against any glibc and link nothing from
  # Homebrew.
  on_linux do
    on_arm do
      url "https://github.com/brettdavies/agentnative-cli/releases/download/v0.9.2/agentnative-aarch64-unknown-linux-musl.tar.gz"
      sha256 "e9eb60086bc17ca96271591663e8d4f3c6fd017cdcacec4d9237be1ce30f5f8c"
    end
    on_intel do
      url "https://github.com/brettdavies/agentnative-cli/releases/download/v0.9.2/agentnative-x86_64-unknown-linux-musl.tar.gz"
      sha256 "ed6f5dfe7197aec3a7555b3ca847ff2dbb6453ce09025ce3a212e08f87301982"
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
