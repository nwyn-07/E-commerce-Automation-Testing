*** Settings ***
Resource          ../keywords/cart_keywords.robot
Resource          ../keywords/search_keywords.robot
Test Setup        Run Keywords    Open Browser    ${BASE_URL}    ${BROWSER}    options=${BROWSER_OPTIONS}
...               AND             Set Window Size    1600    900
...               AND             Set Language To Vietnamese
Test Teardown     Close Browser

*** Test Cases ***
TC01: Thêm từ chi tiết sản phẩm
    [Documentation]    Thêm sản phẩm từ trang chi tiết
    cart_keywords.Login To System    ${EMAIL}    ${PASSWORD}
    Add First Product To Cart From Detail
    Verify Toast Success Contains    vào giỏ hàng

TC02: Thêm từ danh sách
    [Documentation]    Thêm sản phẩm từ danh sách sản phẩm
    cart_keywords.Login To System    ${EMAIL}    ${PASSWORD}
    Add First Product To Cart From List
    # Verify bằng toast cho nhanh và ổn định
    Verify Toast Success Contains    vào giỏ hàng

TC03: Mở mini cart
    cart_keywords.Login To System    ${EMAIL}    ${PASSWORD}
    Add First Product To Cart From List
    Sleep    1s    # Để Badge kịp hiện số 1
    Open Mini Cart
    Sleep    1s
    # Kiểm tra thêm tên sản phẩm trong giỏ nếu muốn kỹ hơn
    Element Should Contain    ${MINI_CART_CONTAINER}    ${CURRENT_PRODUCT_NAME}

TC04: Cập nhật số lượng
    [Documentation]    Cập nhật số lượng sản phẩm trong mini cart (Tăng: 1 -> 2)
    cart_keywords.Login To System    ${EMAIL}    ${PASSWORD}
    Add First Product To Cart From List
    Open Mini Cart
    
    # Đảm bảo Mini Cart đã hiện hoàn toàn trước khi bấm "+"
    Wait Until Element Is Visible    ${MINI_CART_CONTAINER}    timeout=10s
    
    Update Item Quantity In Mini Cart    1    plus
    
    # Kiểm tra badge số lượng đã lên 2 chưa
    Verify Cart Items Count    2

TC05: Xóa sản phẩm
    [Documentation]    Xóa sản phẩm khỏi mini cart
    cart_keywords.Login To System    ${EMAIL}    ${PASSWORD}
    Add First Product To Cart From List
    Open Mini Cart
    Remove Item From Mini Cart    1
    # Thêm 1.5 giây để animation xóa và hiện thông báo trống hoàn tất
    Sleep    1.5s 
    Verify Mini Cart Empty

TC06: Hiển thị empty
    [Documentation]    Kiểm tra trạng thái giỏ hàng trống
    cart_keywords.Login To System    ${EMAIL}    ${PASSWORD}
    Open Mini Cart
    Verify Mini Cart Empty
    Page Should Contain    Giỏ hàng trống
    # Action button "Tiếp tục mua sắm" should be visible
    Page Should Contain    Tiếp tục mua sắm

TC07: Yêu cầu đăng nhập
    [Documentation]    Yêu cầu đăng nhập khi chưa session mà nhấn "Thêm vào giỏ"
    # Do NOT login
    Go To    ${BASE_URL}/products
    Wait Until Element Is Visible    xpath:(//div[@role="article"])[1]    10s
    Sleep    1s
    Execute Javascript    document.querySelector('button[aria-label*="Thêm"]').click()
    # Should see error toast
    Verify Toast Error Contains    đăng nhập

TC08: Lưu localStorage
    [Documentation]    Kiểm tra giỏ hàng được lưu lại sau khi refresh trang
    cart_keywords.Login To System    ${EMAIL}    ${PASSWORD}
    Add First Product To Cart From List
    Verify Cart Items Count    1
    Reload Page
    # Count badge should still be 1
    Verify Cart Items Count    1

TC09: Kiểm tra thông báo lỗi tồn kho
    [Documentation]    Kiểm tra lỗi khi thêm số lượng vượt quá tồn kho (Sản phẩm Test có 2 tồn kho)
    [Tags]    skip
    cart_keywords.Login To System    ${EMAIL}    ${PASSWORD}
    # Go to detail of Product LowStock (inventory = 2)
    Go To Product Detail    Sản phẩm Test (Tồn kho thấp)
    # Increase qty to 3
    Click Element    xpath://button[./svg[contains(@class, "lucide-plus")]]
    Click Element    xpath://button[./svg[contains(@class, "lucide-plus")]]
    # Add to cart
    Click Button    ${ADD_TO_CART_DETAIL}
    # Should show error toast about stock
    Verify Toast Error Contains    Chỉ còn 2

TC10: Chuyển tới checkout
    [Documentation]    Kiểm tra nút "Tiến hành thanh toán" dẫn tới trang checkout
    cart_keywords.Login To System    ${EMAIL}    ${PASSWORD}
    Add First Product To Cart From List
    Proceed To Checkout From Mini Cart
    Location Should Contain    /checkout
