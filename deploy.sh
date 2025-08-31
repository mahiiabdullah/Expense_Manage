#!/bin/bash
# 🚀 One-click deployment script

echo "🔥 Building Expense Tracker..."
flutter build web --release

echo "📦 Build complete! Deploy the 'build/web' folder to:"
echo "  • Vercel: drag & drop to vercel.com"
echo "  • Netlify: drag & drop to netlify.com" 
echo "  • Firebase: firebase deploy"

echo "✅ Done! Your app is ready to deploy."
