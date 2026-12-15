part of 'main.dart';

Color get panel => light ? Colors.white : const Color(0xff111924);
Widget pill(Widget child, VoidCallback tap, {bool highlighted = false}) =>
    GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: tap,
      child: glass(
        Container(
          height: 42,
          constraints: const BoxConstraints(minWidth: 42),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Center(widthFactor: 1, child: child),
        ),
        hot: highlighted,
        radius: 24,
      ),
    );
Widget roundAction(
  IconData icon,
  VoidCallback tap, {
  bool highlighted = false,
}) => pill(
  Icon(icon, size: 22, color: highlighted ? Colors.white : ink),
  tap,
  highlighted: highlighted,
);
Widget searchBox(ValueChanged<String> onChanged) => Padding(
  padding: const EdgeInsets.fromLTRB(15, 5, 15, 12),
  child: CupertinoSearchTextField(
    onSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus(),
    placeholder: 'Поиск',
    style: TextStyle(color: ink, fontSize: 17),
    backgroundColor: light
        ? const Color(0xffe6ebf0)
        : Colors.white.withValues(alpha: .065),
    borderRadius: BorderRadius.circular(24),
    padding: const EdgeInsets.symmetric(vertical: 10),
    onChanged: onChanged,
  ),
);
Widget toolbar(Widget left, Widget middle, Widget right) => Padding(
  padding: const EdgeInsets.fromLTRB(14, 4, 14, 7),
  child: SizedBox(
    height: 44,
    child: Stack(
      alignment: Alignment.center,
      children: [
        middle,
        Align(alignment: Alignment.centerLeft, child: left),
        Align(alignment: Alignment.centerRight, child: right),
      ],
    ),
  ),
);

