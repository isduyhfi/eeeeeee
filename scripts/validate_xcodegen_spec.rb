#!/usr/bin/env ruby
require "yaml"
require "pathname"

root = Pathname.new(ENV.fetch("CM_BUILD_DIR", Dir.pwd)).expand_path
Dir.chdir(root)
spec_path = root.join("project.yml")
abort("ERROR: project.yml not found at #{spec_path}") unless spec_path.file?

begin
  spec = YAML.load_file(spec_path.to_s)
rescue Psych::Exception => e
  abort("ERROR: project.yml YAML parse failed: #{e.message}")
end

targets = spec["targets"]
abort("ERROR: project.yml has no targets mapping") unless targets.is_a?(Hash) && !targets.empty?
errors = []
targets.each do |target_name, target|
  info = target["info"]
  if info
    unless info.is_a?(Hash) && info["path"].is_a?(String) && !info["path"].empty?
      errors << "target #{target_name}: info must include a non-empty path (XcodeGen Plist path is required)"
    else
      info_path = root.join(info["path"])
      errors << "target #{target_name}: info plist not found: #{info["path"]}" unless info_path.file?
    end
  end
  sources = target["sources"]
  unless sources.is_a?(Array) && !sources.empty?
    errors << "target #{target_name}: sources must be a non-empty list"
    next
  end
  sources.each_with_index do |source, index|
    unless source.is_a?(Hash) && source["path"].is_a?(String) && !source["path"].empty?
      errors << "target #{target_name} sources[#{index}]: expected { path: '...' }, got #{source.inspect}"
      next
    end
    source_path = root.join(source["path"])
    errors << "target #{target_name} sources[#{index}]: directory not found: #{source['path']}" unless source_path.directory?
  end
end

schemes = spec["schemes"]
errors << "schemes mapping is missing" unless schemes.is_a?(Hash) && !schemes.empty?
if schemes.is_a?(Hash)
  schemes.each do |scheme_name, scheme|
    test_targets = scheme.dig("test", "targets") if scheme.is_a?(Hash)
    if scheme.is_a?(Hash) && scheme["test"] && (!test_targets.is_a?(Array) || test_targets.empty?)
      errors << "scheme #{scheme_name}: test.targets must be a non-empty list when test is configured"
    end
  end
end

unless errors.empty?
  warn "XcodeGen spec preflight failed:"
  errors.each { |e| warn " - #{e}" }
  exit 1
end

puts "XcodeGen spec preflight OK: #{targets.length} targets; every source has a path and exists."
