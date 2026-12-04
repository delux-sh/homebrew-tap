class Delux < Formula
  desc "Find existing tmux sessions across your computers and attach to them over SSH"
  homepage "https://github.com/delux-sh/delux"
  license "GPL-3.0-or-later"
  depends_on "tmux"

  on_macos do
    on_arm do
      url "https://github.com/delux-sh/delux/releases/download/v0.5.0/delux-0.5.0-aarch64-apple-darwin.tar.gz"
      sha256 "3fb25013df28c0cd411eba74d72201903830d521fb9e5e8b2294446f52291eef"
    end
    on_intel do
      url "https://github.com/delux-sh/delux/releases/download/v0.5.0/delux-0.5.0-x86_64-apple-darwin.tar.gz"
      sha256 "aa72eee6036b25b97dffbd346c7145de032e47aabe44f9804a6f62a7d8286264"
    end
  end

  on_linux do
    depends_on "openssh"

    on_arm do
      url "https://github.com/delux-sh/delux/releases/download/v0.5.0/delux-0.5.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "486e1f7d5bd4ec4c1dfca051f95f92d7ba1ab9da19dadbfa4953b2155865fb93"
    end
    on_intel do
      url "https://github.com/delux-sh/delux/releases/download/v0.5.0/delux-0.5.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "36b2d63597e6878977d077d609cd3bb6d1b8d7446ff02f848d7931b57a194f48"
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
