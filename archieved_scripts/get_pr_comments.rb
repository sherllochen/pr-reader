require_relative './github_client'
# Ensure the `faraday-retry` gem is installed
require 'faraday/retry'
require 'base64' # Added to decode file content
require 'debug'  # Added for debugging purposes
# Repository details
REPO = 'ferocia/johanna-platform'

# Pull Request number (replace with the desired PR number)
PR_NUMBER = 18808

begin
  # Enable auto pagination for GitHub API
  github_client.auto_paginate = true

  # Fetch the pull request details
  pr = github_client.pull_request(REPO, PR_NUMBER)

  # Fetch the comments on the pull request
  comments = github_client.pull_request_comments(REPO, PR_NUMBER)

  # Fetch the files changed in the pull request
  files = github_client.pull_request_files(REPO, PR_NUMBER)

  # Generate markdown output
  markdown_output = "# Pull Request ##{PR_NUMBER}: #{pr[:title]}\n\n"
  markdown_output += "**Author:** #{pr[:user][:login]}\n\n"
  markdown_output += "**Description:**\n#{pr[:body]}\n\n"
  markdown_output += "## Comments\n"

  comments.each do |comment|
    markdown_output += "### Comment by #{comment[:user][:login]}\n"
    markdown_output += "**File:** #{comment[:path]}\n"
    markdown_output += "**Line:** #{comment[:original_line] || 'N/A'}\n"
    markdown_output += "#{comment[:body]}\n\n"

    # Find the corresponding file and add code context
    file = files.find { |f| f[:filename] == comment[:path] }
    if file && file[:patch] && comment[:original_line]
      begin
        markdown_output += "#### Code Context:\n"
        markdown_output += "```\n"
        markdown_output += file[:patch].lines.join
        markdown_output += "\n```\n\n"
      rescue => e
        markdown_output += "Could not process code context: #{e.message}\n\n"
      end
    end
  end

  markdown_output += "## Changed Files\n"

  files.each_with_index do |file, index|
puts "Processing file##{index + 1}: #{file[:filename]}"

    next if file[:filename].end_with?('.png', '.jpg', '.jpeg', '.gif', '.ico', '.svg', '.webp', '.bmp') # Skip binary files
    markdown_output += "### #{file[:filename]}\n"
    markdown_output += "```diff\n"
    if file[:patch]
      markdown_output += file[:patch]
    else
      markdown_output += "No patch available for this file.\n"
    end
    markdown_output += "\n```\n\n"
  end

  # Output the markdown to a file
  File.write("pr_#{PR_NUMBER}_details.md", markdown_output)
  puts "Pull request details and comments have been saved to pr_#{PR_NUMBER}_details.md"
rescue Octokit::Error => e
  puts "An error occurred: #{e.message}"
end