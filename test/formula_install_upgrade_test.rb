# Run offline with ruby test/formula_install_upgrade_test.rb
require "fileutils"
require "tmpdir"

# Capture the formula's actual post-install block without loading Homebrew.
class Formula
  %i[desc homepage version license livecheck on_macos on_linux service test].each do |name|
    define_singleton_method(name) { |*args| }
  end

  def self.post_install_steps(&steps)
    define_singleton_method(:post_install) do |paths|
      Homebrew::InstallSteps::DSL.new(paths).instance_eval(&steps)
    end
  end
end

# Only the two fixture paths are accessible to these install steps.
module Homebrew
  module InstallSteps
    class DSL
      def initialize(paths)
        @paths = paths
      end

      def unless_path_exists(path, base:)
        yield unless File.exist?(@paths.fetch([base, path]))
      end

      def copy(source, target, source_base:, target_base:)
        FileUtils.cp(@paths.fetch([source_base, source]), @paths.fetch([target_base, target]))
      end

      def set_permissions(path, mode, base:)
        File.chmod(Integer(mode, 8), @paths.fetch([base, path]))
      end
    end
  end
end

require_relative "../Formula/provimux"

def check_config(path, bytes, mode)
  raise "Unexpected config contents" unless File.binread(path) == bytes

  actual = File.stat(path).mode & 0o7777
  raise format("Expected config mode %04o, got %04o", mode, actual) unless actual == mode
end

Dir.mktmpdir("provimux-") do |root|
  # A restrictive caller umask must not hide a missing set_permissions step.
  previous_umask = File.umask(0o022)

  # Homebrew supplies the shared etc directory. The formula sets only the file mode.
  Dir.mkdir(File.join(root, "etc"))
  Dir.mkdir(File.join(root, "pkgshare"))
  example = File.join(root, "pkgshare", "config.example.yaml")
  config = File.join(root, "etc", "provimux.conf")
  paths = { [:pkgshare, "config.example.yaml"] => example, [:etc, "provimux.conf"] => config }

  defaults = "server:\n  port: 8317\n"
  File.binwrite(example, defaults)
  Provimux.post_install(paths)
  check_config(config, defaults, 0o600)
  puts "PASS first install copied the example with mode 0600"

  # Use a distinct legacy mode to catch an unconditional chmod during upgrade.
  sentinel = "# user edits\r\nserver:\r\n  port: 9999"
  File.binwrite(config, sentinel)
  File.chmod(0o640, config)
  Provimux.post_install(paths)
  check_config(config, sentinel, 0o640)
  puts "PASS upgrade preserved the exact config bytes and mode 0640"
ensure
  File.umask(previous_umask)
end
