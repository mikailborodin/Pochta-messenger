part of 'main.dart';

extension Social on _Home {
  Widget contacts() => ListView(
    padding: const EdgeInsets.only(bottom: 90),
    children: [
      search(),
      item(
        CupertinoIcons.person_add,
        'Новый контакт',
        () => create(1),
        color: orange,
      ),
      item(
        CupertinoIcons.envelope,
        'Пригласить в POCHTA',
        () => copy('Мой профиль POCHTA: $handle'),
        color: orange,
      ),
      item(
        CupertinoIcons.person_2,
        'Создать группу',
        () => create(2),
        color: orange,
      ),
      item(
        Icons.campaign_outlined,
        'Создать канал',
        () => create(3),
        color: orange,
      ),
      const Padding(
        padding: EdgeInsets.fromLTRB(16, 18, 16, 8),
        child: Text(
          'Контакты',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
      ),
      for (final i
          in ([2, 1, ...List.generate(names.length - 5, (j) => j + 5)]..sort(
            (a, b) => (reverseContacts ? -1 : 1) * names[a].compareTo(names[b]),
          )))
        if (kinds[i] == 1 &&
            names[i].toLowerCase().contains(query.toLowerCase()))
          ListTile(
            leading: avatar(i),
            title: title(names[i], 17),
            subtitle: Text(
              i == 1
                  ? 'Был 5 минут назад'
                  : i == 2
                  ? 'В сети · демо'
                  : 'Локальный контакт',
            ),
            onTap: () => open(i),
          ),
      if (!names.contains('Магомед') && 'магомед'.contains(query.toLowerCase()))
        ListTile(
          leading: face(0, 54),
          title: title('Магомед', 17),
          subtitle: const Text('Был сегодня в 16:40'),
          onTap: () => open(contact('Магомед')),
        ),
    ],
  );
  Widget profilePage() => ListView(
    padding: const EdgeInsets.only(bottom: 90),
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          act(
            light ? CupertinoIcons.moon_fill : CupertinoIcons.sun_max_fill,
            () => theme(!light),
          ),
          TextButton(onPressed: () => edit(0), child: const Text('Изм.')),
          act(CupertinoIcons.gear, settingsPage, color: ink),
        ],
      ),
      Center(
        child: GestureDetector(onTap: chooseAvatar, child: myAvatar(102)),
      ),
      gap(),
      Center(child: title(profile, 27)),
      Center(
        child: Text(handle, style: TextStyle(color: soft)),
      ),
      gap(18),
      block([
        item(
          CupertinoIcons.camera,
          'Фото профиля',
          chooseAvatar,
          color: orange,
        ),
        item(CupertinoIcons.person, 'Изменить профиль', () => edit(0)),
        item(
          CupertinoIcons.at,
          'Имя пользователя',
          () => edit(1),
          note: handle,
        ),
        item(CupertinoIcons.chat_bubble, 'О себе', () => edit(2), note: bio),
        item(
          CupertinoIcons.qrcode,
          'Мой QR-код',
          () => route(
            () => screen(
              Column(
                children: [
                  bar('Мой QR-код'),
                  const Spacer(),
                  QrImageView(
                    data: 'pochta:profile:$handle',
                    size: 246,
                    backgroundColor: Colors.white,
                  ),
                  gap(),
                  title(handle, 21),
                  const Spacer(),
                ],
              ),
            ),
          ),
        ),
      ]),
      block([
        item(
          CupertinoIcons.paintbrush,
          'Оформление и чаты',
          appearance,
          note: light ? 'Светлая тема' : 'Тёмная тема',
          color: orange,
        ),
        item(
          CupertinoIcons.phone_fill,
          'Недавние звонки',
          () => switchTab(1),
          color: Colors.green,
        ),
        item(CupertinoIcons.clock, 'Статусы', showStories, color: Colors.blue),
        item(CupertinoIcons.settings, 'Другие настройки', settingsPage),
      ]),
    ],
  );
  Future<void> edit(int field) async {
    final v = await ask(
      ['Имя', 'Имя пользователя', 'О себе'][field],
      [profile, handle, bio][field],
    );
    if (v == null || v.isEmpty) return;
    if (field == 1 && !RegExp(r'^@?[a-zA-Z0-9_]{3,32}$').hasMatch(v)) {
      notice('Используй от 3 до 32 латинских букв, цифр или _');
      return;
    }
    change(() {
      if (field == 0) {
        profile = v;
      } else if (field == 1) {
        handle = '@${v.replaceFirst(RegExp(r'^@+'), '')}';
      } else {
        bio = v;
      }
    });
  }

  void setting(String key) =>
      change(() => settings[key] = !(settings[key] ?? true));
  void settingsPage() => route(
    () => screen(
      Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                bar(),
                heading('Настройки'),
                block([
                  item(CupertinoIcons.person, 'Аккаунт', () => edit(0)),
                  item(
                    CupertinoIcons.lock,
                    'Приватность',
                    () => options('Приватность', ['Превью сообщений']),
                  ),
                  item(
                    CupertinoIcons.bell_fill,
                    'Уведомления',
                    () => options('Уведомления', ['Значки непрочитанных']),
                    color: orange,
                  ),
                  item(
                    CupertinoIcons.folder,
                    'Данные и память',
                    () => route(
                      () => screen(
                        ListView(
                          children: [
                            bar('Локальные данные'),
                            ListTile(title: Text('Диалогов: ${names.length}')),
                            ListTile(
                              title: Text(
                                'Сообщений: ${chats.values.fold<int>(0, (a, b) => a + b.length)}',
                              ),
                            ),
                            const ListTile(
                              title: Text(
                                'Данные хранятся только на этом устройстве.',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    color: Colors.green,
                  ),
                  item(
                    CupertinoIcons.paintbrush,
                    'Оформление',
                    appearance,
                    color: Colors.blue,
                  ),
                  item(
                    CupertinoIcons.globe,
                    'Язык',
                    () => notice('В бета-версии доступен русский язык'),
                    note: 'Русский',
                    color: orange,
                  ),
                  item(
                    CupertinoIcons.smiley,
                    'Стикеры и реакции',
                    () => options('Реакции', ['Двойное касание']),
                    color: orange,
                  ),
                  item(
                    CupertinoIcons.device_phone_portrait,
                    'Устройства',
                    () => notice('Подключено только это устройство'),
                  ),
                ]),
                TextButton(
                  onPressed: () {
                    back();
                    prefs.setBool('betaLogin', false);
                    change(() {
                      page = 0;
                      tab = 0;
                    });
                  },
                  child: const Text('Выйти из демо'),
                ),
                Center(
                  child: Text(
                    'POCHTA 4.0  •  Beta 44',
                    style: TextStyle(color: soft),
                  ),
                ),
              ],
            ),
          ),
          dock(dismiss: true),
        ],
      ),
    ),
  );
  void options(String label, List<String> keys) => route(
    () => screen(
      ListView(
        children: [
          bar(label),
          for (final s in keys)
            SwitchListTile.adaptive(
              title: Text(s),
              value: settings[s] ?? true,
              onChanged: (_) => setting(s),
            ),
        ],
      ),
    ),
  );
  Widget callList() => ListView(
    padding: const EdgeInsets.only(bottom: 90),
    children: [
      filters(
        ['Все', 'Пропущенные'],
        missed ? 1 : 0,
        (i) => change(() => missed = i == 1),
      ),
      if (!missed)
        for (final entry in calls.reversed)
          ListTile(
            leading: names.contains(entry.split(' · ').first)
                ? avatar(names.indexOf(entry.split(' · ').first))
                : const Icon(CupertinoIcons.phone_arrow_up_right),
            title: title(entry.split(' · ').first, 17),
            subtitle: Text('Исходящий · ${entry.split(' · ').last}'),
            trailing: Icon(
              entry.contains('Видео')
                  ? CupertinoIcons.video_camera
                  : CupertinoIcons.phone,
            ),
            onTap: () {
              final i = names.indexOf(entry.split(' · ').first);
              if (i >= 0) call(i, entry.contains('Видео'));
            },
          ),
      for (final (i, label, video) in [
        (2, 'Исходящий · 22:14', true),
        (1, 'Входящий · 20:23', false),
        (0, 'Групповой · 18:40', true),
        (1, 'Пропущенный · 17:29', false),
        (2, 'Исходящий · 15:02', true),
      ])
        if ((missed && label.startsWith('Пропущенный')) ||
            (!missed &&
                !calls.any(
                  (e) =>
                      e.startsWith('${names[i]} · ') &&
                      e.contains(video ? 'Видео' : 'Аудио'),
                )))
          ListTile(
            leading: avatar(i),
            title: title(i == 0 ? 'Братья (группа)' : names[i], 17),
            subtitle: Text(
              label,
              style: TextStyle(
                color: label.startsWith('Пропущенный')
                    ? Colors.redAccent
                    : soft,
              ),
            ),
            trailing: act(
              video ? CupertinoIcons.video_camera : CupertinoIcons.phone,
              () => call(i, video),
              color: Colors.white,
            ),
            onTap: () => call(i, video),
          ),
    ],
  );
  void call(int i, bool video) {
    change(
      () => calls.add('${names[i]} · ${video ? "Видео" : "Аудио"} · ${now()}'),
    );
    route(() => CallView(names[i], video, i));
  }

  Widget statusList() => ListView(
    padding: const EdgeInsets.only(bottom: 90),
    children: [
      ListTile(
        leading: const CircleAvatar(
          radius: 29,
          backgroundColor: Color(0xff2c1b12),
          child: Icon(Icons.add, color: orange, size: 32),
        ),
        title: title('Мой статус', 17),
        subtitle: const Text('Добавить'),
        onTap: () async {
          final s = await ask('Новый статус');
          if (s != null && s.isNotEmpty) change(() => statuses.add(s));
        },
      ),
      gap(),
      SizedBox(
        height: 106,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            for (final i in [2, 1, 0, 4])
              GestureDetector(
                onTap: () => story(names[i], previews[i]),
                child: SizedBox(
                  width: (MediaQuery.sizeOf(context).width - 8) / 4,
                  child: Column(
                    children: [
                      CircleAvatar(
                        backgroundColor: orange,
                        radius: 35,
                        child: CircleAvatar(
                          radius: 32,
                          backgroundColor: dark,
                          child: avatar(i, radius: 29),
                        ),
                      ),
                      gap(6),
                      Text(names[i], maxLines: 1),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      for (final s in statuses.reversed)
        ListTile(
          leading: face(9),
          title: Text(s),
          onTap: () => story(profile, s),
          trailing: act(
            Icons.delete_outline,
            () => change(() => statuses.remove(s)),
          ),
        ),
      GestureDetector(
        onTap: () => story(names[2], previews[2]),
        child: block([
          ListTile(
            leading: face(2, 41),
            title: Text(names[2]),
            subtitle: const Text('2 часа назад'),
            trailing: const Icon(Icons.more_horiz),
          ),
          AspectRatio(
            aspectRatio: 2.1,
            child: CustomPaint(
              painter: const Light(true),
              child: const Align(
                alignment: Alignment(.9, .85),
                child: Text('0:15'),
              ),
            ),
          ),
        ]),
      ),
    ],
  );
  void story(String name, String text) => route(() => StoryView(name, text));
}

class StoryView extends StatefulWidget {
  final String name, text;
  const StoryView(this.name, this.text, {super.key});
  @override
  State<StoryView> createState() => _StoryView();
}

class _StoryView extends State<StoryView> with SingleTickerProviderStateMixin {
  late final anim =
      AnimationController(vsync: this, duration: const Duration(seconds: 15))
        ..forward()
        ..addStatusListener((s) {
          if (s == AnimationStatus.completed && mounted)
            Navigator.maybePop(context);
        });
  @override
  void dispose() {
    anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => screen(
    GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragEnd: (d) {
        if ((d.primaryVelocity ?? 0) > 120) Navigator.maybePop(context);
      },
      onLongPressStart: (_) => anim.stop(),
      onLongPressEnd: (_) => anim.forward(),
      child: CustomPaint(
        painter: light ? null : Light(false),
        child: Column(
          children: [
            AnimatedBuilder(
              animation: anim,
              builder: (_, child) => LinearProgressIndicator(value: anim.value),
            ),
            ListTile(title: Text(widget.name), trailing: const CloseButton()),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Text(
                    widget.text,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 26),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class CallView extends StatefulWidget {
  final String name;
  final bool video;
  final int id;
  const CallView(this.name, this.video, this.id, {super.key});
  @override
  State<CallView> createState() => _CallView();
}

class _CallView extends State<CallView> {
  bool mute = false, speaker = false, camera = true;
  int seconds = 0;
  Timer? timer;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() => seconds++),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final video = widget.video;
    Widget control(IconData icon, VoidCallback f, [Color? color]) =>
        CircleAvatar(
          backgroundColor: color ?? Colors.white12,
          radius: 29,
          child: act(icon, f, color: Colors.white),
        );
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(decoration: baseLight),
          if (video && camera)
            Align(
              alignment: const Alignment(0, -.5),
              child: FractionallySizedBox(
                heightFactor: .80,
                widthFactor: 1,
                child: ShaderMask(
                  shaderCallback: (r) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.white,
                      Colors.white,
                      Colors.transparent,
                    ],
                    stops: [0, .17, .72, 1],
                  ).createShader(r),
                  blendMode: BlendMode.dstIn,
                  child: FittedBox(
                    fit: BoxFit.cover,
                    clipBehavior: Clip.hardEdge,
                    child: portrait(widget.id, 480),
                  ),
                ),
              ),
            ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black38, Colors.transparent, Colors.black],
                stops: [0, .45, 1],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Row(
                  children: [
                    act(
                      CupertinoIcons.chevron_down,
                      () => Navigator.pop(context),
                      color: Colors.white,
                    ),
                    const Spacer(),
                    Text(
                      'Демо',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                    gap(),
                  ],
                ),
                if (video)
                  Align(
                    alignment: const Alignment(.85, 0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: SizedBox(
                        width: 92,
                        height: 124,
                        child: FittedBox(
                          fit: BoxFit.cover,
                          clipBehavior: Clip.hardEdge,
                          child: portrait(9, 120),
                        ),
                      ),
                    ),
                  ),
                const Spacer(),
                if (!video || !camera)
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 780),
                    builder: (_, v, child) =>
                        Transform.scale(scale: .8 + .2 * v, child: child),
                    child: CustomPaint(
                      painter: Rings(),
                      child: SizedBox.square(
                        dimension: 270,
                        child: Center(child: logo(94)),
                      ),
                    ),
                  ),
                gap(16),
                title(widget.name, 28),
                gap(5),
                Text(
                  '${video ? "Видеозвонок" : "Аудиозвонок"} · ${(seconds ~/ 60).toString().padLeft(2, "0")}:${(seconds % 60).toString().padLeft(2, "0")}',
                ),
                if (!video) const Spacer(),
                gap(video ? 58 : 36),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    control(
                      video
                          ? (camera ? Icons.videocam : Icons.videocam_off)
                          : (speaker ? Icons.volume_up : Icons.volume_down),
                      () => setState(() {
                        if (video) {
                          camera = !camera;
                        } else {
                          speaker = !speaker;
                        }
                      }),
                    ),
                    control(
                      mute ? Icons.mic_off : Icons.mic,
                      () => setState(() => mute = !mute),
                    ),
                    control(
                      Icons.more_horiz,
                      () => showDialog<void>(
                        context: context,
                        builder: (_) => const AlertDialog(
                          content: Text(
                            'Демонстрация интерфейса. Камера и микрофон звонка отключены.',
                          ),
                        ),
                      ),
                    ),
                    control(
                      Icons.call_end,
                      () => Navigator.pop(context),
                      Colors.red,
                    ),
                  ],
                ),
                gap(video ? 58 : 36),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
