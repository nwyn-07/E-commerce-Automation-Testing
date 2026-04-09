*** Settings ***
Library    SeleniumLibrary
Library    String
Resource   ${CURDIR}/login_keywords.robot


*** Variables ***
${CART_ICON_BTN}        css=nav button svg.lucide-shopping-cart
${CART_COUNT_BADGE}     css=nav button svg.lucide-shopping-cart + span
${MINI_CART_CONTAINER}  xpath://div[contains(@class, "max-w-lg") and contains(@class, "bg-white")]
${MINI_CART_CLOSE_BTN}  xpath://button[.//svg[contains(@class, "lucide-x")]]
${MINI_CART_ITEMS}      xpath://div[contains(@class, "flex gap-4 p-4")]
${MINI_CART_REMOVE_BTN}    css=button svg.lucide-trash-2
${CART_ITEM}            css=div.max-w-lg div.bg-slate-50.rounded-2xl
${REMOVE_ITEM_BTN}      xpath://button[./svg[contains(@class, "lucide-trash")]]
${CHECKOUT_BTN}         xpath://a[contains(@href, "/checkout")]
${VIEW_CART_DETAIL_BTN}    xpath://a[contains(@href, "/cart")]
${QUANTITY_SELECTOR}    xpath://div[contains(@class, "flex items-center")]/button
${TOAST_SUCCESS}        xpath://li[@data-sonner-toast and @data-type="success"]
${TOAST_ERROR}          xpath://li[@data-sonner-toast and @data-type="error"]
${EMAIL}             nhuquynhnguyenthi709@gmail.com
${PASSWORD}          Password1!
${BASE_URL}          http://localhost:3000

# Product Detail Locators
${ADD_TO_CART_DETAIL}   xpath://button[contains(., "Thêm vào giỏ")]
${QUANTITY_INPUT}       xpath://div[contains(@class, "flex items-center")]//span[contains(@class, "font-bold")]

*** Keywords ***
Login To System
    [Arguments]    ${email}=${EMAIL}    ${password}=${PASSWORD}
    Go To    ${LOGIN_URL}
    Input Credentials    ${email}    ${password}
    Complete CAPTCHA
    Submit Login
    Verify Success Redirection
    Verify No Error Message

Add Product To Cart From List
    [Arguments]    ${product_name}
    ${locator}=    Set Variable    xpath://div[@role="article" and contains(., "${product_name}")]//button[contains(@aria-label, "Thêm")]
    Wait Until Element Is Visible    ${locator}    timeout=10s
    Click Element    ${locator}
    Wait Until Element Is Visible    ${TOAST_SUCCESS}    timeout=10s

Add Product To Cart From Detail
    [Arguments]    ${product_name}
    Go To Product Detail    ${product_name}
    Wait Until Element Is Visible    ${ADD_TO_CART_DETAIL}    timeout=10s
    Click Button    ${ADD_TO_CART_DETAIL}
    Wait Until Element Is Visible    ${TOAST_SUCCESS}    timeout=10s

