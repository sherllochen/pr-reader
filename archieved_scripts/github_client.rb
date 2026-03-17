require 'octokit'
require 'dotenv/load'

# Load the Bearer token from the .env file
GITHUB_TOKEN = ENV['GITHUB_BEARER_TOKEN']

# Initialize and return a shared Octokit client
def github_client
  @client ||= Octokit::Client.new(:access_token => GITHUB_TOKEN)
end