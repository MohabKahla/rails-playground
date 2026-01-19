#!/bin/bash

# This script generates the Rails application using Docker
echo "Generating Rails application in Docker..."

# Create a temporary Dockerfile just for generating the app
cat > Dockerfile.temp <<EOF
FROM ruby:3.2-slim

RUN apt-get update -qq && apt-get install -y build-essential libpq-dev git nodejs npm

WORKDIR /app

# Install Rails
RUN gem install rails -v '~> 7.1.0'

CMD ["bash"]
EOF

# Build the temporary image
docker build -f Dockerfile.temp -t rails-generator .

# Generate the Rails app (this will overwrite our Gemfile, but we'll fix it)
docker run --rm -v "$(pwd):/app" rails-generator rails new . --database=postgresql --css=tailwind --skip-test --force

# Clean up
rm Dockerfile.temp

echo "Rails application generated successfully!"
echo "Now updating Gemfile and continuing with setup..."
