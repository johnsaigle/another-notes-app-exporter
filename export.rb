#!/usr/bin/env ruby
require 'json'
require 'fileutils'
require 'date'

if ARGV.empty?
  puts 'Usage: ruby export.rb <json_file_path>'
  exit 1
end

file_path = ARGV[0]

unless File.exist?(file_path)
  puts "Error: File '#{file_path}' not found"
  exit 1
end

data = File.read(file_path)
json = JSON.parse(data)
# puts json

# content = json.dig('notes', 'content')
processed = {}
notes = json.dig('notes')
notes.each do |note|
  # Notes are stored as an array.
  # index 0 is the id, index 1 is a map of other fields
  title = note[1].dig('title')
  content = note[1].dig('content')
  processed[title] = content
end

script_dir = __dir__
export_date = Date.today.strftime('%Y-%m-%d')
export_dir = File.join(script_dir, 'export', export_date)
FileUtils.mkdir_p(export_dir)

def sanitize_filename(filename)
  filename.gsub(%r{[/\\:*?"<>|]}, '_').gsub(/\s+/, '_').gsub(/_{2,}/, '_').strip
end

processed.each do |title, content|
  sanitized_title = sanitize_filename(title)
  file_path = File.join(export_dir, "#{sanitized_title}.md")
  File.write(file_path, content)
  puts "Exported: #{sanitized_title}.md"
end

puts "All notes exported to #{export_dir}/"
