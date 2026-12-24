# **KWAME NKRUMAH UNIVERSITY OF SCIENCE AND TECHNOLOGY, KUMASI** 

# **COLLEGE OF SCIENCE** 

**FACULTY OF PHYSICAL AND COMPUTATIONAL SCIENCES** 

**DEPARTMENT OF COMPUTER SCIENCE** 

**PROJECT PROPOSAL** 



**TITLE** 

**RE-ENGINEERING OF THE NATIONAL HEALTH ACCESS PLATFORM (NHAP) PATIENT APPLICATION: DESIGN, IMPLEMENTATION AND EVALUATION OF AN OFFLINE-FIRST MOBILE APP FOR EMERGENCY ACCESS AND FACILITY READINESS INFORMATION IN GHANA** 

**SUBMITTED BY:** 

# **OPPONG-GYABAA GENEVIEVE - 9035723** 

**ASANTE JEFFERY - 3376422** 

**FRANCIS KOJO BUABENG - 9013823** 

# **SUBMITTED TO: DR ROSE-MARY OWUSUWAA MENSAH GYENING** 

1 

# **Project topic/title** 

Re-engineering of the National Health Access Platform (NHAP) patient application: design, implementation and evaluation of an offline-first mobile app for emergency access and facility readiness information in Ghana. 

# **Introduction and background** 

Getting to the right facility quickly can decide how an emergency ends. In Ghana, Communitybased Health Planning and Services (CHPS) compounds bring basic care close to communities, and cases that are too serious for a compound are referred upwards ( _Adusei et al., 2024_ ). The trouble is that this chain of care breaks in several places. 

In four rural districts of northern Ghana, only 6% of facilities could provide basic emergency obstetric care and 3% could provide comprehensive care. In the same study, 39% of the women and newborns who died or nearly died had delivered at places that could not provide even basic emergency services ( _Kaselitz et al., 2019_ ). The national facility assessment found that only 32% of facilities have access to an emergency transport system, and the figure drops to 18% for CHPS compounds and 29% for health centres ( _Ghana Health Service, 2023a_ ). A systematic review of 59 CHPS studies also reports that poor roads, high transport costs and impassable roads hold back referrals ( _Adusei et al., 2024_ ). 

Communication between facilities is a second weakness. In the Sustainable Emergency Referral Care pilot in northern Ghana, receiving facilities were alerted to incoming patients in only 46% of the monitored referrals, and less than half of the patients (49%) travelled with a referring health worker ( _Patel et al., 2016_ ). A patient who arrives without warning, or without anyone who knows the history, is harder to treat. 

Phones are the obvious tool for helping with this. Ghana had a mobile data penetration rate of 80.3% by the end of April 2025, but coverage is concentrated in urban and semi-urban areas, and many rural communities have very poor connectivity ( _Digital Health Exemplars Research Consortium, 2026_ ). The Ghana Health Service Policy and Strategy on Digital Health 2023 to 2027 aims to coordinate digital health work and to reduce fragmentation and duplication ( _Ghana Health Service, 2023b_ ). Any health app for patients therefore has to cope with weak or missing internet. 

The National Health Access Platform (NHAP) is one such app. It was developed by researchers at Kwame Nkrumah University of Science and Technology (KNUST) under Ghana’s Ministry of Environment, Science, Technology and Innovation (MESTI), and it is reported to be funded through the International Development Research Centre (IDRC) and the Science Granting Councils Initiative ( _Debrah, 2024; Mawutor, 2025_ ). It offers appointment booking, a map for finding nearby clinics, electronic referrals, remote consultations, local-language health information, and daily updates from administrators on which facility services are working ( _Mawutor, 2025_ ). The app’s App Store listing describes it as a tool for service coordination and 

2 

general health information, and says first-aid guidance works without internet ( _Kwame Nkrumah University of Science and Technology [KNUST], 2025_ ). The developers have also published a design and evaluation of the platform ( _Gyening et al., 2026_ ). 

Descriptions of how far NHAP works offline are not fully consistent. One report says the app “can operate with or without internet” ( _Debrah, 2024_ ). Another quotes the lead researcher saying that only some functions are available offline and that internet access is eventually needed to get the full benefit ( _Mawutor, 2025_ ). 

Our team looked at the patient side of NHAP screen by screen. We went through all the screens of the released app and wrote down what slows a patient down or leaves them stuck (see Table 1). The problems are mostly about how the app is arranged and how it behaves when the network is poor, not about missing ideas. This project keeps what NHAP does well, such as guest access, emergency numbers, a nearest-hospital map, first-aid guides, doctor shift calendars and one-toone messaging with doctors, and rebuilds the patient experience around it. We are students working from the outside. We do not have access to NHAP’s source code or servers, so we will build a standalone patient app on Flutter and Firebase that follows NHAP’s ideas and could later be connected to the real platform. The project topic was given to us by our supervisor. 

# **Problem statement** 

A patient or a family member in an emergency needs three things quickly: a number to call, the nearest place that can help, and some idea of whether that place is open and has a doctor. From our audit, the current NHAP patient app makes this harder than it needs to be, for five reasons. 

1. **Too many taps.** Tapping a hospital opens a three-card hub (Physicians, Hospital Services, Hospital Calendar) with more buttons at the bottom, and a side drawer hides other sections. Simple look-ups feel like a maze when someone is stressed. 

2. **Offline mode is not fully offline.** The SOS screen shows an offline icon, but in our audit the live map and facility look-ups failed or went blank when mobile data dropped. This matches the developers’ own statement that internet access is eventually needed ( _Mawutor, 2025_ ). The first-aid guides are text only, so someone who cannot read well, or who is panicking, gets no spoken help. The App Store listing also shows English as the only language ( _KNUST, 2025_ ). 

