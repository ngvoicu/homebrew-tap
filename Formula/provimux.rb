class Provimux < Formula
  desc "Self-hosted OpenAI-compatible endpoint for your AI API keys, by providers.dev"
  homepage "https://github.com/ngvoicu/provimux"
  version "8.1.39-pmx.1"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+-pmx\.\d+)$/i)
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/ngvoicu/provimux/releases/download/v8.1.39-pmx.1/provimux_8.1.39-pmx.1_darwin_aarch64.tar.gz"
      sha256 "2152b0ae93d6c7b3a5b7ebbcc395eb9d130edb4995682d7b12b5835523b6522b"
    end
    on_intel do
      url "https://github.com/ngvoicu/provimux/releases/download/v8.1.39-pmx.1/provimux_8.1.39-pmx.1_darwin_amd64.tar.gz"
      sha256 "0e3c6560ba817ee0e9f796b5022a0a77505162200b6285d1dd5601fd56a002e1"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/ngvoicu/provimux/releases/download/v8.1.39-pmx.1/provimux_8.1.39-pmx.1_linux_aarch64.tar.gz"
      sha256 "f11e80b775770752db1c8b3dd6ccf566d13e1e7e52a998a1b1bbb8c06e3fad2b"
    end
    on_intel do
      url "https://github.com/ngvoicu/provimux/releases/download/v8.1.39-pmx.1/provimux_8.1.39-pmx.1_linux_amd64.tar.gz"
      sha256 "88c280cbcc8de12ec1d45436b730e37cd8a4bfdfd97ff853fd14635705fc3533"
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
        access.api-keys        at least one client key of your own (empty by default,
                               so requests return 401 until set; remove any
                               your-api-key-1 to -3 placeholders in older configs).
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
    working_dir var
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