Add First Product To Cart From List
    Go To    ${BASE_URL}/products
    # Chờ trang nạp ổn định (Hydration)
    Sleep    2s
    Wait Until Element Is Visible    xpath:(//div[@role="article"])[1]    timeout=15s
    
    # Lấy tên sản phẩm để verify toast động (Dùng JS để tránh Stale Element)
    ${extracted_name}=    Execute Javascript    return document.querySelector('div[role="article"] h3')?.textContent?.trim()
    Set Test Variable    ${CURRENT_PRODUCT_NAME}    ${extracted_name}
    
    # DÙNG PURE JS HẾT SỨC CẨN THẬN ĐỂ TRÁNH STALE ELEMENT
    Execute Javascript    
    ...    var btn = document.evaluate('(//div[@role="article"])[1]//button[contains(@aria-label, "Thêm")]', document, null, XPathResult.FIRST_ORDERED_NODE_TYPE, null).singleNodeValue;
    ...    if(btn) btn.click();
    
    # Đợi toast xuất hiện
    Wait Until Element Is Visible    ${TOAST_SUCCESS}    timeout=10s

Add First Product To Cart From Detail
    # Không dùng [Arguments] nữa vì mình sẽ lấy động
    Go To    ${BASE_URL}/products
    Wait Until Element Is Visible    xpath:(//div[@role="article"])[1]    timeout=10s
    
    # --- THÊM DÒNG NÀY ĐỂ LẤY TÊN SẢN PHẨM ---
    ${extracted_name}=    Get Text    xpath:(//div[@role="article"])[1]//h3
    Set Test Variable    ${CURRENT_PRODUCT_NAME}    ${extracted_name}
    # ----------------------------------------

    Execute Javascript    document.querySelectorAll('div[role="article"]')[0].click()
    Wait Until Location Contains    /products/    timeout=10s
    Wait Until Element Is Visible    ${ADD_TO_CART_DETAIL}    timeout=10s
    Click Button    ${ADD_TO_CART_DETAIL}
    
    # --- SỬA DÒNG CHECK TOAST ---
    Wait Until Element Is Visible    ${TOAST_SUCCESS}    timeout=10s
    # Dùng Should Contain để chỉ cần chứa tên sản phẩm là PASS
    ${toast_msg}=    Get Text    ${TOAST_SUCCESS}
    Should Contain    ${toast_msg}    ${CURRENT_PRODUCT_NAME}
    Should Contain    ${toast_msg}    vào giỏ hàng

Go To Product Detail
    [Arguments]    ${product_name}
    Go To    ${BASE_URL}/products
    Wait Until Element Is Visible    xpath://div[@role="article" and contains(., "${product_name}")]    timeout=10s
    Click Element    xpath://div[@role="article" and contains(., "${product_name}")]
    Wait Until Location Contains    /products/    timeout=10s

Open Mini Cart
    # 1. Chỉ đợi phần tử tồn tại trong DOM (bỏ qua việc nó có bị che hay không)
    Wait Until Page Contains Element    ${CART_ICON_BTN}    timeout=15s
    
    # 2. Đảm bảo trang được cuộn lên trên cùng
    Execute Javascript    window.scrollTo(0, 0)
    
    # 3. Nghỉ một chút để UI ổn định sau khi thêm hàng
    Sleep    1s
    
    # 4. ÉP CLICK BẰNG JAVASCRIPT
    # Cách này sẽ kích hoạt trực tiếp hàm onClick của React mà không cần quan tâm lớp phủ
    Execute Javascript    
    ...    var btn = document.querySelector('nav button svg.lucide-shopping-cart')?.parentElement 
    ...              || document.querySelector('nav button[aria-label*="giỏ"]');
    ...    if(btn) btn.click();
    Wait Until Element Is Visible    ${MINI_CART_CONTAINER}    timeout=10s

Close Mini Cart
    Click Element    ${MINI_CART_CLOSE_BTN}
    Wait Until Element Is Not Visible    ${MINI_CART_CONTAINER}    timeout=10s

Verify Cart Items Count
    [Arguments]    ${expected_count}
    IF    '${expected_count}' == '0'
        Wait Until Page Does Not Contain Element    ${CART_COUNT_BADGE}    timeout=10s
    ELSE
        Wait Until Element Contains    ${CART_COUNT_BADGE}    ${expected_count}    timeout=10s
        # Dùng nguyên thuỷ JS textContent để bypass bộ lọc Stale Element của Selenium khi Framer motion chớp nháy
        ${count}=    Execute Javascript    return document.querySelector('nav button svg.lucide-shopping-cart + span')?.textContent?.trim()
        Should Be Equal As Strings    ${count}    ${expected_count}
    END

Update Item Quantity In Mini Cart
    [Arguments]    ${index}    ${change}
    # change can be "plus" or "minus"
    # Sử dụng JS để click dựa trên CSS Selector thay vì XPath SVG (tránh SVGAnimatedString error)
    Execute Javascript    
    ...    var btn = document.querySelector('div.space-y-3 > div:nth-child(${index}) button svg.lucide-${change}')?.parentElement;
    ...    if(btn) btn.click();
    Sleep    1.5s

Remove Item From Mini Cart
    [Arguments]    ${index}
    Execute Javascript    
    ...    var btn = document.querySelector('div.space-y-3 > div:nth-child(${index}) button svg.lucide-trash-2')?.parentElement;
    ...    if(btn) btn.click();
    # Đợi thông báo thành công (Toast) hiện lên
    Wait Until Element Is Visible    ${TOAST_SUCCESS}    timeout=10s
    
    # Nghỉ 1.5 giây để animation "Xóa" hoàn tất và UI chuyển sang thông báo trống
    Sleep    1.5s

Verify Mini Cart Empty
    # 1. Đợi thông báo "GIỎ HÀNG TRỐNG" xuất hiện rõ ràng
    Wait Until Element Is Visible    xpath://*[contains(translate(., 'TRỐNG', 'trống'), 'trống')]    timeout=10s
    # 2. Kiểm tra nút "Tiếp tục mua sắm" hiện ra (để xác nhận UI đã chuyển sang trạng thái trống)
    Element Should Be Visible    xpath://button[contains(., "Tiếp tục mua sắm")]
    
    # 3. Kiểm tra Badge số lượng trên Header đã bị xóa khỏi DOM (Vì React render badge chỉ khi count > 0)
    Wait Until Page Does Not Contain Element    ${CART_COUNT_BADGE}    timeout=5s
    
    # 4. Kiểm tra chắc chắn không còn phần tử sản phẩm cũ trong mã nguồn
    Page Should Not Contain Element    ${CART_ITEM}


Proceed To Checkout From Mini Cart
    Open Mini Cart
    Wait Until Element Is Visible    ${CHECKOUT_BTN}    timeout=10s
    Sleep    1s
    
    # Click chuyển sang trang Checkout
    Execute Javascript    document.evaluate('(//a[contains(@href, "/checkout")])[1]', document, null, XPathResult.FIRST_ORDERED_NODE_TYPE, null).singleNodeValue.click()
    Wait Until Location Contains    /checkout    timeout=10s
    Wait Until Page Contains    Thông tin giao hàng   timeout=15s
    Wait Until Element Is Visible    xpath://button[contains(., "Thanh toán")]    timeout=10s
    
    # Bắt lại ảnh màn hình UI trang Checkout để coi chứng thực
    Capture Page Screenshot    checkout_ui.png
    
    # Tăng thời gian chờ lên 3s để bạn (nếu chạy có giao diện) kịp ngắm nhìn UI
    Sleep    3s

Verify Toast Success Contains
    [Arguments]    ${partial_text}=vào giỏ hàng
    Wait Until Element Is Visible    ${TOAST_SUCCESS}    timeout=10s
    # Đợi 1 chút để text kịp render đầy đủ vào element
    Sleep    0.5s 
    ${actual_msg}=    Get Text    ${TOAST_SUCCESS}
    # Lệnh này sẽ giúp bạn không bị lỗi khi Toast có thêm tên sản phẩm hay chữ "Hoàn tác"
    Should Contain    ${actual_msg}    ${partial_text}

Verify Toast Error Contains
    [Arguments]    ${partial_text}
    Wait Until Element Is Visible    ${TOAST_ERROR}    timeout=10s
    Sleep    0.5s
    ${actual_msg}=    Get Text    ${TOAST_ERROR}
    Should Contain    ${actual_msg}    ${partial_text}
