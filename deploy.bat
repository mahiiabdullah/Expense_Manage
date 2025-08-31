@echo off
REM 🚀 One-click deployment script for Windows

echo 🔥 Building Expense Tracker...
flutter build web --release

echo.
echo 📦 Build complete! Deploy the 'build/web' folder to:
echo   • Vercel: drag ^& drop to vercel.com
echo   • Netlify: drag ^& drop to netlify.com
echo   • Firebase: firebase deploy

echo.
echo ✅ Done! Your app is ready to deploy.
pause
