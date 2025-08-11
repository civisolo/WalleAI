import 'package:flutter/material.dart';
import '../global.dart';

var globalData = GlobalData();

class Language {
  final String code;
  final String name;
  final String localizedName;
  final String flag;

  Language(this.code, this.name, this.localizedName, this.flag);
}

List<Language> languages = [
  Language('en', 'English', '英语', 'assets/us.png'),
  Language('zh', 'Simplified Chinese', '简体中文', 'assets/cn.png'),
  Language('zh', 'Traditional Chinese', '繁体中文', 'assets/cn.png'),
  Language('fr', 'French', '法语', 'assets/fr.png'),
  Language('es', 'Spanish', '西班牙语', 'assets/es.png'),
  Language('de', 'German', '德语', 'assets/de.png'),
  Language('it', 'Italian', '意大利语', 'assets/it.png'),
  Language('ja', 'Japanese', '日语', 'assets/jp.png'),
  Language('ko', 'Korean', '韩语', 'assets/kr.png'),
  Language('th', 'Thai', '泰语', 'assets/th.png'),
  Language('id', 'Indonesian', '印尼语', 'assets/id.png'),
  Language('vn', 'Vietnamese', '越南语', 'assets/vn.png'),
  Language('ar', 'Arabic', '阿拉伯语', 'assets/ar.png'),
];

class LanguageSwitcher extends StatefulWidget {
  final Function(String) onLanguageChanged;
  final String? selectedLanguage;

  const LanguageSwitcher({
    super.key,
    required this.onLanguageChanged,
    this.selectedLanguage,
  });

  @override
  State<LanguageSwitcher> createState() => _LanguageSwitcherState();
}

class _LanguageSwitcherState extends State<LanguageSwitcher> {
  Language? _selectedLanguage;

  @override
  void initState() {
    super.initState();
    _selectedLanguage = languages
        .firstWhere((element) => element.name == widget.selectedLanguage);
  }

  void _onLanguageSelected(Language? language) {
    setState(() {
      _selectedLanguage = language;
    });
    widget.onLanguageChanged(language!.name);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
        child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
            fit: BoxFit.fitWidth,
            child: DropdownButton<Language>(
              focusColor: Colors.transparent,
              enableFeedback: false,
              borderRadius: BorderRadius.circular(0),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              isDense: true,
              elevation: 0,
              style: TextStyle(color: Theme.of(context).primaryColor, fontSize: 14),
              underline: const SizedBox(),
              value: _selectedLanguage,
              onChanged: _onLanguageSelected,
              items: languages
                  .map(
                    (language) => DropdownMenuItem<Language>(
                      value: language,
                      child:Text(
                        globalData.currentLocale.languageCode == 'en'
                            ? language.name
                            : language.localizedName,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
            )),
      ],
    ));
  }
}
