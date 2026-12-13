class Delux < Formula
  desc "Find existing tmux sessions across your computers and attach to them over SSH"
  homepage "https://github.com/delux-sh/delux"
  license "GPL-3.0-or-later"
  depends_on "tmux"

  on_macos do
    on_arm do
      url "https://github.com/delux-sh/delux/releases/download/v0.7.0/delux-0.7.0-aarch64-apple-darwin.tar.gz"
      sha256 "3b5c222bd09efd577e782b4c191e3a49e42b2fdae9e9b1090225aa0032dacbe8"
    end
    on_intel do
      url "https://github.com/delux-sh/delux/releases/download/v0.7.0/delux-0.7.0-x86_64-apple-darwin.tar.gz"
      sha256 "71c470fa2afa9d921e7f681380feaf32e5c63bdb85a898d6560ae3992a652bae"
    end
  end

  on_linux do
    depends_on "openssh"

    on_arm do
      url "https://github.com/delux-sh/delux/releases/download/v0.7.0/delux-0.7.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "746375eafbc9b790b2e6373787ddc5b7ef69480b8f6c4f7a48fb9a3674247bd0"
    end
    on_intel do
      url "https://github.com/delux-sh/delux/releases/download/v0.7.0/delux-0.7.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "247f71da75bedcdc024f9971cb68c50aa4cd44b5ea8feae58adc8b9c97bea107"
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
