# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 aktty
# frozen_string_literal: true

require "open3"
require "shellwords"
require "pathname"

module Beam
  module Script
    ROOT = Pathname.new(__dir__).join("..").realpath.freeze

    module_function

    def root
      ROOT
    end

    def command_from_env(name, fallback)
      value = ENV.fetch(name, "").strip
      value.empty? ? fallback : value
    end

    def executable?(program)
      return File.executable?(program) if program.include?(File::SEPARATOR)

      ENV.fetch("PATH", "").split(File::PATH_SEPARATOR).any? do |directory|
        File.executable?(File.join(directory, program))
      end
    end

    def require_command!(program, purpose)
      return program if executable?(program)

      abort "beam: #{purpose} requires `#{program}` on PATH (or an explicit path)."
    end

    def run!(*argv, env: {}, chdir: root)
      printable = argv.map { |part| Shellwords.escape(part.to_s) }.join(" ")
      warn "+ #{printable}"
      success = system(env, *argv, chdir: chdir.to_s)
      return if success

      status = $?&.exitstatus || 1
      abort "beam: command failed (status #{status}): #{printable}"
    end

    def capture!(*argv, env: {}, chdir: root)
      stdout, stderr, status = Open3.capture3(env, *argv, chdir: chdir.to_s)
      return stdout if status.success?

      warn stderr unless stderr.empty?
      abort "beam: command failed (status #{status.exitstatus}): #{argv.join(" ")}"
    end

    def clean_environment
      { "GROVE" => nil, "BEAM_GVC" => nil }
    end
  end
end
