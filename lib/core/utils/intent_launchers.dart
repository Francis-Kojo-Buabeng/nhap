import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/domain/models/coordinates.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a link in another app. False when no app could open it.
typedef LinkOpener = Future<bool> Function(Uri link);

/// A provider so that tests can see which links are opened.
final linkOpenerProvider = Provider<LinkOpener>(
  (ref) => (link) async {
    try {
      return await launchUrl(link, mode: LaunchMode.externalApplication);
    } on Object {
      return false;
    }
  },
);

/// Opens the dialler with [number] filled in. The person still presses call, so
/// the app needs no permission to make calls.
Uri phoneLink(String number) => Uri(scheme: 'tel', path: number);

/// Directions in Google Maps, from where the person is to [destination].
Uri directionsLink(Coordinates destination) =>
    Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '${destination.latitude},${destination.longitude}',
    });

/// A WhatsApp chat with [number]. WhatsApp needs the country code and digits only.
Uri whatsAppLink(String number) {
  final digits = number.replaceAll(RegExp(r'\D'), '');
  final international = digits.startsWith('0')
      ? '233${digits.substring(1)}'
      : digits;
  return Uri.https('wa.me', '/$international');
}

/// Opens the dialler. If that fails, shows the number so it can be typed in.
void callNumber(BuildContext context, WidgetRef ref, String number) =>
    unawaited(
      _open(
        context,
        ref,
        phoneLink(number),
        'We could not open the phone app. Call $number.',
      ),
    );

void openWhatsApp(BuildContext context, WidgetRef ref, String number) =>
    unawaited(
      _open(
        context,
        ref,
        whatsAppLink(number),
        'We could not open WhatsApp. Call the desk instead.',
      ),
    );

void openDirections(
  BuildContext context,
  WidgetRef ref,
  Coordinates destination,
) => unawaited(
  _open(
    context,
    ref,
    directionsLink(destination),
    'We could not open the map app.',
  ),
);

void openWebPage(BuildContext context, WidgetRef ref, String url) => unawaited(
  _open(context, ref, Uri.parse(url), 'We could not open the web page.'),
);

Future<void> _open(
  BuildContext context,
  WidgetRef ref,
  Uri link,
  String failure,
) async {
  // Take the messenger first: the screen may be gone when the answer comes.
  final messenger = ScaffoldMessenger.of(context);
  if (await ref.read(linkOpenerProvider)(link)) return;
  messenger.showSnackBar(SnackBar(content: Text(failure)));
}
