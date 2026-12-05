class Delux < Formula
  desc "Find existing tmux sessions across your computers and attach to them over SSH"
  homepage "https://github.com/delux-sh/delux"
  license "GPL-3.0-or-later"
  depends_on "tmux"

  on_macos do
    on_arm do
      url "https://github.com/delux-sh/delux/releases/download/v0.5.1/delux-0.5.1-aarch64-apple-darwin.tar.gz"
      sha256 "98038704e24df4a88255d06b1c1f408829e0405666775dd3ae249ae1975ae2ea"
    end
    on_intel do
      url "https://github.com/delux-sh/delux/releases/download/v0.5.1/delux-0.5.1-x86_64-apple-darwin.tar.gz"
      sha256 "271795fb9d09aae56cd95d1dda27915f64dbc5c31055bc512c54ff6c003b8ddf"
    end
  end

  on_linux do
    depends_on "openssh"

    on_arm do
      url "https://github.com/delux-sh/delux/releases/download/v0.5.1/delux-0.5.1-aarch64-unknown-linux-musl.tar.gz"
      sha256 "2b15eb4eb2aece4b03c73d85627de27abe8170d99087c9efa2ce28203e0876de"
    end
    on_intel do
      url "https://github.com/delux-sh/delux/releases/download/v0.5.1/delux-0.5.1-x86_64-unknown-linux-musl.tar.gz"
      sha256 "6da4b2709132456392e3492447ac7b980fc911fa4520ddf2a1d687e09f5db36b"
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
