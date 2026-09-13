/// Where the "Update now" button sends the user.
///
/// THE SIDELOAD APK WINS FIRST, and only on Android, and only in a build
/// compiled with `--dart-define=SIDELOAD=true`. An app handed out directly has
/// no listing to send anyone to, and the store fallbacks below would send its
/// users to a Play page for a build they did not install and cannot update
/// from. The gate is a compile-time constant rather than a manifest field
/// because it must be impossible for a Play build to follow: an app
/// distributed on Play may not update itself by any route but Play, so the
/// binary that goes to Play must not contain the behaviour at all.
///
/// After that, the manifest's own `storeUrl` wins when it is set, because only
/// the manifest knows about a listing that does not follow the usual shape. The
/// fallbacks are the two URLs that can be derived from what the running build
/// already knows:
///
///  * Android: the Play listing for the running package name. This is derived
///    rather than configured on purpose -- a hard-coded package name in a
///    template is the kind of value a child app forgets to change, and it
///    would send that app's users to a competitor's listing.
///  * iOS: `apps.apple.com/app/id<APP_STORE_ID>`. There is nothing on the
///    device to derive it from, so it comes from the `APP_STORE_ID` define
///    that `account_view.dart` already reads.
///
/// Returns an empty string when nothing can be resolved. The dialog then
/// shows no update button rather than a dead one.
String storeUrlFor({
  required String manifestUrl,
  required bool isAndroid,
  String packageName = '',
  String appStoreId = '',
  String apkUrl = '',
  bool isSideload = false,
}) {
  if (isSideload && isAndroid && apkUrl.isNotEmpty) {
    return apkUrl;
  }

  if (manifestUrl.isNotEmpty) {
    return manifestUrl;
  }

  if (isAndroid) {
    if (packageName.isEmpty) {
      return '';
    }

    return 'https://play.google.com/store/apps/details?id=$packageName';
  }

  if (appStoreId.isEmpty) {
    return '';
  }

  return 'https://apps.apple.com/app/id$appStoreId';
}
