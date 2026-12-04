class Provimux < Formula
  desc "Self-hosted OpenAI-compatible endpoint for your AI API keys, by providers.dev"
  homepage "https://github.com/ngvoicu/provimux"
  version "8.1.15-pmx.1"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+-pmx\.\d+)$/i)
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/ngvoicu/provimux/releases/download/v8.1.15-pmx.1/provimux_8.1.15-pmx.1_darwin_aarch64.tar.gz"
      sha256 "97bec74ebfd9675c4dec56655e6ea1272604cc6e12848de870fa075928ede774"
    end
    on_intel do
      url "https://github.com/ngvoicu/provimux/releases/download/v8.1.15-pmx.1/provimux_8.1.15-pmx.1_darwin_amd64.tar.gz"
      sha256 "39ce417fbdd3d340703c30df3454742aee6660fa030acc4495f33958aa9ae864"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/ngvoicu/provimux/releases/download/v8.1.15-pmx.1/provimux_8.1.15-pmx.1_linux_aarch64.tar.gz"
      sha256 "eed2d6000d221dc3a139dcae9bb062448d39cf12113505ceea4efba92982aa07"
    end
    on_intel do
      url "https://github.com/ngvoicu/provimux/releases/download/v8.1.15-pmx.1/provimux_8.1.15-pmx.1_linux_amd64.tar.gz"
      sha256 "f34f6ae168ec6911929b086988b14e7813fd9816325cdc2d27db1ab848018e61"
    end
  end

  def install
    bin.install "provimux"
    pkgshare.install "config.example.yaml"
  end

  # The steps below need Homebrew 6.0.12 or newer (unless_path_exists, and copy with source_base and
  # target_base, arrived in 6.0.12). An older Homebrew stops here, when it reads the formula, with this
  # message and before anything is installed.
  homebrew_has_install_steps = defined?(Homebrew::InstallSteps::DSL) &&
                               Homebrew::InstallSteps::DSL.method_defined?(:unless_path_exists)
  unless homebrew_has_install_steps
    raise ArgumentError, "provimux needs Homebrew 6.0.12 or newer, and this is Homebrew #{HOMEBREW_VERSION}: " \
                         "run `brew update`, then `brew install ngvoicu/tap/provimux` again"
  end

  post_install_steps do
    # The config holds provider keys, client keys and the management key: it is created readable by its
    # owner only, and Provimux keeps it so at every start and save.
    unless_path_exists "provimux.conf", base: :etc do
      copy "config.example.yaml", "provimux.conf", source_base: :pkgshare, target_base: :etc
      set_permissions "provimux.conf", "0600", base: :etc
    end
  end

  def caveats
    <<~EOS
      Config: #{etc}/provimux.conf (created from the example on first install, mode 0600).
      Before the first start, set two things in that file:
        management.secret-key  a secret you choose, to sign in to the console;
        access.api-keys        at least one client key of your own, with none of the
                               placeholder keys (your-api-key-1 to -3) left.
      Then start the service and check that your client key works:
        brew services start provimux
        curl -fsS http://127.0.0.1:8317/v1/models -H "Authorization: Bearer <your client key>"
      The console is http://127.0.0.1:8317/management.html, on the same machine.
      A config from an earlier install may be readable by other users; fix it with:
        chmod 600 #{etc}/provimux.conf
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
