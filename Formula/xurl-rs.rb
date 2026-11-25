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
      url "https://github.com/brettdavies/xurl-rs/releases/download/v4.9.0/xurl-rs-aarch64-apple-darwin.tar.gz"
      sha256 "899193c302adf567caad119bcdc5ff763f9a057fed92427f2330bd907fd22aed"
    end
    on_intel do
      url "https://github.com/brettdavies/xurl-rs/releases/download/v4.9.0/xurl-rs-x86_64-apple-darwin.tar.gz"
      sha256 "02af3679c8ffba4ee5393a168c5250de680f0b1e5b47ce83d4c62711ba010e20"
    end
  end

  # Static musl builds: they run against any glibc and link nothing from
  # Homebrew.
  on_linux do
    on_arm do
      url "https://github.com/brettdavies/xurl-rs/releases/download/v4.9.0/xurl-rs-aarch64-unknown-linux-musl.tar.gz"
      sha256 "11b2b9640fcb661ab9ceb43c9a01bc8599184cef833d88d8b9a7e5095f998072"
    end
    on_intel do
      url "https://github.com/brettdavies/xurl-rs/releases/download/v4.9.0/xurl-rs-x86_64-unknown-linux-musl.tar.gz"
      sha256 "5b865464511fcde9ea3021ad0f0dfcff369b86da97a957995da420116142fb52"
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
