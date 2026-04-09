*** Settings ***
Resource          ../keywords/search_keywords.robot
Test Setup        Run Keywords    Open Browser    ${BASE_URL}    ${BROWSER}    options=${BROWSER_OPTIONS}
...               AND             Set Window Size    1600    900
...               AND             Set Language To Vietnamese
Test Teardown     Close Browser

*** Test Cases ***
TC01: Search By Keyword
    [Documentation]    Tìm kiếm sản phẩm bằng từ khóa "Ngũ cốc"
    Open Products Page
    Search For Product    Ngũ cốc
    Click Element    //button[contains(text(),"Xem tất cả kết quả")]
    Wait Until Page Contains    Ngũ cốc    10s
    Location Should Contain    search=

TC02: Search With Empty Input
    [Documentation]    Tìm kiếm với ô nhập trống (mặc định hiển thị tất cả)
    Open Products Page
    Search For Product    ${EMPTY}
    # Should see many products
    Wait Until Element Is Visible    ${PRODUCT_CARD}    timeout=10s
    ${count}=    Get Element Count    ${PRODUCT_CARD}
    Should Be True    ${count} > 0

TC03: Filter By Category
    [Documentation]    Lọc sản phẩm theo danh mục "Trái cây sấy"
    Open Products Page
    Filter By Category    Trái cây sấy
    # Verify some product exists
    Wait Until Element Is Visible    ${PRODUCT_CARD}    timeout=10s

TC04: Filter By Price Range
    [Documentation]    Lọc sản phẩm theo khoảng giá $5-$10 (100k-200k)
    Open Products Page
    Set Price Range    5        10
    Verify Current URL Contains    minPrice=5
    Verify Current URL Contains    maxPrice=10
    Wait Until Element Is Visible    ${PRODUCT_CARD}    timeout=10s

TC05: Filter By Brand
    [Documentation]    Lọc sản phẩm theo thương hiệu "Vinamilk"
    [Tags]    skip  
    Open Products Page
    Filter By Brand    Vinamilk
    Verify Current URL Contains    brand=vinamilk
    Wait Until Element Is Visible    ${PRODUCT_CARD}    timeout=10s
    # In my seed, I assigned some products to Vinamilk

TC06: Sort By Price Ascending
    [Documentation]    Sắp xếp sản phẩm theo giá tăng dần
    Open Products Page
    Sort By Price Ascending
    #Verify Current URL Contains    ?sort=price-asc
    Wait Until Element Is Visible    ${PRODUCT_CARD}    timeout=10s

TC07: Search With No Results
    [Documentation]    Tìm kiếm với từ khóa không tồn tại "abcdef123"
    Open Products Page
    Search For Product    abcdef123
    Click Element    //button[contains(text(),"Xem tất cả kết quả")]
    Verify No Results

TC08: Pagination Test
    [Documentation]    Kiểm tra chuyển trang (Phân trang)
    Open Products Page
    # Ensure we are on page 1
    Verify Current URL Contains    products
    Go To Next Page
    Verify Current URL Contains    page=2

TC09: Navigate To Product Detail
    Open Products Page

    Wait Until Element Is Visible    ${PRODUCT_CARD}    10s
    Click First Product Card

    Wait Until Location Contains    /products/    10s

    Wait Until Page Contains Element    //h1    10s

TC10: Loading State Verification
    Open Products Page
    Input Text    ${SEARCH_INPUT}    tai
    Wait Until Keyword Succeeds    5x    1s
    ...    Element Should Be Visible    ${PRODUCT_CARD}
