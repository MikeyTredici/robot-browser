*** Settings ***
Documentation     Global common imports for all test suites
...               Import this file to get all essential resources and environment configuration
...
...               Usage in tests:
...               Resource    ../../resources/common/common_imports.resource
...
...               Default: Uses dev environment
...               Override: robot --variable ENVIRONMENT:staging tests/

# Core browser management
Resource          ./browser_utils.resource

# Page objects (add more as framework grows)
Resource          ../pages/login_page.resource

# Assertions (add more as framework grows)
Resource          ../assertions/auth_assertions.resource

# Environment configuration - dynamically loaded based on ENVIRONMENT variable
Variables         ../../config/environments/${ENVIRONMENT}.yaml

*** Variables ***
# Default environment for local IDE runs
${ENVIRONMENT}    dev
