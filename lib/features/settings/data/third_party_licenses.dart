import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// 补到开源许可页里的声明（A8）。
///
/// pub 包的 LICENSE 由 Flutter 自动收集；下面几项不是从 pub 包来的：EFF 词表是
/// 源码里的数据，iOS 上的 SQLCipher 由 CocoaPods 引入，内置字体的 OFL 文本在 assets 里。
class ThirdPartyLicenses {
  ThirdPartyLicenses._();

  static bool _registered = false;

  static const effWordlist =
      'EFF Large Wordlist for Passphrases\n'
      'Copyright Electronic Frontier Foundation (https://www.eff.org/dice).\n\n'
      'Used under the Creative Commons Attribution 3.0 United States license '
      '(CC BY 3.0 US): https://creativecommons.org/licenses/by/3.0/us/\n\n'
      'Changes: the four hyphenated words (drop-down, felt-tip, t-shirt, '
      'yo-yo) were removed, leaving 7772 words.';

  static const sqlCipher = 'Copyright (c) 2008-2020 Zetetic LLC\n'
      'All rights reserved.\n\n'
      'Redistribution and use in source and binary forms, with or without '
      'modification, are permitted provided that the following conditions are '
      'met:\n'
      '    * Redistributions of source code must retain the above copyright '
      'notice, this list of conditions and the following disclaimer.\n'
      '    * Redistributions in binary form must reproduce the above copyright '
      'notice, this list of conditions and the following disclaimer in the '
      'documentation and/or other materials provided with the distribution.\n'
      '    * Neither the name of the ZETETIC LLC nor the names of its '
      'contributors may be used to endorse or promote products derived from '
      'this software without specific prior written permission.\n\n'
      "THIS SOFTWARE IS PROVIDED BY ZETETIC LLC ''AS IS'' AND ANY EXPRESS OR "
      'IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED '
      'WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE '
      'DISCLAIMED. IN NO EVENT SHALL ZETETIC LLC BE LIABLE FOR ANY DIRECT, '
      'INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES '
      '(INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR '
      'SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) '
      'HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, '
      'STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING '
      'IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE '
      'POSSIBILITY OF SUCH DAMAGE.';

  /// 内置字体：许可页上的名字 → OFL 文本
  static const fontLicenses = {
    'Noto Sans SC (KeystowTitleSC)': 'assets/fonts/licenses/NotoSansSC-OFL.txt',
    'Noto Sans TC (KeystowTitleTC)': 'assets/fonts/licenses/NotoSansTC-OFL.txt',
    'Noto Sans JP (KeystowTitleJP)': 'assets/fonts/licenses/NotoSansJP-OFL.txt',
    'Noto Sans KR (KeystowTitleKR)': 'assets/fonts/licenses/NotoSansKR-OFL.txt',
    'Rubik (KeystowTitleAR)': 'assets/fonts/licenses/Rubik-OFL.txt',
    'Geologica': 'assets/fonts/licenses/Geologica-OFL.txt',
    'Figtree': 'assets/fonts/licenses/Figtree-OFL.txt',
    'JetBrains Mono': 'assets/fonts/licenses/JetBrainsMono-OFL.txt',
  };

  static Stream<LicenseEntry> _fontEntries() async* {
    for (final MapEntry(key: name, value: asset) in fontLicenses.entries) {
      yield LicenseEntryWithLineBreaks(
        [name],
        await rootBundle.loadString(asset),
      );
    }
  }

  /// 注册一次；重复调用不会重复添加。
  static void ensureRegistered() {
    if (_registered) return;
    _registered = true;
    LicenseRegistry.addLicense(() => Stream.fromIterable(const [
          LicenseEntryWithLineBreaks(['EFF Large Wordlist'], effWordlist),
          LicenseEntryWithLineBreaks(['SQLCipher'], sqlCipher),
        ]));
    LicenseRegistry.addLicense(_fontEntries);
  }
}
