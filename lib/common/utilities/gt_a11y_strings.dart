import 'package:easy_localization/easy_localization.dart' as l10n;
import 'package:flutter/material.dart';

/// The words the design system gives screen readers when a host app supplies
/// none of its own.
///
/// Flutter's `MaterialLocalizations` already translates the common control
/// names (back, close, delete, clear, search, refresh), and widgets use those
/// first. These cover the rest.
///
/// Each string is looked up under its key in the host app's translations, so
/// a host translates it by adding the key, such as `"a11yLoading": "Chargement"`
/// in its French file. When the host has no such key the English fallback is
/// used, so a screen reader never reads out the key itself.
abstract final class GtA11yStrings {
  /// Translates [key] when the host app defines it, or returns [fallback].
  ///
  /// [namedArgs] replace `{name}` placeholders in either string.
  static String resolve(
    String key,
    String fallback, [
    Map<String, String>? namedArgs,
  ]) {
    if (l10n.trExists(key)) return l10n.tr(key, namedArgs: namedArgs);
    var text = fallback;
    namedArgs?.forEach(
      (name, value) => text = text.replaceAll('{$name}', value),
    );
    return text;
  }

  /// The [MaterialLocalizations] above [context], or null when the app has
  /// none, such as a bare `WidgetsApp`.
  static MaterialLocalizations? _material(BuildContext context) {
    return Localizations.of<MaterialLocalizations>(
      context,
      MaterialLocalizations,
    );
  }

  /// Names a button that returns to the previous screen.
  static String back(BuildContext context) =>
      _material(context)?.backButtonTooltip ?? 'Back';

  /// Names a button that closes a screen, sheet or banner.
  static String close(BuildContext context) =>
      _material(context)?.closeButtonTooltip ?? 'Close';

  /// Names a key or button that deletes the last character or an item.
  static String delete(BuildContext context) =>
      _material(context)?.deleteButtonTooltip ?? 'Delete';

  /// Names a button that clears a field.
  static String clear(BuildContext context) =>
      _material(context)?.clearButtonTooltip ?? 'Clear text';

  /// Names a button or field that searches.
  static String search(BuildContext context) =>
      _material(context)?.searchFieldLabel ?? 'Search';

  /// Names a button that opens a menu.
  static String showMenu(BuildContext context) =>
      _material(context)?.showMenuTooltip ?? 'Show menu';

  /// Names a button that refreshes content.
  static String refresh(BuildContext context) =>
      _material(context)?.refreshIndicatorSemanticLabel ?? 'Refresh';

  /// Names a button that shows the next month.
  static String nextMonth(BuildContext context) =>
      _material(context)?.nextMonthTooltip ?? 'Next month';

  /// Names a button that shows the previous month.
  static String previousMonth(BuildContext context) =>
      _material(context)?.previousMonthTooltip ?? 'Previous month';

  /// Names a field that opens a date picker.
  static String selectDate(BuildContext context) =>
      _material(context)?.datePickerHelpText ?? 'Select date';

  /// Names a field that opens a time picker.
  static String selectTime(BuildContext context) =>
      _material(context)?.timePickerDialHelpText ?? 'Select time';

  /// Read for the tab at [index] (counted from 0) of [count], as in
  /// "Tab 1 of 4".
  static String tabPosition(BuildContext context, int index, int count) =>
      _material(context)?.tabLabel(tabIndex: index + 1, tabCount: count) ??
      'Tab ${index + 1} of $count';

  /// Announced with a control's name while it is busy, as in "Pay, loading".
  static String get loading => resolve('a11yLoading', 'Loading');

  /// Names a control that reveals a hidden balance.
  static String get showBalance => resolve('a11yShowBalance', 'Show balance');

  /// Names a control that hides a visible balance.
  static String get hideBalance => resolve('a11yHideBalance', 'Hide balance');

  /// Read in place of a balance that is hidden.
  static String get balanceHidden =>
      resolve('a11yBalanceHidden', 'Balance hidden');

  /// Read for a visible [amount], such as "Balance, ₦22,096.06".
  static String balance(String amount) =>
      resolve('a11yBalance', 'Balance, {amount}', {'amount': amount});

  /// Read in place of an amount that is masked.
  static String get amountHidden =>
      resolve('a11yAmountHidden', 'Amount hidden');

  /// Names a control that reveals an obscured password or PIN.
  static String get showPassword =>
      resolve('a11yShowPassword', 'Show password');

