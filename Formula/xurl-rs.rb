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
      url "https://github.com/brettdavies/xurl-rs/releases/download/v4.10.0/xurl-rs-aarch64-apple-darwin.tar.gz"
      sha256 "edc2d2ec73154092cb4589186b0dfdf8699ebef6c3dbf591d7553372649a8955"
    end
    on_intel do
      url "https://github.com/brettdavies/xurl-rs/releases/download/v4.10.0/xurl-rs-x86_64-apple-darwin.tar.gz"
      sha256 "8f9e86378cec88a99b42e5a3f1f864e4886b54eacafd1114fe31929f3be35c66"
    end
  end

  # Static musl builds: they run against any glibc and link nothing from
  # Homebrew.
  on_linux do
    on_arm do
      url "https://github.com/brettdavies/xurl-rs/releases/download/v4.10.0/xurl-rs-aarch64-unknown-linux-musl.tar.gz"
      sha256 "5f4fa6a8a6b54ee35f7c44cd68e37a046687974c236ae9d054a0b4a29e719816"
    end
    on_intel do
      url "https://github.com/brettdavies/xurl-rs/releases/download/v4.10.0/xurl-rs-x86_64-unknown-linux-musl.tar.gz"
      sha256 "49b38df3cac98fe834887c1ac471cca3fe2be68d25fc3e968283a1eb4bf7b83c"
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
