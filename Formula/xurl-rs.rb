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
      url "https://github.com/brettdavies/xurl-rs/releases/download/v4.9.1/xurl-rs-aarch64-apple-darwin.tar.gz"
      sha256 "0a4b788e5331b95f6b24b0d31d1406ef2056b2cebe04a6b151853692be34d17b"
    end
    on_intel do
      url "https://github.com/brettdavies/xurl-rs/releases/download/v4.9.1/xurl-rs-x86_64-apple-darwin.tar.gz"
      sha256 "f387c3e81873fd1c9026afe042aa87aebb847dad0b2269ba8f73014f42bd15e6"
    end
  end

  # Static musl builds: they run against any glibc and link nothing from
  # Homebrew.
  on_linux do
    on_arm do
      url "https://github.com/brettdavies/xurl-rs/releases/download/v4.9.1/xurl-rs-aarch64-unknown-linux-musl.tar.gz"
      sha256 "788e13af2f6ae004f88e4f523291f7e093ef2ef169a204cd052b58f3ca657abc"
    end
    on_intel do
      url "https://github.com/brettdavies/xurl-rs/releases/download/v4.9.1/xurl-rs-x86_64-unknown-linux-musl.tar.gz"
      sha256 "ca0b2713562d82587630e0f5cfc86c17e419ffea373a065ded8602b4e6808370"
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