3. **Patients cannot see readiness before they travel.** The services screen shows clock icons without opening and closing times. There is no sign of whether a unit or machine is down, and no sign of whether the National Health Insurance Scheme (NHIS) covers a service or what it may cost if it does not, so a patient can make a long trip for nothing. 

4. **Booking ignores the doctor roster.** The hospital calendar warns in red that no physicians are available on certain days, yet the booking form still lets a patient pick those days. 

3 

5. **Confusing and dead-end screens.** Different screens use different names for the same unit (for example, “Childrens Ward” and “Child Health department”). “Refer” and “My Referrals” are shown to patients even though patient accounts cannot use them. Colours and system emojis are mixed without a clear meaning. 

The result is a patient app that is hard to use under pressure and unreliable exactly where connectivity is weakest. This project asks a practical question: can a patient app that is flat, offline-first and honest about facility readiness let people finish the key emergency tasks faster and more reliably than the current one? 

# **Aim of project** 

The aim of this project is to design, implement and evaluate an offline-first mobile app for patients that lets a person in Ghana call for help, find the nearest suitable facility, check whether it is ready to receive them, and book a visit on a day when a doctor is on duty, with or without mobile data. 

# **Specific objectives of the project** 

1. Audit the existing NHAP patient app and set a baseline, by timing and counting the taps for five common tasks with test users: finding the nearest hospital, calling an ambulance, checking whether a doctor is on duty, booking a visit and reading a first-aid guide. 

2. Design and build a flat navigation of four tabs (Home, SOS, My Care, Profile) and one hospital page with four tabs (Services and Hours, Doctors and Shifts, Book Visit, About and Reviews), so that the common tasks take one or two taps. 

3. Build offline emergency access: a facility list kept on the phone, nearest-facility ranking from the phone’s GPS, one-tap calling to emergency numbers and hospital desks, a map that works from bundled regional tiles, and first-aid guides with audio in English and Twi packed inside the app. 

4. Show readiness before travel: opening hours for each day of the week, unit status, bed count, NHIS cover or estimated cost, and a “last updated” label on cached data, together with a “who is on duty today” view and the full monthly shift calendar. Link booking to the roster so that days with no physician cannot be booked. 

5. Build patient accounts and consultation: guest use without signing up, upgrade to an email and password account without losing data, a "Message Doctor" feature with text, short voice notes, video calls and a read-only state when a clinician blocks a thread, and a readonly "My Referrals" list that shows referrals issued to the patient, with one-tap call, navigation and booking actions. 

6. Build the backend on the free Firebase Spark plan for design and testing, with security rules that protect each patient’s data and keep usage inside the free limits. 

4 

7. Evaluate the app through offline-scenario testing, sync testing, performance measurement and a usability study with about 20 participants that compares it with the baseline from objective 1 and reports System Usability Scale (SUS) scores. 

# **Justification of the project** 

Speed matters most in an emergency, and every extra screen costs time. Cutting common tasks to one or two taps is a small change on paper, but it is the difference between finding a number and getting lost in a menu. 

Connectivity cannot be assumed. Because many rural communities have very poor connectivity ( _Digital Health Exemplars Research Consortium, 2026_ ), the emergency path has to work from data already on the phone. A call or an SMS may still go through when mobile data does not, so the app must at least find the nearest facility and dial it without a network. 

Cost matters too. A student or public-sector prototype cannot pay for servers every month. Firebase’s no-cost Spark plan gives 1 GiB of Firestore storage and 50,000 reads and 20,000 writes per day, and Firebase Cloud Messaging is free ( _Firebase, n.d.-a_ ). Keeping the design and testing stage on Spark means anyone can run and test it at no cost. If the app is deployed to the public, it will move to the paid Blaze plan. The catch is that Spark does not include Cloud Storage, Cloud Functions or phone SMS sign-in ( _Firebase, n.d.-a, n.d.-b_ ), so the design has to work around that (see Table 3). 

Language is part of access. Audio first-aid guides in English and Twi help patients who cannot read well and help anyone who is too stressed to read. 

# **Motivation of the project** 

NHAP already holds good ideas, and the developers have shown that a platform like this can be built at KNUST. What we noticed on screen after screen was that the ideas were harder to use than they should be. We wanted to find out how much of that can be fixed by a clearer layout, honest offline behaviour and information a patient needs before leaving home, and to measure it instead of just claiming it. 

# **Scope of project** 

This project is a mobile app for patients, built with Flutter and Dart, with a serverless Firebase backend. We will build and test on Android phones first, because that is what the team can test on. The same code can be built for iOS, but we do not promise to test it. The app will be loaded with a seeded dataset of Ghanaian facilities (for example Prestea Government Hospital, KNUST Hospital, Effia Nkwanta Regional Hospital and some CHPS compounds), with departments, services, physicians, shift calendars and first-aid packs. The facility names are real, but the bed counts, unit status, costs and shift rosters are invented for testing, because no real data has been provided for this prototype. The screens will not carry a demo label, so we will explain this to test participants before they use the app. 

The project covers: 

5 

- the four-tab layout, the unified hospital page and the guest-to-account flow; 

- the SOS tab: emergency dialling, nearest-facility ranking, the offline map and first-aid guides with audio; 

- facility readiness information, shift calendars and the booking guard; 

- appointment booking requests with a preview of NHIS cover or estimated cost, and a “My Care” list of visits; 

- read-only display of referrals issued to a patient, with call, navigate and prefilled booking actions; 

- Message Doctor with text, voice notes, video calls and the blocked state; and 

