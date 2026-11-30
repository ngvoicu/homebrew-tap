class Provimux < Formula
  desc "Self-hosted OpenAI-compatible endpoint for your AI API keys, by providers.dev"
  homepage "https://github.com/ngvoicu/provimux"
  version "8.1.8-pmx.2"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+-pmx\.\d+)$/i)
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/ngvoicu/provimux/releases/download/v8.1.8-pmx.2/provimux_8.1.8-pmx.2_darwin_aarch64.tar.gz"
      sha256 "8b1daa27b2f74ca20e63de020d22e6a3febe2afa5ba7aa9e56d1a9d1ee9f102d"
    end
    on_intel do
      url "https://github.com/ngvoicu/provimux/releases/download/v8.1.8-pmx.2/provimux_8.1.8-pmx.2_darwin_amd64.tar.gz"
      sha256 "7554f0a32478b29873cc63a21887cdc01ea87a4bffc9678366270c6be54aa292"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/ngvoicu/provimux/releases/download/v8.1.8-pmx.2/provimux_8.1.8-pmx.2_linux_aarch64.tar.gz"
      sha256 "74ae197cffbd0580a62b312399f01f0f377095b7dda7e3920ed773dccdaabeae"
    end
    on_intel do
      url "https://github.com/ngvoicu/provimux/releases/download/v8.1.8-pmx.2/provimux_8.1.8-pmx.2_linux_amd64.tar.gz"
      sha256 "3a90bac8c3346a243025fb3affd13c967621af180ed0882744773f9a8cc6750f"
    end
  end

  def install
    bin.install "provimux"
    pkgshare.install "config.example.yaml"
  end

  post_install_steps do
    unless_path_exists "provimux.conf", base: :etc do
      copy "config.example.yaml", "provimux.conf", source_base: :pkgshare, target_base: :etc
    end
  end

  def caveats
    <<~EOS
      Config: #{etc}/provimux.conf (created from the example on first install).
      Before the first start, set management.secret-key in that file to a secret you choose;
      then start the service, open http://127.0.0.1:8317/management.html on the same machine
      and sign in with that secret.
      Docs: https://provimux.providers.dev
    EOS
  end

  service do
    run [opt_bin/"provimux", "--config", etc/"provimux.conf"]
    keep_alive true
    # On a stop or restart Provimux waits for the answers in flight (server.restart-drain-seconds,
    # 25 seconds by default, 30 at most: the gateway gives its whole stop 30 seconds); launchd and
    # systemd kill it only after 40. stop_timeout exists from Homebrew 6.0.13; an older Homebrew skips it.
    stop_timeout 40 if respond_to?(:stop_timeout)
    log_path var/"log/provimux.log"
    error_log_path var/"log/provimux.log"
  end

  test do
    assert_match "Provimux Version:", shell_output("#{bin}/provimux --help 2>&1")
  end
end
