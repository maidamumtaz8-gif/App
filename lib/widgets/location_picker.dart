import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Curated list of "proper" full addresses (city, province/region, country)
/// the user can pick from, instead of typing a free-form location by hand
/// (which used to let people save inconsistent values like "lhr",
/// "Lahore ", "multan pakistan", etc.).
///
/// Grouped by province/region so the picker can show section headers.
/// Extend this list with more cities/towns as needed — every entry should
/// already be in "City, Province, Country" form so whatever the user picks
/// is saved as a complete, correctly-formatted address with no extra
/// clean-up required downstream (profile, resume, admin panel, etc.).
const Map<String, List<String>> kPakistanLocationsByRegion = {
  'Punjab': [
    'Lahore, Punjab, Pakistan',
    'Multan, Punjab, Pakistan',
    'Faisalabad, Punjab, Pakistan',
    'Rawalpindi, Punjab, Pakistan',
    'Gujranwala, Punjab, Pakistan',
    'Sialkot, Punjab, Pakistan',
    'Bahawalpur, Punjab, Pakistan',
    'Sargodha, Punjab, Pakistan',
    'Sheikhupura, Punjab, Pakistan',
    'Rahim Yar Khan, Punjab, Pakistan',
    'Jhang, Punjab, Pakistan',
    'Gujrat, Punjab, Pakistan',
    'Kasur, Punjab, Pakistan',
    'Okara, Punjab, Pakistan',
    'Sahiwal, Punjab, Pakistan',
    'Wah Cantonment, Punjab, Pakistan',
    'Dera Ghazi Khan, Punjab, Pakistan',
    'Chiniot, Punjab, Pakistan',
    'Kamoke, Punjab, Pakistan',
    'Vehari, Punjab, Pakistan',
    'Muzaffargarh, Punjab, Pakistan',
    'Jhelum, Punjab, Pakistan',
    'Attock, Punjab, Pakistan',
    'Khanewal, Punjab, Pakistan',
    'Bahawalnagar, Punjab, Pakistan',
    'Mianwali, Punjab, Pakistan',
    'Toba Tek Singh, Punjab, Pakistan',
  ],
  'Sindh': [
    'Karachi, Sindh, Pakistan',
    'Hyderabad, Sindh, Pakistan',
    'Sukkur, Sindh, Pakistan',
    'Larkana, Sindh, Pakistan',
    'Mirpur Khas, Sindh, Pakistan',
    'Nawabshah, Sindh, Pakistan',
    'Jacobabad, Sindh, Pakistan',
    'Shikarpur, Sindh, Pakistan',
    'Dadu, Sindh, Pakistan',
    'Thatta, Sindh, Pakistan',
  ],
  'Khyber Pakhtunkhwa': [
    'Peshawar, Khyber Pakhtunkhwa, Pakistan',
    'Mardan, Khyber Pakhtunkhwa, Pakistan',
    'Abbottabad, Khyber Pakhtunkhwa, Pakistan',
    'Swat (Mingora), Khyber Pakhtunkhwa, Pakistan',
    'Kohat, Khyber Pakhtunkhwa, Pakistan',
    'Dera Ismail Khan, Khyber Pakhtunkhwa, Pakistan',
    'Bannu, Khyber Pakhtunkhwa, Pakistan',
    'Nowshera, Khyber Pakhtunkhwa, Pakistan',
    'Swabi, Khyber Pakhtunkhwa, Pakistan',
  ],
  'Balochistan': [
    'Quetta, Balochistan, Pakistan',
    'Gwadar, Balochistan, Pakistan',
    'Turbat, Balochistan, Pakistan',
    'Khuzdar, Balochistan, Pakistan',
    'Sibi, Balochistan, Pakistan',
  ],
  'Islamabad Capital Territory': [
    'Islamabad, Islamabad Capital Territory, Pakistan',
  ],
  'Azad Jammu & Kashmir': [
    'Muzaffarabad, Azad Jammu & Kashmir, Pakistan',
    'Mirpur, Azad Jammu & Kashmir, Pakistan',
  ],
  'Gilgit-Baltistan': [
    'Gilgit, Gilgit-Baltistan, Pakistan',
    'Skardu, Gilgit-Baltistan, Pakistan',
  ],
};

/// Opens a searchable bottom sheet of full, properly-formatted addresses
/// and returns the one the user picked (or `null` if they backed out).
///
/// If nothing in the curated list matches, the user can still type a
/// custom address at the top and use "Use this address" — so the picker
/// never blocks someone whose town isn't in the list, it just makes the
/// common case a tap instead of free typing.
Future<String?> pickLocation(BuildContext context, {String? initialQuery}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _LocationPickerSheet(initialQuery: initialQuery),
  );
}

class _LocationPickerSheet extends StatefulWidget {
  final String? initialQuery;
  const _LocationPickerSheet({this.initialQuery});

  @override
  State<_LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<_LocationPickerSheet> {
  late final TextEditingController _search =
      TextEditingController(text: widget.initialQuery ?? '');
  String _query = '';

  @override
  void initState() {
    super.initState();
    _query = _search.text.trim();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Map<String, List<String>> get _filtered {
    if (_query.isEmpty) return kPakistanLocationsByRegion;
    final q = _query.toLowerCase();
    final result = <String, List<String>>{};
    kPakistanLocationsByRegion.forEach((region, cities) {
      final matches = cities.where((c) => c.toLowerCase().contains(q)).toList();
      if (matches.isNotEmpty) result[region] = matches;
    });
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    final hasExactMatch = kPakistanLocationsByRegion.values
        .expand((v) => v)
        .any((c) => c.toLowerCase() == _query.toLowerCase());

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text('Select your location',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _search,
                  autofocus: true,
                  onChanged: (v) => setState(() => _query = v.trim()),
                  decoration: InputDecoration(
                    hintText: 'Search city, or type your full address',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: AppColors.scaffold,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  children: [
                    if (_query.isNotEmpty && !hasExactMatch)
                      _LocationTile(
                        icon: Icons.edit_location_alt_outlined,
                        title: 'Use "$_query"',
                        subtitle: "Not in the list? Use it as you've typed it",
                        onTap: () => Navigator.of(context).pop(_query),
                      ),
                    if (filtered.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: Text('No matching city — you can still use the "Use ..." option above.',
                              style: TextStyle(color: AppColors.textGrey)),
                        ),
                      ),
                    for (final region in filtered.keys) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                        child: Text(region,
                            style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textGrey)),
                      ),
                      for (final city in filtered[region]!)
                        _LocationTile(
                          icon: Icons.location_on_outlined,
                          title: city,
                          onTap: () => Navigator.of(context).pop(city),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LocationTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _LocationTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}
