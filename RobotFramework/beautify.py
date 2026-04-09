import os
import shutil

# Custom CSS for the "Beautiful" look
css_injection = """
<style>
    /* Beautiful Robot Framework log and report */
    @import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap');
    
    *, body, table, th, td, a, span, div, p, h1, h2, h3, h4, h5, h6 {
        font-family: 'Inter', sans-serif !important;
    }
    
    body {
        background-color: #f7f9fc !important;
        color: #1a202c !important;
    }
    
    /* Header Personalization */
    #custom-brand-header {
        background: white;
        padding: 20px 30px;
        display: flex;
        align-items: center;
        gap: 20px;
        border-bottom: 2px solid #3182ce;
        margin-bottom: 20px;
        box-shadow: 0 2px 10px rgba(0,0,0,0.05);
    }
    .brand-logo { width: 50px; height: 50px; object-fit: contain; }
    .brand-title h1 { margin: 0; font-size: 20px; color: #1a202c; text-transform: uppercase !important; }
    .brand-title p { margin: 2px 0 0; font-size: 13px; color: #718096; }

    /* Hide parent name in Test Details to shorten Test case ID */
    #test-details .parent-name {
        display: none;
    }

    #test-details th {
        background-color: #0073C1 !important;
        color: white !important;
        text-align: center !important;
        vertical-align: middle !important;
        font-weight: bold !important;
        text-transform: none !important; /* Keep original casing or as set in template */
        border: 1px solid #ddd !important;
        padding: 10px !important;
    }

    #test-details td {
        vertical-align: middle !important;
        border: 1px solid #eee !important;
        padding: 8px !important;
    }

    /* Blue Spreadsheet Headers (Uniform) */
    th, .statistics th, .test-details th, .metadata th,
    .col-header, .header {
        background: #0078d4 !important; /* Office/Excel Blue */
        color: white !important;
        font-weight: 500 !important;
        border: 1px solid #ddd !important;
        text-transform: none !important;
        font-size: 0.9em !important;
    }
    
    .test-details th div, .test-details th span, .details-col-toggle {
        background: transparent !important;
    }
    
    /* Uniform Log Tree Fonts */
    .suite .name, .test .name, .kw .name, .parent-name {
        font-size: 1.1em !important;
        font-weight: 600 !important;
        color: #1a5cad !important;
    }
    
    .parent-name { font-size: 1em !important; }

    /* Spacing between Test Cases */
    .test {
        margin-top: 24px !important;
        margin-bottom: 24px !important;
        padding: 15px !important;
        background: rgba(255, 255, 255, 0.5) !important;
        border-radius: 8px !important;
        border: 1px solid rgba(0, 0, 0, 0.05) !important;
        box-shadow: 0 2px 4px rgba(0, 0, 0, 0.02) !important;
    }
    
    .test::before {
        content: "";
        display: block;
        height: 2px;
        background: linear-gradient(to right, #3182ce, transparent);
        margin-bottom: 10px;
        width: 100%;
    }

    table.suite, table.test, table.keyword, table.statistics {
        box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
        border-radius: 8px;
        overflow: hidden;
        margin-bottom: 20px;
    }
    
    .pass, .PASS { color: #38a169 !important; font-weight: 700 !important; }
    .fail, .FAIL { color: #e53e3e !important; font-weight: 700 !important; }

    /* Hide redundant metadata but keep the rest */
    .metadata tr.hidden { display: none !important; }
    
    #header h1 { display: none !important; } /* Hide default title as we have brand header */

    /* ===== PIE CHART ===== */
    #chart-section {
        background: white;
        border-radius: 12px;
        padding: 24px 30px;
        margin: 20px auto;
        max-width: 960px;
        box-shadow: 0 2px 12px rgba(0,0,0,0.08);
        display: flex;
        align-items: center;
        gap: 40px;
    }
    #chart-section h2 {
        margin: 0 0 8px; font-size: 16px; color: #1a202c;
    }
    .pie-chart {
        width: 140px; height: 140px;
        border-radius: 50%;
        flex-shrink: 0;
    }
    .chart-legend {
        display: flex; flex-direction: column; gap: 10px;
    }
    .legend-item {
        display: flex; align-items: center; gap: 8px; font-size: 14px;
    }
    .legend-dot {
        width: 14px; height: 14px; border-radius: 50%; flex-shrink: 0;
    }
    .chart-stats {
        display: flex; gap: 30px; margin-top: 10px;
    }
    .stat-box {
        text-align: center;
    }
    .stat-box .num {
        font-size: 28px; font-weight: 700; display: block;
    }
    .stat-box .lbl {
        font-size: 12px; color: #718096; text-transform: uppercase;
    }

    /* ===== SCREENSHOT THUMBNAIL ===== */
    .screenshot-thumb {
        max-height: 60px;
        border: 1px solid #ddd;
        border-radius: 4px;
        cursor: pointer;
        margin-top: 6px;
        transition: transform 0.2s;
    }
    .screenshot-thumb:hover {
        transform: scale(2.5);
        position: relative;
        z-index: 999;
        box-shadow: 0 4px 20px rgba(0,0,0,0.3);
    }

    /* Hide Skip and Tag (Elapsed) in Statistics tables */
    .statistics th:nth-child(5), .statistics td:nth-child(5),
    .statistics th:nth-child(6), .statistics td:nth-child(6) {
        display: none !important;
    }

    /* Hide Tag column in Test Details table */
    #test-details th:nth-child(3), #test-details td:nth-child(3),
    .details-col-data {
        display: none !important;
    }
</style>
"""

