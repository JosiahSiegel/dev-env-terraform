#!/bin/bash
# Workarounds for known test issues in DevContainer on Windows

# Function to detect if we're on a Windows-mounted filesystem
is_windows_mount() {
    # Check if /workspace is mounted from Windows
    mount | grep -q "/workspace.*9p\|/workspace.*cifs\|/workspace.*drvfs" && return 0
    
    # Alternative check: try to chmod a test file
    local test_file="/tmp/chmod_test_$$"
    touch "$test_file" 2>/dev/null
    chmod 000 "$test_file" 2>/dev/null
    local can_chmod=$?
    rm -f "$test_file" 2>/dev/null
    
    # If we can chmod in /tmp but not in /workspace, it's likely a Windows mount
    if [ $can_chmod -eq 0 ]; then
        test_file="/workspace/.chmod_test_$$"
        touch "$test_file" 2>/dev/null
        chmod 000 "$test_file" 2>/dev/null
        local workspace_chmod=$?
        rm -f "$test_file" 2>/dev/null
        [ $workspace_chmod -ne 0 ] && return 0
    fi
    
    return 1
}

# Function to run tests with appropriate skips
run_terraform_tests() {
    local test_args="$@"
    
    if is_windows_mount; then
        echo "⚠️  Detected Windows filesystem mount - some permission-based tests will be skipped"
        echo ""
        
        # Tests that fail on Windows mounts due to permission issues
        local skip_tests=(
            "TestFileExists"  # Requires chmod to make files unreadable
            "TestFileBase64Sha256"  # May have permission issues
            "TestFileBase64Sha512"  # May have permission issues
            "TestFileMd5"  # May have permission issues
            "TestFileSha1"  # May have permission issues
            "TestFileSha256"  # May have permission issues
            "TestFileSha512"  # May have permission issues
        )
        
        # Build skip pattern
        local skip_pattern=""
        for test in "${skip_tests[@]}"; do
            if [ -z "$skip_pattern" ]; then
                skip_pattern="$test"
            else
                skip_pattern="$skip_pattern|$test"
            fi
        done
        
        # Run tests with skip pattern
        if [ -n "$skip_pattern" ]; then
            echo "Skipping tests that require Unix permissions: $skip_pattern"
            go test -skip "($skip_pattern)" $test_args
        else
            go test $test_args
        fi
    else
        # Normal test run
        go test $test_args
    fi
}

# Export function for use in aliases
export -f is_windows_mount
export -f run_terraform_tests

# Alias for running tests with workarounds
alias tftest-safe='cd /workspace/terraform && run_terraform_tests -short -timeout 10m ./...'