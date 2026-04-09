*** Settings ***
Library    SeleniumLibrary

*** Variables ***
${BROWSER}        Chrome
${URL}            http://localhost:3000/login
${EMAIL}          nhuquynhnguyenthi709@gmail.com
${PASSWORD}       Password1!

*** Test Cases ***
Successful Login Flow
    [Documentation]    Test case for successful login based on the provided steps.
    Open Browser To Login Page
    Input Email    ${EMAIL}
    Input Password    ${PASSWORD}
    Complete CAPTCHA
    Click Login Button
    Verify Login Success
    [Teardown]    Close Browser

*** Keywords ***
Open Browser To Login Page
    Open Browser    ${URL}    ${BROWSER}
    Maximize Browser Window
    Wait Until Page Contains Element    xpath://input[@type="email"]    timeout=10s

Input Email
    [Arguments]    ${email}
    Input Text    xpath://input[@type="email"]    ${email}

Input Password
    [Arguments]    ${password}
    Input Text    xpath://input[@type="password"]    ${password}

Complete CAPTCHA
    [Documentation]    Turnstile demo key passes automatically or requires a simple click if visible.
    ...               In many dev environments, we can skip or wait for the 'isCaptchaValid' state.
    Sleep    2s    # Wait for Turnstile to initialize and auto-verify if using demo key

Click Login Button
    # Explicitly wait for the button to be enabled (Captcha valid)
    Wait Until Element Is Enabled    xpath://button[@type="submit"]    timeout=10s
    Click Button    xpath://button[@type="submit"]

Verify Login Success
    # 1. Check for redirection (Next.js might take a second)
    Sleep    2s
    Location Should Be    http://localhost:3000/
    
    # 2. Check for success message or user info (from auth.loginGreeting: "Xin chào bạn!")
    Wait Until Page Contains    Xin chào bạn!    timeout=10s
    
    # 3. Ensure no error messages are visible
    Page Should Not Contain Element    xpath://div[contains(@class, 'bg-red-50')]
