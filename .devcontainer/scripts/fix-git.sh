#!/bin/bash
# Fix Git availability for VS Code

echo "Checking Git installation..."

# Find Git executable
GIT_PATH=$(which git)
if [ -z "$GIT_PATH" ]; then
    echo "Git not found in PATH, searching..."
    if [ -f /usr/bin/git ]; then
        GIT_PATH="/usr/bin/git"
    elif [ -f /usr/local/bin/git ]; then
        GIT_PATH="/usr/local/bin/git"
    elif [ -f /usr/lib/git-core/git ]; then
        GIT_PATH="/usr/lib/git-core/git"
    fi
fi

if [ -n "$GIT_PATH" ]; then
    echo "Git found at: $GIT_PATH"
    $GIT_PATH --version
    
    # Create symlinks if needed
    if [ "$GIT_PATH" != "/usr/bin/git" ] && [ ! -f /usr/bin/git ]; then
        echo "Creating symlink at /usr/bin/git"
        sudo ln -sf "$GIT_PATH" /usr/bin/git
    fi
    
    if [ "$GIT_PATH" != "/usr/local/bin/git" ] && [ ! -f /usr/local/bin/git ]; then
        echo "Creating symlink at /usr/local/bin/git"
        sudo ln -sf "$GIT_PATH" /usr/local/bin/git
    fi
    
    # Update VS Code settings if needed
    VSCODE_SETTINGS="/home/vscode/.vscode-server/data/Machine/settings.json"
    if [ ! -f "$VSCODE_SETTINGS" ]; then
        mkdir -p $(dirname "$VSCODE_SETTINGS")
        echo '{"git.path": "'$GIT_PATH'"}' > "$VSCODE_SETTINGS"
        echo "Created VS Code settings with Git path"
    else
        # Check if git.path is already set
        if ! grep -q "git.path" "$VSCODE_SETTINGS"; then
            # Add git.path to existing settings
            sed -i 's/^{/{\"git.path\": \"'$(echo $GIT_PATH | sed 's/\//\\\//g')'\",/' "$VSCODE_SETTINGS"
            echo "Updated VS Code settings with Git path"
        fi
    fi
else
    echo "ERROR: Git not found! Installing Git..."
    sudo apt-get update && sudo apt-get install -y git
fi

echo "Git setup complete!"