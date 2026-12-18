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
      url "https://github.com/brettdavies/xurl-rs/releases/download/v4.12.0/xurl-rs-aarch64-apple-darwin.tar.gz"
      sha256 "2add4885f986711a45f624049ccc4f377a0d90ddd85ec42b39b121f08959fcac"
    end
    on_intel do
      url "https://github.com/brettdavies/xurl-rs/releases/download/v4.12.0/xurl-rs-x86_64-apple-darwin.tar.gz"
      sha256 "71afe70973193536395e0ab8d3dc6f9145500319947cba99096c27c895d243cb"
    end
  end

  # Static musl builds: they run against any glibc and link nothing from
  # Homebrew.
  on_linux do
    on_arm do
      url "https://github.com/brettdavies/xurl-rs/releases/download/v4.12.0/xurl-rs-aarch64-unknown-linux-musl.tar.gz"
      sha256 "679f8170b3f9ba77dc3ce8226abf2f47524b228828792cfb15b666767359a083"
    end
    on_intel do
      url "https://github.com/brettdavies/xurl-rs/releases/download/v4.12.0/xurl-rs-x86_64-unknown-linux-musl.tar.gz"
      sha256 "dcb4b192f0b17fc8b896512428aa450c5be835bb87d26e5d413a74b33f7e2ec5"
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