js_injection = """
<script>
    function applyPersonalization() {
        if (document.getElementById('custom-brand-header')) return;

        // 1. Add Brand Header
        const header = document.querySelector('#header') || document.body;
        const brand = document.createElement('div');
        brand.id = 'custom-brand-header';
        brand.innerHTML = `
            <img src="logo.png" class="brand-logo" onerror="this.style.display='none'">
            <div class="brand-title" style="display: flex; flex-direction: column; align-items: flex-start; gap: 5px;">
                <h1 style="margin: 0; font-size: 22px; white-space: nowrap; color: #1a202c; letter-spacing: 0.5px;">BÁO CÁO KIỂM THỬ TỰ ĐỘNG</h1>
                <p style="margin: 0; font-size: 16px; font-weight: 600; color: #1a5cad; white-space: nowrap;">Dự án Demo Robot Framework</p>
            </div>
        `;
        document.body.insertBefore(brand, document.body.firstChild);

        // 2. Hide unwanted metadata rows
        const unwanted = ["Full Name", "Source", "Elapsed Time"];
        document.querySelectorAll(".metadata tr").forEach(tr => {
            const th = tr.querySelector("th");
            if (th && unwanted.some(text => th.textContent.includes(text))) {
                tr.style.display = "none";
            }
        });

        // 3. Simplify keyword names
        document.querySelectorAll(".name, .kw").forEach(el => {
            let text = el.textContent.trim();
            if (text && text.includes(".") && !text.startsWith("http")) {
                const parts = text.split(".");
                el.textContent = parts[parts.length - 1];
            }
        });

        // 4. Aggressive Multi-Strategy Renaming
        const mapping = {
            "Name": "Test case ID",
            "Documentation": "Test case summary",
            "Tags": "Expected result",
            "Status": "Test case status",
            "Message": "Actual result",
            "Elapsed": "Tag"
        };

        // Strategy A: By Class (Fastest)
        const selectors = {
            ".col-name": "Test case ID",
            ".col-doc": "Test case summary",
            ".col-tags": "Expected result",
            ".col-status": "Test case status",
            ".col-msg": "Actual result",
            ".col-elapsed": "Tag"
        };
        document.querySelectorAll('.details-col-data .details-col-header').forEach(el => el.textContent = 'Tag');
        for (let sel in selectors) {
            document.querySelectorAll(sel).forEach(el => {
                const target = el.querySelector('div') || el;
                if (target.textContent.trim().length > 1) {
                    // Only replace the text node, preserve icons
                    for (let node of target.childNodes) {
                        if (node.nodeType === 3 && node.textContent.trim().length > 1) {
                            node.textContent = selectors[sel];
                        }
                    }
                }
            });
        }

        // Strategy B: By Text Content (Fallback)
        document.querySelectorAll("th").forEach(th => {
            const walker = document.createTreeWalker(th, NodeFilter.SHOW_TEXT, null, false);
            let node;
            while (node = walker.nextNode()) {
                const text = node.textContent.trim();
                if (mapping[text]) {
                    node.textContent = mapping[text];
                }
            }
        });
    }

    // ===== PIE CHART INJECTION =====
    function injectPieChart() {
        if (document.getElementById('chart-section')) return;
        var totalRow = document.querySelector('#total-stats tbody tr:first-child');
        if (!totalRow) return;

        var cells = totalRow.querySelectorAll('td, th');
        var counts = [];
        cells.forEach(c => {
            var val = parseInt(c.textContent);
            if (!isNaN(val)) counts.push(val);
        });
        
        // Robot total stats row typically: Label, Total, Pass, Fail, Skip...
        // counts[0] = Total, counts[1] = Pass, counts[2] = Fail
        if (counts.length < 3) return;
        var totalPass = counts[1];
        var totalFail = counts[2];
        var total = counts[0];
        
        if (total === 0) return;
        var passPct = Math.round((totalPass / total) * 100);
        var failPct = 100 - passPct;
        var passColor = '#38a169';
        var failColor = '#e53e3e';
        var chart = document.createElement('div');
        chart.id = 'chart-section';
        chart.innerHTML = '<div class="pie-chart" style="background: conic-gradient(' + passColor + ' 0% ' + passPct + '%, ' + failColor + ' ' + passPct + '% 100%)"></div>' +
            '<div>' +
            '<h2>TỔNG QUAN KẾT QUẢ KIỂM THỬ</h2>' +
            '<div class="chart-stats">' +
            '<div class="stat-box"><span class="num" style="color:' + passColor + '">' + totalPass + '</span><span class="lbl">Passed</span></div>' +
            '<div class="stat-box"><span class="num" style="color:' + failColor + '">' + totalFail + '</span><span class="lbl">Failed</span></div>' +
            '<div class="stat-box"><span class="num">' + total + '</span><span class="lbl">Total</span></div>' +
            '<div class="stat-box"><span class="num" style="color:' + passColor + '">' + passPct + '%</span><span class="lbl">Pass Rate</span></div>' +
            '</div>' +
            '<div class="chart-legend" style="margin-top:12px">' +
            '<div class="legend-item"><span class="legend-dot" style="background:' + passColor + '"></span> Pass (' + totalPass + ')</div>' +
            '<div class="legend-item"><span class="legend-dot" style="background:' + failColor + '"></span> Fail (' + totalFail + ')</div>' +
            '</div>' +
            '</div>';
        var brand = document.getElementById('custom-brand-header');
        if (brand && brand.nextSibling) {
            brand.parentNode.insertBefore(chart, brand.nextSibling);
        } else {
            var header = document.querySelector('#header');
            if (header && header.nextSibling) header.parentNode.insertBefore(chart, header.nextSibling);
        }
    }

    setInterval(function() { applyPersonalization(); injectPieChart(); }, 500);
    window.addEventListener("load", function() { applyPersonalization(); injectPieChart(); });
</script>
"""

