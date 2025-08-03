#!/bin/bash
set -e

echo "Starting Flutter web build process..."

# Set Flutter version
FLUTTER_VERSION="3.24.5"
FLUTTER_DIR="/tmp/flutter"

# Download and setup Flutter if not exists
if [ ! -d "$FLUTTER_DIR" ]; then
  echo "Downloading Flutter $FLUTTER_VERSION..."
  cd /tmp
  wget -q https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz
  tar xf flutter_linux_${FLUTTER_VERSION}-stable.tar.xz
  rm flutter_linux_${FLUTTER_VERSION}-stable.tar.xz
else
  echo "Flutter already downloaded"
fi

# Add Flutter to PATH
export PATH="$FLUTTER_DIR/bin:$PATH"

# Go back to project directory
cd $VERCEL_PROJECT_ROOT || cd .

# Configure Flutter
echo "Configuring Flutter..."
flutter config --no-analytics
flutter config --enable-web

# Verify Flutter installation
echo "Flutter version:"
flutter --version

# Install dependencies
echo "Installing dependencies..."
flutter pub get

# Build web app
echo "Building Flutter web app..."
flutter build web --release --web-renderer html --dart-define=FLUTTER_WEB_USE_SKIA=false

echo "Build completed successfully!"
