# QueueLess presentation guide

This guide covers the customer and business admin parts of QueueLess. It includes a recording checklist and a timed script for the 10-minute live presentation.

## Before you present

1. Add your name, class or section, instructor, and presentation date to the cover slide.
2. The customer and admin screens in the deck are labeled wireframes. They illustrate the current app flow. Replace them with current phone screenshots if you have time.
3. Prepare a demo place and test customer. Use a place where it is safe to create and finish test tickets. Do not use a real customer queue.
4. Keep a customer session and the assigned business admin session ready. Two devices are easiest. If you plan to switch roles on one device, rehearse that exact path first.
5. Sign in to the demo app and open the Firebase Console before the presentation. Keep the Firestore Data view ready on the `queues` and `lines` collections.
6. Charge your phone, check the Wi-Fi connection, and close unrelated apps and notifications. Do not show passwords, account credentials, or customer identifiers on screen.

### Screenshots that would improve the deck

If you want to replace the wireframes, capture these current screens from your phone as PNG or JPG files:

- Customer Home with the place list.
- Place Details before joining.
- My Queue with a test ticket.
- Business admin Manage Queue with a test ticket.

Crop out personal notifications and account details. The current deck is usable without these images because it labels the drawings as wireframes.

## Recording the presentation video

### Recommended single recording

Use this if your phone can already mirror to your Windows laptop and you have a screen recorder such as OBS Studio:

1. Connect and mirror the phone. Open the QueueLess customer session and the business admin session.
2. Open the PowerPoint and arrange the phone mirror beside it. Check that the phone screen is large enough to read.
3. In the recorder, capture the desktop and select your microphone. Make a 15-second test recording and play it back to check the screen and voice.
4. Start recording. Present slides 1 to 8, switch to the phone mirror for slide 9, then return to slides 10 and 11.
5. Stop recording and watch the full video once. Check that the audio is clear and no private account information appears.

Do not depend on phone mirroring until you have tested it. If you do not have a working mirror, record the narrated slides in PowerPoint and record the app walkthrough separately with Android’s built-in screen recorder. Join the two clips in Clipchamp and place the app walkthrough between the database slide and the testing/conclusion slides. Keep the narration from the live demo section below when recording the app clip.

### PowerPoint narration steps

1. Open the deck and choose **Slide Show > Record > From Beginning**.
2. Turn on the microphone. The camera is optional.
3. Read the notes and script below at a steady pace. Pause briefly when changing slides.
4. For the app walkthrough, switch to the phone mirror or insert your recorded app clip on slide 9.
5. Export a copy as MP4 using **File > Export > Create a Video** and the recorded timings and narration.
6. Play the MP4 from start to finish before submitting it.

## 10-minute face-to-face script

The timings include the app walkthrough and a short closing. Keep the app and Firebase Console open before you start.

### 0:00–0:20 | Slide 1: QueueLess

**Say:** “Good day. I’m [your name], and I’m presenting QueueLess, a mobile queue management app for customers and local service businesses in Davao City.”

### 0:20–0:55 | Slide 2: Project introduction

**Say:** “Customers can have difficulty knowing how many people are ahead or when their turn is near. Staff also need a clear way to manage the waiting line. QueueLess aims to let customers check a place, join as a guest or account holder, and follow a ticket while business admins manage the queue.”

### 0:55–1:30 | Slide 3: Target users and features

**Say:** “QueueLess has two user groups in this presentation. Customers can search for places, join a queue, see an estimated wait, and view or leave their ticket. Business admins can manage their assigned place, control whether queueing is open, and call, finish, or skip tickets.”

### 1:30–2:10 | Slide 4: Customer UI wireframes

**Say:** “These wireframes show the customer path. The customer finds a place, checks its queue information, and joins. The My Queue screen shows the ticket number, status, people ahead, and estimated wait. The values here are examples. I’ll show the running app next.”

### 2:10–2:45 | Slide 5: Admin UI wireframes

**Say:** “The business admin dashboard summarizes the place and queue. In Manage Queue, the admin calls a waiting ticket. After serving the customer, the admin marks it done or skips it. Place settings also control queue availability and limits.”

### 2:45–3:15 | Slide 6: Technologies

**Say:** “I built the mobile app with Flutter and Dart. Provider and ChangeNotifier connect the screens to their view models. Firebase Authentication handles guest and email account sign-in. Cloud Firestore stores queue data, and Cloudinary stores uploaded photos. The app stores the photo URL in Firestore.”

### 3:15–3:55 | Slide 7: Implementation

**Say:** “A customer chooses guest access or an account, finds an open place, and joins. The app creates a ticket and keeps its status updated. The business admin sees the waiting list, calls the next ticket, and marks the service done or skipped. The queue rules check that the customer can join and that the place accepts tickets.”

### 3:55–4:40 | Slide 8: Database and API integration

**Say:** “Firestore keeps private tickets in the queues collection and public waiting status in the lines collection. The public line record does not contain the customer’s identity or ticket number. Joining uses a transaction to create the related records and update the queue state together. Photos upload to Cloudinary, while Firestore stores their HTTPS URLs.”

### 4:40–8:25 | Slide 9: Live application walkthrough

**Say and do:**

1. **4:40–5:15, customer Home:** “I’ll start in the customer app. I’ll continue as a guest, search for a demo place, and open its details.” Show the place status and queue information.
2. **5:15–5:50, join and ticket:** “The place is open, so I can join. This creates my ticket, and My Queue shows my number and current status.” Tap **Join queue** and show the ticket.
3. **5:50–6:25, business admin:** “Now I’ll switch to the business admin session. The dashboard shows the queue, and Manage Queue lets the admin call the next waiting ticket.” Tap **Call next** on the prepared demo ticket.
4. **6:25–6:55, finish service:** “The ticket is now called. After serving the customer, the admin marks it done.” Tap **Done** and, if possible, return to the customer screen to show the updated status.
5. **6:55–8:25, Firestore:** “I’ll show the matching demo records in Firestore. The private ticket is in `queues`, and the corresponding public status is in `lines`. The app writes both as part of the queue workflow.” Show only the demo ticket. Do not open account credentials or expose a customer identifier.

If a screen does not update, say what you expected and move on. Do not claim the operation succeeded unless you see the updated state. If you cannot open Firebase Console in time, keep the walkthrough moving and explain the collections using slide 8.

### 8:25–9:00 | Slide 10: Testing and results

**Say:** “In the latest output I shared, 101 Flutter tests passed, and Flutter analyze reported no errors. These are automated checks. A live phone walkthrough and manual Firestore security-rule checks are separate from those results.”

### 9:00–10:00 | Slide 11: Conclusion

**Say:** “QueueLess connects the customer’s ticket with the business admin’s queue controls. It demonstrates guest and account access, live queue handling, and Firestore integration. Possible next improvements include notifications when the app is closed, server-side queue counters, and more usability testing. Thank you. I’m ready for your questions.”

## Last-minute fallback

- If the internet fails, explain the expected flow and show the prepared wireframes. Do not say a live write succeeded if it did not.
- If the admin session is unavailable, show the customer flow and explain the admin queue screen from slide 5.
- If the Firestore Console is unavailable, explain the `queues` and `lines` records from slide 8 and continue.
- Avoid deleting tickets or changing business settings during rehearsal. Use only the prepared demo data.
