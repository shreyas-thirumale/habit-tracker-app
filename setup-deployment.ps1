# Habit Tracker App - Deployment Setup Script
# This script helps set up automated deployment using GitHub Actions

Write-Host "🚀 Habit Tracker App - Deployment Setup" -ForegroundColor Green
Write-Host "=============================================" -ForegroundColor Green
Write-Host ""

# Check if git is available
try {
    $gitVersion = git --version
    Write-Host "✅ Git found: $gitVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ Git not found. Please install Git first." -ForegroundColor Red
    exit 1
}

# Check if Firebase CLI is available
try {
    $firebaseVersion = firebase --version
    Write-Host "✅ Firebase CLI found: $firebaseVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ Firebase CLI not found. Installing..." -ForegroundColor Yellow
    Write-Host "Please run: npm install -g firebase-tools" -ForegroundColor Yellow
    Write-Host "Then run this script again." -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "📋 Setup Steps:" -ForegroundColor Cyan
Write-Host "1. Create two Firebase projects (production and development)" -ForegroundColor White
Write-Host "2. Generate Firebase CI tokens" -ForegroundColor White
Write-Host "3. Add GitHub secrets" -ForegroundColor White
Write-Host "4. Update project IDs in workflow files" -ForegroundColor White
Write-Host ""

# Step 1: Firebase Projects
Write-Host "🔧 Step 1: Firebase Projects" -ForegroundColor Yellow
Write-Host "You need to create two Firebase projects:" -ForegroundColor White
Write-Host "  - Production project (e.g., habit-tracker-prod)" -ForegroundColor White
Write-Host "  - Development project (e.g., habit-tracker-dev)" -ForegroundColor White
Write-Host ""

# Step 2: Generate Tokens
Write-Host "🔑 Step 2: Generate Firebase CI Tokens" -ForegroundColor Yellow
Write-Host "Run these commands for each project:" -ForegroundColor White
Write-Host ""
Write-Host "For Production:" -ForegroundColor Cyan
Write-Host "  firebase login:ci --project YOUR_PRODUCTION_PROJECT_ID" -ForegroundColor White
Write-Host ""
Write-Host "For Development:" -ForegroundColor Cyan
Write-Host "  firebase login:ci --project YOUR_DEV_PROJECT_ID" -ForegroundColor White
Write-Host ""

# Step 3: GitHub Secrets
Write-Host "🔐 Step 3: Add GitHub Secrets" -ForegroundColor Yellow
Write-Host "1. Go to your GitHub repository" -ForegroundColor White
Write-Host "2. Click Settings → Secrets and variables → Actions" -ForegroundColor White
Write-Host "3. Add these secrets:" -ForegroundColor White
Write-Host "   - FIREBASE_TOKEN (production token)" -ForegroundColor White
Write-Host "   - FIREBASE_DEV_TOKEN (development token)" -ForegroundColor White
Write-Host ""

# Step 4: Update Project IDs
Write-Host "📝 Step 4: Update Project IDs" -ForegroundColor Yellow
Write-Host "Update these files with your actual project IDs:" -ForegroundColor White
Write-Host "  - .github/workflows/deploy-production.yml" -ForegroundColor White
Write-Host "  - .github/workflows/deploy-development.yml" -ForegroundColor White
Write-Host ""

# Check if workflows exist
$productionWorkflow = ".github/workflows/deploy-production.yml"
$developmentWorkflow = ".github/workflows/deploy-development.yml"

if (Test-Path $productionWorkflow) {
    Write-Host "✅ Production workflow found" -ForegroundColor Green
} else {
    Write-Host "❌ Production workflow not found" -ForegroundColor Red
}

if (Test-Path $developmentWorkflow) {
    Write-Host "✅ Development workflow found" -ForegroundColor Green
} else {
    Write-Host "❌ Development workflow not found" -ForegroundColor Red
}

Write-Host ""
Write-Host "🎯 Next Steps:" -ForegroundColor Cyan
Write-Host "1. Complete the setup steps above" -ForegroundColor White
Write-Host "2. Push to 'dev' branch to test development deployment" -ForegroundColor White
Write-Host "3. Push to 'main' branch to test production deployment" -ForegroundColor White
Write-Host ""

Write-Host "📚 Documentation:" -ForegroundColor Cyan
Write-Host "See DEPLOYMENT.md for detailed information" -ForegroundColor White
Write-Host ""

Write-Host "🚀 Ready to deploy!" -ForegroundColor Green
Write-Host "Push to your branches to trigger automated deployments." -ForegroundColor White
