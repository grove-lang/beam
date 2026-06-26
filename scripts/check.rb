#!/usr/bin/env ruby
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 aktty
# frozen_string_literal: true

require "optparse"
require "pathname"
require_relative "common"

options = { static: false }
OptionParser.new do |opts|
  opts.banner = "Usage: ruby scripts/check.rb --static"
  opts.on("--static", "Run repository checks without a Grove toolchain") { options[:static] = true }
  opts.on("-h", "--help", "Show this help") { puts opts; exit 0 }
end.parse!(ARGV)
abort "beam: this script currently supports only --static" unless options[:static]

root = Beam::Script.root
failures = []

def assert!(failures, condition, message)
  failures << message unless condition
end

required = %w[
  Beam.toml LICENSE NOTICE README.md CHANGELOG.md CONTRIBUTING.md SECURITY.md
  CODE_OF_CONDUCT.md SUPPORT.md bootstrap scripts/common.rb scripts/bootstrap.rb
  scripts/check.rb scripts/ci.rb scripts/archive.rb scripts/release.rb
  docs/index.md docs/installation.md docs/bootstrap.md docs/manifest.md docs/cli.md
  docs/cache.md docs/architecture.md docs/testing.md docs/releasing.md
  .github/workflows/ci.yml .github/workflows/release.yml src/main.gv
]
required.each { |relative| assert!(failures, root.join(relative).file?, "missing required file: #{relative}") }

manifest = File.binread(root.join("Beam.toml")).force_encoding(Encoding::UTF_8)
assert!(failures, manifest.include?("name = \"beam\""), "Beam.toml must declare package name beam")
assert!(failures, manifest.match?(/version\s*=\s*"[^"]+"/), "Beam.toml must declare a version")
assert!(failures, manifest.include?("license = \"Apache-2.0\""), "Beam.toml must declare Apache-2.0")
assert!(failures, manifest.include?("repository = \"https://github.com/grove-lang/beam\""), "Beam.toml must declare the canonical repository")
version = manifest[/^version\s*=\s*"([^"]+)"\s*$/m, 1]
model = File.binread(root.join("src", "core", "model.gv")).force_encoding(Encoding::UTF_8)
assert!(failures, !version.nil? && model.include?("BEAM_VERSION: String = str(\"#{version}\")"), "Beam.toml and BEAM_VERSION must stay in sync")
assert!(failures, !root.join("beam.toml").exist?, "lowercase beam.toml must not exist")
assert!(failures, File.binread(root.join("LICENSE")).force_encoding(Encoding::UTF_8).include?("Apache License"), "LICENSE must contain Apache-2.0 text")
assert!(failures, File.binread(root.join("NOTICE")).force_encoding(Encoding::UTF_8).include?("aktty"), "NOTICE must attribute aktty")

forbidden_dirs = %w[grove gvc toolchain llvm vendor build dist]
forbidden_dirs.each do |name|
  next unless root.join(name).directory?
  next if %w[build dist].include?(name) && root.join(name).children.empty?

  failures << "repository must not vendor Grove/toolchain content: #{name}/"
end

Dir.glob(root.join("src", "**", "*.gv").to_s).sort.each do |filename|
  text = File.binread(filename).force_encoding(Encoding::UTF_8)
  relative = Pathname.new(filename).relative_path_from(root).to_s
  assert!(failures, !text.include?(")->"), "return-type spacing must use `) ->` in #{relative}")
  assert!(failures, text.include?("SPDX-License-Identifier: Apache-2.0"), "missing SPDX header in #{relative}")
  text.each_line.with_index do |line, index|
    next unless line.match?(/^\s*pub fun\s+/)
    previous = text.lines[[index - 1, 0].max]
    assert!(failures, previous&.lstrip&.start_with?("///"), "missing public API documentation in #{relative}:#{index + 1}")
  end
end

Dir.glob(root.join("**", "*"), File::FNM_DOTMATCH).each do |entry|
  next if [".", ".."].include?(File.basename(entry))
  relative = Pathname.new(entry).relative_path_from(root).to_s
  next if relative.start_with?(".git/")
  assert!(failures, !relative.match?(%r{(^|/)(build|dist)/}), "generated output must not be tracked: #{relative}")
end

if failures.empty?
  puts "beam: static repository checks passed"
  exit 0
end

warn "beam: static repository checks failed:"
failures.each { |failure| warn "  - #{failure}" }
exit 1
