# shellcheck shell=bash
# A prebuilt Logos Basecamp with its QML inspector, so agents can run a module
# in the real app and drive it as a user would.
link_bin ca-basecamp
link_bin ca-session-start
link_bin ca-basecamp-build
install_skill verify-basecamp-app

# If the deadline cuts this short, ca-session-start resumes it.
"$CA_DIR/bin/ca-basecamp-build"
