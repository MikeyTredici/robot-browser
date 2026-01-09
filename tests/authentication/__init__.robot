*** Settings ***
Documentation     Authentication test suite
...               Tests for login, logout, and password management
...
...               Suite Setup: Initialize browser once (expensive operation)
...               Test Setup: Fresh context per test (cheap, isolation)
...               Suite Teardown: Close all browsers

Resource          ./common.resource

Suite Setup       Setup Authentication Test Suite
Suite Teardown    Teardown Authentication Test Suite

Force Tags        authentication

*** Keywords ***
Setup Authentication Test Suite
    [Documentation]    Initialize browser for all authentication tests
    Log    Starting Authentication Test Suite    console=yes
    Initialize Browser For Suite

Teardown Authentication Test Suite
    [Documentation]    Cleanup after all authentication tests
    Log    Completing Authentication Test Suite    console=yes
    Close Browser    ALL
