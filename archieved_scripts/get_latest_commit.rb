require_relative './github_client'

# Repository details
REPO = 'ferocia/johanna-platform'

begin
  # Fetch the latest commit
  latest_commit = github_client.commits(REPO).first

  # Output the latest commit details
  puts "Latest Commit SHA: #{latest_commit[:sha]}"
  puts "Author: #{latest_commit[:commit][:author][:name]}"
  puts "Date: #{latest_commit[:commit][:author][:date]}"
  puts "Message: #{latest_commit[:commit][:message]}"
rescue Octokit::Error => e
  puts "An error occurred: #{e.message}"
end

