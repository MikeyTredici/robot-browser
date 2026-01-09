*** Settings ***
Documentation     Common imports for authentication test suite
...               All authentication tests should import only this file
...               Imports the global common_imports.resource which handles environment configuration

# Import global common resources (includes browser_utils, pages, assertions, and environment YAML)
Resource          ../../resources/common/common_imports.resource
