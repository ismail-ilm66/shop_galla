import 'package:flutter/services.dart';
import 'package:flutter_native_contact_picker/flutter_native_contact_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef PickedContact = ({String name, String? phone});

/// The system contact picker: needs no READ_CONTACTS permission (brief §13).
class ContactPicker {
  const ContactPicker();

  Future<PickedContact?> pick() async {
    try {
      final c = await FlutterNativeContactPicker().selectPhoneNumber();
      if (c == null) return null;
      final phone = c.selectedPhoneNumber ?? c.phoneNumbers?.firstOrNull;
      return (name: (c.fullName ?? '').trim(), phone: phone);
    } on PlatformException {
      return null;
    }
  }
}

final contactPickerProvider = Provider<ContactPicker>(
  (ref) => const ContactPicker(),
);
