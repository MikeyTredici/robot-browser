*** Settings ***
Documentation     Login functionality tests
...               Verifies user can authenticate with valid credentials
...
...               Test Setup: Fresh browser context per test
...               Auto Teardown: Context closed automatically (auto_closing_level=TEST)

Resource          ./common.resource

Test Setup        Create Fresh Test Context

*** Test Cases ***
User Can Login With Valid Credentials
    [Documentation]    Verify successful login with valid credentials
    ...                Expected: User reaches secure area with success message
    [Tags]    smoke    positive

    Navigate To Login Page
    Input Username    ${VALID_USERNAME}
    Input Password    ${VALID_PASSWORD}
    Click Login Button
    Should Be Logged In Successfully
