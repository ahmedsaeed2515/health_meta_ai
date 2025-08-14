import 'package:flutter/material.dart';
import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'dart:ui' as ui;
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../providers/settings_provider.dart';
import '../../providers/health/facilities_provider.dart';
import '../../services/database/tips_service.dart';
import '../../services/doctor/doctor_repository.dart';
import '../../models/doctor/doctor_model.dart';
import '../../models/health/tip_model.dart';
import '../../models/health/facility_model.dart';
import '../doctor/doctor_profile_screen.dart';
import '../health/reminder_bloc_consumer_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final DoctorRepository _doctorRepository = const DoctorRepository();

  List<DoctorModel> _allDoctors = <DoctorModel>[];
  List<TipModel> _allTips = <TipModel>[];
  List<FacilityModel> _allHospitals = <FacilityModel>[];
  String _query = '';
  bool _isLoadingTips = true;
  bool _isLoadingHospitals = true;

  @override
  void initState() {
    super.initState();
    _allDoctors = _doctorRepository.listDoctors();
    _fetchTips();
    _fetchHospitals();
    // Debounce search input to avoid excessive rebuilds
    _searchController.addListener(_onSearchChanged);
  }

  Timer? _debounce;
  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() => _query = _searchController.text.trim());
    });
  }

  Future<void> _fetchTips() async {
    final List<TipModel> tips = await TipsService().fetchTipsOrFallback();
    if (!mounted) return;
    setState(() {
      _allTips = tips;
      _isLoadingTips = false;
    });
  }

  Future<void> _fetchHospitals() async {
    final FacilitiesProvider facilitiesProvider =
        context.read<FacilitiesProvider>();
    facilitiesProvider.setType('hospital');
    await facilitiesProvider.fetchFacilities();
    if (!mounted) return;
    setState(() {
      _allHospitals = facilitiesProvider.facilities;
      _isLoadingHospitals = false;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isRtl = context.locale.languageCode == 'ar';
    final SettingsProvider settings = context.watch<SettingsProvider>();
    final ui.TextDirection textDir =
        isRtl ? ui.TextDirection.rtl : ui.TextDirection.ltr;

    final bool hasQuery = _query.isNotEmpty;
    final List<DoctorModel> filteredDoctors = hasQuery
        ? _allDoctors.where((DoctorModel d) {
            final String q = _query.toLowerCase();
            return d.name.toLowerCase().contains(q) ||
                d.specialty.toLowerCase().contains(q) ||
                d.phone.toLowerCase().contains(q);
          }).toList()
        : _allDoctors;
    final List<TipModel> filteredTips = hasQuery
        ? _allTips.where((TipModel t) {
            final String q = _query.toLowerCase();
            return t.title.toLowerCase().contains(q) ||
                t.description.toLowerCase().contains(q);
          }).toList()
        : _allTips;
    final List<FacilityModel> filteredHospitals = hasQuery
        ? _allHospitals.where((FacilityModel h) {
            final String q = _query.toLowerCase();
            final String address = (h.address ?? '').toLowerCase();
            return h.name.toLowerCase().contains(q) || address.contains(q);
          }).toList()
        : _allHospitals;

    return Directionality(
      textDirection: textDir,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: <Widget>[
              const Icon(Icons.health_and_safety),
              const SizedBox(width: 8),
              Text(tr('app_name')),
            ],
          ),
          actions: <Widget>[
            IconButton(
              tooltip: tr('toggle_language'),
              icon: const Icon(Icons.language),
              onPressed: () async {
                final Locale newLocale =
                    isRtl ? const Locale('en') : const Locale('ar');
                await context.setLocale(newLocale);
                await context
                    .read<SettingsProvider>()
                    .setLanguageCode(newLocale.languageCode);
              },
            ),
            IconButton(
              tooltip: tr('toggle_theme'),
              icon: Icon(settings.themeMode == ThemeMode.dark
                  ? Icons.dark_mode
                  : Icons.light_mode),
              onPressed: () {
                final ThemeMode next = settings.themeMode == ThemeMode.dark
                    ? ThemeMode.light
                    : ThemeMode.dark;
                settings.setThemeMode(next);
              },
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Text(
              tr('welcome_title'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: tr('search_placeholder'),
                prefixIcon: const Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 16),
            if (hasQuery) ...<Widget>[
              _SearchResultsSection(
                doctors: filteredDoctors,
                tips: filteredTips,
                hospitals: filteredHospitals,
                isLoadingTips: _isLoadingTips,
                isLoadingHospitals: _isLoadingHospitals,
              ),
            ] else ...<Widget>[
              // Quick actions
              SizedBox(
                height: 110,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: <Widget>[
                    _quickButton(
                      icon: Icons.notifications,
                      label: tr('Reminders'),
                      onTap: () {
                        final String userId = Provider.of<SettingsProvider>(
                                context,
                                listen: false)
                            .languageCode;
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                ReminderBlocConsumerScreen(userId: userId),
                          ),
                        );
                      },
                    ),
                    _quickButton(
                      icon: Icons.smart_toy,
                      label: tr('ai'),
                      onTap: () => Navigator.pushNamed(context, '/ai'),
                    ),
                    _quickButton(
                      icon: Icons.map,
                      label: tr('map'),
                      onTap: () => Navigator.pushNamed(context, '/map'),
                    ),
                    _quickButton(
                      icon: Icons.local_hospital,
                      label: tr('hospitals'),
                      onTap: () {},
                    ),
                    _quickButton(
                      icon: Icons.person,
                      label: tr('profile'),
                      onTap: () => Navigator.pushNamed(context, '/profile'),
                    ),
                    _quickButton(
                      icon: Icons.chat,
                      label: tr('Chat Rooms'),
                      onTap: () => Navigator.pushNamed(context, '/chat_rooms'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Doctors section
              const _DoctorsHorizontalList(),
              const SizedBox(height: 24),

              // Hospitals section
              _HospitalsHorizontalList(
                hospitals: _allHospitals,
                isLoading: _isLoadingHospitals,
              ),
              const SizedBox(height: 24),

              // Health tips section
              _TipsHorizontalList(
                tips: _allTips,
                isLoading: _isLoadingTips,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _quickButton(
      {required IconData icon,
      required String label,
      required VoidCallback onTap}) {
    return Container(
      width: 90,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.2)),
        boxShadow: <BoxShadow>[
          BoxShadow(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              blurRadius: 8),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, color: Theme.of(context).colorScheme.primary, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.primary, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  static Widget _suggestionCard(
      BuildContext context, IconData icon, String label) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      width: 120,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outline.withOpacity(0.3)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: scheme.shadow.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(icon, color: scheme.primary, size: 24),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: scheme.primary, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _DoctorsHorizontalList extends StatelessWidget {
  final DoctorRepository repo = const DoctorRepository();
  const _DoctorsHorizontalList();

  @override
  Widget build(BuildContext context) {
    final List<DoctorModel> doctors = repo.listDoctors();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(tr('suggested_doctors'),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                )),
        const SizedBox(height: 8),
        SizedBox(
          height: 160,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: doctors.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (BuildContext context, int i) {
              final DoctorModel d = doctors[i];
              return GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => DoctorProfileScreen(doctor: d),
                    ),
                  );
                },
                child: Container(
                  width: 220,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color:
                        Theme.of(context).colorScheme.surface.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withOpacity(0.6)),
                  ),
                  child: Row(
                    children: <Widget>[
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: Theme.of(context)
                            .colorScheme
                            .primary
                            .withOpacity(0.1),
                        child: ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: d.imageUrl,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            errorWidget: (_, __, ___) => Icon(
                              Icons.person,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(d.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.bold)),
                            Text(d.specialty,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    color:
                                        Theme.of(context).colorScheme.primary)),
                            Text(d.phone,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface
                                            .withOpacity(0.7))),
                            const SizedBox(height: 4),
                            Row(
                              children: <Widget>[
                                Icon(Icons.star,
                                    color:
                                        Theme.of(context).colorScheme.secondary,
                                    size: 16),
                                const SizedBox(width: 4),
                                Text(d.rating.toStringAsFixed(1)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _HospitalsHorizontalList extends StatelessWidget {
  final List<FacilityModel> hospitals;
  final bool isLoading;
  const _HospitalsHorizontalList(
      {required this.hospitals, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(tr('hospitals'),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                )),
        const SizedBox(height: 8),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: isLoading
              ? const SizedBox(
                  key: ValueKey('hospitals_loading'),
                  height: 120,
                  child: Center(child: CircularProgressIndicator()))
              : hospitals.isEmpty
                  ? Padding(
                      key: const ValueKey('hospitals_empty'),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(tr('no_results')),
                    )
                  : SizedBox(
                      key: const ValueKey('hospitals_list'),
                      height: 140,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: hospitals.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (BuildContext context, int i) {
                          final FacilityModel h = hospitals[i];
                          return Container(
                            width: 240,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .primary
                                      .withOpacity(0.4)),
                            ),
                            child: Row(
                              children: <Widget>[
                                CircleAvatar(
                                  radius: 26,
                                  backgroundColor: Theme.of(context)
                                      .colorScheme
                                      .primary
                                      .withOpacity(0.15),
                                  child: Icon(Icons.local_hospital,
                                      color:
                                          Theme.of(context).colorScheme.error),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(h.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                  fontWeight: FontWeight.bold)),
                                      if (h.address != null &&
                                          h.address!.isNotEmpty)
                                        Text(h.address!,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSurface
                                                        .withOpacity(0.7))),
                                      if (h.phone != null &&
                                          h.phone!.isNotEmpty)
                                        Text(h.phone!,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSurface
                                                        .withOpacity(0.7))),
                                    ],
                                  ),
                                )
                              ],
                            ),
                          );
                        },
                      ),
                    ),
        ),
      ],
    );
  }
}

class _TipsHorizontalList extends StatelessWidget {
  final List<TipModel> tips;
  final bool isLoading;
  const _TipsHorizontalList({required this.tips, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(tr('health_tips'),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                )),
        const SizedBox(height: 8),
        if (isLoading)
          const SizedBox(
              height: 110, child: Center(child: CircularProgressIndicator()))
        else if (tips.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(tr('no_results')),
          )
        else
          SizedBox(
            height: 110,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: tips.length,
              itemBuilder: (BuildContext context, int i) {
                final TipModel t = tips[i];
                return GestureDetector(
                  onTap: () => showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text(t.title),
                      content: Text(t.description),
                      actions: <Widget>[
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(tr('close')),
                        )
                      ],
                    ),
                  ),
                  child: _HomeScreenState._suggestionCard(
                      context, Icons.tips_and_updates, t.title),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _SearchResultsSection extends StatelessWidget {
  final List<DoctorModel> doctors;
  final List<TipModel> tips;
  final List<FacilityModel> hospitals;
  final bool isLoadingTips;
  final bool isLoadingHospitals;

  const _SearchResultsSection({
    required this.doctors,
    required this.tips,
    required this.hospitals,
    required this.isLoadingTips,
    required this.isLoadingHospitals,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // Doctors
        if (doctors.isNotEmpty) ...<Widget>[
          Text(tr('doctors'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  )),
          const SizedBox(height: 8),
          SizedBox(
            height: 160,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: doctors.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (BuildContext context, int index) {
                final DoctorModel d = doctors[index];
                return Container(
                  width: 220,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withOpacity(0.4)),
                  ),
                  child: Row(
                    children: <Widget>[
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: Theme.of(context)
                            .colorScheme
                            .primary
                            .withOpacity(0.1),
                        child: ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: d.imageUrl,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            errorWidget: (_, __, ___) => Icon(
                              Icons.person,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(d.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.bold)),
                            Text(d.specialty,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    color:
                                        Theme.of(context).colorScheme.primary)),
                            Text(d.phone,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface
                                            .withOpacity(0.7))),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Hospitals
        Text(tr('hospitals'),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                )),
        const SizedBox(height: 8),
        if (isLoadingHospitals)
          const SizedBox(
              height: 120, child: Center(child: CircularProgressIndicator()))
        else if (hospitals.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(tr('no_results')),
          )
        else
          SizedBox(
            height: 140,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: hospitals.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (BuildContext context, int i) {
                final FacilityModel h = hospitals[i];
                return Container(
                  width: 240,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withOpacity(0.4)),
                  ),
                  child: Row(
                    children: <Widget>[
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: Theme.of(context)
                            .colorScheme
                            .primary
                            .withOpacity(0.15),
                        child: Icon(Icons.local_hospital,
                            color: Theme.of(context).colorScheme.error),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(h.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.bold)),
                            if (h.address != null && h.address!.isNotEmpty)
                              Text(h.address!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface
                                              .withOpacity(0.7))),
                            if (h.phone != null && h.phone!.isNotEmpty)
                              Text(h.phone!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface
                                              .withOpacity(0.7))),
                          ],
                        ),
                      )
                    ],
                  ),
                );
              },
            ),
          ),
        const SizedBox(height: 16),

        // Tips
        Text(tr('health_tips'),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                )),
        const SizedBox(height: 8),
        if (isLoadingTips)
          const SizedBox(
              height: 110, child: Center(child: CircularProgressIndicator()))
        else if (tips.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(tr('no_results')),
          )
        else
          SizedBox(
            height: 110,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: tips.length,
              itemBuilder: (BuildContext context, int i) {
                final TipModel t = tips[i];
                return GestureDetector(
                  onTap: () => showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text(t.title),
                      content: Text(t.description),
                      actions: <Widget>[
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(tr('close')),
                        )
                      ],
                    ),
                  ),
                  child: _HomeScreenState._suggestionCard(
                      context, Icons.tips_and_updates, t.title),
                );
              },
            ),
          ),
      ],
    );
  }
}
