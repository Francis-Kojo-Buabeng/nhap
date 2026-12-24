Design the patient app for NHAP (National Health Access Platform), Ghana. It will be built in Flutter with Firebase, so use only components that Flutter Material 3 can reproduce.

USERS: patients and families in Ghana, many on low-cost Android phones with weak data. Some are under stress or read little English.

FRAME: Android phone, 390 x 844.

STYLE
- Primary emerald #0B8468, soft tint #E2F2EC, page background #F1F5F4, cards #FFFFFF, text #0F172A, secondary text #475569, input outline #94A3B8.
- Status: open/on duty #15803D, emergency/closed #B91C1C, pending/cost notice #92400E, scheduled #1D4ED8. Never show status by colour alone.
- Archivo for headings, Source Sans 3 for body text. Body 16, never below 12.
- Flat and calm. White cards with 18 radius and no border, pill buttons with 26 radius, inputs with 16 radius. Large screen titles.
- No gradients, emoji, flags, glass effects, stock illustrations or decorative charts.
- Touch targets at least 48. Text contrast at least 4.5:1.

NAVIGATION: bottom bar with exactly 4 tabs: Home, SOS, My Care, Profile. A hospital page has tabs Services, Doctors, Book, About. My Care has Visits, Chats, Referrals.

RULES
- Guests can browse and use SOS and first aid without signing in. Booking and messaging ask them to sign in first.
- A patient can never book a day or unit with no doctor on duty.
- Referrals are read-only. There is no Refer button.
- Show NHIS acceptance, and for each service "NHIS covered" or "Not covered by NHIS, estimated cost". Never "co-pay".
- Emergency numbers: 112, Police 191, Fire 192, Ambulance 193.
- Staff shift codes: WD whole day, MS morning, AS afternoon, NS night, OF day off, HO holiday, LV leave, NA not available.
- Language choice applies only to first-aid audio. Menus and written text stay in English.
- Audio languages, always in this order: English and Twi are available. Ga, Ewe, Dagbani and Hausa are disabled and labelled "Coming soon".
- If Twi audio is missing, show a short notice with "Play in English".
- Use plain English and sentence case. All data is sample data, but no screen says so. Do not invent medical advice: use the text I give or clear placeholders.

SAMPLE DATA
- Hospitals: KNUST Hospital (1.2 km, NHIS), Ayeduase CHPS Compound (2.0 km, NHIS), Emena Community Hospital (no NHIS), Effia Nkwanta (trauma, maternity), Prestea.
- Doctors at KNUST: Dr. Faustina Eshun (general outpatient), Dr. Mark (child health), Dr. Dzomeku (eye care).
- Patient: Ama Mensah. Current month: December 2026.

Build one reusable component set first (app bar, bottom bar, segmented tabs, hospital list item, doctor list item, status chip, buttons, text fields, audio language selector, audio player) and reuse it on every screen. Reply with that component set only. I will then send the screens in batches.