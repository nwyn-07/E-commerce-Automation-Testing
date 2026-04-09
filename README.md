E-commerce Automation Testing - LikeFood System
This project contains an automated testing suite for the LikeFood e-commerce platform using Robot Framework. The goal is to ensure the stability of critical user journeys such as authentication, product management, and the checkout process.

🚀 Key Features
Automated End-to-End Flows: Covers Login, Search, Add to Cart, Checkout, and Order Tracking.

Page Object Model (POM): Organized structure for high maintainability and reusability.

Data-Driven Testing: Verified various scenarios with multiple data sets.

Validation: Asserted UI elements, order status transitions, and success messages.

🛠 Tech Stack
Language: Python

Framework: Robot Framework

Library: SeleniumLibrary

Reporting: Built-in Robot Framework HTML Reports


📂 Project Structure

LIKEFOOD/
├── .vscode/
├── ..
├── ..
└── RobotFramework/
    ├── data/
    ├── resources/
    ├── test/
    │   ├── test_cart.robot
    │   ├── test_checkout.robot
    │   ├── test_login.robot 
    │   └── test_search.robot
    ├── apply_gray.py
    ├── beautify.py
    ├── README.rst
    ├── requirements.txt
    ├── run_tests.bat
    └── run_tests.ps1

    
## 📊 Test Results
Below is the execution summary for the latest test run. 
Total Test Cases: 40 | Passed: 36 | Failed: 4 (Documented as valid bugs)

![Execution Report](./RobotFramework/results/report_screenshot.png)
*Figure 1: Robot Framework HTML Report Summary*
<img width="1919" height="760" alt="image" src="https://github.com/user-attachments/assets/0a4465ad-59fd-408c-ba10-974e26326c5e" />


## ⚙️ How to Run
This project includes handy scripts for easy execution:
* For PowerShell: `./run_tests.ps1`
