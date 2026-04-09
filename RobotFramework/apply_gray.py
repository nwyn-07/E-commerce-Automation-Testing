import os

files = ['results/log.html', 'results/report.html']
for f in files:
    if os.path.exists(f):
        with open(f, 'r', encoding='utf-8') as file:
            content = file.read()
        
        # Replace purples with grays
        content = content.replace('linear-gradient(135deg, #667eea 0%, #764ba2 100%)', '#64748b')
        content = content.replace('linear-gradient(135deg, #1e3a8a 0%, #312e81 100%)', '#334155')
        content = content.replace('border-bottom: 4px solid #4338ca;', 'border-bottom: 4px solid #1e293b;')
        content = content.replace('background: #ebf4ff !important;', 'background: #f1f5f9 !important;')
        content = content.replace('color: #2b6cb0 !important;', 'color: #475569 !important;')
        
        with open(f, 'w', encoding='utf-8') as file:
            file.write(content)
print("Updated HTML files to gray.")
