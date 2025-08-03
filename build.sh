#!/bin/bash

# Download and setup Flutter
if [ ! -d "/vercel/.flutter" ]; then
  echo "Downloading Flutter..."
  git clone -b stable --depth 1 https://github.com/flutter/flutter.git /vercel/.flutter
fi

export PATH="/vercel/.flutter/bin:$PATH"

# Verify Flutter installation
flutter doctor --android-licenses
flutter doctor

# Install dependencies
flutter pub get

# Build web app
flutter build web --release --web-renderer html
