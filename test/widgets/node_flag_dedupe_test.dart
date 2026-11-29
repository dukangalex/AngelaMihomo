import 'package:angelamihomo/widgets/text.dart';
import 'package:flutter_test/flutter_test.dart';

/// T362: current-node displays show one flag. Names that repeat
/// their own leading flag segment collapse (name-only displays);
/// names shown beside a rendered flag drop their leading flag
/// segment (the rendered flag stays). A flag followed by a
/// different code token is never stripped as if it were the
/// code, and stored names are never touched — display only.
void main() {
  int flagCount(String text) => '🇺🇸'.allMatches(text).length;

  group('collapseRepeatedLeadingFlag（仅名字显示处）', () {
    test('带旗且重复：只剩一面旗，其余文字不丢', () {
      final result = collapseRepeatedLeadingFlag('🇺🇸 US 🇺🇸 US snell-v6');
      expect(result, '🇺🇸 US snell-v6');
      expect(flagCount(result), 1);
    });

    test('带旗不重复：原样', () {
      expect(
        collapseRepeatedLeadingFlag('🇺🇸 US snell-v6'),
        '🇺🇸 US snell-v6',
      );
    });

    test('不带旗：原样', () {
      expect(collapseRepeatedLeadingFlag('snell-v6'), 'snell-v6');
    });

    test('带旗但后跟异名文字：不误剥', () {
      expect(collapseRepeatedLeadingFlag('🇺🇸 HK relay'), '🇺🇸 HK relay');
    });

    test('第二面是不同的旗：不折叠', () {
      expect(
        collapseRepeatedLeadingFlag('🇺🇸 US 🇯🇵 JP tokyo'),
        '🇺🇸 US 🇯🇵 JP tokyo',
      );
    });

    test('链式 ⛓ 前缀保留，旗照常折叠', () {
      expect(
        collapseRepeatedLeadingFlag('⛓ 🇺🇸 US 🇺🇸 US snell-v6'),
        '⛓ 🇺🇸 US snell-v6',
      );
    });

    // T363: the chain overlay renames provider nodes at the core
    // level to "⛓/<provider> <name>" (profile_chain_overlay), so
    // the pill's real input carries the slash form, not "⛓ <name>".
    test('链式 ⛓/<provider> 真实形态：旗照常折叠，前缀原样', () {
      final result = collapseRepeatedLeadingFlag(
        '⛓/Provider 🇺🇸 US 🇺🇸 US node-1',
      );
      expect(result, '⛓/Provider 🇺🇸 US node-1');
      expect(flagCount(result), 1);
    });

    test('链式 ⛓/<provider> 形态带旗不重复：原样', () {
      expect(
        collapseRepeatedLeadingFlag('⛓/Provider 🇺🇸 US node-1'),
        '⛓/Provider 🇺🇸 US node-1',
      );
    });
  });

  group('stripLeadingFlagSegment（自带旗的显示处）', () {
    test('旗＋同码：整段剥掉，只留名字', () {
      expect(stripLeadingFlagSegment('🇺🇸 US snell-v6'), 'snell-v6');
    });

    test('只有旗：剥旗留名', () {
      expect(stripLeadingFlagSegment('🇺🇸 snell-v6'), 'snell-v6');
    });

    test('旗后异名文字：只剥旗，文字不误剥', () {
      expect(stripLeadingFlagSegment('🇺🇸 HK relay'), 'HK relay');
    });

    test('不带旗：原样', () {
      expect(stripLeadingFlagSegment('snell-v6'), 'snell-v6');
    });

    test('名字只剩旗时不剥成空', () {
      expect(stripLeadingFlagSegment('🇺🇸'), '🇺🇸');
    });

    test('链式 ⛓ 前缀保留', () {
      expect(stripLeadingFlagSegment('⛓ 🇺🇸 US snell-v6'), '⛓ snell-v6');
    });

    test('链式 ⛓/<provider> 真实形态：剥旗留名，前缀原样', () {
      expect(
        stripLeadingFlagSegment('⛓/Provider 🇺🇸 US node-1'),
        '⛓/Provider node-1',
      );
    });
  });
}
