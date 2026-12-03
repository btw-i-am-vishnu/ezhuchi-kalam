import 'package:flutter/widgets.dart';

class AppStrings {
  const AppStrings._(this.isTamil);
  final bool isTamil;

  static AppStrings of(BuildContext context) =>
      AppStrings._(Localizations.localeOf(context).languageCode == 'ta');

  static const _ta = <String, String>{
    'Community feed': 'சமூகப் புகார்கள்',
    'My reports': 'என் புகார்கள்',
    'Raise a report': 'புகார் பதிவு',
    'Admin command center': 'நிர்வாக மையம்',
    'Choose a category': 'வகையைத் தேர்ந்தெடுக்கவும்',
    'Choose a category to view its tickets':
        'புகார்களைப் பார்க்க ஒரு வகையைத் தேர்ந்தெடுக்கவும்',
    'Others · All categories': 'மற்றவை · அனைத்து வகைகளும்',
    'Photo suspicious': 'புகைப்படம் சந்தேகத்திற்குரியது',
    'Photo verified': 'புகைப்படம் சரிபார்க்கப்பட்டது',
    'Photo review needed': 'புகைப்பட ஆய்வு தேவை',
    'Settings': 'அமைப்புகள்',
    'Sign out': 'வெளியேறு',
    'Community': 'சமூகம்',
    'My reports tab': 'என் புகார்கள்',
    'Report': 'புகார்',
    'Map view': 'வரைபடம்',
    'List view': 'பட்டியல்',
    'All': 'அனைத்தும்',
    'Road': 'சாலை',
    'Water': 'குடிநீர்',
    'Electricity': 'மின்சாரம்',
    'Garbage': 'குப்பை',
    'Other': 'மற்றவை',
    'High': 'அதிகம்',
    'Medium': 'நடுத்தரம்',
    'Low': 'குறைவு',
    'Submitted': 'சமர்ப்பிக்கப்பட்டது',
    'Assigned': 'ஒதுக்கப்பட்டது',
    'In Progress': 'நடைபெறுகிறது',
    'Resolved': 'தீர்க்கப்பட்டது',
    'Ticket': 'புகார் எண்',
    'upvotes': 'ஆதரவு வாக்குகள்',
    'Upvote added.': 'உங்கள் ஆதரவு பதிவு செய்யப்பட்டது.',
    'You already voted on this report.':
        'இந்தப் புகாருக்கு ஏற்கனவே வாக்களித்துள்ளீர்கள்.',
    'No reports yet. Be the first to report an issue.':
        'புகார்கள் இல்லை. முதல் புகாரை நீங்கள் பதிவு செய்யலாம்.',
    'Could not load complaints': 'புகார்களை ஏற்ற முடியவில்லை',
    'Active': 'செயலில்',
    'High priority': 'அதிக முன்னுரிமை',
    'In progress': 'நடைபெறுகிறது',
    'Status': 'நிலை',
    'Officer remarks': 'அதிகாரியின் குறிப்பு',
    'Submitted date': 'சமர்ப்பித்த நேரம்',
    'This complaint is resolved and locked.':
        'இந்தப் புகார் தீர்க்கப்பட்டு பூட்டப்பட்டுள்ளது.',
    'Capture a live after photo': 'தீர்வுக்குப் பிறகு நேரடி படம் எடுக்கவும்',
    'After photo captured': 'படம் எடுக்கப்பட்டது',
    'Capture a live after photo before resolving.':
        'தீர்க்கும் முன் நேரடி படத்தை எடுக்கவும்.',
    'Could not update. This complaint may already be resolved and locked.':
        'புதுப்பிக்க முடியவில்லை. புகார் ஏற்கனவே தீர்க்கப்பட்டு பூட்டப்பட்டிருக்கலாம்.',
    'Save update': 'மாற்றத்தைச் சேமி',
    'Before and after evidence': 'முன் மற்றும் பின் ஆதாரப் படங்கள்',
    'Before': 'முன்பு',
    'After': 'பிறகு',
    'Short title': 'சுருக்கமான தலைப்பு',
    'Describe the issue': 'பிரச்சினையை விவரிக்கவும்',
    'AI category': 'AI வகை',
    'Priority': 'முன்னுரிமை',
    'Pinned location': 'தேர்ந்தெடுத்த இடம்',
    'Getting GPS location…': 'GPS இடத்தைப் பெறுகிறது…',
    'Use current location': 'தற்போதைய இடத்தைப் பயன்படுத்து',
    'GPS is off. Choose the location by moving the pin on the map.':
        'GPS முடக்கப்பட்டுள்ளது. வரைபடத்தில் குறியை நகர்த்தி இடத்தைத் தேர்ந்தெடுக்கவும்.',
    'Capture watermarked live photo':
        'இடம், நேர முத்திரையுடன் நேரடி படம் எடுக்கவும்',
    'Retake photo': 'மீண்டும் படம் எடுக்கவும்',
    'Submitting…': 'சமர்ப்பிக்கிறது…',
    'Check nearby and submit': 'அருகிலுள்ள புகாரைப் பார்த்து சமர்ப்பி',
    'Add a title and description.': 'தலைப்பும் விளக்கமும் சேர்க்கவும்.',
    'A nearby report already exists': 'அருகில் இதே புகார் உள்ளது',
    'Create new ticket anyway': 'புதிய புகாரைத் தொடரவும்',
    'Nearby report upvoted.': 'அருகிலுள்ள புகாருக்கு ஆதரவு அளிக்கப்பட்டது.',
    'You cannot upvote your own report.':
        'உங்கள் சொந்த புகாருக்கு வாக்களிக்க முடியாது.',
    'This report is already resolved.':
        'இந்தப் புகார் ஏற்கனவே தீர்க்கப்பட்டது.',
    'Your report has been submitted.': 'உங்கள் புகார் சமர்ப்பிக்கப்பட்டது.',
    'Could not submit report': 'புகாரைச் சமர்ப்பிக்க முடியவில்லை',
    'You have not submitted any reports yet.':
        'நீங்கள் இன்னும் புகார் சமர்ப்பிக்கவில்லை.',
    'Progress': 'முன்னேற்றம்',
    'Officer remarks:': 'அதிகாரியின் குறிப்பு:',
    'Email': 'மின்னஞ்சல்',
    'Password': 'கடவுச்சொல்',
    'Create account': 'கணக்கை உருவாக்கு',
    'Sign in': 'உள்நுழை',
    'Continue with Google': 'Google மூலம் தொடரவும்',
    'Already registered? Sign in': 'ஏற்கனவே கணக்கு உள்ளதா? உள்நுழைக',
    'New here? Create a citizen account':
        'புதியவரா? குடிமகன் கணக்கை உருவாக்கவும்',
    'PUBLIC SERVICE / CITIZEN ACCESS': 'பொது சேவை / குடிமக்கள் அணுகல்',
    'SMART PUBLIC COMPLAINT MANAGEMENT': 'பொதுப் புகார் மேலாண்மை',
    'Firebase is not configured. Add platform Firebase files and run again.':
        'Firebase அமைக்கப்படவில்லை. Firebase கோப்புகளைச் சேர்த்து மீண்டும் இயக்கவும்.',
    'Location & privacy': 'இடம் மற்றும் தனியுரிமை',
    'Use device GPS': 'சாதன GPS-ஐப் பயன்படுத்து',
    'When enabled, reports can use your current location. When disabled, choose a pin on the map.':
        'இயக்கினால் புகாரில் தற்போதைய இடம் சேர்க்கப்படும். முடக்கினால் வரைபடத்தில் இடத்தைத் தேர்ந்தெடுக்கலாம்.',
    'GPS is on': 'GPS இயக்கத்தில் உள்ளது',
    'GPS is off': 'GPS முடக்கப்பட்டுள்ளது',
    'Language': 'மொழி',
    'Choose app language': 'செயலி மொழியைத் தேர்ந்தெடுக்கவும்',
    'English': 'ஆங்கிலம்',
    'Tamil': 'தமிழ்',
    'No camera is available.': 'கேமரா கிடைக்கவில்லை.',
    'Could not process camera image.': 'கேமரா படத்தைச் செயலாக்க முடியவில்லை.',
    'Capture live photo': 'நேரடி படம் எடு',
    'Capture failed': 'படம் எடுக்க முடியவில்லை',
    'GPS': 'GPS',
    'Admin access required.': 'நிர்வாக அணுகல் தேவை.',
    'Could not load reports': 'புகார்களை ஏற்ற முடியவில்லை',
    'Photo review: Pending review': 'புகைப்பட ஆய்வு: சரிபார்க்க வேண்டும்',
    'Photo review: Suspicious': 'புகைப்பட ஆய்வு: சந்தேகத்திற்குரியது',
    'Photo review: Verified': 'புகைப்பட ஆய்வு: சரிபார்க்கப்பட்டது',
    'Photo review: Not provided': 'புகைப்பட ஆய்வு: படம் இல்லை',
    'Automated screening found no basic image issue.':
        'தானியங்கி சோதனையில் அடிப்படைப் படக் குறைபாடு இல்லை.',
    'Very low image resolution; please review manually.':
        'படத்தின் தெளிவுத்திறன் குறைவு; கைமுறையாகச் சரிபார்க்கவும்.',
    'Photo is almost entirely dark or blank; please review manually.':
        'படம் பெரும்பாலும் இருட்டாக அல்லது காலியாக உள்ளது; கைமுறையாகச் சரிபார்க்கவும்.',
    'Could not load your reports': 'உங்கள் புகார்களை ஏற்ற முடியவில்லை',
    'Mark verified': 'சரிபார்க்கப்பட்டது எனக் குறி',
    'Flag suspicious': 'சந்தேகத்திற்குரியது எனக் குறி',
  };

  String text(String english) => isTamil ? (_ta[english] ?? english) : english;

  String category(String value) => text(value);
  String priority(String value) => text(value);
  String status(String value) => text(value);
  String photoReview(String value) => text('Photo review: $value');

  String ticket(String id) => '${text('Ticket')} $id';

  String upvotes(int count) =>
      isTamil ? '$count ${text('upvotes')}' : '$count ${text('upvotes')}';

  String communityError(Object error) =>
      '${text('Could not load complaints')}: $error';
}