extension Panels on _Home {
  int get badgeCount => [
    for (var i = 0; i < names.length; i++)
      if (unread(i) &&
          !removed.contains(i) &&
          !muted.contains(i) &&
          !archived.contains(i))
        i == 0 && !read.contains(i) ? 3 : 1,
  ].fold<int>(0, (n, v) => n + v);
  Widget topLine() {
    if (tab == 3)
      return toolbar(
        roundAction(
          CupertinoIcons.line_horizontal_3_decrease,
          () => change(() => reverseContacts = !reverseContacts),
        ),
        title('Контакты', 17),
        roundAction(CupertinoIcons.add, () => create(1)),
      );
    if (tab == 1)
      return toolbar(
        pill(const Text('Изм.'), clearCalls),
        SizedBox(
          width: 174,
          child: CupertinoSlidingSegmentedControl<bool>(
            groupValue: missed,
            children: const {
              false: Text('Все'),
              true: Text('Пропущ.', style: TextStyle(fontSize: 13)),
            },
            onValueChanged: (v) => change(() => missed = v ?? false),
          ),
        ),
        roundAction(
          CupertinoIcons.phone_badge_plus,
          () => compose(calling: true),
        ),
      );
    return AnimatedBuilder(
      animation: threadScroll,
      builder: (_, child) {
        final progress = storiesOn && threadScroll.hasClients
            ? (threadScroll.positions.last.pixels / 84).clamp(0.0, 1.0)
            : 0.0;
        return ColoredBox(
          color: Color.lerp(panel, light ? Colors.white : dark, progress)!,
          child: toolbar(
            pill(
              Text(
                editing ? 'Готово' : 'Изм.',
                style: const TextStyle(fontSize: 15),
              ),
              () => change(() {
                editing = !editing;
                selected.clear();
              }),
            ),
            GestureDetector(
              onTap: () {
                if (threadScroll.hasClients)
                  threadScroll.animateTo(
                    0,
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOut,
                  );
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (progress > 0)
                    SizedBox(
                      width: progress * 44,
                      height: 26,
                      child: Opacity(
                        opacity: progress,
                        child: Stack(
                          children: [
                            for (var j = 0; j < 3; j++)
                              Positioned(
                                left: j * 10.0,
                                top: 2,
                                child: avatar(j, radius: 10),
                              ),
                          ],
                        ),
                      ),
                    ),
                  title(
                    editing
                        ? 'Выбрано: ${selected.length}'
                        : archive
                        ? 'Архив'
                        : 'Чаты',
                    17,
                  ),
                ],
              ),
            ),
            editing
                ? roundAction(CupertinoIcons.folder, folderList)
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      roundAction(CupertinoIcons.plus_circle, showStories),
                      gap(8),
                      roundAction(
                        CupertinoIcons.square_pencil,
                        createMenu,
                        highlighted: true,
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Future<void> clearCalls() async {
    final yes = await showCupertinoDialog<bool>(
      context: context,
      builder: (c) => CupertinoAlertDialog(
        title: const Text('Очистить историю звонков?'),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Отмена'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Очистить'),
          ),
        ],
      ),
    );
    if (yes == true)
      change(() {
        calls.clear();
        settings['callsCleared'] = true;
      });
  }

  Widget selectionBar() => ColoredBox(
    color: panel,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        TextButton(
          onPressed: () => change(() {
            for (var i = 0; i < names.length; i++) {
              if (selected.isEmpty || selected.contains(i)) {
                read.add(i);
                marked.remove(i);
              }
            }
            selected.clear();
            editing = false;
          }),
          child: Text(selected.isEmpty ? 'Прочесть все' : 'Прочесть'),
        ),
        TextButton(
          onPressed: selected.isEmpty
              ? null
              : () => change(() {
                  if (archive) {
                    archived.removeAll(selected);
                  } else {
                    archived.addAll(selected);
                  }
                  selected.clear();
                  editing = false;
                }),
          child: Text(archive ? 'Вернуть' : 'В архив'),
        ),
        TextButton(
          onPressed: () => newFolder(selected),
          child: const Text('В папку'),
        ),
      ],
    ),
  );
  List<int> people(String q) => [
    for (var i = 0; i < names.length; i++)
      if (kinds[i] == 1 && names[i].toLowerCase().contains(q.toLowerCase())) i,
  ]..sort((a, b) => (reverseContacts ? -1 : 1) * names[a].compareTo(names[b]));
  Widget person(int i, VoidCallback tap) => ListTile(
    minTileHeight: 54,
    visualDensity: VisualDensity.compact,
    leading: avatar(i, radius: 21),
    horizontalTitleGap: 11,
    title: title(names[i], 17),
    subtitle: Text(
      i == 2
          ? 'В сети · демо'
          : i == 1
          ? 'Был 5 минут назад'
          : 'Локальный контакт',
      style: TextStyle(color: soft, fontSize: 13),
    ),
    onTap: tap,
  );
  Widget directory() => ListView(
    key: const PageStorageKey('contacts'),
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    padding: const EdgeInsets.only(bottom: 96),
    children: [
      search(),
      ListTile(
        leading: Icon(CupertinoIcons.person_add, color: accent),
        title: Text('Пригласить', style: TextStyle(color: accent)),
        onTap: () => copy('Мой профиль POCHTA: $handle'),
      ),
      if (people(query).isEmpty &&
          (names.contains('Магомед') ||
              !'магомед'.contains(query.toLowerCase())))
        emptyState(
          CupertinoIcons.person_2,
          'Контакты не найдены',
          'Проверьте имя или добавьте контакт кнопкой «+».',
        ),
      for (final i in people(query)) person(i, () => open(i)),
      if (!names.contains('Магомед') && 'магомед'.contains(query.toLowerCase()))
        ListTile(
          leading: face(0, 42),
          title: title('Магомед', 17),
          onTap: () => open(contact('Магомед')),
        ),
    ],
  );
  Future<void> compose({bool calling = false, bool gift = false}) async {
    String q = '';
    final id = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: light ? Colors.white : dark,
      builder: (c) => StatefulBuilder(
        builder: (c, update) => FractionallySizedBox(
          heightFactor: .95,
          child: Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
            child: Column(
              children: [
                toolbar(
                  roundAction(
                    CupertinoIcons.line_horizontal_3_decrease,
                    () => update(() => reverseContacts = !reverseContacts),
                  ),
                  title(
                    calling
                        ? 'Новый звонок'
                        : gift
                        ? 'Отправить подарок'
                        : 'Написать сообщение',
                    16,
                  ),
                  roundAction(Icons.close, () => Navigator.pop(c)),
                ),
                searchBox((v) => update(() => q = v)),
                Expanded(
                  child: ListView(
                    children: [
                      if (!calling && !gift && q.isEmpty)
                        for (final k in [2, 1, 3])
                          ListTile(
                            leading: Icon(
                              [
                                Icons.add,
                                CupertinoIcons.person_add,
                                CupertinoIcons.person_2,
                                Icons.campaign_outlined,
                              ][k],
                              color: accent,
                            ),
                            title: Text(
                              [
                                '',
                                'Создать контакт',
                                'Создать группу',
                                'Создать канал',
                              ][k],
                              style: TextStyle(color: accent),
                            ),
                            onTap: () => Navigator.pop(c, -k),
                          ),
                      for (final i in people(q))
                        person(i, () => Navigator.pop(c, i)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (id == null || !mounted) return;
    if (id < 0) {
      await create(-id);
      return;
    }
    if (calling) {
      call(id, false);
      return;
    }
    if (gift) {
      final emoji = await showModalBottomSheet<String>(
        context: context,
        builder: (c) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text('Подарок в демо-чате'),
                subtitle: Text(
                  'Бесплатный эмодзи. Сохранится только на устройстве.',
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final e in ['🎁', '💐', '💝', '⭐'])
                    TextButton(
                      onPressed: () => Navigator.pop(c, e),
                      child: Text(e, style: const TextStyle(fontSize: 35)),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
      if (emoji == null || !mounted) return;
      change(() {
        bump(id);
        (chats['$id'] ??= []).add(emoji);
        prefs.setString('time$id', now());
      });
    }
    open(id);
  }

  Future<void> newFolder(Set<int> initial) async {
    final name = await ask('Название папки');
    if (name == null || name.isEmpty || !mounted) return;
    change(() => folders.putIfAbsent(name, () => <int>{}).addAll(initial));
    editFolder(name);
  }

  void editFolder(String name) => route(
    () => screen(
      ListView(
        children: [
          bar(name),
          for (var i = 0; i < names.length; i++)
            if (!removed.contains(i))
              CheckboxListTile(
                secondary: avatar(i, radius: 20),
                title: title(names[i], 16),
                value: folders[name]?.contains(i) ?? false,
                onChanged: (_) {
                  final group = folders[name];
                  if (group != null) toggle(group, i);
                },
              ),
          TextButton(
            onPressed: () {
              back();
              change(() {
                folders.remove(name);
                if (folder == name) folder = null;
              });
            },
            child: const Text(
              'Удалить папку',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    ),
  );
  void folderList() => route(
    () => screen(
      ListView(
        children: [
          bar('Папки с чатами'),
          gap(20),
          Icon(CupertinoIcons.folder_fill, size: 70, color: accent),
          gap(16),
          block([
            item(
              CupertinoIcons.add,
              'Создать папку',
              () => newFolder(<int>{}),
              color: accent,
            ),
            for (final e in folders.entries)
              item(
                CupertinoIcons.folder,
                e.key,
                () => editFolder(e.key),
                note: 'Чатов: ${e.value.length}',
              ),
          ]),
          SwitchListTile.adaptive(
            title: const Text('Типы чатов'),
            value: settings['Фильтры'] ?? true,
            onChanged: (v) => change(() {
              settings['Фильтры'] = v;
              filter = 0;
            }),
          ),
        ],
      ),
    ),
  );
  int savedIndex() {
    var i = prefs.getInt('savedIndex');
    if (i == null || i < 0 || i >= names.length || names[i] != 'Избранное') {
      change(() {
        names.add('Избранное');
        kinds.add(0);
        previews.add('Ваше личное хранилище');
      });
      i = names.length - 1;
      prefs.setInt('savedIndex', i);
    }
    return i;
  }

  void saved() => open(savedIndex());
  void saveCopy(String m) {
    final id = savedIndex();
    change(() {
      bump(id);
      removed.remove(id);
      final list = chats['$id'] ??= [];
      prefs.setString('sent-$id-${list.length}', now());
      list.add(m);
      prefs.setString('time$id', now());
    });
    notice('Сохранено в Избранном');
  }

  void qr() => route(
    () => screen(
      Column(
        children: [
          bar('Мой QR-код'),
          const Spacer(),
          QrImageView(
            data: 'pochta:profile:$handle',
            size: 230,
            backgroundColor: Colors.white,
          ),
          gap(),
          title(handle, 20),
          const Spacer(),
        ],
      ),
    ),
  );
  void myPage() => route(
    () => screen(
      ListView(
        children: [
          toolbar(
            roundAction(CupertinoIcons.chevron_left, back),
            const SizedBox(),
            pill(const Text('Изм.'), editor),
          ),
          Center(child: myAvatar(100)),
          gap(),
          Center(child: title(profile, 25)),
          if (settings['Показывать статус в профиле'] ?? true)
            Center(
              child: Text('В сети · демо', style: TextStyle(color: accent)),
            ),
          Center(
            child: Text(handle, style: TextStyle(color: soft)),
          ),
          block([
            ListTile(title: const Text('О себе'), subtitle: Text(bio)),
            if (prefs.getString('birthday') != null)
              ListTile(
                title: const Text('День рождения'),
                subtitle: Text(prefs.getString('birthday')!),
              ),
          ]),
          Center(child: title('Публикации', 17)),
          gap(),
          if (statuses.isEmpty)
            const Center(child: Text('Публикаций пока нет…')),
          for (final s in statuses.reversed)
            ListTile(title: Text(s), onTap: () => story(profile, s)),
          TextButton(
            onPressed: showStories,
            child: const Text('Добавить публикацию'),
          ),
        ],
      ),
    ),
  );
  void editor() => route(() => ProfileEditor(this));
  void privacy() => route(
    () => screen(
      ListView(
        children: [
          bar('Конфиденциальность'),
          block([
            for (final k in [
              'Превью сообщений',
              'Значки непрочитанных',
              'Показывать статус в профиле',
            ])
              SwitchListTile.adaptive(
                title: Text(k),
                value: settings[k] ?? true,
                onChanged: (_) => setting(k),
              ),
          ]),
          const Padding(
            padding: EdgeInsets.all(18),
            child: Text(
              'Профиль и переписки этой версии хранятся на устройстве. Управление доступом других пользователей требует подключения к серверу.',
            ),
          ),
        ],
      ),
    ),
  );
  void power() => route(
    () => screen(
      ListView(
        children: [
          bar('Энергосбережение'),
          block([
            for (final k in [
              'Анимации интерфейса',
              'Обои чата',
              'Размытие панели',
            ])
              SwitchListTile.adaptive(
                title: Text(k),
                value: settings[k] ?? true,
                onChanged: (_) => setting(k),
              ),
          ]),
        ],
      ),
    ),
  );
  void dataInfo() => route(
    () => screen(
      ListView(
        children: [
          bar('Данные и память'),
          block([
            ListTile(
              title: const Text('Беседы'),
              trailing: Text('${names.length - removed.length}'),
            ),
            ListTile(
              title: const Text('Сообщения'),
              trailing: Text(
                '${chats.values.fold<int>(0, (total, l) => total + l.length)}',
              ),
            ),
            ListTile(
              title: const Text('Данные без вложений'),
              trailing: Text(
                '${(utf8.encode(prefs.getString("betaData") ?? "").length / 1024).toStringAsFixed(1)} КБ',
              ),
            ),
          ]),
        ],
      ),
    ),
  );
  void devices() => route(
    () => screen(
      ListView(
        children: [
          bar('Устройства'),
          block([
            ListTile(
              leading: Icon(
                CupertinoIcons.device_phone_portrait,
                color: accent,
              ),
              title: const Text('Это устройство'),
              subtitle: const Text('Локальная версия POCHTA · Beta 46'),
            ),
          ]),
        ],
      ),
    ),
  );
  List<List<(IconData, String, VoidCallback)>> get sections => [
    [(CupertinoIcons.person_crop_circle_fill, 'Мой профиль', myPage)],
    [
      (CupertinoIcons.bookmark_fill, 'Избранное', saved),
      (CupertinoIcons.phone_fill, 'Недавние звонки', () => switchTab(1)),
      (CupertinoIcons.device_phone_portrait, 'Устройства', devices),
      (CupertinoIcons.folder_fill, 'Папки с чатами', folderList),
    ],
    [
      (
        CupertinoIcons.bell_fill,
        'Уведомления и звуки',
        () => options('Уведомления', ['Значки непрочитанных']),
      ),
      (CupertinoIcons.lock_fill, 'Конфиденциальность', privacy),
      (CupertinoIcons.square_stack_fill, 'Данные и память', dataInfo),
      (CupertinoIcons.paintbrush_fill, 'Оформление', appearance),
      (CupertinoIcons.battery_100, 'Энергосбережение', power),
      (
        CupertinoIcons.globe,
        'Язык',
        () => notice('В этой версии доступен русский язык'),
      ),
    ],
    [
      (
        CupertinoIcons.gift_fill,
        'Отправить подарок',
        () => compose(gift: true),
      ),
      (CupertinoIcons.gear, 'Другие настройки', settingsPage),
    ],
  ];
  Widget preferences() => CustomScrollView(
    key: const PageStorageKey("preferences"),
    slivers: [
      SliverAppBar(
        pinned: true,
        automaticallyImplyLeading: false,
        backgroundColor: light
            ? const Color(0xfff2f4f8)
            : const Color(0xff080e16),
        surfaceTintColor: Colors.transparent,
        expandedHeight: 230,
        leading: Center(child: roundAction(CupertinoIcons.qrcode, qr)),
        actions: [
          roundAction(CupertinoIcons.search, searchSettings),
          gap(6),
          pill(const Text('Изм.'), editor),
          gap(14),
        ],
        flexibleSpace: LayoutBuilder(
          builder: (_, c) => c.maxHeight < 120
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 120),
                    child: title(profile, 16),
                  ),
                )
              : FlexibleSpaceBar(
                  background: Column(
                    children: [
                      gap(20),
                      GestureDetector(onTap: myPage, child: myAvatar(101)),
                      gap(),
                      title(profile, 27),
                      Text(
                        handle,
                        style: TextStyle(color: accent, fontSize: 16),
                      ),
                      if (bio.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(28, 5, 28, 0),
                          child: Text(
                            bio,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: soft, fontSize: 14),
                          ),
                        ),
                    ],
                  ),
                ),
        ),
      ),
      SliverToBoxAdapter(
        child: Column(
          children: [
            block([
              item(
                CupertinoIcons.camera,
                'Выбрать фотографию',
                chooseAvatar,
                color: accent,
              ),
              item(
                CupertinoIcons.at,
                'Имя пользователя',
                () => edit(1),
                color: accent,
              ),
            ]),
            for (final section in sections)
              block([
                for (final (icon, label, action) in section)
                  ListTile(
                    minTileHeight: 51,
                    horizontalTitleGap: 12,
                    leading: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: accent.withValues(alpha: .13),
                      ),
                      child: Icon(icon, color: accent, size: 20),
                    ),
                    title: Text(label, style: const TextStyle(fontSize: 16)),
                    trailing: Icon(
                      CupertinoIcons.chevron_right,
                      size: 15,
                      color: soft,
                    ),
                    onTap: action,
                  ),
              ]),
            gap(10),
            Center(
              child: Text(
                'POCHTA  •  4.0 Beta 46',
                style: TextStyle(fontSize: 12, letterSpacing: .45, color: soft),
              ),
            ),
            gap(100),
          ],
        ),
      ),
    ],
  );
  void searchSettings() {
    String q = '';
    route(
      () => screen(
        Column(
          children: [
            bar('Настройки'),
            StatefulBuilder(
              builder: (_, update) => searchBox((v) {
                q = v;
                changes.value++;
              }),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final (icon, name, go) in sections.expand((l) => l))
                    if (name.toLowerCase().contains(q.toLowerCase()))
                      item(icon, name, () {
                        back();
                        go();
                      }, color: accent),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileEditor extends StatefulWidget {
  final _Home home;
  const ProfileEditor(this.home, {super.key});
  @override
  State<ProfileEditor> createState() => _ProfileEditor();
}

class _ProfileEditor extends State<ProfileEditor> {
  _Home get h => widget.home;
  late final parts = h.profile.split(' ');
  late String first = parts.first,
      last = parts.skip(1).join(' '),
      about = h.bio,
      user = h.handle;
  String? birthday = prefs.getString('birthday');
  String? error;
  void done() {
    final nick = user.trim().replaceFirst(RegExp(r'^@+'), '');
    if (first.trim().isEmpty ||
        !RegExp(r'^[A-Za-z0-9_]{3,32}$').hasMatch(nick)) {
      setState(
        () => error = 'Укажи имя и ник из 3–32 латинских букв, цифр или _',
      );
      return;
    }
    h.change(() {
      h.profile = [
        first.trim(),
        last.trim(),
      ].where((v) => v.isNotEmpty).join(' ');
      h.bio = about.trim();
      h.handle = '@$nick';
      if (birthday != null) prefs.setString('birthday', birthday!);
    });
    h.back();
  }

  Widget input(String hint, String initial, ValueChanged<String> fn) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
    child: TextFormField(
      initialValue: initial,
      onChanged: fn,
      decoration: InputDecoration(
        hintText: hint,
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) => screen(
    Column(
      children: [
        toolbar(
          roundAction(Icons.close, h.back),
          const SizedBox(),
          roundAction(CupertinoIcons.check_mark, done, highlighted: true),
        ),
        if (error != null)
          Text(error!, style: const TextStyle(color: Colors.redAccent)),
        Expanded(
          child: ListView(
            children: [
              Center(
                child: GestureDetector(
                  onTap: h.chooseAvatar,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Opacity(opacity: .32, child: h.myAvatar(94)),
                      Icon(CupertinoIcons.camera_fill, color: accent, size: 38),
                    ],
                  ),
                ),
              ),
              TextButton(
                onPressed: h.chooseAvatar,
                child: const Text('Выбрать фотографию'),
              ),
              block([
                input('Имя', first, (v) => first = v),
                input('Фамилия', last, (v) => last = v),
              ]),
              block([input('О себе', about, (v) => about = v)]),
              block([
                ListTile(
                  leading: Icon(CupertinoIcons.calendar, color: accent),
                  title: const Text('День рождения'),
                  trailing: Text(birthday ?? 'Указать'),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now(),
                      initialDate:
                          DateTime.tryParse(birthday ?? '') ?? DateTime(2000),
                    );
                    if (mounted && date != null)
                      setState(
                        () =>
                            birthday = date.toIso8601String().substring(0, 10),
                      );
                  },
                ),
              ]),
              block([
                input('Имя пользователя', user, (v) => user = v),
                item(CupertinoIcons.paintbrush, 'Оформление', h.appearance),
              ]),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Изменения профиля сохраняются на этом устройстве. Фото обновляется сразу.',
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
