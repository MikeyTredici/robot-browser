# Robot Framework Browser Test Automation

Enterprise-grade test automation framework using Robot Framework with Browser library (Playwright) and Page Object Model pattern.

## Quick Start

### Prerequisites

- Python 3.12+ (3.14 works but 3.12 recommended for stability)
- Node.js and npm (for Playwright browsers)

### Installation

```bash
# Install Python dependencies
pip install -r requirements.txt

# Initialize Playwright browsers (~700MB download)
rfbrowser init
```

## Running Tests

### Option 1: Helper Scripts (Recommended)

**Windows PowerShell:**
```powershell
.\run-tests.ps1              # Run all tests in dev (default)
.\run-tests.ps1 staging      # Run all tests in staging
.\run-tests.ps1 dev authentication  # Run specific suite
.\run-tests.ps1 dev "" smoke        # Run smoke-tagged tests
```

**Linux/Mac Bash:**
```bash
chmod +x run-tests.sh        # Make executable (first time only)
./run-tests.sh               # Run all tests in dev (default)
./run-tests.sh staging       # Run all tests in staging
./run-tests.sh dev authentication  # Run specific suite
./run-tests.sh dev tests/ smoke    # Run smoke-tagged tests
```

### Option 2: Direct Robot Command

```bash
# Development (browser visible) - uses default ENVIRONMENT=dev
robot --outputdir results/dev tests/

# Staging (headless) - override ENVIRONMENT variable
robot --variable ENVIRONMENT:staging --outputdir results/staging tests/

# Or explicitly set dev
robot --variable ENVIRONMENT:dev --outputdir results/dev tests/

# Specific suite
robot --variable ENVIRONMENT:dev --outputdir results/dev tests/authentication/

# With tags
robot --variable ENVIRONMENT:dev --outputdir results/dev --include smoke tests/
```

## Project Structure

```
c:\Projects\robot-browser\
├── .github\workflows\
│   └── test.yml                    # GitHub Actions CI/CD pipeline
├── config\
│   └── environments\
│       ├── dev.yaml                # Dev configuration
│       └── staging.yaml            # Staging configuration
├── libraries\
│   └── __init__.py                 # Custom Python libraries (future)
├── resources\
│   ├── assertions\
│   │   └── auth_assertions.resource  # Business validation keywords
│   ├── common\
│   │   ├── browser_utils.resource    # Browser management
│   │   └── common_imports.resource   # Global common imports + environment loader
│   ├── locators\
│   │   ├── __init__.py
│   │   └── login_locators.py       # Element locators as Python classes
│   └── pages\
│       └── login_page.resource     # Page interaction keywords
├── tests\
│   └── authentication\
│       ├── __init__.robot          # Suite setup/teardown
│       ├── common.resource         # Suite-specific imports
│       └── login_test.robot        # Test cases
├── requirements.txt                # Python dependencies
├── run-tests.ps1                   # PowerShell helper script
├── run-tests.sh                    # Bash helper script
└── README.md                       # This file
```

## Configuration

### How It Works

The framework uses a **dynamic environment loading system**:

1. **common_imports.resource** has a default `${ENVIRONMENT}` variable set to `dev`
2. It loads the environment YAML dynamically: `Variables ../../config/environments/${ENVIRONMENT}.yaml`
3. You can override via command line: `robot --variable ENVIRONMENT:staging tests/`

This means:
- **No --variablefile needed** for local IDE runs (defaults to dev)
- **Easy environment switching** via `--variable ENVIRONMENT:staging`
- **Single source of truth** for all configuration

### Environment Files

Environment-specific settings are in `config/environments/`:

**dev.yaml:**
- Browser visible (HEADLESS: false)
- For local development and debugging
- Uses test credentials

**staging.yaml:**
- Headless mode (HEADLESS: true)
- For CI/CD and pre-production testing
- Same test credentials (demo site)

### Adding New Environments

Create a new YAML file (e.g., `config/environments/prod.yaml`):