- the Firebase configuration, security rules and the seed script. 

The project does not cover: 

- clinician or administrator apps and web portals. Because of this, doctor replies in our tests will come from seeded test accounts and a small script, not from a real clinician app; 

- creating referrals, and any clinician-side referral tracking. Patients cannot start referrals in NHAP, so the patient app has no "Refer" button. Referrals shown in the app are seeded demo records. Closed-loop referral tracking needs a clinician side and is left as future work; 

- live facility data. Facility status will not come from real hospital systems in this project; 

- any automated diagnosis, symptom checker or prescription. The SOS tab only guides a person to the right first-aid guide and the right place; 

- paid Firebase services such as Cloud Functions, Cloud Storage and phone-number SMS sign-in. These belong to the deployment stage; 

- first-aid audio packs in languages other than English and Twi. Audio in Ga, Ewe, Dagbani, Hausa and other languages is left as future work; and 

- connection to NHAP’s real servers, and any clinical trial with real patients. 

# **Beneficiaries of the project** 

|**Beneficiaries**|**How they benefit**|
|---|---|
|Patients and families in underserved<br>communities|They can find a number to call and the nearest facility with or without<br>mobile data, and see hours, unit status and NHIS cover before travelling.|
|People who do not read English well|First-aid guides can be listened to in Twi<br>or English.|
|Visitors and first-time users|Guest mode lets them reach emergency tools without creating an<br>account.|
|Doctors and hospital desks|Patients can see who is on duty and cannot book days with no doctor,<br>which should mean fewer wasted visits.|
|The NHAP team|They get a tested patient interface design, a list of usability findings<br>and a workingofflinepattern theycan reuse.|
|Student developers|They get an open example of offline-first design with Firebase,<br>includingthe securityrules and testingset-up.|



6 

# **Academic and practical relevance** 

Academically, the project shows offline-first design on a free backend: local persistence, queued writes that sync later, security rules that stop one patient reading another’s data, and quota-aware queries. It also shows how to measure a design change, by comparing task times, tap counts and SUS scores before and after ( _Brooke, 1996; Bangor et al., 2008_ ), rather than saying the new design feels better. 

Practically, it produces a patient-side app and design guidelines that the NHAP team could adopt, and a worked example of how to keep health information useful when the network fails. 

# **Analysis of the existing system** 

Table 1 summarises what we found in the existing NHAP patient app and what we plan to do about each point. The findings come from our own audit of the 22 screens. Before the design is frozen, we will re-check them in the baseline tests in Stage 1, so that nothing is built on a wrong guess. 

**Table 1: Audit findings and planned responses** 

