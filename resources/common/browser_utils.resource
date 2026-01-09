*** Settings ***
Documentation     Common browser management utilities
Library           Browser    auto_closing_level=TEST

*** Keywords ***
Initialize Browser For Suite
    [Documentation]    Create browser instance for entire suite
    ...                Browser is expensive to create, reuse it across tests
    ...                Context will be created fresh per test for isolation
    ${headless_bool}=    Evaluate    str($HEADLESS).lower() == 'true'
    New Browser    ${BROWSER_TYPE}    headless=${headless_bool}
    Set Browser Defaults

Set Browser Defaults
    [Documentation]    Configure browser timeouts and settings
    Set Browser Timeout    ${DEFAULT_TIMEOUT}

Create Fresh Test Context
    [Documentation]    Create new context for test isolation
    ...                Context is cheap (~50ms), provides clean state per test
    ...                Includes fresh cookies, storage, cache
    New Context    viewport={'width': ${VIEWPORT_WIDTH}, 'height': ${VIEWPORT_HEIGHT}}
    New Page    ${BASE_URL}
