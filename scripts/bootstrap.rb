#!/usr/bin/env ruby
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 aktty
# frozen_string_literal: true

require "optparse"
require_relative "common"

options = {
  grove: Beam::Script.command_from_env("GROVE", "grove"),
  gvc: Beam::Script.command_from_env("BEAM_GVC", "gvc"),
  profile: "debug",
  no_exec: false,
  stage_only: false
}

parser = OptionParser.new do |opts|
  opts.banner = "Usage: ruby scripts/bootstrap.rb [options] [-- beam-arguments...]"
  opts.on("--grove PATH", "Stage-zero Grove wrapper (default: GROVE or grove)") { |value| options[:grove] = value }
  opts.on("--gvc PATH", "Raw compiler passed to Beam (default: BEAM_GVC or gvc)") { |value| options[:gvc] = value }
  opts.on("--release", "Build the self-hosted release profile") { options[:profile] = "release" }
  opts.on("--no-exec", "Build Beam but do not execute the resulting binary") { options[:no_exec] = true }
  opts.on("--stage-only", "Produce only build/bootstrap/beam") { options[:stage_only] = true }
  opts.on("-h", "--help", "Show this help") { puts opts; exit 0 }
end
parser.order!(ARGV)

root = Beam::Script.root
manifest = root.join("Beam.toml")
entry = root.join("src", "main.gv")
stage = root.join("build", "bootstrap", "beam")
final = root.join("build", options[:profile], "beam")

abort "beam: missing Beam.toml at #{manifest}" unless manifest.file?
abort "beam: missing source entrypoint at #{entry}" unless entry.file?
Beam::Script.require_command!(options[:grove], "bootstrap")
Beam::Script.require_command!(options[:gvc], "self-hosted compilation")

require "fileutils"
FileUtils.mkdir_p(stage.dirname)
Beam::Script.run!(options[:grove], "build", entry.to_s, "-o", stage.to_s)
exit 0 if options[:stage_only]

args = [stage.to_s, "build", "--manifest-path", manifest.to_s]
args << "--release" if options[:profile] == "release"
Beam::Script.run!(*args, env: { "BEAM_GVC" => options[:gvc] })

abort "beam: self-hosted build did not produce #{final}" unless final.executable?
exit 0 if options[:no_exec]
exec final.to_s, *ARGV
