# Run using bin/ci

CI.run do
  passed = []
  failed = []

  run_step = lambda do |name, command|
    if system(command)
      passed << name
    else
      failed << name
    end
  end

  run_step.call "Setup", "RAILS_ENV=test bin/setup --skip-server"

  run_step.call "Style: Ruby", "bin/rubocop"

  run_step.call "Security: Gem audit", "bin/bundler-audit"
  if File.exist?("config/importmap.rb")
    run_step.call "Security: Importmap vulnerability audit", "bin/importmap audit"
  else
    puts "Skipping importmap audit: no config/importmap.rb"
    passed << "Security: Importmap vulnerability audit (skipped)"
  end
  run_step.call "Security: Brakeman code analysis", "bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error --confidence-level 2"

  run_step.call "Tests: Seeds", "RAILS_ENV=test bin/rails db:seed:replant"
  run_step.call "Tests: Rails", "bin/rails test"

  run_step.call "Tests: RSpec", "bin/rails spec"

  # Optional: Run system tests
  # run_step.call "Tests: System", "bin/rails test:system"

  # Print Summary Report
  puts "\n" + "=" * 50
  puts " CI SUMMARY REPORT"
  puts "=" * 50
  puts " Passed: #{passed.size}"
  passed.each { |name| puts "   ✓ #{name}" }

  if failed.any?
    puts "\n Failed: #{failed.size}"
    failed.each { |name| puts "   ✗ #{name}" }
    puts "=" * 50
    exit 1
  else
    puts "\n All checks passed successfully! 🎉"
    puts "=" * 50
  end
end