def beautify_file(filepath, screenshot_map=None):
    if not os.path.exists(filepath):
        return
        
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    # Build screenshot map JS
    ss_js = "var screenshotMap = {};\n"
    if screenshot_map:
        import json
        ss_js = "var screenshotMap = " + json.dumps(screenshot_map, ensure_ascii=False) + ";\n"

    # 1. Inject Helper Functions into JS
    js_helper = r"""
    function parseDoc(doc, tags) {
        let summary = doc || "";
        let steps = "Theo kịch bản test";
        let expected = "Hệ thống xử lý đúng yêu cầu";
        
        if (tags.includes('sql_injection')) {
            expected = 'Hiển thị lỗi "Invalid input characters"';
        } else if (tags.includes('security') && (tags.includes('slow') || tags.includes('password'))) {
            expected = 'Hiển thị thông báo "Password too short"';
        } else if (tags.includes('positive')) {
            expected = "Đăng nhập thành công và chuyển hướng đến trang Welcome";
        } else if (tags.includes('negative')) {
            expected = "Hiển thị thông báo lỗi 'Invalid username or password'";
        } else if (tags.includes('security')) {
            expected = "Hệ thống cảnh báo lỗi bảo mật và từ chối truy cập";
        }

        if (summary.toLowerCase().includes("steps:")) {
            let parts = summary.split(/steps:/i);
            summary = parts[0].trim();
            steps = parts[1].trim();
        } else if (summary.includes("B1:")) {
            let idx = summary.indexOf("B1:");
            summary = summary.substring(0, idx).trim();
            steps = summary.substring(idx).trim();
        }
        
        if (steps.toLowerCase().includes("expected:")) {
            let parts = steps.split(/expected:/i);
            steps = parts[0].trim();
            expected = parts[1].trim();
        }
        
        return { summary, steps, expected };
    }
    
    function getActualResult(status, message, tags, testName) {
        if (status === 'PASS') {
            if (tags.includes('positive')) return "Hiển thị trang welcome.html thành công";
            if (tags.includes('negative')) return "Hiển thị thông báo lỗi đúng kịch bản";
            return "Hệ thống phản hồi đúng kịch bản";
        }
        
        let msg = message || "Có lỗi xảy ra";
        let result = '';
        if (msg.includes("Password too short")) {
            result = msg + " <br><b>→ System missing validation rule for password length</b>";
        } else if (tags.includes('positive')) {
            result = "Không thể truy cập trang Welcome. <br>Lỗi: " + msg;
        } else {
            result = "Hệ thống không báo lỗi như mong đợi. <br>Lỗi: " + msg;
        }
        
        // Embed screenshot from screenshotMap
        if (typeof screenshotMap !== 'undefined' && testName && screenshotMap[testName]) {
            let ssPath = screenshotMap[testName];
            result += '<br><div style="margin-top:10px"><b>Screenshot lúc FAIL:</b><br><img src="' + ssPath + '" class="screenshot-thumb" title="Hover để phóng to" onclick="window.open(\'' + ssPath + '\')"></div>';
        }
        return result;
    }
    """
    
    # 2. Complete Template Replacement
    new_header_template = """
<script type="text/x-jquery-tmpl" id="testDetailsTableTemplate">
  <table id="test-details">
    <thead>
      <tr>
        <th class="details-col-name" title="Test case ID"><div class='details-col-header'>Test case ID</div></th>
        <th class="details-col-doc" title="Test case summary"><div class='details-col-header'>Test case summary</div></th>
        <th class="details-col-data" title="Tag"><div class='details-col-header'>Tag</div></th>
        <th class="details-col-steps" title="Reproduce Steps"><div class='details-col-header'>Reproduce Steps</div></th>
        <th class="details-col-exp" title="Expected result"><div class='details-col-header'>Expected result</div></th>
        <th class="details-col-actual" title="Actual result"><div class='details-col-header'>Actual result</div></th>
        <th class="details-col-status" title="Status"><div class='details-col-header'>Test case status</div></th>
      </tr>
    </thead>
    <tbody></tbody>
  </table>
</script>
"""

    new_row_template = """
<script type="text/x-jquery-tmpl" id="testDetailsTableRowTemplate">
  <tr {{if $item.logURL}}onclick="location = '${$item.logURL}#${id}'"{{/if}} title="{{html fullName}}">
    <td class="details-col-name"><div><a href="${$item.logURL}#${id}">${name}</a></div></td>
    <td class="details-col-doc"><div class="doc">{{html parseDoc(doc(), tags).summary}}</div></td>
    <td class="details-col-data"><div>{{html tags.join(', ')}}</div></td>
    <td class="details-col-steps"><div class="doc">{{html parseDoc(doc(), tags).steps}}</div></td>
    <td class="details-col-exp"><div class="doc">{{html parseDoc(doc(), tags).expected}}</div></td>
    <td class="details-col-actual"><div class="message">{{html getActualResult(status, message(), tags, name)}}</div></td>
    <td class="details-col-status"><div><span class="label ${status.toLowerCase()}">${status}</span></div></td>
  </tr>
</script>
"""

    # Apply replacements
    header_start = '<script type="text/x-jquery-tmpl" id="testDetailsTableTemplate">'
    row_start = '<script type="text/x-jquery-tmpl" id="testDetailsTableRowTemplate">'
    script_end = '</script>'
    
    h_idx = content.find(header_start)
    if h_idx != -1:
        h_end = content.find(script_end, h_idx) + len(script_end)
        content = content[:h_idx] + new_header_template.strip() + content[h_end:]
    
    r_idx = content.find(row_start)
    if r_idx != -1:
        r_end = content.find(script_end, r_idx) + len(script_end)
        content = content[:r_idx] + new_row_template.strip() + content[r_end:]
    
    content = content.replace(">Name</div>", ">Test case ID</div>")
    
    head_open = '<head>'
    idx = content.lower().find(head_open.lower())
    if idx != -1:
        insert_pos = idx + len(head_open)
        final_js = js_injection.replace("<script>", "<script>\n" + ss_js + js_helper)
        content = content[:insert_pos] + "\n" + css_injection + "\n" + final_js + content[insert_pos:]
        
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)
    print(f"Beautified {filepath}")


