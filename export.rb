#!/usr/bin/env ruby
require 'json'
require 'fileutils'
require 'date'

# Converts an export from Another Notes App (maltaisn/another-notes-app) to
# per-note Markdown files.
#
# Supported formats:
#   v1-4: {"notes": [[id, {...}], ...]}                 (array of pairs)
#   v5+:  {"version":5, "notes": {"id": {...}, ...}}    (object map)

if ARGV.empty?
  puts 'Usage: ruby export.rb <json_file_path>'
  exit 1
end

file_path = ARGV[0]

unless File.exist?(file_path)
  puts "Error: File '#{file_path}' not found"
  exit 1
end

json = JSON.parse(File.read(file_path))

notes = case json['notes']
        when Hash
          # v5+: id => note fields
          json['notes'].map { |id, fields| [id, fields] }
        when Array
          # Legacy: [id, fields] pairs
          json['notes']
        else
          abort "Error: unrecognized 'notes' structure"
        end

script_dir = __dir__
export_date = Date.today.strftime('%Y-%m-%d')
export_dir = File.join(script_dir, 'export', export_date)
FileUtils.mkdir_p(export_dir)

def sanitize_filename(filename)
  filename.gsub(%r{[/\\:*?"<>|]}, '_').gsub(/\s+/, '_').gsub(/_{2,}/, '_').strip
end

# status: 0 = active, 1 = archived/trashed (per v5 exports). Exported into a
# subfolder so the distinction survives the migration.
counts = Hash.new(0)

notes.each do |id, meta|
  next unless meta.is_a?(Hash)

  title = meta['title'].to_s.strip
  title = "(untitled #{id})" if title.empty?
  content = meta['content'].to_s
  status = meta['status'].to_i

  subdir = status == 1 ? 'archived' : ''
  dest_dir = FileUtils.mkdir_p(subdir.empty? ? export_dir : File.join(export_dir, subdir))

  modified = meta['modified'] ? Date.parse(meta['modified']).strftime('%Y-%m-%d') : nil
  front = []
  front << "modified: #{modified}" if modified
  front << "status: archived" if status == 1

  sanitized = sanitize_filename(title)
  # Disambiguate same-titled notes (e.g. active + archived copy).
  dest = File.join(dest_dir, "#{sanitized}.md")
  dest = File.join(dest_dir, "#{sanitized}_#{id}.md") if File.exist?(dest)

  File.write(dest, front.empty? ? content : "#{front.join("\n")}\n\n#{content}")
  counts[subdir.empty? ? 'active' : 'archived'] += 1
end

puts "Exported #{counts['active']} active note(s)#{counts['archived'].positive? ? " and #{counts['archived']} archived" : ''} to #{export_dir}/"
