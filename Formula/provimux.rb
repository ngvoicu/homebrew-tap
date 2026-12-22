class Provimux < Formula
  desc "Self-hosted OpenAI-compatible endpoint for your AI API keys, by providers.dev"
  homepage "https://github.com/ngvoicu/provimux"
  version "8.1.33-pmx.3"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+-pmx\.\d+)$/i)
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/ngvoicu/provimux/releases/download/v8.1.33-pmx.3/provimux_8.1.33-pmx.3_darwin_aarch64.tar.gz"
      sha256 "461b1e82052c00a0901cef22652f42f53ce099a357193a09419f6657f686c439"
    end
    on_intel do
      url "https://github.com/ngvoicu/provimux/releases/download/v8.1.33-pmx.3/provimux_8.1.33-pmx.3_darwin_amd64.tar.gz"
      sha256 "c5a3959462de23af9f5274a3734b02d3271fb4d70231b241ceb7d1968804a7b5"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/ngvoicu/provimux/releases/download/v8.1.33-pmx.3/provimux_8.1.33-pmx.3_linux_aarch64.tar.gz"
      sha256 "f77c14f35b0aec66da948d1e18306841c2e3bd774cc927bce00a1755e96087cf"
    end
    on_intel do
      url "https://github.com/ngvoicu/provimux/releases/download/v8.1.33-pmx.3/provimux_8.1.33-pmx.3_linux_amd64.tar.gz"
      sha256 "26dea7d6ae214bde162318dc6302f05915c846a403bf982f7a12a233b5054a79"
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
