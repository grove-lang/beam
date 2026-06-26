#!/usr/bin/env ruby
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 aktty
# frozen_string_literal: true

require "optparse"
require "tmpdir"
require_relative "common"

options = { require_toolchain: false }
OptionParser.new do |opts|
  opts.banner = "Usage: ruby scripts/ci.rb [--require-toolchain]"
  opts.on("--require-toolchain", "Fail instead of skipping integration without Grove") { options[:require_toolchain] = true }
  opts.on("-h", "--help", "Show this help") { puts opts; exit 0 }
end.parse!(ARGV)

Beam::Script.run!("ruby", "scripts/check.rb", "--static")
grove = Beam::Script.command_from_env("GROVE", "grove")
gvc = Beam::Script.command_from_env("BEAM_GVC", "gvc")

unless Beam::Script.executable?(grove) && Beam::Script.executable?(gvc)
  abort "beam: Grove toolchain is required for CI" if options[:require_toolchain]
  warn "beam: integration skipped; grove and gvc are not both available"
  exit 0
end

Beam::Script.run!("ruby", "scripts/bootstrap.rb", "--no-exec", "--grove", grove, "--gvc", gvc)
beam = Beam::Script.root.join("build", "debug", "beam")
Beam::Script.run!(beam.to_s, "--version")
Beam::Script.run!(beam.to_s, "check")
Beam::Script.run!(beam.to_s, "build")
Beam::Script.run!(beam.to_s, "build")
Beam::Script.run!(beam.to_s, "test")

Dir.mktmpdir("beam-smoke-") do |directory|
  Beam::Script.run!(beam.to_s, "new", "smoke", directory)
  package = File.join(directory, "smoke")
  Beam::Script.run!(beam.to_s, "run", chdir: package)
end

puts "beam: integration checks passed"
