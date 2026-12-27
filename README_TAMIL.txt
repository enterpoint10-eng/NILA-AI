NILA AI - மொபைல் மூலம் Cloud Build செய்வதற்கான கோப்பு

இந்த ZIP-இல் GitHub Actions மூலம் APK உருவாக்கும் workflow உள்ளது.
இது முழுமையான AI அல்ல; குரல் உள்ளீடு + சாதனத்தின் Text-to-Speech கொண்ட தொடக்க மாதிரி.

மொபைலில் செய்ய வேண்டியது:
1. ZIP-ஐ Extract செய்யவும்.
2. Chrome-ல் github.com திறந்து இலவச கணக்கு உருவாக்கவும் / உள்நுழையவும்.
3. New repository உருவாக்கவும். பெயர்: nila-ai, Public அல்லது Private.
4. Add file > Upload files மூலம் இந்த ZIP-ஐ Extract செய்த பிறகு உள்ளே இருக்கும் கோப்புகள் மற்றும் .github folder-ஐ repository-க்கு upload செய்யவும்.
   முக்கியம்: ZIP-ஐ அப்படியே upload செய்ய வேண்டாம்; Extract செய்த உள்ளடக்கத்தை upload செய்ய வேண்டும்.
5. Commit changes அழுத்தவும்.
6. Repository-ல் Actions tab திறக்கவும். Build NILA AI APK workflow ஓடும்.
7. Workflow முடிந்ததும் அந்த run-ஐத் திறந்து கீழே Artifacts பகுதியில் NILA-AI-APK என்பதைப் பதிவிறக்கவும்.
8. பதிவிறங்கிய ZIP-ஐ Extract செய்து app-release.apk-ஐ அழுத்தி நிறுவவும்.
9. Android கேட்கும் போது இந்த APK-ஐ நிறுவ அனுமதி அளிக்கவும். மைக்ரோஃபோன் அனுமதியை செயலி கேட்கும் போது மட்டும் அனுமதிக்கவும்.

குறிப்புகள்:
- .github என்பது மறைக்கப்பட்ட பெயர் போலத் தோன்றலாம். Upload செய்யும்போது அந்த folder-ஐயும் சேர்க்க வேண்டும்.
- GitHub-இல் browser-ல் Desktop site விருப்பம் உதவியாக இருக்கலாம்.
- GitHub Actions இலவச பயன்பாட்டு வரம்புகளுக்கு உட்பட்டது.
- இந்த மாதிரி தொடர்ச்சியான phone-call உரையாடல், wake word, உண்மையான AI பதில்கள் அல்லது SIM call வசதிகளை வழங்காது.
- தேவையற்ற Accessibility, SMS, Contacts, Call log அனுமதிகள் தேவையில்லை.