|**#**|**What we found in the current app**|**What thisproject will do**|
|---|---|---|
|1|Cluttered home screen with many tiles and a<br>side drawer.|Four labelled bottom tabs and four quick-action cards<br>on Home.|
|2|Hospital opens a three-card hub, then sub-<br>screens.|One hospital page with four swipeable tabs.|
|3|Mixed bright colours and system emojis.|One brand colour (NHAP Emerald, #0B8468) and<br>fixed status colours: green for open or on duty, red<br>for SOS or closed, amber for pending or cost notices, blue<br>for scheduled,greyfor off duty. Vector icons only.|
|4|Offline icon shown, but live maps and look-ups<br>fail without data.|Facility data cached on the phone, distance ranking<br>done on thephone and a mapfrom bundled tiles.|
|5|First-aidguides are text only.|Audio packs in English and Twi bundled in the app.|
|6|No one-tap call or WhatsApp to a hospital<br>desk.|Call, WhatsApp and Navigate buttons on every<br>hospital header.|
|7|Clock icons without actual hours.|Real openingand closingtimes for each day.|
|8|No unit status or NHIS cover before travel.|Status, beds, NHIS cover or estimated cost, and a “last updated”<br>label.|
|9|Same unit has different names on different<br>screens.|One department list with plain-English labels (for<br>example “ENT: Ear, Nose and Throat Care”).|
|10|Booking allows days with no physician.|Dates with no physician are blocked or warned in the<br>datepicker.|
|11|Dense monthly grid of eight shift codes.|“On dutytoday” list first, full calendar one tapaway.|
|12|“Refer” and “My Referrals” shown to patients<br>who cannot use them.|Remove "Refer" from the patient app. Replace "My<br>Referrals" with a read-only list in My Care, so every<br>visible button works.|



7 

NHAP also has strengths that we want to keep: guest entry, national emergency numbers, a nearest-hospital map, first-aid knowledge packs, doctor shift calendars, appointment booking and one-to-one doctor messaging with voice notes and a video call button. Our proposed system keeps all of these and changes how they are arranged and how they behave without a network. 

# **The proposed system** 

The proposed app is a patient-only mobile app. A visitor can open it as a guest and use the SOS tab, facility search and first-aid guides straight away. Creating an account is only asked for when the person books a visit, messages a doctor or saves a profile. The key features are shown in Table 2. 

**Table 2: Main features of the proposed app** 

|**Feature**|**Description**|
|---|---|
|SOS tab|One-tap dialling of emergency numbers, a nearest-facility list with distance and<br>capabilities, a map, guided emergency categories (bleeding or trauma, labour,<br>child with fever, bites or poison) and a “Describe the emergency” box that<br>suggests matchingfirst-aidguides.|
|First-aid guides with audio|Step-by-step guides in two groups, emergency steps and health information, with<br>warning signs, sources and audio in English and Twi.|
|Home tab|A banner for the nearest emergency facility, four quick actions (Find Hospital,<br>Talk to a Doctor, Book Visit, First-Aid Guides) and a list of nearby facilities<br>withphotos, status and distance.|
|Hospital page|Services and hours by day, doctors and shifts, a three-step booking flow, and<br>About and Reviews with the full description, address and ratings.|
|Shift calendar|Monthly calendar with eight codes: WD whole day, MS morning, AS<br>afternoon, NS night, OF day off, HO holiday, LV leave, NA not available, plus<br>a red warningfor days with nophysician.|
|My Care tab|Appointments with status and NHIS cover or cost, Message Doctor threads, and a read-only<br>Referrals list.|
|Message Doctor|Private chat with text, short voice notes, a Jitsi video call button and a read-only<br>state when blocked. The doctor’spersonalphone number is never shown.|
|Referrals (read-only)|Shows referrals issued to the patient: destination facility, department, urgency<br>and status. Each card has Call Desk, Navigate and Book Visit (prefilled).<br>Works offline from cached data.|
|Profile tab|Sign in or register, edit profile with explicit Save and Cancel, NHIS number,<br>preferred language and downloaded offline data status.|



## **Where our sources disagreed, and what we decided** 

While checking our design notes against current documentation, we found several places where the plan could not be followed as written. Table 3 lists them with our decision. 

8 

**Table 3: Design decisions** 

|**Issue**|**What we found**|**Our decision**|
|---|---|---|
|Offline maps|The OpenStreetMap tile server states that<br>offline use is not permitted and that bulk<br>downloading and building tile archives are<br>prohibited (_OpenStreetMap Foundation, n.d._).<br>flutter_map also warns that many tile servers<br>forbid bulk downloads and points to bundled<br>tiles as an option(_flutter_map, n.d._).|We will not download tiles from the<br>OpenStreetMap server. We will make<br>small regional tile files ourselves from<br>OpenStreetMap data and bundle them<br>in the app, with the required<br>attribution.|
|Voice notes and<br>audio files|Firebase’s pricing page lists Cloud Storage as<br>not available on the Spark plan (_Firebase, n.d.-_<br>_a_).|First-aid audio is compressed and<br>bundled in the app. Voice notes are<br>kept short, compressed and stored<br>inside the Firestore message<br>document. If the team later moves to a<br>paid plan, they can move to Cloud<br>Storage.|
|Phone-number<br>sign-in|Phone authentication is not available on Spark<br>(_Firebase, n.d.-a_).|Email and password or Google sign-in,<br>plus anonymous guest sign-in that is<br>later linked to an account.|
|Emergency<br>numbers|A 2020 report says Ghana merged the police,<br>fire and ambulance lines into 112 and that 191,<br>192 and 193 were no longer effective (_Modern_<br>_Ghana, 2020_). A 2025 commentary says Ghana<br>still operates 191, 192 and 193 (_Ahlijah, 2025_).|The app will show 112 and the three<br>separate numbers, stored as editable<br>data. We will confirm the current<br>numbers with the Ghana Health<br>Service or the National Ambulance<br>Service in Stage 1.|
|On-device triage<br>model|An earlier plan included a machine-learning<br>model to rate symptom urgency. It needs<br>clinical training data and careful safety review<br>that we do not have.|Dropped. We use fixed emergency<br>category buttons that link to first-aid<br>guides and to the nearest facility. The<br>appdoes not diagnose.|
|Referrals|NHAP patient accounts cannot create referrals,<br>and the original referral screens are for<br>clinicians.|Patient-created referrals are out of<br>scope, as in NHAP. The app includes a<br>read-only list of referrals issued to the<br>patient. Clinician-side creation and<br>closed-looptrackingare future work.|
|NHIS costs|Our first design showed an “NHIS co-pay”. The<br>National Health Insurance Authority says there is<br>no co-payment policy for covered services and<br>treats such charges as unauthorised (_Ackon,<br>2026; National Health Insurance Authority, 2025_).|The app never shows a co-pay. Each<br>service is marked “NHIS covered” or<br>“Not covered by NHIS, estimated<br>cost”.|
|First launch<br>without internet|Firestore only keeps data the phone has already<br>loaded, so a new installation has nothing to show<br>offline.|Facilities, first-aid text and<br>emergency numbers are also bundled<br>in the app.|
|Booking slots|A patient cannot see other patients’ bookings, and<br>Firestore transactions fail offline (_Firebase,<br>n.d.-c_), so the app cannot reserve a slot.|A booking is sent as a request with<br>the status pending. Reserving slots<br>needs a server and is left for<br>deployment.|



# **Project limitations** 

We want to be clear about what this project will not be able to show. 

- The app will be a standalone prototype and will not read from NHAP’s real servers. 

- The facility information will be seeded demo data. Because it is invented, we cannot say anything about how accurate real facility data would be, or about how a hospital would keep it up to date. 

- We will measure usability and offline reliability. We will not measure patient health outcomes or referral outcomes, so the project cannot claim to reduce deaths or referral delays. 

9 

- Doctors’ replies in Message Doctor will be simulated in tests, because a clinician-side app is out of scope. 

- Twi audio guides need fluent speakers. We will record and check them as well as we can, but a clinical review of the Twi translation may not be possible in 15 weeks. 

- Booking, chat, video calls and referrals have no hospital or clinician side in this project. They will be used only with test users and demo data, and are not ready for real patients. 

- On the Spark plan the app cannot send notifications by itself. Test notifications will be sent by the team from the Firebase console. 

- We will use the public Jitsi Meet service for video calls in the prototype. We have not confirmed its terms for long-term production use, and a real deployment would need its own Jitsi server or a hosted service. 

- The usability study will use about 20 participants, mostly students, which is small and not representative of all rural users. 

- Referrals shown in the app are seeded demo data. There is no clinician side, so referral status changes only through the seed script, and we cannot say anything about real referral workflows or outcomes. 

# **Project methodology** 

## **Chapter overview** 

The work follows six stages. Each stage is small enough to test on its own, and each feeds into the evaluation at the end. 

## **Stage 1: Audit, baseline and requirements** 

We will repeat the audit on the released NHAP app, check each finding on a real phone, and write down functional and non-functional requirements. We will time the five baseline tasks with test users on the existing app. We will also confirm the current Ghanaian emergency numbers and re-check the Firebase plan limits, since pricing pages change. 

## **Stage 2: Design, data model and seed data** 

We will draw wireframes for the four tabs and the hospital page, design the Firestore collections (Table 5), write the security rules, and prepare the seed script that loads the Ghana demo dataset. Department names will come from one plain-English list, so the same unit has the same name everywhere. Names, photos and descriptions will be spell-checked. We will also design the referrals collection and its read-only security rules. 

## **Stage 3: Offline-first client** 

We will build the Flutter app with Firestore offline persistence turned on, so data already on the phone can be read, and writes are saved and sent later. Facility reads will ask for the local copy first. Facilities, first-aid text and emergency numbers will also be bundled in the app, so the SOS tab works on a first launch with no internet. Nearest-facility ranking will be done on the phone using the Haversine formula on the stored coordinates, so it does not need a network. The map will use bundled regional tiles. First-aid audio will be bundled. Every cached facility record will show when it was last updated, so a person who is offline can judge how fresh it is. 

10 

## **Stage 4: Accounts, booking and consultation** 

We will add anonymous guest sign-in, email and password accounts, and Google sign-in. When a guest creates an account, we will link the two with Firebase’s credential linking, so that saved data stays with the person. If the email already belongs to an account, the person will be asked to sign in to it instead. Booking will be a three-step flow that checks the shift roster, shows NHIS cover or the estimated cost, and sends a booking request. Message Doctor will use Firestore for text and short voice notes and the Jitsi Flutter SDK for video calls ( _Jitsi Meet Flutter SDK, n.d._ ). We will add a read-only Referrals segment to My Care. Each referral can open the booking flow with the destination facility and department already filled in, and the roster check and cost preview still apply. 

## **Stage 5: Security rules, synchronisation and quota** 

We will finish the security rules so that a patient can only reach their own appointments, threads and profile, while facility and guide data are read-only for patients. Patients will not be able to confirm their own bookings or unblock a chat. We will tune listeners, pagination and caching so the app stays well inside the Spark limits. Health information is sensitive. The Ghana Health Service policy says health data need high security standards ( _Ghana Health Service, 2023b_ ), and the Data Protection Act, 2012 (Act 843) governs how personal data are processed ( _Government of Ghana, 2012_ ). The app will therefore collect only what it needs (name and email, with phone and NHIS number optional), will not store diagnoses, and will let a user delete their account and data. Visit reasons, messages, voice notes and referral reasons can still reveal a person’s health, so we will treat them as health information and ask for consent before they are first collected. Referral records are read-only in the app, so the team will remove them with the admin script when an account is deleted. Firebase says that on Spark a product whose no-cost quota is used up is shut off ( _Firebase, n.d.-b_ ), so we will track reads and writes during testing and use the Firebase Local Emulator Suite for heavy tests. Referral documents will be readable only by the patient they were issued to, and will not be writable from the app. 

## **Stage 6: Testing and evaluation** 

We will run the tests in Table 4 and write up the results in the report. 

11 

**Table 4: Evaluation plan** 

|**What we test**|**How**|**Target**|
|---|---|---|
|Emergency tasks without<br>internet|Put phones in airplane mode and run the SOS tasks:<br>find nearest facility, open the map, read and play a<br>first-aidguide, start a call.|All tasks complete in<br>every run.|
|Sync after reconnecting|Create more than 100 appointment and message<br>writes while offline or with a dropping network,<br>then reconnect.|No lost writes and no<br>duplicates.|
|Speed|Time from opening the app to a usable SOS tab on a<br>mid-range Androidphone.|Under 2 seconds. This is<br>our own target.|
|Booking guard|Try to book every day marked as having no<br>physician in the seeded roster.|No such booking is<br>accepted.|
|Security rules|Use the emulator to try reading or writing another<br>user’s data and sendinginvalid status values.|All such attempts are<br>refused.|
|Free-plan usage|Count reads and writes for a normal test session.|Well below 50,000 reads<br>and 20,000 writesper day.|
|Task comparison|About 20 participants do the five baseline tasks on<br>the current NHAP app and on our app, in mixed<br>order. We record time, taps and errors.|Fewer taps and less time<br>on our app for each task.|
|Usability score|Participants fill in the System Usability Scale after<br>using our app (_Brooke, 1996_).|Average of at least 80.<br>This is our own target.<br>Bangor et al. (2008) give<br>adjective ratings for<br>readingscores.|
|Referral display offline|In airplane mode, open My Care and view, open and<br>call from a cached referral.|All steps are complete in<br>every run.|
|Referral privacy|In the emulator, try to read another patient's referral<br>and to write or edit any referral|All attempts refused.|



## **Requirements gathering** 

- Our own 22-screen audit of the current NHAP patient app. 

- The research on referral and emergency care in Ghana listed in the references, and the published descriptions of NHAP. 

- The Ghana Health Service digital health policy, for its stance on coordination and data security ( _Ghana Health Service, 2023b_ ). 

- Interviews or short surveys with a few patients, friends and family and, if the supervisor can help, one or two nurses, about what they would want in an emergency app. 

12 

## **Stakeholders of the system** 

|**Stakeholder**|**Role**|
|---|---|
|Guest user|Uses emergency tools, facility search and first-aid guides without an<br>account.|
|Registeredpatient|Books visits, messages doctors and keeps aprofile.|
|Doctor (simulated)|Replies to patient messages and issues referrals. In this project both come<br>from test accounts and the seed script.|
|Hospital desk|Receives calls and WhatsAppmessages frompatients.|
|Developers|Design, build, test and maintain the app.|



## **Functional requirements** 

|**Use case**|**Actor**|**Description**|
|---|---|---|
|Call for help|Guest, Patient|Dials 112 or the ambulance, police or fire number in<br>one tap.|
|Find nearest facility|Guest, Patient|Ranks cached facilities by distance from the phone’s<br>GPS, with or without internet.|
|Read or listen to a first-aid<br>guide|Guest, Patient|Opens a guide and plays the audio in the chosen<br>language.|
|Check readiness|Guest, Patient|Views hours, unit status, beds, NHIS cover or cost, and the last<br>updated time for a facility.|
|See who is on duty|Guest, Patient|Views on-duty doctors for today and the monthly shift<br>calendar.|
|Register or sign in|Guest|Creates an account or signs in; guest data is linked to<br>the account.|
|Book a visit|Patient|Picks a department or doctor, a date with a doctor on<br>duty and a time slot, and sends a request after seeing NHIS<br>cover or the estimated cost.|
|Message a doctor|Patient|Sends text and voice notes, starts a video call, and sees<br>when a thread is blocked.|
|Rate a hospital|Patient|Gives a ratingfrom 1 to 5 and a comment.|
|Manage profile|Patient|Edits personal details with Save and Cancel, picks a<br>preferred language and can delete the account.|
|View my referrals|Patient|Lists referrals issued to the patient, opens details, calls<br>or navigates to the destination, and starts a booking with<br>facilityand departmentprefilled.|



## **Data model** 

Table 5 lists the main Firestore collections. The facility collection includes “service schedules” and “reviews” as sub-collections, and each doctor has a monthly “shifts” sub-collection. Messages are a sub-collection of each consultation thread. 

13 

**Table 5: Main Firestore collections** 

|**Collection**|**What it holds**|
|---|---|
|users|Name, email, optional phone and NHIS number, preferred language,<br>notification token.|
|facilities|Name, photo link, full description, level, region, address, coordinates, desk,<br>WhatsApp and emergency phones, NHIS accreditation, 24-hour emergency and<br>ambulance flags, beds, status, ratingand a department list.|
|clinicians|Facility, department, name, specialty, short bio, picture, whether they accept<br>tele-consults, rating. Shifts for each month use the eight shift codes.|
|appointments|Booking reference, patient, facility, department, doctor, date, time slot, reason,<br>NHIS cover, estimated cost and status (pending, confirmed, completed, cancelled).|
|consultation_threads|Patient, clinician, facility, video room name, blocked flag, last message<br>preview, and a messages sub-collection with text, voice note or video call<br>invite.|
|knowledge_packs|Kind, category, title, summary, steps, warning signs, sources, search<br>keywords and links to the bundled audio for each<br>language.|
|referrals|Patient, referring facility, destination facility, department, urgency (routine,<br>urgent, emergency), plain-English reason, status (issued, accepted, completed,<br>expired), created and updated times. Read-onlyforpatients.|
|app_config|Emergency numbers, so they can be corrected without a new app version. Read-only<br>for patients.|



## **Development tools and environment** 

|**Tool or technology**|**Role in theproject**|
|---|---|
|Flutter and Dart|Builds the mobile appfrom one code base.|
|go_router|Handles the four-tab navigation and the onboardingscreens.|
|Cloud Firestore with offline persistence|Stores app data and keeps a local copy that works without<br>internet.|
|Firebase Authentication|Email and password, Google and anonymous guest sign-in.|
|Firebase Cloud Messaging|Receives test notifications sent by the team. Automatic ones, such as a booking<br>being confirmed, need the paid plan.|
|Firestore securityrules|Decide who can read and write each document.|
|flutter_map with bundled regional tiles|Shows the map without a network. Map data is from<br>OpenStreetMap, with attribution.|
|geolocator and a Haversine function|Gets the phone’s position and ranks facilities by distance on the<br>phone.|
|url_launcher|Startsphone calls, WhatsAppchats and external navigation.|
|just_audio and a recorderpackage|Plays first-aid audio and records andplays voice notes.|
|Jitsi Meet Flutter SDK|Video consultation.|
|Firebase Local Emulator Suite|Runs Firestore and Auth locallyfor sync, rules andquota tests.|
|Android Studio, Visual Studio Code, Git<br>and GitHub|Code editing, version control and the shared repository.|
|Androidphones|Physical testing, includingmid-range devices.|



14 

## **Team roles** 

|**Developer**|**Main responsibilities**|
|---|---|
|Developer 1|Firebase project and security rules, seed script, offline facility cache and distance<br>ranking, map and bundled tiles, emergency dialling, first-aid packs and audio.<br>referral seed data and securityrules|
|Developer 2|Design system and colours, splash and onboarding, four-tab shell, Home feed,<br>unified hospitalpage, doctorprofile sheet and shift calendar.|
|Developer 3|Authentication and guest linking, three-step booking with roster check, My Care,<br>Message Doctor (text, voice, video, blocked state), Profile and Edit Profile. My<br>Care Referrals list, detail sheet andprefilled booking|



All three developers will take part in testing and writing the report. 

# **Benefits of the implementation of the proposed system** 

If the project works, a patient will be able to reach an emergency number, a nearby facility and a first-aid guide in one or two taps, with or without mobile data. They will see opening hours, unit status and NHIS cover before they travel, and they will not be able to book a day with no doctor. For the team, the project gives practical experience in offline-first mobile development, security rules and usability testing, and a clear record of what works and what does not. 

# **From prototype to deployment** 

This project covers the design and testing stage. Before real patients use the app, it would need the following: 

- a move from the Spark plan to the paid Blaze plan, with budget alerts, so that server code, automatic notifications, backups and higher limits are available; 

- a hospital and clinician side, so that bookings, messages and referrals reach real staff; 

- verified facility data, with a named person at each hospital who keeps it current; 

- a clinical review of the first-aid guides in English and Twi; 

- a data protection review under Act 843, a privacy policy and consent; 

- permission to use the NHAP name and hospital photographs; and 

- a Google Play organisation account, which Google requires for health apps (_Google, n.d._). 

# **Project deliverables** 

- A working Flutter patient app for Android, with the source code on GitHub. 

- The four-tab app with the SOS tab, offline map, nearest-facility ranking and first-aid guides with audio. 

- The unified hospital page, shift calendar, booking requests with the roster check and cost preview. 

- Guest-to-account sign-in, My Care and Message Doctor. 

- Firebase files: security rules (including referrals), indexes, the seed script and emulator test scripts. 

- A signed Android build (APK) for field testing. 

- The evaluation data: baseline timings, test logs, sync results, quota measurements and SUS scores. 

- The project report and a final presentation with a live demonstration of the app in airplane mode. 

15 

# **Project activity planning and schedules** 

|**Phase**|**Activity**|**Timeline**|
|---|---|---|
|1. Audit and planning|Re-audit NHAP, baseline timings, requirements, check<br>emergencynumbers and Firebase limits|Week 1 to 2|
|2. Design|Wireframes, data model, security rules, seed data,<br>department list|Week 3 to 4|
|3. Core build|Four-tab shell, offline layer, SOS tab, map tiles, audio,<br>hospitalpage|Week 5 to 8|
|4. Accounts and care|Guest linking, booking, My Care, Message Doctor,<br>Profile|Week 8 to 11|
|5. Rules, sync and<br>notifications|Finish security rules, quota tuning, notifications|Week 11 to 12|
|6. Testingand evaluation|Offline and sync tests, speed tests, usabilitystudy|Week 13 to 14|
|7. Documentation|Report, repositorydocumentation,presentation|Week 15|



## **Work breakdown structure** 

|**ID**|**Workpackage**|
|---|---|
|1.0|**Audit and requirements**|
|1.1|Audit of the 22 NHAPpatient screens and baseline task timings|
|1.2|Review of literature and checkingof emergencynumbers andplatform limits|
|1.3|Requirements specification|
|2.0|**Design**|
|2.1|Wireframes for four tabs and the hospitalpage|
|2.2|Firestore data model, securityrules and seed data|
|3.0|**Offline-first client**|
|3.1|Flutter UI, navigation and design system|
|3.2|Offlinepersistence, distance rankingandguest state|
|3.3|Bundled regional maptiles and first-aid audio|
|4.0|**Accounts, booking and consultation**|
|4.1|Anonymous, email and Google sign-in with account linking|
|4.2|Booking requests with roster check and cost preview|
|4.3|Message Doctor: text, voice notes, video, blocked state|
|4.4|Read-onlyreferrals in MyCare(list, detail,prefilled booking)|
|5.0|**Security, sync and testing**|
|5.1|Rules testingandquota tuningin the emulator|
|5.2|Offline, sync and speed tests|
|5.3|Usabilitystudyand SUS scoring|
|6.0|**Documentation and delivery**|
|6.1|Release build and repositorydocumentation|



16 

- **ID Work package** 

- 6.2 Report and presentation 

## **Gantt chart** 

|**Activity**<br>Audit and requ|irements|**W1**<br>**W2**|**W3**|**W4**|**W5**|**W6**<br>**W7**|**W8**|**W9**|**W10 W11 W12 W13 W14 W15**|
|---|---|---|---|---|---|---|---|---|---|
|Design and dat|a model|||||||||
|Shell, offline l|ayer, SOS|||||||||
|Hospital page|and calendar|||||||||
|Accounts and|booking|||||||||
|Message Doct|or|||||||||
|Rules, sync an|d notifications|||||||||
|Testing and us|ability study|||||||||
|Report and sub<br>**Milestones**<br>|mission<br>|||||||||
|**Week**|**Major target o**|**r achievem**|**ent**|||||||
|Week 2|Audit and basel<br>confirmed.|ine finished|; req|uirem|ents|agreed; e|merge|ncy|numbers and platform limits|
|Week 4|Wireframes, da|ta model, se|curit|yrule|s dra|ft and see|d dat|a ap|proved.|
|Week 8|Offline SOS tab|workingin|airp|lane|mode|, with ma|ptile|s, ran|kingand audio.|
|Week 11|Bookingwith r|oster check,|gues|t link|inga|nd Messa|ge Do|ctor|working.|
|Week 12|Securityrules a|nd sync veri|fied|in the|emu|lator.||||
|Week 14|Offline tests an|d usabilitys|tudy|comp|lete.|||||
|Week 15|Report submitte|d and repos|itory|publ|ished|.||||



## **Milestones** 

# **Structure of report** 

The report will be broken into five chapters: the Introduction; Analysis of Existing Systems; Methodology with requirements and UML diagrams; Implementation and Results; and Findings, Conclusions and Recommendations. 

# **References** 

- Ackon, S. (2026, November 24). There is no co-payment policy under NHIS – C/R Director. _Ghana News Agency_ . https://gna.org.gh/2026/11/there-is-no-co-payment-policy-under-nhis-c-r-director/ 

- Adusei, A. B., Bour, H., Amu, H., & Afriyie, A. (2024). Community-based Health Planning and Services programme in Ghana: A systematic review. _Frontiers in Public Health, 12_ , Article 1337803. https://doi.org/10.3389/fpubh.2024.1337803 

- Ahlijah, L. N. (2025, September 7). Dialing 191: Why Ghana’s emergency response needs urgent reform. _MyJoyOnline_ . https://www.myjoyonline.com/dialing-191-why-ghanas-emergency-response-needsurgent-reform/ 

17 

- Bangor, A., Kortum, P. T., & Miller, J. T. (2008). An empirical evaluation of the System Usability Scale. _International Journal of Human–Computer Interaction, 24_ (6), 574–594. 

- Brooke, J. (1996). SUS: A “quick and dirty” usability scale. In P. W. Jordan, B. Thomas, B. A. Weerdmeester, & I. L. McClelland (Eds.), _Usability evaluation in industry_ (pp. 189–194). Taylor & Francis. 

- Debrah, E. K. (2024, April 10). KNUST app to enhance healthcare accessibility in underserved communities. _MyJoyOnline_ . https://www.myjoyonline.com/knust-app-to-enhance-healthcareaccessibility-in-underserved-communities/ 

- Digital Health Exemplars Research Consortium. (2026, October). _Digital transformation of primary healthcare in Ghana: Findings from the Digital Health Exemplars study_ . University of Ghana School of Public Health; University of Gondar Center for Digital Health and Implementation Science; Johns Hopkins Center for Global Digital Health Innovation. https://publichealth.jhu.edu/sites/default/files/2026-10/DigitalHealthExemplars-GhanaSeptember2026-1.pdf 

- Firebase. (n.d.-a). _Firebase pricing_ . Google. https://firebase.google.com/pricing 

- Firebase. (n.d.-b). _Firebase pricing plans_ . Google. 

https://firebase.google.com/docs/projects/billing/firebase-pricing-plans 

- Firebase. (n.d.-c). _Transactions and batched writes_ . Google. https://firebase.google.com/docs/firestore/manage-data/transactions 

- flutter_map. (n.d.). _Offline mapping_ . https://docs.fleaflet.dev/tile-servers/offline-mapping 

- Ghana Health Service. (2023a). _Ghana Harmonized Health Facility Assessment 2022–2023, Snapshot 5: Overall general service availability and readiness_ . 

   - https://ghs.gov.gh/facts-and-figures/GHANA_HHFA_SNAPSHOT_5_OVERALL_GENERAL.pdf 

- Ghana Health Service. (2023b). _Policy and strategy on digital health 2023–2027_ . https://extranet.who.int/countryplanningcycles/sites/default/files/public_file_rep/ GHA_Ghana_Policy-and-Strategy-on-Digital-Health_2023-2027.Pdf 

- Google. (n.d.). _Choose a developer account type_ . Play Console Help. https://support.google.com/googleplay/android-developer/answer/13634885 

- Government of Ghana. (2012). _Data Protection Act, 2012 (Act 843)_ . https://ghalii.org/akn/gh/act/2012/843/eng@2012-05-18 

- Gyening, R.-M. O. M., et al. (2026). Design and evaluation of a mobile health platform for improved healthcare delivery in underserved communities in Ghana. In _Advances in digital health and medical bioengineering II: Volume 3_ . Springer. https://doi.org/10.1007/978-3-032-23952-5_1 

- Jitsi Meet Flutter SDK. (n.d.). _jitsi_meet_flutter_sdk_ [Software package]. pub.dev. https://pub.dev/packages/jitsi_meet_flutter_sdk 

- Kaselitz, E., et al. (2019). Understanding the gap in emergency obstetric and neonatal care in Ghana through the PREventing Maternal And Neonatal Deaths (PREMAND) study. _International Journal of Gynecology & Obstetrics, 145_ (3), 343–349. https://doi.org/10.1002/ijgo.12803 

- Kwame Nkrumah University of Science and Technology. (2025). _Nhap (National Health Access Platform)_ [Mobile app, version 1.0.3]. Apple App Store. https://apps.apple.com/us/app/nhap/id6749466038 

- Mawutor, T. A. K. (2025, July 24). Mobile app aims to bridge Ghana’s rural healthcare gap. _SciDev.Net_ (supported content). https://www.scidev.net/global/supported-content/mobile-app-aims-to-bridgeghanas-rural-healthcare-gap/ 

- Modern Ghana. (2020, January 28). 112 new hotline for all emergency services. https://www.modernghana.com/news/981740/112-new-hotline-for-all-emergency-services.html 

- National Health Insurance Authority. (2025, September 1). _NHIA boss declares zero tolerance for ‘co payment’, fraudulent claims_ . https://nhis.gov.gh/News/nhia-boss-declares-zero-tolerance-for-%E2%80%98co-payment%E2%80%99%2C-fraudulent-claims-announces-more-clinical-audits-and-sanctions-5875 

- OpenStreetMap Foundation. (n.d.). _Tile usage policy_ . https://operations.osmfoundation.org/policies/tiles/ 

18 

- Patel, S., Awoonor-Williams, J. K., Asuru, R., Boyer, C. B., Tiah, J. A. Y., Sheff, M. C., Schmitt, M. L., Alirigia, R. M., Jackson, E. F., & Phillips, J. F. (2016). Benefits and limitations of a communityengaged emergency referral system in a remote, impoverished setting of Northern Ghana. _Global Health: Science and Practice, 4_ (4), 552–567. 

19 

