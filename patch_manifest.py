import pathlib, re, sys

p = pathlib.Path('android/app/src/main/AndroidManifest.xml')
s = p.read_text(encoding='utf-8')
s = s.replace(
    '<manifest xmlns:android="http://schemas.android.com/apk/res/android">',
    '<manifest xmlns:android="http://schemas.android.com/apk/res/android"\n    xmlns:tools="http://schemas.android.com/tools">')
if 'android.permission.INTERNET' not in s:
    s = s.replace('<application',
                  '    <uses-permission android:name="android.permission.INTERNET" tools:node="remove"/>\n    <application',
                  1)
s = re.sub(r'android:label="[^"]*"', 'android:label="\u0645\u063a\u0627\u0645\u0631\u0627\u062a \u0627\u0644\u062d\u0633\u0627\u0628"', s, count=1)
p.write_text(s, encoding='utf-8')
print(s)
sys.exit(0)
