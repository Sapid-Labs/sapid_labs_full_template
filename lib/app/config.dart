import 'package:flutter/material.dart';
import 'package:slapp/features/subscriptions/models/subscription_feature.dart';

class AppConfig {
  static const String appName = 'Sapid Labs';

  /// The custom URL scheme this app claims, lowercase and with no spaces.
  ///
  /// Do not derive this from [appName]. A scheme must be lowercase and cannot
  /// contain a space, so `appName.toLowerCase()` gives 'sapid labs' here, which
  /// no platform can register. Change this together with the `android:scheme`
  /// filter in `android/app/src/main/AndroidManifest.xml` and
  /// `CFBundleURLSchemes` in `ios/Runner/Info.plist`;
  /// `test/auth/password_reset_link_test.dart` fails when the three disagree.
  static const String urlScheme = 'slapp';

  /// The host half of the deep link, claimed beside [urlScheme] in the same
  /// two platform files.
  static const String urlHost = 'slapp.com';

  /// The sapidlabs.com path segment this app's legal pages live under.
  ///
  /// The account screen opens `https://sapidlabs.com/<urlSlug>/terms-of-service`
  /// and `/privacy-policy` (see `account_view.dart`), and Apple's reviewers
  /// follow both. Never derive this from [appName]: 'Sapid Labs' lower-cases
  /// to 'sapid labs', which is not a path on sapidlabs.com and 404s. It must
  /// match the `slug` of this app's entry in the sapidlabs site's
  /// `src/lib/legal.ts` — the slug the policy pages are actually published
  /// under. Change it when you change [appName].
  static const String urlSlug = 'slapp';

  /// Where the app reads "is there a newer version" from, on launch.
  ///
  /// A static JSON published beside the release on sapidlabs.com, one file per
  /// app, named after [urlSlug]. It is derived from the slug rather than
  /// written out per app because a URL nobody remembers to change is a URL
  /// that 404s, and a 404 here shows nothing at all -- the feature would be
  /// off in a way no build, test or analyzer run can see.
  ///
  /// It is not a store lookup. Play publishes no "latest version" API and
  /// scraping a listing is off-limits, so the current version is a number we
  /// publish ourselves. The shape is documented in
  /// `lib/features/update/models/app_update_info.dart`.
  ///
  /// Set it to an empty string to switch the check off for an app that is not
  /// in a store yet.
  static const String updateManifestUrl =
      'https://sapidlabs.com/app-updates/$urlSlug.json';

  /// Whether this binary was built to be handed out directly rather than
  /// through a store: `flutter build apk --dart-define=SIDELOAD=true`.
  ///
  /// It turns on exactly one behaviour -- "Update now" downloads the APK named
  /// in the manifest instead of opening a store listing. It is a compile-time
  /// constant and not a manifest field or a remote flag ON PURPOSE. Google
  /// Play's policy is that an app distributed through Play may not update
  /// itself by any other route, so the property that matters is not "the Play
  /// build does not do this today" but "the Play build cannot be made to do
  /// this" -- which only a build-time define gives you. A remote switch would
  /// put the policy violation one JSON edit away.
  ///
  /// It follows that an app on Play and an app in the personal store are two
  /// builds of the same source, not one artifact used twice.
  static const bool isSideload =
      bool.fromEnvironment('SIDELOAD');

  /// A bearer token sent with the update manifest request, when there is one.
  ///
  /// Empty by default, which is every app whose manifest is public. It exists
  /// for the case where the manifest -- and the APK beside it -- sit behind a
  /// gate: a private store for family, and later a paid one. Retrofitting an
  /// auth header onto a fleet of shipped binaries is not possible, so the
  /// header is here from the start and simply carries nothing.
  ///
  /// A DEFINE IS THE WRONG HOME FOR A PER-USER TOKEN and this is deliberately
  /// only the shared-secret case: one value baked into a build handed to a
  /// known group. When access becomes per person, [UpdateService.authToken]
  /// is the seam -- point it at the signed-in user's token and leave this
  /// empty.
  static const String updateAuthToken =
      String.fromEnvironment('UPDATE_AUTH_TOKEN');

  static const String instagramUsername = 'sapidlabs';
  static const String threadsUsername = 'sapid_labs';
  static const String cta = "Build A Better App";
  static const bool allowAnonymousUsers = true;
  static const List<String> vipEmails = [];
}

List<SubscriptionFeature> features = [
  SubscriptionFeature(
    title: 'Track all your supplements',
    description: 'Keep tabs on your daily intake and health goals',
    icon: Icons.medication,
  ),
  SubscriptionFeature(
    title: 'Build the best stack',
    description: 'Create personalized supplement stacks for optimal health',
    icon: Icons.build,
  ),
  SubscriptionFeature(
    title: 'Stay in the know',
    description: 'Get the latest news and updates on supplements',
    icon: Icons.whatshot,
  ),
];
