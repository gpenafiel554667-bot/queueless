import 'package:flutter/widgets.dart';

enum AppLanguage {
  english('en', 'English'),
  filipino('fil', 'Filipino'),
  bisaya('ceb', 'Bisaya');

  const AppLanguage(this.code, this.label);

  final String code;
  final String label;

  static AppLanguage fromCode(String code) => AppLanguage.values.firstWhere(
    (language) => language.code == code,
    orElse: () => AppLanguage.english,
  );
}

/// Interface strings used throughout customer and business screens.
/// Bisaya entries are drafts and need review by a fluent speaker.
class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;

  static const _filipino = <String, String>{
    'Edit profile': 'I-edit ang profile',
    'Name': 'Pangalan',
    'Enter a name.': 'Maglagay ng pangalan.',
    'Save changes': 'I-save ang mga pagbabago',
    'Continue as guest': 'Magpatuloy bilang bisita',
    'Your current queue will stay with this account.':
        'Mananatili sa account na ito ang kasalukuyan mong pila.',
    'Starting guest session...': 'Sinisimulan ang guest session…',
    'Agree and continue as guest': 'Sumang-ayon at magpatuloy bilang bisita',
    'Guest access uses a temporary ID. Your active ticket stays on this device until you create an account. Clearing app data can remove access to it.': 'Gumagamit ang guest access ng pansamantalang ID. Nasa device na ito ang aktibong ticket mo hanggang gumawa ka ng account. Maaaring mawala ito kapag binura ang data ng app.',
    'Guest access': 'Guest access',
    'Link an email and password to keep access to this profile.': 'Mag-link ng email at password para patuloy mong magamit ang profile na ito.',
    'Log in to an existing account': 'Mag-log in sa kasalukuyang account',
    'Guest queue history will not transfer.':
        'Hindi maililipat ang kasaysayan ng guest queue.',
    'Finish your guest queue before switching accounts.':
        'Tapusin muna ang guest queue bago magpalit ng account.',
    'Switch accounts?': 'Magpalit ng account?',
    'Your guest queue history will stay on this guest profile and will not transfer.': 'Mananatili sa guest profile na ito ang kasaysayan ng pila at hindi ito maililipat.',
    'Home': 'Tahanan',
    'My Queue': 'Aking Pila',
    'Alerts': 'Mga Abiso',
    'Profile': 'Profile',
    'Profile & Settings': 'Profile at Mga Setting',
    'Language': 'Wika',
    'Place': 'Lugar',
    'Nickname': 'Palayaw',
    'This name appears on your profile.':
        'Lalabas ang pangalang ito sa iyong profile.',
    'Edit profile photo': 'Palitan ang larawan sa profile',
    'Change profile photo': 'Pumili ng larawan sa profile',
    'Remove profile photo': 'Alisin ang larawan sa profile',
    'Remove profile photo?': 'Alisin ang larawan sa profile?',
    'The photo will be removed from your profile. Its Cloudinary file will remain in your Cloudinary account.': 'Aalisin ang larawan sa iyong profile. Mananatili ang file nito sa iyong Cloudinary account.',
    'Profile photo': 'Larawan sa profile',
    'Profile updated.': 'Na-update ang profile.',
    'Profile photo updated.': 'Na-update ang larawan sa profile.',
    'Profile photo removed.': 'Inalis ang larawan sa profile.',
    'Save nickname': 'I-save ang palayaw',
    'Enter a nickname.': 'Maglagay ng palayaw.',
    'Use 40 characters or fewer.': 'Gumamit ng 40 character o mas kaunti.',
    'Search places': 'Maghanap ng mga lugar',
    'Log out': 'Mag-log out',
    'Queue history': 'Kasaysayan ng pila',
    'Your past visits': 'Mga dati mong pagbisita',
    'Waiting': 'Naghihintay',
    'Called': 'Tinawag',
    'Done': 'Tapos na',
    'Skipped': 'Nalaktawan',
    'Left': 'Umalis',
    'Soon': 'Malapit na',
    'Report a problem': 'Mag-ulat ng problema',
    'Tell us what went wrong': 'Sabihin sa amin ang nangyari',
    'My reports': 'Aking mga ulat',
    'See if they are fixed': 'Tingnan kung naayos na',
    'Send feedback': 'Magpadala ng puna',
    'Rate QueueLess': 'I-rate ang QueueLess',
    'Delete account': 'Burahin ang account',
    'Remove your profile and login': 'Alisin ang iyong profile at pag-login',
    'We keep only your name, email, and queue records.':
        'Pangalan, email, at tala ng pila mo lamang ang itinatago namin.',
    'Customer': 'Customer',
    'All': 'Lahat',
    'View': 'Tingnan',
    'Good morning': 'Magandang umaga',
    'Good afternoon': 'Magandang hapon',
    'Good evening': 'Magandang gabi',
    'Something went wrong': 'May nagawang hindi tama',
    'No places found': 'Walang nahanap na lugar',
    'Try another word or choose a different filter.':
        'Sumubok ng ibang salita o pumili ng ibang filter.',
    'You are not in a queue': 'Wala ka sa pila',
    'Find a place and join the line from Home.':
        'Maghanap ng lugar at sumali sa pila mula sa Tahanan.',
    'Find a place': 'Maghanap ng lugar',
    'People ahead': 'Mga nauna sa iyo',
    'Now serving': 'Kasalukuyang tinatawag',
    'You are next. Stay close to the counter.':
        'Ikaw na ang susunod. Manatili malapit sa counter.',
    'You are next.': 'Ikaw na ang susunod.',
    'person': 'tao',
    'people': 'tao',
    'Almost your turn, {ahead} {people} ahead!':
        'Malapit ka nang matawag; {ahead} {people} na lang ang nauuna!',
    'You are in line. This screen updates by itself.':
        'Nasa pila ka. Awtomatikong nag-a-update ang screen na ito.',
    'It is your turn! Please go to the counter.':
        'Ikaw na ang tinatawag! Pumunta sa counter.',
    'All done. Thank you for waiting.': 'Tapos na. Salamat sa paghihintay.',
    'You were skipped. You can join the queue again.':
        'Nalaktawan ka. Maaari kang pumila ulit.',
    'You left this queue.': 'Umalis ka sa pilang ito.',
    'Estimated wait: about': 'Tinatayang paghihintay: humigit-kumulang',
    'Estimated wait: about {minutes} min':
        'Tinatayang paghihintay: mga {minutes} minuto',
    'Leave the queue?': 'Umalis sa pila?',
    'You will lose your number {ticket}. You can join again later, but at the end of the line.': 'Mawawala ang numero mong {ticket}. Maaari kang pumila ulit pero sa hulihan na.',
    'Stay': 'Manatili',
    'Leave': 'Umalis',
    'Leave Queue': 'Umalis sa Pila',
    'Back to places': 'Bumalik sa mga lugar',
    'Leaving…': 'Umaalis…',
    'Your number': 'Numero mo',
    'Alerts show while the app is open. Alerts when the app is closed are planned.': 'Lalabas ang mga alerto habang bukas ang app. Nakaplano ang alerto kapag sarado ang app.',
    'No alerts yet': 'Wala pang alerto',
    'Alerts show up here while you are in a queue.':
        'Dito lalabas ang mga alerto habang nasa pila ka.',
    'Alert me when this many people are ahead':
        'Abisuhan ako kapag ganito na lang karami ang nauuna sa akin',
    'No history yet': 'Wala pang kasaysayan',
    'Your finished visits will show here.':
        'Dito makikita ang mga natapos mong pagbisita.',
    'Please go to the counter at {place}.': 'Pumunta sa counter ng {place}.',
    'Thank you for waiting at {place}.': 'Salamat sa paghihintay sa {place}.',
    '{ahead} {people} ahead of you.': '{ahead} {people} ang nauuna sa iyo.',
    '{ahead} {people} are ahead of you.': '{ahead} {people} ang nauuna sa iyo.',
    '{ahead} person is ahead of you.': '{ahead} tao ang nauuna sa iyo.',
    '{ahead} people are ahead of you.': '{ahead} tao ang nauuna sa iyo.',
    'Almost your turn': 'Malapit ka nang matawag',
    'It is your turn': 'Ikaw na ang tinatawag',
    'All done': 'Tapos na',
    'You were skipped': 'Nalaktawan ka',
    'Welcome back': 'Maligayang pagbabalik',
    'Log in to see your queue and your turn.':
        'Mag-log in upang makita ang iyong pila at kung kailan ka tatawagin.',
    'Email': 'Email',
    'Password': 'Password',
    'Forgot password?': 'Nakalimutan ang password?',
    'Log in': 'Mag-log in',
    'Logging in…': 'Nagla-log in…',
    'New to QueueLess?': 'Bago ka sa QueueLess?',
    'Create an account': 'Gumawa ng account',
    'Business owner? Contact the QueueLess developer ({contact}) to get a business account.': 'May-ari ng negosyo? Makipag-ugnayan sa developer ng QueueLess ({contact}) para makakuha ng business account.',
    'Create your account': 'Gumawa ng iyong account',
    'It takes less than a minute.': 'Wala pang isang minuto ito.',
    'Full name': 'Buong pangalan',
    'At least 6 characters': 'Hindi bababa sa 6 na character',
    'I agree to the privacy notice. QueueLess keeps only my name, email, and queue records (RA 10173).': 'Sumasang-ayon ako sa paunawa sa privacy. Pangalan, email, at tala ng pila ko lamang ang itinatago ng QueueLess (RA 10173).',
    'Read the privacy notice': 'Basahin ang paunawa sa privacy',
    'Create account': 'Gumawa ng account',
    'Creating your account…': 'Ginagawa ang iyong account…',
    'Already have an account?': 'May account ka na ba?',
    'This is for customers. Business owners: contact the developer ({contact}).': 'Para ito sa mga customer. Mga may-ari ng negosyo: makipag-ugnayan sa developer ({contact}).',
    'Enter your email.': 'Ilagay ang iyong email.',
    'Enter your password.': 'Ilagay ang iyong password.',
    'Enter your full name.': 'Ilagay ang iyong buong pangalan.',
    'Use at least 6 characters for the password.':
        'Gumamit ng hindi bababa sa 6 na character para sa password.',
    'Please agree to the privacy notice to continue.':
        'Sumang-ayon muna sa paunawa sa privacy upang magpatuloy.',
    'Reset your password': 'I-reset ang iyong password',
    'Enter your email and we will send you a reset link.': 'Ilagay ang iyong email at padadalhan ka namin ng link para i-reset ang password.',
    'If an account exists for that email, a reset link was sent. Check your spam folder too.': 'Kung may account para sa email na iyon, nagpadala kami ng link. Tingnan din ang iyong spam folder.',
    'Send reset link': 'Ipadala ang reset link',
    'Sending…': 'Ipinapadala…',
    'Back to log in': 'Bumalik sa pag-log in',
    'Skip the line, not the service.': 'Laktawan ang pila, hindi ang serbisyo.',
    'Join queues from your phone and come back when it is almost your turn.': 'Pumila gamit ang iyong telepono at bumalik kapag malapit na ang iyong turno.',
    'Pick a place': 'Pumili ng lugar',
    'Clinics, barbershops, and offices near you.':
        'Mga klinika, barberya, at opisina malapit sa iyo.',
    'Get your number': 'Kunin ang iyong numero',
    'Join the line from your phone.':
        'Sumali sa pila gamit ang iyong telepono.',
    'Come when called': 'Pumunta kapag tinawag',
    'We alert you when your turn is near.':
        'Aabisuhan ka namin kapag malapit na ang iyong turno.',
    'I already have an account': 'May account na ako',
    'Place not found': 'Hindi nahanap ang lugar',
    'This place may have been removed.': 'Maaaring inalis na ang lugar na ito.',
    'This business is not taking customers right now.':
        'Hindi muna tumatanggap ng customer ang negosyong ito.',
    'This place is closed right now. You can join when it opens.': 'Sarado ang lugar na ito ngayon. Maaari kang pumila kapag nagbukas na ito.',
    'The queue is full right now. Please try again later.':
        'Puno ang pila ngayon. Subukan ulit mamaya.',
    'Est. wait': 'Tantyang hintay',
    'Priority: Senior / PWD / Pregnant': 'Prayoridad: Senior / PWD / Buntis',
    'We only keep your name and queue records (RA 10173).':
        'Pangalan at tala ng pila mo lamang ang itinatago namin (RA 10173).',
    'Closed': 'Sarado',
    'Queue full': 'Puno ang pila',
    'Join Queue': 'Sumali sa Pila',
    'Joining...': 'Sumasali…',
    'You are in. We will alert you when it is near.':
        'Kasali ka na. Aabisuhan ka namin kapag malapit na ang iyong turno.',
    'Your queue number': 'Numero mo sa pila',
    'Joined at {time}': 'Sumali nang {time}',
    'We only keep your name and queue records for this visit (RA 10173).': 'Pangalan at tala ng pila mo lamang ang itinatago namin para sa pagbisitang ito (RA 10173).',
    'Track my queue': 'Subaybayan ang pila ko',
    'Dashboard': 'Dashboard',
    'Queue': 'Pila',
    'Settings': 'Mga setting',
    'Businesses': 'Mga negosyo',
    'Add': 'Magdagdag',
    'Reports': 'Mga ulat',
    'Terms': 'Mga tuntunin',
    'No place selected': 'Walang napiling lugar',
    'No place is assigned to your account. Contact the QueueLess developer.': 'Walang lugar na nakatalaga sa iyong account. Makipag-ugnayan sa developer ng QueueLess.',
    'This business is suspended by the developer. Contact them to continue.': 'Sinuspinde ng developer ang negosyong ito. Makipag-ugnayan sa kanila upang magpatuloy.',
    'Tickets today': 'Mga ticket ngayong araw',
    'Served': 'Naserbisyuhan',
    'Avg wait': 'Karaniwang hintay',
    'Avg service': 'Karaniwang serbisyo',
    'Open Queue': 'Buksan ang pila',
    'Admin dashboard': 'Dashboard ng admin',
    'Suspended': 'Sinuspinde',
    'Open': 'Bukas',
    'Choose a place on the Dashboard.': 'Pumili ng lugar sa Dashboard.',
    'No one in line, nice!': 'Walang nakapila, ayos!',
    'Waiting list': 'Listahan ng naghihintay',
    'Waiting tickets will appear here.':
        'Dito lalabas ang mga ticket na naghihintay.',
    'Business suspended': 'Sinuspinde ang negosyo',
    'No one waiting': 'Walang naghihintay',
    'Call Next {ticket}': 'Tawagin ang susunod na {ticket}',
    'Calling...': 'Tumatawag…',
    'Manage Queue': 'Pamahalaan ang pila',
    'NOW SERVING': 'KASALUKUYANG TINATAWAG',
    'Priority': 'Prayoridad',
    'No ticket is being served.':
        'Walang kasalukuyang siniserbisyuhang ticket.',
    'Called {minutes} min ago': 'Tinawag {minutes} minuto na ang nakalipas',
    'Called {minutes} min ago. If they are not here, tap Skip.': 'Tinawag {minutes} minuto na ang nakalipas. Kung wala pa sila, pindutin ang Laktawan.',
    'Skip': 'Laktawan',
    'Remove': 'Alisin',
    'Skip {ticket}?': 'Laktawan ang {ticket}?',
    'Remove {ticket}?': 'Alisin ang {ticket}?',
    'The customer will be marked as skipped and must join the queue again.':
        'Mamarkahang nalaktawan ang customer at kailangang pumila ulit.',
    'This ticket will be taken out of the queue.':
        'Aalisin ang ticket na ito sa pila.',
    'Close the day?': 'Isara ang araw?',
    'Everyone still in line ({waiting} waiting) is removed, the place closes, and tomorrow starts fresh.': 'Aalisin ang lahat ng nasa pila ({waiting} naghihintay), isasara ang lugar, at magsisimula ulit bukas.',
    'Close day': 'Isara ang araw',
    'Day closed. Tomorrow starts fresh.':
        'Sarado na ang araw. Magsisimula ulit bukas.',
    'Place Settings': 'Mga setting ng lugar',
    'This business is suspended by the developer. Settings are locked.':
        'Sinuspinde ng developer ang negosyong ito. Naka-lock ang mga setting.',
    'Open for queueing': 'Bukas para sa pagpila',
    'Customers can join the queue.': 'Maaaring pumila ang mga customer.',
    'Closed. Customers cannot join.':
        'Sarado. Hindi makakapila ang mga customer.',
    'Closing...': 'Isinasara…',
    'Close the day': 'Isara ang araw',
    'Closing the day removes everyone still in line and closes the place. Do it at the end of each day.': 'Aalisin sa pila ang lahat at isasara ang lugar kapag isinara ang araw. Gawin ito sa pagtatapos ng bawat araw.',
    'Queue settings': 'Mga setting ng pila',
    'Average service time': 'Karaniwang oras ng serbisyo',
    'Less time': 'Bawasan ang oras',
    'More time': 'Dagdagan ang oras',
    '{minutes} min per person': '{minutes} minuto bawat tao',
    'Real average today: {minutes} min. Used for the wait estimate customers see.': 'Tunay na average ngayong araw: {minutes} minuto. Ginagamit ito sa tantyang hintay ng mga customer.',
    'Used for the wait estimate customers see.':
        'Ginagamit ito sa tantyang hintay na makikita ng mga customer.',
    'Maximum queue size (0 = no limit)':
        'Pinakamaraming tao sa pila (0 = walang limitasyon)',
    'Priority lane': 'Pilang prayoridad',
    'Senior citizens, persons with disabilities, and pregnant women are called first.': 'Unang tinatawag ang mga senior citizen, taong may kapansanan, at buntis.',
    'Saving...': 'Sine-save…',
    'Save settings': 'I-save ang mga setting',
    'Signed in as {email}': 'Naka-sign in bilang {email}',
    'Settings saved.': 'Na-save ang mga setting.',
    'Place added to the owner.': 'Naidagdag ang lugar sa may-ari.',
    'Account created': 'Nagawa ang account',
    '{place} is ready.': 'Handa na ang {place}.',
    'Login email': 'Email sa pag-login',
    'Temporary password': 'Pansamantalang password',
    'A reset email was also sent, so the owner can choose a new password. It may be in the spam folder.': 'Nagpadala rin kami ng email para makapili ang may-ari ng bagong password. Tingnan ang spam folder.',
    'The reset email could not be sent. Give the password to the owner directly.': 'Hindi naipadala ang email para mag-reset. Direktang ibigay sa may-ari ang password.',
    'Copy the password now. It is not shown again.':
        'Kopyahin na ang password. Hindi na ito ipapakita muli.',
    'Copy password': 'Kopyahin ang password',
    'Add business': 'Magdagdag ng negosyo',
    'New owner': 'Bagong may-ari',
    'Existing owner': 'Kasalukuyang may-ari',
    'Owner': 'May-ari',
    'No owner accounts yet. Create a new owner first.':
        'Wala pang account ng may-ari. Gumawa muna ng bagong may-ari.',
    'The owner already accepted the Terms. This only adds another place to their account.': 'Tinanggap na ng may-ari ang Mga Tuntunin. Magdaragdag lang ito ng lugar sa account nila.',
    'Business': 'Negosyo',
    'Business name': 'Pangalan ng negosyo',
    'Address (street, barangay, Davao City)':
        'Address (kalye, barangay, Davao City)',
    'Type of business': 'Uri ng negosyo',
    'Owner account': 'Account ng may-ari',
    'Owner full name': 'Buong pangalan ng may-ari',
    'Owner email': 'Email ng may-ari',
    'A temporary password is created and shown once after you save.': 'Gagawa ng pansamantalang password at isang beses lang ito ipapakita pagkatapos mag-save.',
    'The business owner has read and agreed to the Terms and Conditions.':
        'Nabasa at sinang-ayunan ng may-ari ang Mga Tuntunin at Kondisyon.',
    'Read the Terms and Conditions': 'Basahin ang Mga Tuntunin at Kondisyon',
    'Add place to owner': 'Magdagdag ng lugar sa may-ari',
    'Create business account': 'Gumawa ng account ng negosyo',
    'No businesses yet': 'Wala pang negosyo',
    'Add the first business and its owner account.':
        'Idagdag ang unang negosyo at account ng may-ari nito.',
    'No owner account yet': 'Wala pang account ng may-ari',
    'Owner: {owners}': 'May-ari: {owners}',
    'More': 'Higit pa',
    'Edit details': 'Baguhin ang detalye',
    'Manage photos': 'Pamahalaan ang mga larawan',
    'Manage place photos': 'Pamahalaan ang mga larawan ng lugar',
    'Add up to four Cloudinary photos for your listing.': 'Magdagdag ng hanggang apat na Cloudinary na larawan para sa iyong listing.',
    'Reactivate': 'Muling buhayin',
    'Suspend': 'Suspindihin',
    'Suspend {place}?': 'Suspindihin ang {place}?',
    'Customers cannot join and the owner cannot process the queue until you reactivate it. People already in line stay.': 'Hindi makakapila ang mga customer at hindi mapoproseso ng may-ari ang pila hangga’t hindi ito muling binubuksan. Mananatili ang mga nakapila na.',
    'Edit business': 'Baguhin ang negosyo',
    'Address': 'Address',
    'Cancel': 'Kanselahin',
    'Save': 'I-save',
    'Feedback': 'Puna',
    'Business admin': 'Admin ng negosyo',
    'No reports': 'Walang ulat',
    'Nothing has been reported yet.': 'Wala pang naiuulat.',
    'No feedback': 'Wala pang puna',
    'No feedback has been sent yet.': 'Wala pang naipapadalang puna.',
    'Average rating {rating} from {count} {responses}.':
        'Karaniwang marka na {rating} mula sa {count} {responses}.',
    'response': 'sagot',
    'responses': 'mga sagot',
    '{count} not fixed yet': '{count} hindi pa naaayos',
    'Sent': 'Naipadala',
    'In review': 'Sinusuri',
    'Fixed': 'Naayos',
    'Wrong queue number': 'Maling numero sa pila',
    'No alert received': 'Walang natanggap na alerto',
    'App is slow or crashing': 'Mabagal o nagsasara ang app',
    'Problem with a business': 'Problema sa negosyo',
    'Other': 'Iba pa',
    'Remove this photo?': 'Alisin ang larawang ito?',
    'It is removed from the app. The file stays in your Cloudinary account until you delete it there.': 'Aalisin ito sa app. Mananatili ang file sa Cloudinary account mo hanggang burahin mo ito roon.',
    'Photo {number}': 'Larawan {number}',
    'Main': 'Pangunahin',
    'Remove photo': 'Alisin ang larawan',
    'Make main': 'Gawing pangunahing larawan',
    'Photo upload is not set up yet. Add your Cloudinary names in lib/core/cloudinary_config.dart.': 'Hindi pa nakaayos ang pag-upload ng larawan. Idagdag ang pangalan ng Cloudinary sa mga setting.',
    '{count}/{max} photos. The first one is the main photo.':
        '{count}/{max} larawan. Ang una ang pangunahing larawan.',
    'No photos yet': 'Wala pang larawan',
    'Add photos so customers can see the place.':
        'Magdagdag ng larawan para makita ng mga customer ang lugar.',
    'Uploading...': 'Ina-upload…',
    'Add photo': 'Magdagdag ng larawan',
    'Photo limit reached': 'Naabot na ang limitasyon ng larawan',
    'Photos': 'Mga larawan',
    'Type of business (for example Pharmacy, Restaurant)':
        'Uri ng negosyo (halimbawa, botika o restawran)',
    'Report sent. Thank you!': 'Naipadala ang ulat. Salamat!',
    'Something wrong? Tell us.': 'May problema ba? Sabihin sa amin.',
    'What kind of problem?': 'Anong uri ng problema?',
    'What happened?': 'Ano ang nangyari?',
    'For example: my number did not move for 30 minutes.':
        'Halimbawa: hindi gumalaw ang numero ko sa loob ng 30 minuto.',
    'We may email you at {email} about this report.':
        'Maaaring mag-email kami sa {email} tungkol sa ulat na ito.',
    'Sending...': 'Ipinapadala…',
    'Send report': 'Ipadala ang ulat',
    'Thank you for your feedback!': 'Salamat sa iyong puna!',
    'How is QueueLess working for you?':
        'Kumusta ang paggamit mo sa QueueLess?',
    'star': 'bituin',
    'stars': 'mga bituin',
    'Your message (optional)': 'Mensahe mo (opsyonal)',
    'What do you like? What should we improve?':
        'Ano ang nagustuhan mo? Ano ang dapat naming pagbutihin?',
    'No reports yet': 'Wala pang ulat',
    'Problems you report will show here with their status.': 'Dito makikita ang mga iniulat mong problema at ang katayuan ng mga ito.',
    'This removes your profile and your login. It cannot be undone. If you are in a queue, your ticket is cancelled first.': 'Aalisin nito ang iyong profile at login. Hindi na ito maibabalik. Kung nasa pila ka, kakanselahin muna ang iyong ticket.',
    'Past queue records stay with an anonymous ID and a ticket number. They no longer point to a profile.': 'Mananatili ang mga dating tala ng pila kasama ang anonymous ID at numero ng ticket. Hindi na nakaturo ang mga ito sa profile.',
    'Your password': 'Iyong password',
    'Type DELETE to confirm': 'I-type ang DELETE para kumpirmahin',
    'Deleting...': 'Binubura…',
    'Delete my account': 'Burahin ang account ko',
    'Keep my account': 'Panatilihin ang account ko',
    'Dark mode': 'Madilim na tema',
    'Terms and Conditions': 'Mga Tuntunin at Kondisyon',
    'Version {version} - for business partners':
        'Bersyon {version} - para sa mga kasosyo sa negosyo',
    'The official Terms text is shown in English.':
        'Ipinapakita sa Ingles ang opisyal na teksto ng Mga Tuntunin.',
    'Questions? Contact the developer: {contact}':
        'May tanong? Makipag-ugnayan sa developer: {contact}',
  };

  static const _bisaya = <String, String>{
    'Edit profile': 'Usba ang profile',
    'Name': 'Ngalan',
    'Enter a name.': 'Pagsulod og ngalan.',
    'Save changes': 'I-save ang mga kausaban',
    'Continue as guest': 'Padayon isip bisita',
    'Your current queue will stay with this account.':
        'Magpabilin sa kini nga account ang imong kasamtangang linya.',
    'Starting guest session...': 'Gisugdan ang guest session…',
    'Agree and continue as guest': 'Uyon ug padayon isip bisita',
    'Guest access uses a temporary ID. Your active ticket stays on this device until you create an account. Clearing app data can remove access to it.': 'Ang guest access mogamit og temporaryong ID. Magpabilin sa kini nga device ang imong aktibong ticket hangtod maghimo ka og account. Mahimong mawala ang access kon papason ang data sa app.',
    'Guest access': 'Guest access',
    'Link an email and password to keep access to this profile.': 'I-link ang email ug password aron magamit gihapon nimo kini nga profile.',
    'Log in to an existing account': 'Sulod sa kasamtangang account',
    'Guest queue history will not transfer.':
        'Dili mabalhin ang kasaysayan sa guest queue.',
    'Finish your guest queue before switching accounts.':
        'Humanon una ang imong guest queue sa dili pa mag-ilis og account.',
    'Switch accounts?': 'Mag-ilis og account?',
    'Your guest queue history will stay on this guest profile and will not transfer.': 'Magpabilin sa guest profile ang kasaysayan sa imong linya ug dili kini mabalhin.',
    'Home': 'Balay',
    'My Queue': 'Akong Linya',
    'Alerts': 'Mga Pahibalo',
    'Profile': 'Akong Profile',
    'Profile & Settings': 'Profile ug Mga Setting',
    'Language': 'Pinulongan',
    'Place': 'Lugar',
    'Nickname': 'Angga',
    'This name appears on your profile.':
        'Mogawas kining ngalan sa imong profile.',
    'Edit profile photo': 'Usba ang litrato sa profile',
    'Change profile photo': 'Pagpili og litrato sa profile',
    'Remove profile photo': 'Tangtanga ang litrato sa profile',
    'Remove profile photo?': 'Tangtangon ang litrato sa profile?',
    'The photo will be removed from your profile. Its Cloudinary file will remain in your Cloudinary account.': 'Tangtangon ang litrato sa imong profile. Magpabilin ang file niini sa imong Cloudinary account.',
    'Profile photo': 'Litrato sa profile',
    'Profile updated.': 'Na-update ang profile.',
    'Profile photo updated.': 'Na-update ang litrato sa profile.',
    'Profile photo removed.': 'Natangtang ang litrato sa profile.',
    'Save nickname': 'I-save ang angga',
    'Enter a nickname.': 'Pagsulod og angga.',
    'Use 40 characters or fewer.': 'Gamita ang 40 ka karakter o mas mubo.',
    'Search places': 'Pangitaa ang mga lugar',
    'Log out': 'Gawas',
    'Queue history': 'Kasaysayan sa linya',
    'Your past visits': 'Imong nangaging mga pagbisita',
    'Waiting': 'Naghulat',
    'Called': 'Gitawag',
    'Done': 'Nahuman',
    'Skipped': 'Nalaktawan',
    'Left': 'Mibiya',
    'Soon': 'Duol na',
    'Report a problem': 'Ireport ang problema',
    'Tell us what went wrong': 'Sultihi kami unsay nahitabo',
    'My reports': 'Akong mga report',
    'See if they are fixed': 'Tan-awa kon naayo na',
    'Send feedback': 'Ipadala ang feedback',
    'Rate QueueLess': 'Hatagi og rating ang QueueLess',
    'Delete account': 'Tangtanga ang account',
    'Remove your profile and login': 'Tangtanga ang imong profile ug login',
    'We keep only your name, email, and queue records.':
        'Imong ngalan, email, ug mga rekord sa linya ra among tipigan.',
    'Customer': 'Kustomer',
    'All': 'Tanan',
    'View': 'Tan-awa',
    'Good morning': 'Maayong buntag',
    'Good afternoon': 'Maayong hapon',
    'Good evening': 'Maayong gabii',
    'Something went wrong': 'Naay problema',
    'No places found': 'Walay nakit-an nga lugar',
    'Try another word or choose a different filter.':
        'Sulayi og laing pulong o pagpili og laing filter.',
    'You are not in a queue': 'Wala ka sa linya',
    'Find a place and join the line from Home.':
        'Pangitaa ang lugar ug apil sa linya gikan sa Balay.',
    'Find a place': 'Pangitaa ang lugar',
    'People ahead': 'Mga nauna kanimo',
    'Now serving': 'Giserbisyohan karon',
    'You are next. Stay close to the counter.':
        'Ikaw na ang sunod. Duol lang sa counter.',
    'You are next.': 'Ikaw na ang sunod.',
    'person': 'ka tawo',
    'people': 'ka tawo',
    'Almost your turn, {ahead} {people} ahead!':
        'Duol na imong turno; {ahead} {people} na lang ang una.',
    'You are in line. This screen updates by itself.':
        'Naa ka sa linya. Awtomatikong mo-update kining screen.',
    'It is your turn! Please go to the counter.':
        'Imoha na ang turno! Adto sa counter.',
    'All done. Thank you for waiting.': 'Human na. Salamat sa paghulat.',
    'You were skipped. You can join the queue again.':
        'Nalaktawan ka. Mahimo kang moapil pag-usab sa linya.',
    'You left this queue.': 'Mibiya ka sa linya.',
    'Estimated wait: about': 'Gibanabanang hulat: mga',
    'Estimated wait: about {minutes} min':
        'Gibanabanang hulat: mga {minutes} ka minuto',
    'Leave the queue?': 'Mobiya sa linya?',
    'You will lose your number {ticket}. You can join again later, but at the end of the line.': 'Mawala ang imong numero nga {ticket}. Mahimo ka moapil pag-usab pero sa luyo na sa linya.',
    'Stay': 'Pabilin',
    'Leave': 'Biyaa',
    'Leave Queue': 'Biyaa ang Linya',
    'Back to places': 'Balik sa mga lugar',
    'Leaving…': 'Mobiya…',
    'Your number': 'Imong numero',
    'Alerts show while the app is open. Alerts when the app is closed are planned.': 'Makita ang mga pahibalo samtang bukas ang app. Nakanus-a ang pahibalo kon sirado ang app.',
    'No alerts yet': 'Wala pay pahibalo',
    'Alerts show up here while you are in a queue.':
        'Dinhi makita ang mga pahibalo samtang naa ka sa linya.',
    'Alert me when this many people are ahead':
        'Pahibaloa ko kon ingon ani na lang kadaghan ang nauna kanako',
    'No history yet': 'Wala pay kasaysayan',
    'Your finished visits will show here.':
        'Dinhi makita ang nahuman nimong mga pagbisita.',
    'Please go to the counter at {place}.': 'Adto sa counter sa {place}.',
    'Thank you for waiting at {place}.': 'Salamat sa paghulat sa {place}.',
    '{ahead} {people} ahead of you.': '{ahead} {people} ang una kanimo.',
    '{ahead} {people} are ahead of you.': '{ahead} {people} ang una kanimo.',
    '{ahead} person is ahead of you.': '{ahead} ka tawo ang una kanimo.',
    '{ahead} people are ahead of you.': '{ahead} ka tawo ang una kanimo.',
    'Almost your turn': 'Duol na imong turno',
    'It is your turn': 'Imoha na ang turno',
    'All done': 'Human na',
    'You were skipped': 'Nalaktawan ka',
    'Welcome back': 'Maayong pagbalik',
    'Log in to see your queue and your turn.':
        'Sulod aron makita ang imong linya ug turno.',
    'Email': 'Email',
    'Password': 'Password',
    'Forgot password?': 'Nakalimot sa password?',
    'Log in': 'Sulod',
    'Logging in…': 'Gisudlan…',
    'New to QueueLess?': 'Bag-o ka sa QueueLess?',
    'Create an account': 'Paghimo og account',
    'Business owner? Contact the QueueLess developer ({contact}) to get a business account.': 'Tag-iya og negosyo? Kontaka ang developer sa QueueLess ({contact}) aron makakuha og business account.',
    'Create your account': 'Paghimo sa imong account',
    'It takes less than a minute.': 'Mubo ra kini og usa ka minuto.',
    'Full name': 'Tibuok ngalan',
    'At least 6 characters': 'Labing menos 6 ka karakter',
    'I agree to the privacy notice. QueueLess keeps only my name, email, and queue records (RA 10173).': 'Nauyon ko sa pahibalo sa pribasiya. Imong ngalan, email, ug rekord sa linya ra ang tipigan sa QueueLess (RA 10173).',
    'Read the privacy notice': 'Basaha ang pahibalo sa pribasiya',
    'Create account': 'Paghimo og account',
    'Creating your account…': 'Gihimo ang imong account…',
    'Already have an account?': 'Aduna na kay account?',
    'This is for customers. Business owners: contact the developer ({contact}).': 'Para kini sa mga kustomer. Mga tag-iya sa negosyo: kontaka ang developer ({contact}).',
    'Enter your email.': 'Isulod ang imong email.',
    'Enter your password.': 'Isulod ang imong password.',
    'Enter your full name.': 'Isulod ang imong tibuok ngalan.',
    'Use at least 6 characters for the password.':
        'Gamita ang labing menos 6 ka karakter sa password.',
    'Please agree to the privacy notice to continue.':
        'Uyon una sa pahibalo sa pribasiya aron mopadayon.',
    'Reset your password': 'I-reset ang imong password',
    'Enter your email and we will send you a reset link.': 'Isulod ang imong email ug ipadad-an ka namo og link sa pag-reset sa password.',
    'If an account exists for that email, a reset link was sent. Check your spam folder too.': 'Kon adunay account para niana nga email, gipadala na ang reset link. Susiha usab ang spam folder.',
    'Send reset link': 'Ipadala ang reset link',
    'Sending…': 'Gipadala…',
    'Back to log in': 'Balik sa pagsulod',
    'Skip the line, not the service.': 'Laktawi ang linya, ayaw ang serbisyo.',
    'Join queues from your phone and come back when it is almost your turn.': 'Apil sa linya gamit ang imong telepono ug balik kon duol na imong turno.',
    'Pick a place': 'Pagpili og lugar',
    'Clinics, barbershops, and offices near you.':
        'Mga klinika, barberya, ug opisina duol kanimo.',
    'Get your number': 'Kuhaa ang imong numero',
    'Join the line from your phone.': 'Apil sa linya gamit ang imong telepono.',
    'Come when called': 'Adto kon tawagon na',
    'We alert you when your turn is near.':
        'Pahibal-on ka namo kon duol na imong turno.',
    'I already have an account': 'Aduna na koy account',
    'Place not found': 'Walay nakit-an nga lugar',
    'This place may have been removed.':
        'Mahimong gitangtang na kining lugara.',
    'This business is not taking customers right now.':
        'Dili modawat og kustomer ang maong negosyo karon.',
    'This place is closed right now. You can join when it opens.':
        'Sirado kining lugara karon. Mahimo kang mopila kon moabli na.',
    'The queue is full right now. Please try again later.':
        'Puno ang linya karon. Sulayi pag-usab unya.',
    'Est. wait': 'Banabanang hulat',
    'Priority: Senior / PWD / Pregnant': 'Prayoridad: Senior / PWD / Buntis',
    'We only keep your name and queue records (RA 10173).':
        'Imong ngalan ug rekord sa linya ra ang tipigan namo (RA 10173).',
    'Closed': 'Sirado',
    'Queue full': 'Puno ang linya',
    'Join Queue': 'Apil sa Linya',
    'Joining...': 'Nag-apil…',
    'You are in. We will alert you when it is near.':
        'Naa na ka sa linya. Pahibal-on ka namo kon duol na imong turno.',
    'Your queue number': 'Imong numero sa linya',
    'Joined at {time}': 'Mi-apil sa {time}',
    'We only keep your name and queue records for this visit (RA 10173).': 'Imong ngalan ug rekord sa linya ra ang tipigan namo para niining pagbisita (RA 10173).',
    'Track my queue': 'Sunda ang akong linya',
    'Dashboard': 'Dashboard',
    'Queue': 'Linya',
    'Settings': 'Mga setting',
    'Businesses': 'Mga negosyo',
    'Add': 'Dugang',
    'Reports': 'Mga report',
    'Terms': 'Mga kondisyon',
    'No place selected': 'Walay napiling lugar',
    'No place is assigned to your account. Contact the QueueLess developer.': 'Walay lugar nga gi-assign sa imong account. Kontaka ang developer sa QueueLess.',
    'This business is suspended by the developer. Contact them to continue.': 'Gisuspinde sa developer kining negosyoha. Kontaka sila aron makapadayon.',
    'Tickets today': 'Mga ticket karong adlawa',
    'Served': 'Naasikaso',
    'Avg wait': 'Kasagarang hulat',
    'Avg service': 'Kasagarang serbisyo',
    'Open Queue': 'Ablihi ang linya',
    'Admin dashboard': 'Dashboard sa admin',
    'Suspended': 'Gisuspinde',
    'Open': 'Abli',
    'Choose a place on the Dashboard.': 'Pagpili og lugar sa Dashboard.',
    'No one in line, nice!': 'Walay nagpila, maayo!',
    'Waiting list': 'Listahan sa naghulat',
    'Waiting tickets will appear here.':
        'Dinhi makita ang mga ticket nga naghulat.',
    'Business suspended': 'Gisuspinde ang negosyo',
    'No one waiting': 'Walay naghulat',
    'Call Next {ticket}': 'Tawaga ang sunod nga {ticket}',
    'Calling...': 'Nagtawag…',
    'Manage Queue': 'Pagdumala sa linya',
    'NOW SERVING': 'GASERBISYOHAN KARON',
    'Priority': 'Prayoridad',
    'No ticket is being served.': 'Walay ticket nga giatiman karon.',
    'Called {minutes} min ago': 'Gitawag {minutes} minuto na ang milabay',
    'Called {minutes} min ago. If they are not here, tap Skip.': 'Gitawag {minutes} minuto na ang milabay. Kon wala pa sila, pindota ang Laktawi.',
    'Skip': 'Laktawi',
    'Remove': 'Tangtanga',
    'Skip {ticket}?': 'Laktawan ang {ticket}?',
    'Remove {ticket}?': 'Tangtangon ang {ticket}?',
    'The customer will be marked as skipped and must join the queue again.':
        'Markahan nga nalaktawan ang kustomer ug kinahanglan mopila pag-usab.',
    'This ticket will be taken out of the queue.':
        'Tangtangon kining ticket gikan sa linya.',
    'Close the day?': 'Isira ang adlaw?',
    'Everyone still in line ({waiting} waiting) is removed, the place closes, and tomorrow starts fresh.': 'Tangtangon ang tanan nga naa pa sa linya ({waiting} naghulat), sirad-an ang lugar, ug magsugod pag-usab ugma.',
    'Close day': 'Isira ang adlaw',
    'Day closed. Tomorrow starts fresh.':
        'Sirado na ang adlaw. Magsugod pag-usab ugma.',
    'Place Settings': 'Mga setting sa lugar',
    'This business is suspended by the developer. Settings are locked.':
        'Gisuspinde sa developer kining negosyoha. Naka-lock ang mga setting.',
    'Open for queueing': 'Abli para sa pagpila',
    'Customers can join the queue.': 'Mahimong mopila ang mga kustomer.',
    'Closed. Customers cannot join.': 'Sirado. Dili makapila ang mga kustomer.',
    'Closing...': 'Gisirad-an…',
    'Close the day': 'Isira ang adlaw',
    'Closing the day removes everyone still in line and closes the place. Do it at the end of each day.': 'Tangtangon ang tanan sa linya ug sirad-an ang lugar kon sirad-an ang adlaw. Buhata kini sa katapusan sa matag adlaw.',
    'Queue settings': 'Mga setting sa linya',
    'Average service time': 'Kasagarang oras sa serbisyo',
    'Less time': 'Mubo nga oras',
    'More time': 'Dugangan ang oras',
    '{minutes} min per person': '{minutes} minuto matag tawo',
    'Real average today: {minutes} min. Used for the wait estimate customers see.': 'Tinuod nga kasagaran karong adlawa: {minutes} minuto. Gamiton sa banabanang hulat sa mga kustomer.',
    'Used for the wait estimate customers see.':
        'Gamiton sa banabanang hulat nga makita sa mga kustomer.',
    'Maximum queue size (0 = no limit)':
        'Pinakadaghang tawo sa linya (0 = walay limitasyon)',
    'Priority lane': 'Prayoridad nga linya',
    'Senior citizens, persons with disabilities, and pregnant women are called first.': 'Unang tawagon ang mga senior citizen, tawo nga adunay kapansanan, ug mga mabdos.',
    'Saving...': 'Gina-save…',
    'Save settings': 'I-save ang mga setting',
    'Signed in as {email}': 'Naka-sign in isip {email}',
    'Settings saved.': 'Na-save ang mga setting.',
    'Place added to the owner.': 'Nadugang ang lugar sa tag-iya.',
    'Account created': 'Nahimo ang account',
    '{place} is ready.': 'Andam na ang {place}.',
    'Login email': 'Email sa pagsulod',
    'Temporary password': 'Temporaryong password',
    'A reset email was also sent, so the owner can choose a new password. It may be in the spam folder.': 'Nagpadala usab og email aron makapili ang tag-iya og bag-ong password. Susiha ang spam folder.',
    'The reset email could not be sent. Give the password to the owner directly.': 'Wala mapadala ang reset email. Ihatag direkta sa tag-iya ang password.',
    'Copy the password now. It is not shown again.':
        'Kopyaha na ang password. Dili na kini ipakita pag-usab.',
    'Copy password': 'Kopyaha ang password',
    'Add business': 'Dugang og negosyo',
    'New owner': 'Bag-ong tag-iya',
    'Existing owner': 'Aduna nay tag-iya',
    'Owner': 'Tag-iya',
    'No owner accounts yet. Create a new owner first.':
        'Wala pay account sa tag-iya. Paghimo una og bag-ong tag-iya.',
    'The owner already accepted the Terms. This only adds another place to their account.': 'Gidawat na sa tag-iya ang mga kondisyon. Dugangan lang kini og lugar sa iyang account.',
    'Business': 'Negosyo',
    'Business name': 'Ngalan sa negosyo',
    'Address (street, barangay, Davao City)':
        'Address (dalan, barangay, Davao City)',
    'Type of business': 'Klase sa negosyo',
    'Owner account': 'Account sa tag-iya',
    'Owner full name': 'Tibuok ngalan sa tag-iya',
    'Owner email': 'Email sa tag-iya',
    'A temporary password is created and shown once after you save.': 'Paghimoon og temporaryong password ug ipakita kausa human nimo i-save.',
    'The business owner has read and agreed to the Terms and Conditions.':
        'Nabasa ug gidawat sa tag-iya sa negosyo ang mga kondisyon.',
    'Read the Terms and Conditions': 'Basaha ang mga kondisyon',
    'Add place to owner': 'Dugang og lugar sa tag-iya',
    'Create business account': 'Paghimo og account sa negosyo',
    'No businesses yet': 'Wala pay negosyo',
    'Add the first business and its owner account.':
        'Idugang ang unang negosyo ug ang account sa tag-iya niini.',
    'No owner account yet': 'Wala pay account sa tag-iya',
    'Owner: {owners}': 'Tag-iya: {owners}',
    'More': 'Dugang',
    'Edit details': 'Usba ang detalye',
    'Manage photos': 'Dumalaa ang mga litrato',
    'Manage place photos': 'Dumalaa ang mga litrato sa lugar',
    'Add up to four Cloudinary photos for your listing.': 'Idugang ang hangtod upat ka Cloudinary nga litrato para sa imong listing.',
    'Reactivate': 'Ablihi pag-usab',
    'Suspend': 'Suspindihon',
    'Suspend {place}?': 'Suspindihon ang {place}?',
    'Customers cannot join and the owner cannot process the queue until you reactivate it. People already in line stay.': 'Dili makapila ang mga kustomer ug dili makadumala sa linya ang tag-iya hangtod ablihan kini pag-usab. Magpabilin ang naa na sa linya.',
    'Edit business': 'Usba ang negosyo',
    'Address': 'Address',
    'Cancel': 'Kanselahon',
    'Save': 'I-save',
    'Feedback': 'Puna',
    'Business admin': 'Admin sa negosyo',
    'No reports': 'Walay report',
    'Nothing has been reported yet.': 'Wala pay nareport.',
    'No feedback': 'Walay puna',
    'No feedback has been sent yet.': 'Wala pay gipadalang puna.',
    'Average rating {rating} from {count} {responses}.':
        'Kasagarang marka nga {rating} gikan sa {count} ka {responses}.',
    'response': 'tubag',
    'responses': 'mga tubag',
    '{count} not fixed yet': '{count} wala pa maayo',
    'Sent': 'Gipadala',
    'In review': 'Gisusi',
    'Fixed': 'Naayo',
    'Wrong queue number': 'Sayop nga numero sa linya',
    'No alert received': 'Walay nadawat nga pahibalo',
    'App is slow or crashing': 'Hinay o mohunong ang app',
    'Problem with a business': 'Problema sa negosyo',
    'Other': 'Uban pa',
    'Remove this photo?': 'Tangtangon kining litrato?',
    'It is removed from the app. The file stays in your Cloudinary account until you delete it there.': 'Tangtangon kini sa app. Magpabilin ang file sa imong Cloudinary account hangtod imo kining papason didto.',
    'Photo {number}': 'Litrato {number}',
    'Main': 'Pangunahon',
    'Remove photo': 'Tangtangon ang litrato',
    'Make main': 'Himoon nga pangunang litrato',
    'Photo upload is not set up yet. Add your Cloudinary names in lib/core/cloudinary_config.dart.': 'Wala pa ma-set up ang pag-upload og litrato. Idugang ang mga ngalan sa Cloudinary sa mga setting.',
    '{count}/{max} photos. The first one is the main photo.':
        '{count}/{max} ka litrato. Ang una mao ang pangunang litrato.',
    'No photos yet': 'Wala pay litrato',
    'Add photos so customers can see the place.':
        'Dugangi og litrato aron makita sa mga kustomer ang lugar.',
    'Uploading...': 'Gi-upload…',
    'Add photo': 'Dugang og litrato',
    'Photo limit reached': 'Naabot na ang limitasyon sa litrato',
    'Photos': 'Mga litrato',
    'Type of business (for example Pharmacy, Restaurant)':
        'Klase sa negosyo (sama sa botika o restawran)',
    'Report sent. Thank you!': 'Napadala na ang report. Salamat!',
    'Something wrong? Tell us.': 'Naay problema? Sultihi kami.',
    'What kind of problem?': 'Unsang matang sa problema?',
    'What happened?': 'Unsa ang nahitabo?',
    'For example: my number did not move for 30 minutes.':
        'Pananglitan: wala molihok ang akong numero sulod sa 30 minutos.',
    'We may email you at {email} about this report.':
        'Mahimong mag-email kami kanimo sa {email} bahin niini nga report.',
    'Sending...': 'Gipadala…',
    'Send report': 'Ipadala ang report',
    'Thank you for your feedback!': 'Salamat sa imong puna!',
    'How is QueueLess working for you?':
        'Kumusta ang paggamit nimo sa QueueLess?',
    'star': 'bituon',
    'stars': 'mga bituon',
    'Your message (optional)': 'Imong mensahe (opsyonal)',
    'What do you like? What should we improve?':
        'Unsa imong ganahan? Unsa ang among pauswagon?',
    'No reports yet': 'Wala pay report',
    'Problems you report will show here with their status.': 'Dinhi makita ang mga problema nga imong gi-report ug ang ilang kahimtang.',
    'This removes your profile and your login. It cannot be undone. If you are in a queue, your ticket is cancelled first.': 'Tangtangon niini ang imong profile ug login. Dili na kini mabawi. Kon naa ka sa linya, kanselahon una ang imong ticket.',
    'Past queue records stay with an anonymous ID and a ticket number. They no longer point to a profile.': 'Magpabilin ang nangaging rekord sa linya uban sa anonymous ID ug numero sa ticket. Dili na kini nagtudlo sa profile.',
    'Your password': 'Imong password',
    'Type DELETE to confirm': 'I-type ang DELETE aron mokumpirma',
    'Deleting...': 'Gina-delete…',
    'Delete my account': 'Tangtangon ang akong account',
    'Keep my account': 'Ibilin ang akong account',
    'Dark mode': 'Ngitngit nga tema',
    'Terms and Conditions': 'Mga kondisyon ug kasabutan',
    'Version {version} - for business partners':
        'Bersyon {version} - para sa mga kauban sa negosyo',
    'The official Terms text is shown in English.':
        'Gipakita sa Iningles ang opisyal nga teksto sa mga kondisyon.',
    'Questions? Contact the developer: {contact}':
        'Aduna kay pangutana? Kontaka ang developer: {contact}',
  };

  String text(String english) {
    final translations = switch (language) {
      AppLanguage.english => const <String, String>{},
      AppLanguage.filipino => _filipino,
      AppLanguage.bisaya => _bisaya,
    };
    final exact = translations[english];
    if (exact != null) return exact;

    for (final entry in translations.entries) {
      final names = <String>[];
      final pattern = StringBuffer('^');
      for (var index = 0; index < entry.key.length; index++) {
        if (entry.key[index] == '{') {
          final end = entry.key.indexOf('}', index);
          if (end > index) {
            names.add(entry.key.substring(index + 1, end));
            pattern.write('(.+?)');
            index = end;
            continue;
          }
        }
        pattern.write(RegExp.escape(entry.key[index]));
      }
      if (names.isEmpty) continue;

      final match = RegExp('$pattern\$').firstMatch(english);
      if (match == null) continue;
      var translated = entry.value;
      for (var index = 0; index < names.length; index++) {
        translated = translated.replaceAll(
          '{${names[index]}}',
          match.group(index + 1)!,
        );
      }
      return translated;
    }
    return english;
  }

  static AppStrings of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppStringsScope>()?.strings ??
      const AppStrings(AppLanguage.english);
}

class AppStringsScope extends InheritedWidget {
  const AppStringsScope({
    super.key,
    required this.strings,
    required super.child,
  });

  final AppStrings strings;

  @override
  bool updateShouldNotify(AppStringsScope oldWidget) =>
      strings.language != oldWidget.strings.language;
}
