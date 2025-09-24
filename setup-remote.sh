#!/bin/bash

# Setup script for adding GitHub/GitLab remote to snap-happy repository

echo "🚀 Snap-Happy MCP Server - Remote Setup"
echo "========================================"
echo ""

# Check if we're in a git repository
if ! git rev-parse --is-inside-work-tree > /dev/null 2>&1; then
    echo "❌ Error: Not in a git repository!"
    echo "Please run this script from the snap-happy directory."
    exit 1
fi

# Check if remote already exists
if git remote get-url origin > /dev/null 2>&1; then
    echo "⚠️  Remote 'origin' already exists:"
    git remote get-url origin
    echo ""
    read -p "Do you want to update it? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Keeping existing remote."
        exit 0
    fi
    git remote remove origin
fi

echo "Please choose your Git hosting service:"
echo "1) GitHub"
echo "2) GitLab"
echo "3) Other (custom URL)"
echo ""
read -p "Enter your choice (1-3): " choice

case $choice in
    1)
        echo ""
        read -p "Enter your GitHub username: " username
        read -p "Enter repository name (default: snap-happy): " repo_name
        repo_name=${repo_name:-snap-happy}

        echo ""
        echo "Choose protocol:"
        echo "1) HTTPS (recommended)"
        echo "2) SSH"
        read -p "Enter choice (1-2): " protocol

        if [ "$protocol" = "2" ]; then
            remote_url="git@github.com:${username}/${repo_name}.git"
        else
            remote_url="https://github.com/${username}/${repo_name}.git"
        fi
        ;;
    2)
        echo ""
        read -p "Enter your GitLab username: " username
        read -p "Enter repository name (default: snap-happy): " repo_name
        repo_name=${repo_name:-snap-happy}

        echo ""
        echo "Choose protocol:"
        echo "1) HTTPS (recommended)"
        echo "2) SSH"
        read -p "Enter choice (1-2): " protocol

        if [ "$protocol" = "2" ]; then
            remote_url="git@gitlab.com:${username}/${repo_name}.git"
        else
            remote_url="https://gitlab.com/${username}/${repo_name}.git"
        fi
        ;;
    3)
        echo ""
        read -p "Enter the full remote URL: " remote_url
        ;;
    *)
        echo "Invalid choice. Exiting."
        exit 1
        ;;
esac

echo ""
echo "Adding remote: $remote_url"
git remote add origin "$remote_url"

if [ $? -eq 0 ]; then
    echo "✅ Remote 'origin' added successfully!"
    echo ""
    echo "Current remotes:"
    git remote -v
    echo ""
    echo "📝 Next steps:"
    echo "1. Create the repository on your Git hosting service (if not already created)"
    echo "2. Push your code with: git push -u origin main"
    echo ""
    echo "🎉 Your repository is ready to push!"
else
    echo "❌ Failed to add remote. Please check the URL and try again."
    exit 1
fi