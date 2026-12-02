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

/// Short interface strings used by the customer navigation and profile.
/// Bisaya entries are drafts and need review by a fluent speaker.
class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;

  static const _filipino = <String, String>{
    'Home': 'Tahanan',
    'My Queue': 'Aking Pila',
    'Alerts': 'Mga Abiso',
    'Profile': 'Profile',
    'Language': 'Wika',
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
  };

  static const _bisaya = <String, String>{
    'Home': 'Balay',
    'My Queue': 'Akong Linya',
    'Alerts': 'Mga Pahibalo',
    'Profile': 'Akong Profile',
    'Language': 'Pinulongan',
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
