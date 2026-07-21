namespace :audit do
  desc "Run all code quality checks"
  task all: :environment do
    system "reek app/"
    system "flay app/"
    system "rubocop app/"
    system "rails_best_practices ."
    system "rake traceroute"
  end
end
