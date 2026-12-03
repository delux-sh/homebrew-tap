class Delux < Formula
  desc "Find existing tmux sessions across your computers and attach to them over SSH"
  homepage "https://github.com/delux-sh/delux"
  license "GPL-3.0-or-later"
  depends_on "tmux"

  on_macos do
    on_arm do
      url "https://github.com/delux-sh/delux/releases/download/v0.4.0/delux-0.4.0-aarch64-apple-darwin.tar.gz"
      sha256 "5a3d06514a1521ab71c4faf7728c2ad34a7cddaa33f12a7bb1d070a7ef9221a7"
    end
    on_intel do
      url "https://github.com/delux-sh/delux/releases/download/v0.4.0/delux-0.4.0-x86_64-apple-darwin.tar.gz"
      sha256 "84c973e6cc8f3f7c4f777d813709503db8451e6e37256464f275e14985f600d9"
    end
  end

  on_linux do
    depends_on "openssh"

    on_arm do
      url "https://github.com/delux-sh/delux/releases/download/v0.4.0/delux-0.4.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "edbbb937a5ca4047484e9150b109963c8cceaf72fc8cae919601948cef392893"
    end
    on_intel do
      url "https://github.com/delux-sh/delux/releases/download/v0.4.0/delux-0.4.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "1a2ea17868a5fc430b2d2be87ccb6fc72666e975932cc0dba912e93ebb2e2c29"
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
