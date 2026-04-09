*** Settings ***
Library    SeleniumLibrary
Resource   env.robot

*** Variables ***
${LOGIN_URL}         ${BASE_URL}/login
${HOME_URL}          ${BASE_URL}/
# Selectors
${INPUT_EMAIL}       xpath://input[@type="email"]
${INPUT_PASSWORD}    xpath://input[@type="password"]
${BTN_LOGIN}         xpath://button[@type="submit"]
${BTN_SPINNER}       xpath://button[@type="submit"]//svg
${LNK_FORGOT_PASS}    xpath://a[contains(@href, "forgot-password")]
${LBL_SUCCESS}       xpath://h1[contains(text(), "Hương vị")]
${HOME_SEARCH_BAR}   xpath://input[contains(@placeholder, "Tìm")]
${ERR_BOX}           xpath://div[contains(@class, "bg-red-50") or contains(@class, "text-red-600")]

*** Keywords ***
Open Browser To Login Page
    [Arguments]    ${url}=${LOGIN_URL}
    Open Browser    ${url}    ${BROWSER}
    # Ép trình duyệt sử dụng tiếng Việt để khớp với các kịch bản test Locale VI
    Execute JavaScript    document.cookie = "language=vi; path=/";
    Execute JavaScript    localStorage.setItem("language", "vi");
    Reload Page
    Maximize Browser Window
    Wait Until Element Is Visible    ${INPUT_EMAIL}    timeout=10s

Input Credentials
    [Arguments]    ${email}    ${password}
    Wait Until Element Is Visible    ${INPUT_EMAIL}    timeout=15s
    Wait Until Element Is Enabled    ${INPUT_EMAIL}    timeout=5s
    Sleep    0.5s
    Input Text    ${INPUT_EMAIL}    ${email}
    
    Wait Until Element Is Enabled    ${INPUT_PASSWORD}    timeout=5s
    Input Text    ${INPUT_PASSWORD}    ${password}

Complete CAPTCHA
    [Documentation]    In local dev, Turnstile might auto-pass or use a demo key. 
    Sleep    2s
    Wait Until Element Is Enabled    ${BTN_LOGIN}    timeout=10s

Submit Login
    Click Button    ${BTN_LOGIN}

Verify Success Redirection
    [Arguments]    ${expected_url}=${HOME_URL}
    Wait Until Location Is    ${expected_url}    timeout=20s
    IF    '${expected_url}' == '${HOME_URL}'
        Wait Until Element Is Visible    ${HOME_SEARCH_BAR}    timeout=15s
    END

Verify No Error Message
    Page Should Not Contain Element    ${ERR_BOX}

Verify Error Message
    [Arguments]    ${expected_msg}
    Wait Until Page Contains    ${expected_msg}    timeout=15s
    Element Should Be Visible    ${ERR_BOX}

Click Forgot Password
    Click Link    ${LNK_FORGOT_PASS}

Verify Page Contains Label
    [Arguments]    ${text}
    Page Should Contain    ${text}

Verify Input Placeholder
    [Arguments]    ${locator}    ${expected_placeholder}
    ${actual}=    Get Element Attribute    ${locator}    placeholder
    Should Be Equal    ${actual}    ${expected_placeholder}

Verify Button Is Disabled
    [Arguments]    ${locator}
    Element Should Be Disabled    ${locator}

Verify Loading State
    [Documentation]    Kiểm tra xem spinner có xuất hiện khi nhấn button không
    # Sử dụng chân thực hơn bằng cách đợi element xuất hiện trong tích tắc
    Wait Until Element Is Visible    ${BTN_SPINNER}    timeout=5s
    Page Should Contain Element    ${BTN_SPINNER}

Mock Network Failure
    [Documentation]    Giả lập lỗi kết nối (Network Error) bằng cách chặn request Auth
    Execute JavaScript    window._originalFetch = window.fetch; window.fetch = function(u, o) { if (u.toString().includes('/api/auth')) { return Promise.reject(new TypeError('Failed to fetch')); } return window._originalFetch(u, o); };

Restore Network
    [Documentation]    Khôi phục lại hàm fetch nguyên bản bằng cách reload trang hoặc gán lại
    Reload Page

Set Language To Vietnamese
    [Documentation]    Thiết lập ngôn ngữ hiển thị sang tiếng Việt
    Execute JavaScript    document.cookie = "language=vi; path=/";
    Execute JavaScript    localStorage.setItem("language", "vi");
    Reload Page

Login To System
    [Arguments]    ${email}    ${password}
    Go To    ${LOGIN_URL}
    Wait Until Element Is Visible    ${INPUT_EMAIL}    timeout=10s
    Input Credentials    ${email}    ${password}
    Submit Login
    Verify Success Redirection
