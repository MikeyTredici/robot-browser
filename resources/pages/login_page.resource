*** Settings ***
Documentation     Login page interaction keywords
...               Page objects handle UI interactions only
...               No browser initialization, no assertions
Variables         ../locators/login_locators.py

*** Keywords ***
Navigate To Login Page
    [Documentation]    Navigate to login page
    ...                Assumes browser context already exists
    Go To    ${BASE_URL}/login
    Wait For Load State    domcontentloaded

Input Username
    [Documentation]    Enter username into login form
    [Arguments]    ${username}
    Fill Text    ${LoginPage.USERNAME_INPUT}    ${username}

Input Password
    [Documentation]    Enter password into login form
    [Arguments]    ${password}
    Fill Text    ${LoginPage.PASSWORD_INPUT}    ${password}

Click Login Button
    [Documentation]    Submit login form
    Click    ${LoginPage.LOGIN_BUTTON}

Wait For Flash Message
    [Documentation]    Wait for flash message to appear after login
    Wait For Elements State    ${LoginPage.FLASH_MESSAGE}    visible    timeout=5s

Get Flash Message Text
    [Documentation]    Return flash message text (no assertion)
    ${text}=    Get Text    ${LoginPage.FLASH_MESSAGE}
    RETURN    ${text}
