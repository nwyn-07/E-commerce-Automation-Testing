*** Settings ***
Documentation     Suite kiểm thử tự động cho luồng Giao dịch / Thanh toán (Checkout)
Library           SeleniumLibrary
Resource          ../keywords/env.robot
Resource          ../keywords/checkout_keywords.robot
Resource          ../keywords/login_keywords.robot
Resource          ../keywords/search_keywords.robot
Resource          ../keywords/cart_keywords.robot

Suite Setup       Run Keywords    Open Browser    ${BASE_URL}    ${BROWSER}    options=${BROWSER_OPTIONS}
...               AND             Set Window Size    1600    900
...               AND             Set Language To Vietnamese
...               AND             cart_keywords.Login To System    ${EMAIL}    ${PASSWORD}
...               AND             Sleep    2s
Suite Teardown    Close Browser

Test Setup        Go To    ${BASE_URL}

*** Variables ***
# Test Data
${VALID_NAME}     Nguyễn Văn Khách Hàng
${VALID_EMAIL}    democheckout@dev.com
${VALID_PHONE}    +14081234567
${VALID_ADDR}     123 Đường Tự Động
${VALID_CITY}     California
${VALID_STATE}    California
${VALID_ZIP}      90001
${INVALID_PHONE}  abcxyz123

*** Test Cases ***

TC01: Đặt hàng Pickup thành công (Mock Success)
    [Documentation]    Mock quy trình thanh toán thành công sau khi Submit Order.
    Add First Product To Cart From List
    Proceed To Checkout From Mini Cart
    Select Delivery Method    pickup
    Fill Checkout Form    fullname=${VALID_NAME}    phone=${VALID_PHONE}    email=${VALID_EMAIL}
    
    # 1. Nhấn nút Submit để tạo session ở Backend
    Click Element    ${BTN_SUBMIT_PAYMENT}
    Wait Until Element Is Visible    xpath://button[contains(@disabled, "")]    timeout=10s
    
    # 2. Mock Redirect (Bypass Stripe)
    Mock Stripe Success Redirect
    
    # 3. Kiểm tra kết quả thành công trên UI
    Capture Page Screenshot    tc01_order_success.png

TC02: Đặt hàng online thành công (Standard) (Mock Success)
    [Documentation]    Nhập full địa chỉ và chọn Giao hàng tiêu chuẩn. Mock kết quả thành công.
    Add First Product To Cart From List
    Proceed To Checkout From Mini Cart
    Select Delivery Method    standard
    Fill Checkout Form    fullname=${VALID_NAME}    phone=${VALID_PHONE}    email=${VALID_EMAIL}    address=${VALID_ADDR}    city=${VALID_CITY}    state=${VALID_STATE}    zipcode=${VALID_ZIP}
    
    # 1. Nhấn nút Submit
    Click Element    ${BTN_SUBMIT_PAYMENT}
    Wait Until Element Is Visible    xpath://button[contains(@disabled, "")]    timeout=5s
    
    # 2. Mock Redirect (Bypass Stripe)
    Mock Stripe Success Redirect
    
    # 3. Kiểm tra kết quả
    Capture Page Screenshot    tc02_standard_success.png

TC03: Bỏ trống họ tên
    [Documentation]    Làm trống họ tên xem có bắn lỗi Required không.
    Add First Product To Cart From List
    Proceed To Checkout From Mini Cart
    Select Delivery Method    pickup
    Fill Checkout Form    fullname=${EMPTY}    phone=${VALID_PHONE}    email=${VALID_EMAIL}    address=${VALID_ADDR}    city=${VALID_CITY}    state=${VALID_STATE}    zipcode=${VALID_ZIP}
    Sleep    0.5s
    Click Element    ${BTN_SUBMIT_PAYMENT}
    Wait Until Page Contains    Vui lòng điền đầy đủ thông tin    timeout=5s

TC04: Bỏ trống số điện thoại
    [Documentation]    Làm trống dòng Phone xem form error hiện không.
    Add First Product To Cart From List
    Proceed To Checkout From Mini Cart
    Select Delivery Method    pickup
    Fill Checkout Form    fullname=${VALID_NAME}    phone=${EMPTY}    email=${VALID_EMAIL}    address=${VALID_ADDR}    city=${VALID_CITY}    state=${VALID_STATE}    zipcode=${VALID_ZIP}
    Sleep    0.5s
    Click Element    ${BTN_SUBMIT_PAYMENT}
    Wait Until Page Contains    Vui lòng điền đầy đủ thông tin    timeout=5s

