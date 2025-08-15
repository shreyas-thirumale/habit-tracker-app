# Automated Deployment Documentation

This document describes the automated deployment setup for the Habit Tracker App using GitHub Actions.

## Overview

The application uses a **branch-based deployment strategy**:
- **`main` branch** → Production deployment
- **`dev` branch** → Development deployment
- **Pull Requests** → CI/CD pipeline with tests and security scans

## Deployment Workflows

### 1. Production Deployment (`deploy-production.yml`)

**Trigger:** Push to `main` branch or manual workflow dispatch

**What it deploys:**
- Flutter web frontend to Firebase Hosting (production)
- Firebase Cloud Functions to production project
- Firestore security rules and indexes to production

**Environment:** Production Firebase project

### 2. Development Deployment (`deploy-development.yml`)

**Trigger:** Push to `dev` branch or manual workflow dispatch

**What it deploys:**
- Flutter web frontend to Firebase Hosting (development)
- Firebase Cloud Functions to development project
- Firestore security rules and indexes to development

**Environment:** Development Firebase project

### 3. Continuous Integration (`ci.yml`)

**Trigger:** Push to `main`/`dev` branches or Pull Requests

**What it does:**
- Runs Flutter tests and analysis
- Runs backend tests and linting
- Performs security vulnerability scanning
- Builds Flutter web application

## Prerequisites

### 1. GitHub Repository Setup

- Repository must have GitHub Actions enabled
- Branch protection rules recommended for `main` branch

### 2. Firebase Projects

You need **two separate Firebase projects**:
- **Production project** (e.g., `habit-tracker-prod`)
- **Development project** (e.g., `habit-tracker-dev`)

### 3. Firebase Service Account Tokens

Generate Firebase CI tokens for both projects:

```bash
# For production
firebase login:ci --project production-project-id

# For development  
firebase login:ci --project dev-project-id
```

### 4. GitHub Secrets

Add these secrets to your GitHub repository (`Settings` → `Secrets and variables` → `Actions`):

| Secret Name | Description | Example |
|-------------|-------------|---------|
| `FIREBASE_TOKEN` | Production Firebase CI token | `1//...` |
| `FIREBASE_DEV_TOKEN` | Development Firebase CI token | `1//...` |

## Configuration

### 1. Update Project IDs

In the workflow files, replace the placeholder project IDs:

**Production workflow:**
```yaml
firebase deploy --only hosting --project production-project-id
```

**Development workflow:**
```yaml
firebase deploy --only hosting --project dev-project-id
```

### 2. Environment-Specific Configuration

The development build includes environment flags:
```yaml
flutter build web --release --dart-define=ENVIRONMENT=development
```

### 3. Firebase Configuration Files

Ensure you have separate Firebase configuration files for each environment:

- `backend/firebase.json` (production)
- `backend/firebase.dev.json` (development)

## Workflow Execution

### Automatic Deployment

1. **Push to `main`** → Triggers production deployment
2. **Push to `dev`** → Triggers development deployment
3. **Pull Request** → Triggers CI pipeline (no deployment)

### Manual Deployment

You can manually trigger deployments from the GitHub Actions tab:
1. Go to `Actions` tab in your repository
2. Select the desired workflow
3. Click `Run workflow`
4. Choose the branch and click `Run workflow`

## Deployment Process

### Frontend Deployment
1. Checkout code
2. Setup Flutter environment
3. Install dependencies
4. Build Flutter web application
5. Deploy to Firebase Hosting

### Backend Deployment
1. Checkout code
2. Setup Node.js environment
3. Install dependencies
4. Deploy Cloud Functions
5. Deploy Firestore rules and indexes

## Monitoring and Troubleshooting

### 1. Workflow Status

Monitor deployment status in the GitHub Actions tab:
- ✅ Green: Success
- ❌ Red: Failure
- 🟡 Yellow: In progress

### 2. Deployment Logs

View detailed logs for each step:
1. Click on the workflow run
2. Click on the specific job
3. Click on individual steps to see logs

### 3. Common Issues

**Firebase Token Issues:**
- Ensure tokens are valid and not expired
- Check if tokens have proper permissions

**Build Failures:**
- Verify Flutter and Node.js versions
- Check dependency compatibility
- Review error logs for specific issues

**Deployment Failures:**
- Verify Firebase project configuration
- Check if Firebase CLI is properly configured
- Ensure proper permissions for the service account

## Security Considerations

### 1. Token Security
- Never commit Firebase tokens to version control
- Use GitHub Secrets for all sensitive information
- Rotate tokens regularly

### 2. Branch Protection
- Enable branch protection for `main` branch
- Require status checks to pass before merging
- Require pull request reviews

### 3. Security Scanning
- Trivy vulnerability scanner runs on every PR
- Results are uploaded to GitHub Security tab
- Review and address security findings

## Best Practices

### 1. Development Workflow
1. Create feature branch from `dev`
2. Make changes and test locally
3. Push to feature branch
4. Create PR to `dev` branch
5. After review, merge to `dev` (triggers dev deployment)
6. Create PR from `dev` to `main`
7. After review, merge to `main` (triggers production deployment)

### 2. Testing
- Always run tests locally before pushing
- Ensure CI pipeline passes before merging
- Test in development environment before production

### 3. Monitoring
- Monitor deployment success rates
- Set up notifications for deployment failures
- Regular review of security scan results

## Support and Maintenance

### 1. Updating Workflows
- Workflows are versioned with the code
- Update workflows when updating dependencies
- Test workflow changes in development first

### 2. Troubleshooting
- Check GitHub Actions documentation
- Review Firebase deployment logs
- Consult team members for complex issues

### 3. Documentation Updates
- Keep this document updated with changes
- Document any custom configurations
- Share knowledge with team members

---

**Last Updated:** $(date)
**Version:** 1.0.0
