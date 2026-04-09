*** Settings ***
Library    SeleniumLibrary
Library    String
Resource   ${CURDIR}/login_keywords.robot

*** Variables ***
${BASE_URL}           http://localhost:3000
${BROWSER}           Chrome
${BROWSER_OPTIONS}    add_argument("--lang=vi-VN"); add_argument("--no-sandbox"); add_argument("--disable-dev-shm-usage")
${SEARCH_INPUT}       xpath://input[contains(@placeholder, "Tìm")]
${PRODUCT_CARD}       xpath://div[@role="article"]
${EMPTY_SEARCH_MSG}   xpath://p[contains(text(), "Không tìm thấy sản phẩm")]
${CATEGORY_BTN}       xpath://button[contains(@class, "rounded-lg") and text()="TEXT_REPLACE"]
${BRAND_BTN}          xpath://button[contains(@class, "rounded-lg") and text()="TEXT_REPLACE"]
${MIN_PRICE_INPUT}    xpath://input[contains(@placeholder, "Từ")]
${MAX_PRICE_INPUT}    xpath://input[contains(@placeholder, "Đến")]
${SORT_DROPDOWN}      xpath://button[contains(text(), "Sắp xếp:")]
${PRICE_ASC_OPT}      xpath://button[text()="Giá: Thấp → Cao"]
${SPINNER}            xpath://div[contains(@class, "animate-spin")]
${NEXT_PAGE_BTN}      xpath://button[text()="Sau"]
${PAGE_2_BTN}         xpath://button[text()="2"]

*** Keywords ***
Open Products Page
    Go To    ${BASE_URL}/products
    Wait Until Element Is Visible    ${SEARCH_INPUT}    timeout=10s

Search For Product
    [Arguments]    ${keyword}
    Input Text    ${SEARCH_INPUT}    ${keyword}
    # Wait for debounce and loading
    Sleep    1s
    Wait Until Element Is Not Visible    ${SPINNER}    timeout=10s

Filter By Category
    [Arguments]    ${category_name}
    ${locator}=    Replace String    ${CATEGORY_BTN}    TEXT_REPLACE    ${category_name}
    Click Button    ${locator}
    Sleep    1s
    Wait Until Element Is Not Visible    ${SPINNER}    timeout=10s

Filter By Brand
    [Arguments]    ${brand_name}
    ${locator}=    Replace String    ${BRAND_BTN}    TEXT_REPLACE    ${brand_name}
    Click Button    ${locator}
    Sleep    1s
    Wait Until Element Is Not Visible    ${SPINNER}    timeout=10s

Set Price Range
    [Arguments]    ${min}    ${max}
    Clear Element Text    ${MIN_PRICE_INPUT}
    Input Text    ${MIN_PRICE_INPUT}    ${min}
    Press Keys    ${MIN_PRICE_INPUT}    TAB
    Wait Until Keyword Succeeds    5x    1s
    ...    Location Should Contain    minPrice=${min}
    Clear Element Text    ${MAX_PRICE_INPUT}
    Input Text    ${MAX_PRICE_INPUT}    ${max}
    Press Keys    ${MAX_PRICE_INPUT}    TAB
    Wait Until Keyword Succeeds    5x    1s
    ...    Location Should Contain    maxPrice=${max}

Sort By Price Ascending
    Click Button    ${SORT_DROPDOWN}
    Wait Until Element Is Visible    ${PRICE_ASC_OPT}    timeout=5s
    Click Button    ${PRICE_ASC_OPT}
    Sleep    1s
    Wait Until Element Is Not Visible    ${SPINNER}    timeout=10s

Verify Results Contain Product
    [Arguments]    ${keyword}

    Wait Until Keyword Succeeds    5x    1s
    ...    Page Should Contain    ${keyword}

Verify No Results
    Wait Until Element Is Visible    ${EMPTY_SEARCH_MSG}    timeout=10s

Go To Next Page
    Click Button    ${NEXT_PAGE_BTN}
    Sleep    1s
    Wait Until Element Is Not Visible    ${SPINNER}    timeout=10s

Verify Current URL Contains
    [Arguments]    ${expected_text}
    ${url}=    Get Location
    Should Contain    ${url}    ${expected_text}

Click First Product Card
    Wait Until Element Is Visible    ${PRODUCT_CARD}    timeout=10s
    # Using Javascript click to avoid potential overlay issues
    Execute Javascript    document.querySelectorAll('div[role="article"]')[0].click()
    Sleep    2s
