#!/usr/bin/env ruby
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 aktty
# frozen_string_literal: true

require "rubygems/package"
require "zlib"
require "fileutils"
require_relative "common"

root = Beam::Script.root
manifest = root.join("Beam.toml").read
version = manifest[/^version\s*=\s*"([^"]+)"\s*$/m, 1]
abort "beam: cannot read version from Beam.toml" unless version

prefix = "beam-#{version}"
destination = root.join("dist", "#{prefix}.tar.gz")
FileUtils.mkdir_p(destination.dirname)
exclude = %w[.git build dist .beam-bootstrap]

entries = Dir.children(root).reject { |name| exclude.include?(name) }.sort
Zlib::GzipWriter.open(destination.to_s) do |gzip|
  Gem::Package::TarWriter.new(gzip) do |tar|
    add = lambda do |absolute, relative|
      stat = File.lstat(absolute)
      if stat.directory?
        tar.mkdir(relative, stat.mode)
        Dir.children(absolute).sort.each { |child| add.call(File.join(absolute, child), File.join(relative, child)) }
      elsif stat.file?
        tar.add_file_simple(relative, stat.mode, stat.size) { |io| io.write(File.binread(absolute)) }
      elsif stat.symlink?
        tar.add_symlink(relative, File.readlink(absolute), stat.mode)
      end
    end
    entries.each { |entry| add.call(root.join(entry).to_s, File.join(prefix, entry)) }
  end
end

puts destination
