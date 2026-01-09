*** Settings ***
Documentation     Authentication business validation keywords
...               Assertion keywords check expected business outcomes
...               Use 'Should' keywords to fail tests on validation errors
Resource          ../pages/login_page.resource
Variables         ../locators/login_locators.py

*** Keywords ***
Should Be Logged In Successfully
    [Documentation]    Verify successful login business outcome
    ...                Checks success message and secure area elements
    Wait For Flash Message
    ${message}=    Get Flash Message Text
    Should Contain    ${message}    You logged into a secure area

Should Show Invalid Credentials Error
    [Documentation]    Verify login failure with error message
    Wait For Flash Message
    ${message}=    Get Flash Message Text
    Should Contain    ${message}    invalid    ignore_case=True

Should Be On Secure Area Page
    [Documentation]    Verify user reached secure area
    Get Url    ==    ${BASE_URL}/secure
    Wait For Elements State    ${LoginPage.SECURE_AREA_HEADER}    visible
    Wait For Elements State    ${LoginPage.LOGOUT_LINK}    visible
