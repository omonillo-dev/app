import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../state/session.dart';
import '../../widgets/common.dart';
import '../../theme/app_theme.dart';
import '../../widgets/course_cards.dart';
import '../../widgets/fx.dart';
import 'course_detail_screen.dart';
import '../../widgets/app_icons.dart';

enum _Scope { path, mine, all }

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  _Scope _scope = _Scope.path;
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<List<Course>> _load() async {
    final api = SessionScope.of(context, listen: false).api;
    final json = await switch (_scope) {
      _Scope.path => api.get('/courses'),
      _Scope.mine => api.get('/my-courses'),
      _Scope.all => api.get('/courses', query: {'all': 1, 'q': _query}),
    } as Json;
    return (json['data'] as List).cast<Json>().map(Course.fromJson).toList();
  }

  @override
  Widget build(BuildContext context) {

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 18),
            child: ScreenTitle(title: 'Kurslar', subtitle: 'Bilim kutubxonasi'),
          ),
          ChoiceChips<_Scope>(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            items: const [(_Scope.path, 'Yo‘nalishim'), (_Scope.mine, 'Kurslarim'), (_Scope.all, 'Barchasi')],
            selected: _scope,
            onSelected: (value) => setState(() => _scope = value),
          ),
          if (_scope == _Scope.all)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: TextField(
                controller: _search,
                textInputAction: TextInputAction.search,
                style: const TextStyle(fontWeight: FontWeight.w500),
                onSubmitted: (value) => setState(() => _query = value.trim()),
                decoration: InputDecoration(
                  fillColor: AppColors.paper,
                  hintText: 'Kurs nomi bo‘yicha qidirish',
                  prefixIcon: Glyph(AppIcons.magnifyingGlassBold, size: 20),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Tozalash',
                          icon: Glyph(AppIcons.xCircleBold),
                          onPressed: () => setState(() {
                            _search.clear();
                            _query = '';
                          }),
                        ),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Expanded(
            child: AsyncLoader<List<Course>>(
              key: ValueKey('${_scope.name}|$_query'),
              load: _load,
              builder: (context, courses, reload) => RefreshIndicator(
                onRefresh: reload,
                color: AppColors.violet,
                backgroundColor: AppColors.surfaceHigh,
                child: courses.isEmpty
                    ? ListView(padding: const EdgeInsets.only(bottom: 120), children: [_empty()])
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
                        itemCount: courses.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) => (_scope == _Scope.mine
                                ? LearningCard(course: courses[index], onTap: () => openCourse(context, courses[index].slug))
                                : CourseTile(course: courses[index], onTap: () => openCourse(context, courses[index].slug)) as Widget)
                            .entrance(index.clamp(0, 8)),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _empty() => switch (_scope) {
        _Scope.path => EmptyView(
            icon: AppIcons.compassDuotone,
            title: 'Yo‘nalishingizda hozircha kurs yo‘q',
            message: '“Barchasi” bo‘limida boshqa kurslarni ko‘ring yoki profilda yo‘nalishni o‘zgartiring.',
          ),
        _Scope.mine => EmptyView(
            icon: AppIcons.graduationCapDuotone,
            title: 'Hali kurs sotib olinmagan',
            message: 'Kursni oling — darslar shu yerda doim qo‘l ostida bo‘ladi.',
            action: OutlinedButton(onPressed: () => setState(() => _scope = _Scope.path), child: const Text('Kurs tanlash')),
          ),
        _Scope.all => EmptyView(
            icon: AppIcons.magnifyingGlassDuotone,
            title: _query.isEmpty ? 'Kurslar topilmadi' : '“$_query” bo‘yicha hech narsa topilmadi',
          ),
      };
}
