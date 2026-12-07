class Delux < Formula
  desc "Find existing tmux sessions across your computers and attach to them over SSH"
  homepage "https://github.com/delux-sh/delux"
  license "GPL-3.0-or-later"
  depends_on "tmux"

  on_macos do
    on_arm do
      url "https://github.com/delux-sh/delux/releases/download/v0.6.0/delux-0.6.0-aarch64-apple-darwin.tar.gz"
      sha256 "4d2bdc875f84d091435bcfa3a513afa777b211252d268ca09ed1fa4f7738229a"
    end
    on_intel do
      url "https://github.com/delux-sh/delux/releases/download/v0.6.0/delux-0.6.0-x86_64-apple-darwin.tar.gz"
      sha256 "7cc83e6ce9be2f619fe090c2c06ed1a8de01da4998753606d5a7c8b45ce894c2"
    end
  end

  on_linux do
    depends_on "openssh"

    on_arm do
      url "https://github.com/delux-sh/delux/releases/download/v0.6.0/delux-0.6.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "6203d3f669abab429f529a58ff03f2165c214a73a9dcc1725647e506824e6427"
    end
    on_intel do
      url "https://github.com/delux-sh/delux/releases/download/v0.6.0/delux-0.6.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "05bb77e81b9a3e4fb235097f18eff1d3ddef194af1c54ef107986680eee8a885"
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
