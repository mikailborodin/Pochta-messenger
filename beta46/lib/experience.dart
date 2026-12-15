part of 'main.dart';

extension Experience on _Home {
  Widget dock({bool dismiss = false}) => Padding(
    padding: const EdgeInsets.fromLTRB(15, 4, 15, 5),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: glass(
        SizedBox(
          height: 62,
          child: LayoutBuilder(
            builder: (_, box) {
              final width = box.maxWidth / 4;
              return GestureDetector(
                onHorizontalDragUpdate: dismiss
                    ? null
                    : (d) {
                        final next =
                            _Home.tabs[(d.localPosition.dx / width)
                                .floor()
                                .clamp(0, 3)];
                        if (next != tab) switchTab(next);
                      },
                child: Stack(
                  children: [
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 265),
                      curve: Curves.easeOutCubic,
                      left: width * _Home.tabs.indexOf(tab) + 4,
                      width: width - 8,
                      top: 4,
                      bottom: 4,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          color: light
                              ? const Color(0xffffedda)
                              : const Color(0xff0a111c),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        for (final i in _Home.tabs)
                          Expanded(
                            child: Semantics(
                              button: true,
                              selected: i == tab,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  if (dismiss) back();
                                  switchTab(i);
                                },
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Badge(
                                      backgroundColor: accent,
                                      textColor: Colors.white,
                                      isLabelVisible:
                                          i == 0 &&
                                          (settings['Значки непрочитанных'] ??
                                              true) &&
                                          badgeCount > 0,
                                      label: Text('$badgeCount'),
                                      child: AnimatedScale(
                                        scale: i == tab ? 1.09 : 1,
                                        duration: const Duration(
                                          milliseconds: 190,
                                        ),
                                        child: Icon(
                                          const [
                                            CupertinoIcons.chat_bubble_2_fill,
                                            CupertinoIcons.phone_fill,
                                            CupertinoIcons.clock,
                                            CupertinoIcons
                                                .person_crop_circle_fill,
                                            CupertinoIcons.gear_alt_fill,
                                          ][i],
                                          size: 24,
                                          color: i == tab
                                              ? accent
                                              : ink.withValues(alpha: .9),
                                        ),
                                      ),
                                    ),
                                    gap(3),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        labels[i],
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: i == tab
                                              ? accent
                                              : ink.withValues(alpha: .9),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        nav: true,
        blur: settings['Размытие панели'] ?? true,
        radius: 34,
      ),
    ),
  );
  void theme(bool value) {
    daylight.value = value;
    prefs.setBool('daylight', value);
    change(() {});
  }

  void appearance() => route(
    () => screen(
      ListView(
        children: [
          bar('Оформление и чаты'),
          block([
            for (final v in [false, true])
              ListTile(
                leading: Icon(
                  v ? CupertinoIcons.sun_max_fill : CupertinoIcons.moon_fill,
                  color: accent,
                ),
                title: Text(v ? 'Светлая тема' : 'Тёмная тема'),
                trailing: light == v
                    ? Icon(CupertinoIcons.check_mark, color: accent)
                    : null,
                onTap: () => theme(v),
              ),
          ]),
          block([
            ListTile(
              title: const Text('Размер сообщений'),
              trailing: Text('${fontSize.round()}'),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: messageCard('Привет! Как дела?', true),
              ),
            ),
            Slider(
              value: fontSize,
              min: 14,
              max: 22,
              divisions: 8,
              onChanged: (v) => change(() => fontSize = v),
            ),
          ]),
          block([
            for (final key in [
              'Компактный список',
              'Фильтры',
              'Обои чата',
              'Превью сообщений',
              'Значки непрочитанных',
              'Двойное касание',
            ])
              SwitchListTile.adaptive(
                title: Text(key),
                subtitle: key == 'Двойное касание'
                    ? const Text('Поставить ❤️ сообщению')
                    : null,
                value: settings[key] ?? key != 'Компактный список',
                onChanged: (v) => change(() => settings[key] = v),
              ),
          ]),
        ],
      ),
    ),
  );

  Widget myAvatar(double size) {
    final data = avatarPhoto;
    if (data == null)
      return Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xffffad47), Color(0xffdf5100)],
          ),
        ),
        child: Text(
          profile.isEmpty
              ? '?'
              : String.fromCharCode(profile.runes.first).toUpperCase(),
          style: TextStyle(
            fontSize: size * .44,
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    return ClipOval(
      child: Image.memory(
        base64Decode(data),
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, a, b) => face(9, size),
      ),
    );
  }

  Future<void> chooseAvatar() async {
    final pick = await showCupertinoModalPopup<bool>(
      context: context,
      builder: (c) => CupertinoActionSheet(
        actions: [
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Выбрать фотографию'),
          ),
          if (avatarPhoto != null)
            CupertinoActionSheetAction(
              isDestructiveAction: true,
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Сбросить фото'),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(c),
          child: const Text('Отмена'),
        ),
      ),
    );
    if (pick == null || !mounted) return;
    if (!pick) {
      change(() => avatarPhoto = null);
      return;
    }
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxHeight: 480,
        maxWidth: 480,
        imageQuality: 76,
        requestFullMetadata: false,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.length > 400000) throw const FormatException();
      change(() => avatarPhoto = base64Encode(bytes));
    } catch (_) {
      if (mounted)
        notice('Не удалось загрузить фото. Попробуй другое изображение.');
    }
  }

  void showStories() => route(
    () => screen(
      Column(
        children: [
          bar('Статусы'),
          Expanded(child: statusList()),
        ],
      ),
    ),
  );
  Widget stories() => SizedBox(
    height: 84,
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      children: [
        for (final i in [-1, 2, 1, 0, 4])
          GestureDetector(
            onTap: i < 0 ? showStories : () => story(names[i], previews[i]),
            child: SizedBox(
              width: 70,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [Color(0xffffbc4b), Color(0xffff5900)],
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 26,
                      backgroundColor: light ? Colors.white : dark,
                      child: i < 0
                          ? Stack(
                              children: [
                                myAvatar(48),
                                const Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: CircleAvatar(
                                    radius: 9,
                                    backgroundColor: orange,
                                    child: Icon(
                                      Icons.add,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : avatar(i, radius: 24),
                    ),
                  ),
                  gap(4),
                  Text(
                    i < 0 ? 'Моя история' : names[i].split(' ').first,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );

  Widget messageCard(String text, bool mine) => Container(
    margin: const EdgeInsets.symmetric(vertical: 3),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      color: mine
          ? null
          : light
          ? Colors.white
          : const Color(0xff1a2534),
      gradient: mine ? outgoing : null,
    ),
    child: Text(
      text,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: fontSize, color: mine ? Colors.white : ink),
    ),
  );

  Future<void> chatMenu(int i) async {
    HapticFeedback.mediumImpact();
    final history = chats['$i'] ?? const <String>[];
    final messages = <(String, bool)>[
      if (i < 5 && settings['cleared$i'] != true)
        if (i == 2) ...[
          ('Я скучаю по тебе', false),
          ('Я тоже ❤️', true),
          ('🎵 Демо-мелодия', false),
          ('Обязательно ❤️', true),
        ] else
          (previews[i], false),
      for (final m in history.reversed.take(5).toList().reversed)
        (summary(m), true),
    ];
    final action = await showGeneralDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Закрыть',
      barrierColor: Colors.black38,
      transitionDuration: const Duration(milliseconds: 230),
      transitionBuilder: (_, a, b, w) => FadeTransition(
        opacity: a,
        child: ScaleTransition(
          scale: Tween(
            begin: .94,
            end: 1.0,
          ).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
          child: w,
        ),
      ),
      pageBuilder: (c, a, b) {
        Widget option(String id, IconData icon, String text) => ListTile(
          dense: true,
          minLeadingWidth: 20,
          leading: Icon(
            icon,
            size: 21,
            color: id == 'delete' ? Colors.red : ink,
          ),
          title: Text(
            text,
            style: TextStyle(
              fontSize: 15,
              color: id == 'delete' ? Colors.red : ink,
            ),
          ),
          onTap: () => Navigator.pop(c, id),
        );
        return BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Material(
            type: MaterialType.transparency,
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(14),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(c, 'open'),
                          child: Container(
                            height: (MediaQuery.sizeOf(c).height * .41).clamp(
                              155.0,
                              370.0,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(26),
                              color: light ? const Color(0xffe7ecf4) : dark,
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (settings['Обои чата'] ?? true)
                                  Opacity(
                                    opacity: light ? 0.08 : .42,
                                    child: CustomPaint(painter: Pattern()),
                                  ),
                                Column(
                                  children: [
                                    ListTile(
                                      leading: avatar(i, radius: 18),
                                      title: title(names[i], 17),
                                      trailing: IconButton(
                                        icon: const Icon(Icons.close),
                                        onPressed: () => Navigator.pop(c),
                                      ),
                                    ),
                                    Expanded(
                                      child: ListView(
                                        reverse: true,
                                        padding: const EdgeInsets.all(12),
                                        children: [
                                          if (!(settings['Превью сообщений'] ??
                                              true))
                                            const Center(
                                              child: Text('Превью скрыто'),
                                            )
                                          else if (messages.isEmpty)
                                            const Center(
                                              child: Text('Нет сообщений'),
                                            )
                                          else
                                            for (final (text, mine)
                                                in messages.reversed)
                                              Align(
                                                alignment: mine
                                                    ? Alignment.centerRight
                                                    : Alignment.centerLeft,
                                                child: messageCard(text, mine),
                                              ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        gap(9),
                        SizedBox(
                          width: 267,
                          child: glass(
                            Column(
                              children: [
                                option(
                                  'read',
                                  CupertinoIcons.chat_bubble,
                                  unread(i)
                                      ? 'Пометить прочитанным'
                                      : 'Пометить как новое',
                                ),
                                option(
                                  'pin',
                                  CupertinoIcons.pin,
                                  pinned.contains(i)
                                      ? 'Открепить'
                                      : 'Закрепить',
                                ),
                                option(
                                  'mute',
                                  CupertinoIcons.bell_slash,
                                  muted.contains(i)
                                      ? 'Включить уведомления'
                                      : 'Выключить уведомления',
                                ),
                                option(
                                  'archive',
                                  CupertinoIcons.archivebox,
                                  archive ? 'Вернуть из архива' : 'В архив',
                                ),
                                option(
                                  'delete',
                                  CupertinoIcons.trash,
                                  'Удалить чат',
                                ),
                              ],
                            ),
                            radius: 24,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    if (!mounted) return;
    switch (action) {
      case 'open':
        open(i);
      case 'read':
        change(() {
          if (unread(i)) {
            read.add(i);
            marked.remove(i);
          } else {
            marked.add(i);
          }
        });
      case 'pin':
        toggle(pinned, i);
      case 'mute':
        toggle(muted, i);
      case 'archive':
        toggle(archived, i);
      case 'delete':
        final yes = await showCupertinoDialog<bool>(
          context: context,
          builder: (c) => CupertinoAlertDialog(
            title: const Text('Удалить чат?'),
            content: Text(
              'Переписка «${names[i]}» исчезнет из списка. Локальную историю нельзя будет восстановить.',
            ),
            actions: [
              CupertinoDialogAction(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('Отмена'),
              ),
              CupertinoDialogAction(
                isDestructiveAction: true,
                onPressed: () => Navigator.pop(c, true),
                child: const Text('Удалить'),
              ),
            ],
          ),
        );
        if (yes == true && mounted)
          change(() {
            for (var j = -4; j < history.length; j++) {
              settings.remove('heart$i$j');
              if (j >= 0) prefs.remove('sent-$i-$j');
            }
            for (final m in history) {
              for (final r in ['❤️', '🔥', '👍']) {
                settings.remove('$i$m$r');
              }
            }
            chats.remove('$i');
            prefs.remove('time$i');
            prefs.remove('draft-$i');
            recent.remove(i);
            for (final ids in folders.values) {
              ids.remove(i);
            }
            removed.add(i);
            read.add(i);
            marked.remove(i);
            pinned.remove(i);
            muted.remove(i);
            archived.remove(i);
            settings['cleared$i'] = true;
          });
      case null:
        break;
    }
  }
}
