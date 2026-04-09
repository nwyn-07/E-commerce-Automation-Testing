*** Settings ***
Library    SeleniumLibrary
Library    String
Resource   ${CURDIR}/login_keywords.robot
Resource   ${CURDIR}/cart_keywords.robot

*** Variables ***
${CHECKOUT_URL}         ${BASE_URL}/checkout
${INPUT_NAME_FIELD}     css=input[autocomplete="name"]
${INPUT_MAIL_FIELD}     css=input[autocomplete="email"]
${INPUT_PHONE_FIELD}    css=input[autocomplete="tel"]
${INPUT_ADDR_FIELD}     css=input[autocomplete="street-address"]
${INPUT_CITY_FIELD}     css=input[autocomplete="address-level2"]
${SELECT_STATE_FIELD}   css=select[autocomplete="address-level1"]
${INPUT_ZIP_FIELD}      css=input[autocomplete="postal-code"]

${RADIO_PICKUP}         xpath://button[contains(., "Đến cửa hàng nhận") or contains(., "Store Pickup")]
${RADIO_STANDARD}       xpath://button[contains(., "Giao hàng tiêu chuẩn") or contains(., "Standard Shipping")]

${BTN_SUBMIT_PAYMENT}   xpath://button[contains(., "Thanh toán qua Stripe") or contains(., "Pay with Stripe")]

${ERROR_MESSAGE_TXT}    xpath://p[contains(@class, "text-red-500")]
${TOAST_INFO}           xpath://li[@data-sonner-toast and @data-type="info"]
${SUMMARY_TOTAL_PRICE}  xpath://div[contains(@class, "font-extrabold") and contains(@class, "text-slate-900")]//span[contains(@class, "font-black")]
${INVALID_PHONE}        abc123

*** Keywords ***
Go To Checkout Page
    Go To    ${CHECKOUT_URL}
    # Dùng h1 linh hoạt hơn cho cả Pickup và Standard
    Wait Until Element Is Visible    xpath://h1[contains(., "Thông tin")]    timeout=15s
    # Cuộn xuống để thấy nút bấm
    Execute Javascript    window.scrollTo(0, document.body.scrollHeight)
    Wait Until Element Is Visible    ${BTN_SUBMIT_PAYMENT}    timeout=10s

Fill Checkout Form
    [Arguments]    ${fullname}=    ${email}=    ${phone}=    ${address}=    ${city}=    ${state}=    ${zipcode}=
    Wait Until Element Is Visible    ${INPUT_NAME_FIELD}    timeout=10s
    
    IF    '${fullname}' != ''
        Input Text    ${INPUT_NAME_FIELD}    ${fullname}
    END
    
    IF    '${email}' != ''
        Input Text    ${INPUT_MAIL_FIELD}    ${email}
    END
    
    IF    '${phone}' != ''
        Input Text    ${INPUT_PHONE_FIELD}    ${phone}
    END

    ${is_address_visible}=    Run Keyword And Return Status    Element Should Be Visible    ${INPUT_ADDR_FIELD}
    IF    ${is_address_visible}
        IF    '${address}' != ''
            Input Text    ${INPUT_ADDR_FIELD}    ${address}
        END
        IF    '${city}' != ''
            Input Text    ${INPUT_CITY_FIELD}    ${city}
        END
        IF    '${zipcode}' != ''
            Input Text    ${INPUT_ZIP_FIELD}    ${zipcode}
        END
    END

Select Delivery Method
    [Arguments]    ${method}=standard
    IF    '${method}' == 'pickup'
        Click Element    ${RADIO_PICKUP}
    ELSE
        Click Element    ${RADIO_STANDARD}
    END
    Sleep    0.5s

Verify Form Error Message
    [Arguments]    ${expected_msg}
    Wait Until Element Is Visible    ${ERROR_MESSAGE_TXT}    timeout=5s
    ${errors}=    Get WebElements    ${ERROR_MESSAGE_TXT}
    ${found}=    Set Variable    ${False}
    FOR    ${err}    IN    @{errors}
        ${text}=    Get Text    ${err}
        ${found}=    Evaluate    '${expected_msg}' in '${text}' or ${found}
    END
    Should Be True    ${found}    Lỗi '${expected_msg}' không xuất hiện!

Submit Order And Wait For Redirect
    Click Element    ${BTN_SUBMIT_PAYMENT}
    # Nút chuyển sang trạng thái Loading (Có hiệu ứng quay hoăc text nháy)
    Wait Until Element Is Visible    xpath://button[contains(@disabled, "")]    timeout=5s
    # Chờ Redirect
    Wait Until Location Does Not Contain    /checkout    timeout=15s

Mock Stripe Success Redirect
    [Documentation]    Giả lập API và redirect về trang thành công (Bypass Stripe & Backend)
    # Hijack fetch để trả về dữ liệu đơn hàng giả khi web gọi API
    Execute Javascript    
    ...    if (!window._originalFetch) window._originalFetch = window.fetch;
    ...    window.fetch = async (url, options) => {
    ...        if (url.includes('/api/user/orders/9999')) {
    ...            return {
    ...                ok: true,
    ...                json: async () => ({
    ...                    id: 9999,
    ...                    status: 'paid',
    ...                    total: 15.00,
    ...                    createdAt: new Date().toISOString(),
    ...                    items: [{
    ...                        id: 1, quantity: 1, price: 15.00,
    ...                        product: { id: 101, name: 'Sản phẩm Mock Success' }
    ...                    }]
    ...                })
    ...            };
    ...        }
    ...        return window._originalFetch(url, options);
    ...    };
    
    # Đi thẳng tới trang success với ID giả
    Go To    ${BASE_URL}/order-success?orderId=9999
    
    # Chờ UI hiển thị (Tên sản phẩm mock và chữ Thành công)
    Wait Until Page Contains    Thanh toán thành công    timeout=15s
    Page Should Contain    Cảm ơn bạn đã đặt hàng
