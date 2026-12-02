// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get clipFiltersTitle => 'Filters';

  @override
  String get clipFiltersActiveTooltip => 'Filters active';

  @override
  String get clearClipFiltersAction => 'Clear filters';

  @override
  String get undoAction => 'Undo';

  @override
  String get clipActionFailedMessage =>
      'Couldn\'t complete the action. Try again.';

  @override
  String get clipRestoredMessage => 'Clip restored';

  @override
  String get clipRestoreConflict => 'This clip already exists.';

  @override
  String get clipRestoreFailedMessage => 'Couldn\'t restore the clip.';

  @override
  String get appName => 'ClipStack';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get saveClipTooltip => 'Save Clip';

  @override
  String get historyTab => 'History';

  @override
  String get starredTab => 'Starred';

  @override
  String get folderTab => 'Folders';

  @override
  String get foldersTitle => 'Folders';

  @override
  String get emptyFoldersMessage =>
      'No folders yet. Add a folder when creating or editing a clip.';

  @override
  String get emptyFolderClipsMessage => 'No clips in this folder.';

  @override
  String folderClipCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clips',
      one: '1 clip',
    );
    return '$_temp0';
  }

  @override
  String get drawerDescription =>
      'Your copied snippets stay organized and ready to reuse.';

  @override
  String savedPinnedSummary(int savedCount, int pinnedCount) {
    return '$savedCount saved | $pinnedCount pinned';
  }

  @override
  String get searchClipboardPlaceholder => 'Search clipboard...';

  @override
  String get clearSearchTooltip => 'Clear search';

  @override
  String get recentSnippetsTitle => 'Recent snippets';

  @override
  String get recentSnippetsHelper =>
      'Tap to copy instantly, or long press for more actions.';

  @override
  String get pinnedSnippetsTitle => 'Pinned snippets';

  @override
  String get pinnedSnippetsHelper =>
      'Your starred clips stay at the top for quick reuse.';

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get copiedMessage => 'Copied';

  @override
  String get copyAction => 'Copy';

  @override
  String get pinAction => 'Pin';

  @override
  String get unpinAction => 'Unpin';

  @override
  String get lockClipAction => 'Lock clip';

  @override
  String get unlockClipAction => 'Unlock clip';

  @override
  String get pinnedMessage => 'Pinned';

  @override
  String get unpinnedMessage => 'Unpinned';

  @override
  String get clipLockedMessage => 'Clip locked';

  @override
  String get clipUnlockedMessage => 'Clip unlocked';

  @override
  String get clipLockRequiresAppLockMessage =>
      'Turn on app lock first to lock clips.';

  @override
  String get editAction => 'Edit';

  @override
  String get deleteAction => 'Delete';

  @override
  String get moreActionsTooltip => 'More actions';

  @override
  String get deletedMessage => 'Deleted';

  @override
  String get savedMessage => 'Saved';

  @override
  String get clipSaveFailedMessage => 'Couldn\'t save the clip. Try again.';

  @override
  String get saveCurrentClipboardTooltip => 'Save current clipboard';

  @override
  String get emptySystemClipboardMessage =>
      'There is no text on the clipboard.';

  @override
  String get updatedMessage => 'Updated';

  @override
  String get duplicateClipMessage => 'That clip is already in your stack';

  @override
  String get saveClipTitle => 'Save Clip';

  @override
  String get editClipTitle => 'Edit Clip';

  @override
  String get saveClipButton => 'Save Clip';

  @override
  String get updateClipButton => 'Update Clip';

  @override
  String get editorCreateDescription =>
      'Write a new snippet and organize it with a folder or tags.';

  @override
  String get editorEditDescription =>
      'Refine the snippet and keep it ready to reuse.';

  @override
  String get editorHint => 'Paste or type text here';

  @override
  String get editorOrganizationTitle => 'Organization';

  @override
  String get clipFolderLabel => 'Folder';

  @override
  String get clipTagsLabel => 'Tags';

  @override
  String get editorFolderHint => 'e.g. Work';

  @override
  String get editorSelectFolderHint => 'Choose folder';

  @override
  String get createFolderAction => 'Create new';

  @override
  String get chooseExistingFolderAction => 'Choose existing';

  @override
  String get editorTagsHint => 'Separate tags with commas';

  @override
  String get allClipsFilter => 'All clips';

  @override
  String get folderFilterTooltip => 'Filter by folder';

  @override
  String get tagFilterTooltip => 'Filter by tag';

  @override
  String get settingsIntro =>
      'Tune the experience and keep clipboard capture running smoothly.';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get darkModeTitle => 'Dark mode';

  @override
  String get darkModeSubtitle => 'Switch between the light and dark workspace.';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageVietnamese => 'Vietnamese';

  @override
  String get securitySectionTitle => 'Security';

  @override
  String get appLockSettingTitle => 'App lock';

  @override
  String get appLockSettingSubtitle => 'Require a PIN when opening ClipStack.';

  @override
  String get biometricLockTitle => 'Fingerprint / Face unlock';

  @override
  String get biometricLockSubtitle => 'Use biometrics to unlock faster.';

  @override
  String get biometricUnavailableSubtitle =>
      'No enrolled biometric method is available on this device.';

  @override
  String get changePinAction => 'Change PIN';

  @override
  String get changePinSubtitle => 'Update your ClipStack lock PIN.';

  @override
  String get createAppLockPinTitle => 'Create app PIN';

  @override
  String get disableAppLockTitle => 'Turn off app lock';

  @override
  String get appLockPinLabel => 'PIN';

  @override
  String get appLockConfirmPinLabel => 'Confirm PIN';

  @override
  String get currentPinLabel => 'Current PIN';

  @override
  String get newPinLabel => 'New PIN';

  @override
  String get createPinAction => 'Create PIN';

  @override
  String get appLockTitle => 'ClipStack is locked';

  @override
  String get appLockSubtitle => 'Enter your PIN or use biometrics to continue.';

  @override
  String get appLockUnlockAction => 'Unlock';

  @override
  String get appLockBiometricAction => 'Use biometrics';

  @override
  String get appLockBiometricReason => 'Unlock ClipStack';

  @override
  String get clipUnlockBiometricReason => 'Unlock locked clip';

  @override
  String get appLockWrongPinMessage => 'Wrong PIN';

  @override
  String get appLockInvalidPinMessage => 'PIN must be 4-8 digits';

  @override
  String get appLockPinMismatchMessage => 'PINs do not match';

  @override
  String get appLockGenericError => 'Could not update app lock';

  @override
  String get appLockBiometricFailed => 'Biometric unlock was not completed';

  @override
  String get appLockEnabledMessage => 'App lock is on';

  @override
  String get appLockDisabledMessage => 'App lock is off';

  @override
  String get biometricEnabledMessage => 'Biometric unlock is on';

  @override
  String get biometricDisabledMessage => 'Biometric unlock is off';

  @override
  String get pinChangedMessage => 'PIN updated';

  @override
  String get overlaySectionTitle => 'Floating access';

  @override
  String get overlayBubbleTitle => 'ClipStack bubble';

  @override
  String get overlayBubbleSubtitleOn => 'Showing over other apps';

  @override
  String get overlayBubbleSubtitleOff =>
      'Show a draggable bubble over other apps.';

  @override
  String get overlayBubblePermissionSubtitle =>
      'Allow display over other apps to use the bubble.';

  @override
  String get overlayPermissionMessage =>
      'Turn on Display over other apps for ClipStack, then return here.';

  @override
  String get overlayStartedMessage => 'Bubble is showing';

  @override
  String get overlayStoppedMessage => 'Bubble is hidden';

  @override
  String get clipboardSectionTitle => 'Clipboard';

  @override
  String get autoTrackingTitle => 'Auto tracking';

  @override
  String get autoTrackingSubtitle =>
      'Automatically saves clipboard text while ClipStack is in the foreground. When you return, ClipStack can save the text currently on your clipboard.';

  @override
  String get shareToClipStackTitle => 'Save from another app';

  @override
  String get shareToClipStackSubtitle =>
      'Select text or a link, tap Share, then choose ClipStack to save it to History.';

  @override
  String get savedSnippetsTitle => 'Saved snippets';

  @override
  String savedSnippetsSubtitle(int count) {
    return '$count in your history';
  }

  @override
  String pinnedSnippetsSubtitle(int count) {
    return '$count ready at the top';
  }

  @override
  String get duplicateProtectionTitle => 'Duplicate protection';

  @override
  String get duplicateProtectionSubtitle =>
      'Repeated text is skipped automatically';

  @override
  String get emptyClipboardDescription =>
      'Return to ClipStack after copying text, or tap Save current clipboard.';

  @override
  String get pinClipPrompt => 'Pin a clip to keep it close.';

  @override
  String get noSearchResultsMessage =>
      'No clipboard snippets match your search yet.';

  @override
  String get linkChip => 'Link';

  @override
  String get phoneChip => 'Phone';

  @override
  String get pinnedChip => 'Pinned';

  @override
  String get lockedClipChip => 'Locked';

  @override
  String get lockedClipTitle => 'Locked clip';

  @override
  String get lockedClipHiddenMessage =>
      'Content is hidden until you unlock this clip.';

  @override
  String get clipUnlockFailedMessage => 'Could not unlock this clip';

  @override
  String get justNow => 'Just now';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String weeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks ago',
      one: '1 week ago',
    );
    return '$_temp0';
  }

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginWelcomeMessage => 'Welcome back to ClipStack';

  @override
  String get loginEmailLabel => 'Gmail';

  @override
  String get loginEmailHint => 'name@gmail.com';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginPasswordHint => 'Enter your password';

  @override
  String get loginShowPasswordTooltip => 'Show password';

  @override
  String get loginHidePasswordTooltip => 'Hide password';

  @override
  String get loginForgotPasswordButton => 'Forgot password?';

  @override
  String get loginButton => 'Sign in';

  @override
  String get loginLoadingButton => 'Signing in...';

  @override
  String get loginGoogleButton => 'Continue with Google';

  @override
  String get loginPrivacyNote => 'Keep your personal clipboard data protected.';

  @override
  String get loginBrandTagline => 'Manage quick notes neatly and safely';

  @override
  String get loginForgotPasswordUnavailable =>
      'Password recovery will be available soon';

  @override
  String get loginEmailRequired => 'Please enter your Gmail';

  @override
  String get loginEmailInvalid => 'Please enter a valid Gmail address';

  @override
  String get loginPasswordRequired => 'Please enter your password';

  @override
  String get loginPasswordTooShort => 'Password must be at least 6 characters';

  @override
  String get loginRegisterPrompt => 'Don\'t have an account?';

  @override
  String get loginRegisterAction => 'Register now';

  @override
  String get registerTitle => 'Create account';

  @override
  String get registerWelcomeMessage =>
      'Register with your Gmail to start saving clips';

  @override
  String get registerNameLabel => 'Full name';

  @override
  String get registerNameHint => 'Your name';

  @override
  String get registerNameRequired => 'Please enter your name';

  @override
  String get registerNameTooShort => 'Name must be at least 2 characters';

  @override
  String get registerConfirmPasswordLabel => 'Confirm password';

  @override
  String get registerConfirmPasswordHint => 'Enter your password again';

  @override
  String get registerConfirmPasswordRequired => 'Please confirm your password';

  @override
  String get registerPasswordsDoNotMatch => 'Passwords do not match';

  @override
  String get registerButton => 'Create account';

  @override
  String get registerLoadingButton => 'Creating account...';

  @override
  String get registerGoToLoginButton => 'Already have an account? Sign in';

  @override
  String get accountSectionTitle => 'Account';

  @override
  String get logoutAction => 'Log out';

  @override
  String get logoutSubtitle => 'Sign out and return to the login screen';

  @override
  String get textOr => 'Or';
}
