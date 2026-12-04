class Delux < Formula
  desc "Find existing tmux sessions across your computers and attach to them over SSH"
  homepage "https://github.com/delux-sh/delux"
  license "GPL-3.0-or-later"
  depends_on "tmux"

  on_macos do
    on_arm do
      url "https://github.com/delux-sh/delux/releases/download/v0.4.2/delux-0.4.2-aarch64-apple-darwin.tar.gz"
      sha256 "2509cba9703542a31faf9172fccb044bd23c9cb99d1b2fd7f74df25a151e5041"
    end
    on_intel do
      url "https://github.com/delux-sh/delux/releases/download/v0.4.2/delux-0.4.2-x86_64-apple-darwin.tar.gz"
      sha256 "25157a91c4c1ded7116894b2193c441c55c71ab29eac1b2ffc6f5d85b20ac232"
    end
  end

  on_linux do
    depends_on "openssh"

    on_arm do
      url "https://github.com/delux-sh/delux/releases/download/v0.4.2/delux-0.4.2-aarch64-unknown-linux-musl.tar.gz"
      sha256 "654ee9cdd0ee15c9a1a72866c35a856f24b3ebf4631422d4d8662b274ef88a63"
    end
    on_intel do
      url "https://github.com/delux-sh/delux/releases/download/v0.4.2/delux-0.4.2-x86_64-unknown-linux-musl.tar.gz"
      sha256 "41d43e2b40d3f1bf92154573d08c440448500b67ef2574edcbf7d5a668f98110"
    end
  end

  def install
    bin.install "delux"
    doc.install "README.md", "LICENSE",
                "THIRD-PARTY-NOTICES.txt", "RUST-NOTICES.html", "MUSL-COPYRIGHT"
  end

  test do
    assert_match "delux #{version}", shell_output("#{bin}/delux --version")
    ENV.delete "TMUX"
    ENV.delete "TMUX_PANE"
    ENV["XDG_CONFIG_HOME"] = testpath/"config"
    ENV["XDG_STATE_HOME"] = testpath/"state"
    ENV["SHELL"] = "/bin/sh"
    # Homebrew's macOS sandbox permits Unix sockets inside testpath.
    ENV["TMUX_TMPDIR"] = testpath
    config = testpath/"tmux.conf"
    config.write "set -g default-shell /bin/sh\n"
    socket = "#{testpath}/tmux-#{Process.uid}/default"
    begin
      system "tmux", "-f", config, "new-session", "-d", "-s", "brew-test"
      inventory = JSON.parse(shell_output("#{bin}/delux list --local --json"))
      assert_equal ["brew-test"], inventory.fetch("computers").flat_map { |computer|
        computer.fetch("sessions").map { |session| session.fetch("name") }
      }
    ensure
      system "tmux", "-S", socket, "kill-server" if File.socket?(socket)
    end
  end
end