TC05: Sai định dạng số điện thoại
    [Documentation]    Gõ sai định dạng SDT để test regex/validation.
    Add First Product To Cart From List
    Proceed To Checkout From Mini Cart
    Select Delivery Method    pickup
    Fill Checkout Form    fullname=${VALID_NAME}    phone=${INVALID_PHONE}    email=${VALID_EMAIL}    address=${VALID_ADDR}    city=${VALID_CITY}    state=${VALID_STATE}    zipcode=${VALID_ZIP}
    Sleep    0.5s
    Click Element    ${BTN_SUBMIT_PAYMENT}
    Wait Until Page Contains    Số điện thoại không hợp lệ    timeout=5s

TC06: Bỏ trống địa chỉ giao hàng
    [Documentation]    Chọn Standard nhưng không điền địa chỉ.
    Add First Product To Cart From List
    Proceed To Checkout From Mini Cart
    Select Delivery Method    standard
    Fill Checkout Form    fullname=${VALID_NAME}    phone=${VALID_PHONE}    email=${VALID_EMAIL}    address=${EMPTY}    city=${VALID_CITY}    state=${VALID_STATE}    zipcode=${VALID_ZIP}
    Sleep    0.5s
    Click Element    ${BTN_SUBMIT_PAYMENT}
    Wait Until Page Contains    Vui lòng điền đầy đủ thông tin    timeout=5s

TC07: Đổi phương thức nhận hàng liên tục
    [Documentation]    Xác minh nút Submit thay đổi Context và không văng lỗi khi hoán đổi Pickup/Standard. Đồng thời giá tiền thay đổi (Phí Ship).
    Add First Product To Cart From List
    Proceed To Checkout From Mini Cart
    Select Delivery Method    pickup
    ${price_pickup}=    Get Text    ${SUMMARY_TOTAL_PRICE}
    
    Select Delivery Method    standard
    ${price_standard}=    Get Text    ${SUMMARY_TOTAL_PRICE}
    
    Should Not Be Equal    ${price_pickup}    ${price_standard}

TC08: Sản phẩm hết hàng khi đặt
    [Documentation]    Đặt hàng khi SL Tồn kho mấp mé. (Đang chờ Backend API error rules).
    [Tags]    skip
    No Operation

TC09: Thanh toán online thất bại (Hủy từ Stripe)
    [Documentation]    Khách hàng ấn Back quay về từ trang Stripe, tạo lỗi Hủy thanh toán.
    cart_keywords.Add First Product To Cart From List
    cart_keywords.Proceed To Checkout From Mini Cart
    # Mô phỏng User quay lại URL bằng query param ?cancelled=true
    Go To    ${CHECKOUT_URL}?cancelled=true
    Location Should Contain    /checkout
    Wait Until Element Is Visible    ${TOAST_INFO}    timeout=10s
    ${msg}=    Get Text    ${TOAST_INFO}
    Should Contain    ${msg}    đã hủy

TC10: Click nhiều lần nút đặt hàng
    [Documentation]    Test Spam Click bằng JS chặn gửi Request rác.
    cart_keywords.Add First Product To Cart From List
    cart_keywords.Proceed To Checkout From Mini Cart
    Select Delivery Method    pickup
    Input Text    ${INPUT_NAME_FIELD}    Nguyễn Spam
    Input Text    ${INPUT_PHONE_FIELD}    0987654321
    
    Scroll Element Into View    ${BTN_SUBMIT_PAYMENT}
    # Dùng JS lấy nút và click liên thanh 5 nhát
    Execute Javascript    
    ...    var btn = document.evaluate('//button[contains(., "Thanh toán")]', document, null, XPathResult.FIRST_ORDERED_NODE_TYPE, null).singleNodeValue;
    ...    if(btn) { for(let i=0; i<5; i++){ btn.click(); } }
    
    # Verify rằng nút lập tức chuyển sang disabled
    Wait Until Element Is Visible    xpath://button[@disabled]    timeout=5s
