# Canonical version: 2026.11.03 (rust)
#
# The four archive names are what `update-formula.yml` reads to detect this
# form, download, verify, and re-pin on each release. Keep the `url` line
# directly above its `sha256` line.
#
# macOS 15 is the oldest macOS the tap supports, so `on_macos` opens by
# declaring it, in the formula form `:sequoia`. At the top level the same line
# would refuse every Linux install.
class XurlRs < Formula
  desc "Fast, ergonomic CLI for the X (Twitter) API — the Rust port of xurl"
  homepage "https://github.com/brettdavies/xurl-rs"
  license any_of: ["MIT", "Apache-2.0"]

  head do
    url "https://github.com/brettdavies/xurl-rs.git", branch: "main"

    depends_on "rust" => :build
  end

  on_macos do
    depends_on macos: :sequoia
    on_arm do
      url "https://github.com/brettdavies/xurl-rs/releases/download/v4.9.2/xurl-rs-aarch64-apple-darwin.tar.gz"
      sha256 "38359fc43093c4c74db33e8eaee9a4c18659b1290870a7d186d283f91e4fa8bd"
    end
    on_intel do
      url "https://github.com/brettdavies/xurl-rs/releases/download/v4.9.2/xurl-rs-x86_64-apple-darwin.tar.gz"
      sha256 "907e5fa1539eddfec922b3a89e83783a65dfbfbed0a125cab4f6dcf18446110b"
    end
  end

  # Static musl builds: they run against any glibc and link nothing from
  # Homebrew.
  on_linux do
    on_arm do
      url "https://github.com/brettdavies/xurl-rs/releases/download/v4.9.2/xurl-rs-aarch64-unknown-linux-musl.tar.gz"
      sha256 "a82034e1bccae9727e2116df44f69c28fa6d9ddda8754449a2e57c2c0755fc0b"
    end
    on_intel do
      url "https://github.com/brettdavies/xurl-rs/releases/download/v4.9.2/xurl-rs-x86_64-unknown-linux-musl.tar.gz"
      sha256 "e17dc2adcf8bed10b08a85102a12edcb8dd63c1ecedb1b0de4c419d77c3d42d2"
    end
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args(path: "crates/xurl-cli")
    else
      bin.install "xr"
    end
    bin.install_symlink bin/"xr" => "xurl-rs"
    generate_completions_from_executable(bin/"xr", "completions")
  end

  def caveats
    <<~EOS
      The command is `xr`. `xurl-rs` is linked as an alias so the formula
      name also runs; the documentation and shell completions use `xr`.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/xr --version")
    assert_match version.to_s, shell_output("#{bin}/xurl-rs --version")
  end
end