```yaml
BASE_URL: https://production.example.com
BROWSER_TYPE: chromium
HEADLESS: true
DEFAULT_TIMEOUT: 60s
# ... other settings
```

Run with:
```bash
robot --variable ENVIRONMENT:prod --outputdir results/prod tests/
```

## Architecture

### Page Object Model (POM)

**Locators** (`resources/locators/*.py`):
- Element locators as Python classes
- Easy IDE autocomplete and refactoring
- Example: `${LoginPage.USERNAME_INPUT}`

**Page Objects** (`resources/pages/*.resource`):
- UI interaction keywords
- No assertions, no browser initialization
- Example: `Input Username`, `Click Login Button`

**Assertions** (`resources/assertions/*.resource`):
- Business validation keywords
- Use Robot's `Should` keywords
- Example: `Should Be Logged In Successfully`

**Tests** (`tests/**/*.robot`):
- Test cases calling page objects and assertions
- Focus on business workflow
- Clear, readable scenarios

### Browser Lifecycle

**Efficient performance + test isolation:**
- **Browser**: Created once per suite (~1-2 seconds)
- **Context**: Fresh per test (~50ms) for isolation
- **Auto-cleanup**: `auto_closing_level=TEST` handles teardown

## CI/CD Integration

### GitHub Actions

The project includes a ready-to-use workflow (`.github/workflows/test.yml`):
- Runs on push/PR to main/develop
- Tests both dev and staging environments
- Uploads test results as artifacts
- Publishes summary to PR

### Other CI Systems

**Jenkins:**
```groovy
stage('Test') {
    sh './run-tests.sh staging'
}
```

**GitLab CI:**
```yaml
test:
  script:
    - pip install -r requirements.txt
    - rfbrowser init chromium
    - ./run-tests.sh staging
  artifacts:
    paths:
      - results/
```

## Development

### Adding New Tests

1. Create test file in appropriate suite directory
2. Import necessary resources
3. Add test setup if needed
4. Write test cases using page objects

Example:
```robot
*** Settings ***
Resource          ../../resources/common/browser_utils.resource
Resource          ../../resources/pages/login_page.resource

Test Setup        Create Fresh Test Context

*** Test Cases ***
My New Test
    Navigate To Login Page
    # ... test steps
```

### Adding New Page Objects

1. Create locators in `resources/locators/page_name_locators.py`
2. Create page resource in `resources/pages/page_name.resource`
3. Add interaction keywords (no assertions)
4. Import locators: `Variables    ../locators/page_name_locators.py`

### Best Practices

- **Keep tests declarative** - Use high-level keywords
- **One assertion per test** - Clear pass/fail criteria
- **No hard waits** - Use Browser library's built-in waits
- **Descriptive names** - Tests should read like documentation
- **Tags** - Use for selective execution (`smoke`, `critical`, etc.)

## Troubleshooting

### Browser not launching

```bash
# Reinitialize browsers
rfbrowser init chromium
```

### Import errors

```bash
# Reinstall dependencies
pip install -r requirements.txt --force-reinstall
```

### PowerShell execution policy

```powershell
# Allow script execution (if needed)
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

## Results

After test execution, view results:
- **log.html** - Detailed execution log with screenshots
- **report.html** - Test summary and statistics
- **output.xml** - Machine-readable results (for CI/CD)

## Framework Features

✅ **Scalable** - Ready for 50+ test files
✅ **Maintainable** - Clear separation of concerns
✅ **Fast** - Browser reuse + context isolation
✅ **Flexible** - Multiple environment support
✅ **CI/CD Ready** - GitHub Actions included
✅ **Industry Standard** - Follows RF best practices

## Support

- [Robot Framework User Guide](https://robotframework.org/robotframework/)
- [Browser Library Documentation](https://marketsquare.github.io/robotframework-browser/)
- [Playwright Documentation](https://playwright.dev/)

## License

This is a template framework - use freely for your projects.
