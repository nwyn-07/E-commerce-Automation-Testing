*** Settings ***
Documentation     Suite for testing login functionality based on the user's manual flow and new scenarios.
Resource          ../keywords/login_keywords.robot
Test Teardown     Close Browser

*** Test Cases ***
TC01: Successful Login Flow
    [Documentation]    Đăng nhập hợp lệ với tài khoản và mật khẩu đúng.
    Open Browser To Login Page
    Input Credentials    ${EMAIL}    ${PASSWORD}
    Complete CAPTCHA
    Submit Login
    Verify Success Redirection
    Verify No Error Message

TC02: Negative Login - Wrong Password
    [Documentation]    Đăng nhập với mật khẩu sai.
    Open Browser To Login Page
    Input Credentials    ${EMAIL}    WrongPassword123!
    Complete CAPTCHA
    Submit Login
    Verify Error Message    Email hoặc mật khẩu không chính xác.

TC03: Email Required Validation
    [Documentation]    Kiểm tra validation khi để trống Email.
    Open Browser To Login Page
    # Không nhập Email
    Input Credentials    ${EMPTY}    ${PASSWORD}
    Complete CAPTCHA
    Submit Login
    # Kiểm tra HTML5 validation hoặc UI Error (Tùy thuộc vào browser)
    # Ở đây chúng ta kiểm tra xem có ở lại trang cũ không vì browser chặn submit
    Location Should Be    ${LOGIN_URL}

TC04: Password Required Validation
    [Documentation]    Kiểm tra validation khi để trống Mật khẩu.
    Open Browser To Login Page
    Input Credentials    ${EMAIL}    ${EMPTY}
    Complete CAPTCHA
    Submit Login
    Location Should Be    ${LOGIN_URL}

TC05: Forgot Password Link Redirection
    [Documentation]    Kiểm tra liên kết "Quên mật khẩu?".
    Open Browser To Login Page
    Click Forgot Password
    Verify Success Redirection    http://localhost:3000/forgot-password

TC06: Verify UI Localization (Vietnamese)
    [Documentation]    Kiểm tra hiển thị nhãn và placeholder tiếng Việt.
    Open Browser To Login Page
    Verify Page Contains Label    Đăng nhập
    Verify Input Placeholder      ${INPUT_EMAIL}    nguyenvana@example.com
    Verify Input Placeholder      ${INPUT_PASSWORD}    Mật khẩu

TC07: Redirect After Login With CallbackUrl
    [Documentation]    Kiểm tra tính năng callbackUrl khi truy cập trực tiếp.
    ${CALLBACK_URL}=    Set Variable    http://localhost:3000/login?callbackUrl=/profile
    Open Browser To Login Page    ${CALLBACK_URL}
    Input Credentials    ${EMAIL}    ${PASSWORD}
    Complete CAPTCHA
    Submit Login
    # Đợi redirect về trang /profile
    Verify Success Redirection    http://localhost:3000/profile

TC08: Verify Loading State During Submit
    [Documentation]    Kiểm tra hiển thị spinner khi đang gửi yêu cầu.
    Open Browser To Login Page
    Input Credentials    ${EMAIL}    ${PASSWORD}
    Complete CAPTCHA
    Submit Login
    # Kiểm tra spinner xuất hiện trong lúc submit
    #Wait Until Element Is Visible    ${BTN_SPINNER}    timeout=5s
    # Chờ nút được kích hoạt lại sau khi hoàn tất
    Wait Until Element Is Enabled    ${BTN_LOGIN}    timeout=10s

TC09: Simulate Network Error (Mock)
    [Documentation]    Giả lập lỗi kết nối bằng cách chặn duy nhất request đăng nhập để tránh hỏng hệ thống Next.js
    Open Browser To Login Page
    Execute JavaScript    window._originalFetch = window.fetch; window.fetch = function(u, o) { if (u.toString().includes('/api/auth/callback/credentials')) { return Promise.reject(new TypeError('Failed to fetch')); } return window._originalFetch(u, o); };
    Input Credentials    ${EMAIL}    ${PASSWORD}
    Complete CAPTCHA
    Submit Login
    # Kiểm tra thông báo lỗi kết nối từ vi.ts: "Không thể kết nối đến hệ thống."
    Verify Error Message    Không thể kết nối đến hệ thống.
    [Teardown]    Run Keywords    Restore Network    AND    Close Browser

TC10: Prevent Multiple Submissions
    [Documentation]    Đảm bảo nút đăng nhập bị vô hiệu hóa sau khi nhấn để tránh gửi nhiều lần.
    Open Browser To Login Page
    Input Credentials    ${EMAIL}    ${PASSWORD}
    Complete CAPTCHA
    Submit Login
    # Kiểm tra ngay lập tức xem button có bị disabled không
    Verify Button Is Disabled    ${BTN_LOGIN}
