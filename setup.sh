#!/usr/bin/env bash
# Create streamlit config directory and set server to enable CORS for Heroku
mkdir -p .streamlit
cat > .streamlit/config.toml <<EOF
[server]
headless = true
enableCORS = false
port = ${PORT:-8501}

[global]
showWarningOnDirectExecution = false
EOF

# (No-op return)
exit 0