  /// Names a control that obscures a revealed password or PIN.
  static String get hidePassword =>
      resolve('a11yHidePassword', 'Hide password');

  /// Names a key or button that signs in with Face ID or a fingerprint.
  static String get biometrics => resolve('a11yBiometrics', 'Use biometrics');

  /// Names an icon that opens more information about the row it sits in.
  static String get moreInfo => resolve('a11yMoreInfo', 'More information');

  /// Names a button that opens notifications.
  static String get notifications =>
      resolve('a11yNotifications', 'Notifications');

  /// Names a button that opens help or support.
  static String get help => resolve('a11yHelp', 'Help');

  /// Names a button that downloads a document.
  static String get download => resolve('a11yDownload', 'Download');

  /// Names a button that shares a document.
  static String get share => resolve('a11yShare', 'Share');

  /// Names a button that copies a value.
  static String get copy => resolve('a11yCopy', 'Copy');

  /// Names a button that opens the user's profile.
  static String get profile => resolve('a11yProfile', 'Profile');

  /// Names a button that opens account statistics.
  static String get statistics => resolve('a11yStatistics', 'Statistics');

  /// Read for a verified badge.
  static String get verified => resolve('a11yVerified', 'Verified');

  /// Names a button that chooses a country code.
  static String get countryCode => resolve('a11yCountryCode', 'Country code');

  /// Names a field that chooses a transfer category.
  static String get category => resolve('a11yCategory', 'Category');

  /// Names the action that goes to the next slide.
  static String get nextSlide => resolve('a11yNextSlide', 'Next slide');

  /// Names the action that goes to the previous slide.
  static String get previousSlide =>
      resolve('a11yPreviousSlide', 'Previous slide');

  /// Names the action that pauses slides that advance on their own.
  static String get pause => resolve('a11yPause', 'Pause');

  /// Names the action that resumes paused slides.
  static String get resume => resolve('a11yResume', 'Resume');

  /// Read for the slide at [index] (counted from 1) of [count].
  static String slidePosition(int index, int count) => resolve(
    'a11ySlidePosition',
    'Slide {index} of {count}',
    {'index': '$index', 'count': '$count'},
  );

  /// Read for the account at [index] (counted from 1) of [count].
  static String accountPosition(int index, int count) => resolve(
    'a11yAccountPosition',
    'Account {index} of {count}',
    {'index': '$index', 'count': '$count'},
  );

  /// Read for a playback [position] within media of [length], as in
  /// "0:12 of 1:30".
  static String playbackPosition(String position, String length) => resolve(
    'a11yPlaybackPosition',
    '{position} of {length}',
    {'position': position, 'length': length},
  );

  /// Names a field for a code of [length] digits, as in "6-digit code".
  static String codeField(int length) =>
      resolve('a11yCodeField', '{length}-digit code', {'length': '$length'});

  /// Stands in for a person's name when none is known, as in a greeting.
  ///
  /// Shown on screen as well as read, unlike the other strings here.
  static String get user => resolve('a11yUser', 'User');

  /// Read for how many of a code's [length] digits have been [entered].
  static String digitsEntered(int entered, int length) => resolve(
    'a11yDigitsEntered',
    '{entered} of {length} digits entered',
    {'entered': '$entered', 'length': '$length'},
  );

  /// Read for a count of [count] messages.
  static String messageCount(int count) =>
      resolve('a11yMessageCount', '{count} messages', {'count': '$count'});

  /// Read for a count of [count] unread items.
  static String unreadCount(int count) =>
      resolve('a11yUnreadCount', '{count} unread', {'count': '$count'});

  /// Read for a step or task that has not started.
  static String get pending => resolve('a11yPending', 'Pending');

  /// Read for a step or task that is under way.
  static String get inProgress => resolve('a11yInProgress', 'In progress');

  /// Read for a step or task that is done.
  static String get completed => resolve('a11yCompleted', 'Completed');

  /// Read for a step or task that failed.
  static String get failed => resolve('a11yFailed', 'Failed');

  /// Read for a step or transaction that was reversed.
  static String get reversed => resolve('a11yReversed', 'Reversed');

  /// Read for a chart of [count] points that runs from [first] to [last],
  /// between [min] and [max].
  static String chartSummary({
    required int count,
    required String first,
    required String last,
    required String min,
    required String max,
  }) => resolve(
    'a11yChartSummary',
    'Chart of {count} points, from {first} to {last}. '
        'Lowest {min}, highest {max}',
    {'count': '$count', 'first': first, 'last': last, 'min': min, 'max': max},
  );
}