def get_screenshot_map(output_xml_path):
    """Parse output.xml to find screenshot paths for failed tests."""
    import xml.etree.ElementTree as ET
    import re
    
    screenshot_map = {}
    if not os.path.exists(output_xml_path):
        return screenshot_map
    
    tree = ET.parse(output_xml_path)
    root = tree.getroot()
    
    for test in root.iter('test'):
        test_name = test.get('name', '')
        status_el = test.find('status')
        if status_el is not None and status_el.get('status') == 'FAIL':
            for msg in test.iter('msg'):
                if msg.text and ('.png' in str(msg.text) or msg.get('html') == 'true'):
                    # Look for selenium-screenshot-X.png or any .png in href or src
                    match = re.search(r'href="([^"]*\.png)"', str(msg.text))
                    if not match:
                        match = re.search(r'src="([^"]*\.png)"', str(msg.text))
                    if not match:
                        match = re.search(r'(selenium-screenshot-\d+\.png)', str(msg.text))
                        
                    if match:
                        screenshot_map[test_name] = match.group(1)
                        break
    
    return screenshot_map


if __name__ == '__main__':
    logo_src = "C:/Users/Admin/.gemini/antigravity/brain/ec17f431-03de-4491-b983-ba631476cc8a/test_report_logo_1774260765276.png"
    if os.path.exists(logo_src):
        shutil.copy(logo_src, "results/logo.png")
    
    ss_map = get_screenshot_map('results/output.xml')
    print(f"Screenshot map: {ss_map}")
    
    beautify_file('results/log.html', ss_map)
    beautify_file('results/report.html', ss_map)
