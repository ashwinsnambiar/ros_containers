#!/bin/bash
set -e

git config --global --add safe.directory '*'

# Optional: Only run rosdep if src exists and is not empty
if [ -d "src" ] && [ "$(ls -A src)" ]; then
    sudo apt-get update
    rosdep update
    rosdep install --from-paths src --ignore-src -r -y
fi

# Run the passed command (e.g., bash)
exec "$@"