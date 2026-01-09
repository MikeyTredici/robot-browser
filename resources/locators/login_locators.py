"""Login page element locators

This module defines all element locators for the login page.
Using Python classes allows for IDE autocomplete and easier refactoring.
"""


class LoginPage:
    """Login page locator definitions"""

    # Form fields
    USERNAME_INPUT = "id=username"
    PASSWORD_INPUT = "id=password"
    LOGIN_BUTTON = "css=button[type='submit']"

    # Messages and feedback
    FLASH_MESSAGE = "id=flash"

    # Post-login elements
    LOGOUT_LINK = "//a[contains(text(),'Logout')]"
    SECURE_AREA_HEADER = "css=.example h2"
