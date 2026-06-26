#!/usr/bin/env ruby
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 aktty
# frozen_string_literal: true

require "optparse"
require_relative "common"

options = { tag: nil }
OptionParser.new do |opts|
  opts.banner = "Usage: ruby scripts/release.rb --verify-tag vX.Y.Z"
  opts.on("--verify-tag TAG", "Verify that TAG matches Beam.toml") { |value| options[:tag] = value }
  opts.on("-h", "--help", "Show this help") { puts opts; exit 0 }
end.parse!(ARGV)
abort "beam: --verify-tag is required" unless options[:tag]

manifest = Beam::Script.root.join("Beam.toml").read
version = manifest[/^version\s*=\s*"([^"]+)"\s*$/m, 1]
abort "beam: cannot read version from Beam.toml" unless version
expected = "v#{version}"
abort "beam: release tag #{options[:tag]} does not match #{expected}" unless options[:tag] == expected

Beam::Script.run!("ruby", "scripts/check.rb", "--static")
Beam::Script.run!("ruby", "scripts/archive.rb")
puts "beam: release verification passed for #{expected}"
