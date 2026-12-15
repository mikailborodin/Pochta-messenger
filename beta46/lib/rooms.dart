part of 'main.dart';

String summary(String m) => m.startsWith('voice:')
    ? 'Голосовое сообщение'
    : m.startsWith('photo:')
    ? 'Фотография'
    : m;

extension Rooms on _Home {
  static const sampleMembers = [
    'Магомед',
    'Камиль',
    'Артур',
    'Тимур',
    'Даниял',
    'Али',
    'Ислам',
    'Адам',
    'Мурад',
    'Расул',
  ];
  List<String> memberIds(int i) =>
      prefs.getStringList('group$i') ??
      (i == 0 ? ['1', '2', ...sampleMembers] : <String>[]);

  void open(int i) {
    change(() {
      removed.remove(i);
      marked.remove(i);
      read.add(i);
    });
    if (kinds[i] == 3) {
      channel(i);
      return;
    }
    route(() => Room(this, i)).then((_) {
      if (mounted) change(() {});
    });
  }

  void details(int i) => route(
    () => screen(
      ListView(
        children: [
          bar(),
          medallion(
            kinds[i] == 2
                ? CupertinoIcons.group_solid
                : CupertinoIcons.person_solid,
          ),
          gap(),
          Center(child: title(names[i], 26)),
          Center(
            child: Text(
              kinds[i] == 2
                  ? 'Участники: ${memberIds(i).length}'
                  : 'Локальный контакт',
              style: TextStyle(color: soft),
            ),
          ),
          gap(22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              tool(CupertinoIcons.phone, 'Звонок', () => call(i, false)),
              tool(CupertinoIcons.video_camera, 'Видео', () => call(i, true)),
              tool(CupertinoIcons.search, 'Поиск', () => find(i)),
              tool(CupertinoIcons.ellipsis, 'Ещё', () => chatMenu(i)),
            ],
          ),
          gap(18),
          block([
            item(
              CupertinoIcons.folder,
              'Медиа, файлы и ссылки',
              () => find(i, media: true),
            ),
            item(
              CupertinoIcons.bell,
              'Уведомления',
              () => toggle(muted, i),
              note: muted.contains(i) ? 'Выкл.' : 'Вкл.',
            ),
            item(CupertinoIcons.paintbrush, 'Оформление', appearance),
          ]),
          if (kinds[i] == 2)
            block([
              item(CupertinoIcons.person_2, 'Участники', () => members(i)),
              item(
                CupertinoIcons.plus,
                'Добавить участников',
                () => members(i, add: true),
              ),
            ]),
        ],
      ),
    ),
  );
  void members(int i, {bool add = false}) {
    final key = 'group$i';
    route(() {
      final ids = memberIds(i);
      return screen(
        Column(
          children: [
            bar(add ? 'Добавить участников' : 'Участники'),
            Expanded(
              child: ListView(
                children: [
                  if (i == 0)
                    for (final member in sampleMembers)
                      if (add || ids.contains(member))
                        ListTile(
                          leading: member == 'Магомед'
                              ? face(0)
                              : CircleAvatar(
                                  radius: 26,
                                  backgroundColor: const Color(0xff233044),
                                  child: Text(member[0]),
                                ),
                          title: Text(member),
                          trailing: ids.contains(member)
                              ? const Icon(Icons.check, color: orange)
                              : null,
                          onTap: () async {
                            if (!add) {
                              open(contact(member));
                              return;
                            }
                            if (!ids.remove(member)) ids.add(member);
                            await prefs.setStringList(key, ids);
                            change(() {});
                          },
                        ),
                  for (int k = 0; k < names.length; k++)
                    if (kinds[k] == 1 &&
                        (i != 0 || !sampleMembers.contains(names[k])) &&
                        (add || ids.contains('$k')))
                      ListTile(
                        leading: avatar(k),
                        title: Text(names[k]),
                        trailing: ids.contains('$k')
                            ? const Icon(Icons.check, color: orange)
                            : null,
                        onTap: () async {
                          if (!add) {
                            open(k);
                            return;
                          }
                          if (!ids.remove('$k')) ids.add('$k');
                          await prefs.setStringList(key, ids);
                          change(() {});
                        },
                      ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Future<void> find(int i, {bool media = false}) async {
    final key = media ? '' : await ask('Поиск в переписке');
    if (key == null || !mounted) return;
    final results =
        [
              if (settings['cleared$i'] != true) previews[i],
              ...chats['$i'] ?? <String>[],
            ]
            .where(
              (s) => media
                  ? (s.startsWith('photo:') ||
                        s.startsWith('voice:') ||
                        s.contains('https://'))
                  : summary(s).toLowerCase().contains(key.toLowerCase()),
            )
            .toList();
    route(
      () => screen(
        ListView(
          children: [
            bar('Найдено: ${results.length}'),
            for (final s in results)
              Padding(padding: const EdgeInsets.all(14), child: content(s)),
          ],
        ),
      ),
    );
  }

  void channel(int i) => route(
    () => screen(
      ListView(
        children: [
          bar(),
          medallion(Icons.campaign_rounded),
          gap(),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(child: title(i == 3 ? 'Новости POCHTA' : names[i], 24)),
              if (i == 3) const Icon(Icons.verified, color: orange, size: 20),
            ],
          ),
          Center(child: Text(i == 3 ? '256 421 подписчик' : 'Локальный канал')),
          gap(22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              tool(
                muted.contains(i)
                    ? CupertinoIcons.bell_slash
                    : CupertinoIcons.bell,
                'Уведомления',
                () => toggle(muted, i),
              ),
              tool(CupertinoIcons.search, 'Поиск', () => find(i)),
              tool(CupertinoIcons.share, 'Скопировать', () => copy(names[i])),
            ],
          ),
          gap(16),
          for (final text in [
            if (settings["cleared$i"] != true) previews[i],
            ...chats['$i'] ?? <String>[],
          ].reversed)
            block([
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 2.6,
                  child: CustomPaint(painter: Light(true)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    i == 3 && text == previews[i]
                        ? 'Обновление POCHTA 4.0\nуже доступно в тестовой версии!'
                        : text,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Wrap(
                spacing: 5,
                children: [
                  for (final r in ['❤️', '🔥', '👍'])
                    ActionChip(
                      shape: const StadiumBorder(),
                      side: BorderSide.none,
                      backgroundColor: const Color(0xff1b2029),
                      visualDensity: VisualDensity.compact,
                      label: Text(
                        '$r ${(i == 3 && text == previews[3] ? {'❤️': 1200, '🔥': 483, '👍': 276}[r]! : 0) + ((settings['$i$text$r'] ?? false) ? 1 : 0)}',
                      ),
                      onPressed: () => change(
                        () => settings['$i$text$r'] =
                            !(settings['$i$text$r'] ?? false),
                      ),
                    ),
                ],
              ),
              if (i == 3 && text == previews[3])
                Padding(
                  padding: const EdgeInsets.only(right: 14, bottom: 11),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Icon(CupertinoIcons.eye, size: 15, color: soft),
                      Text(
                        '  86,4K   14:20',
                        style: TextStyle(color: soft, fontSize: 12),
                      ),
                    ],
                  ),
                ),
            ]),
          if (i != 3)
            TextButton(
              onPressed: () async {
                final s = await ask('Новая публикация');
                if (s != null && s.isNotEmpty)
                  change(() {
                    bump(i);
                    (chats['$i'] ??= []).add(s);
                    prefs.setString('time$i', now());
                  });
              },
              child: const Text('Опубликовать'),
            ),
        ],
      ),
    ),
  );
  void copy(String s) {
    Clipboard.setData(ClipboardData(text: s));
    notice('Скопировано');
  }
}

Widget tool(IconData icon, String label, VoidCallback f) => GestureDetector(
  onTap: f,
  child: Column(
    children: [
      glass(
        SizedBox.square(dimension: 52, child: Icon(icon, color: ink, size: 25)),
        radius: 26,
      ),
      gap(6),
      Text(label, style: const TextStyle(fontSize: 12)),
    ],
  ),
);
Widget content(String s, {bool mine = false, double size = 17}) {
  if (RegExp(r'^photo:\d+\.jpg$').hasMatch(s))
    return FutureBuilder<Directory>(
      future: getApplicationDocumentsDirectory(),
      builder: (_, v) => v.hasData
          ? Image.file(
              File('${v.data!.path}/${s.substring(6)}'),
              width: 214,
              errorBuilder: (_, __, ___) => const Text('Фото недоступно'),
            )
          : gap(),
    );
  if (RegExp(r'^voice:\d+\.m4a$').hasMatch(s)) return Player(s.substring(6));
  return Text(
    s,
    style: TextStyle(fontSize: size, color: mine ? Colors.white : ink),
  );
}

class Player extends StatefulWidget {
  final String file;
  const Player(this.file, {super.key});
  @override
  State<Player> createState() => _Player();
}

class _Player extends State<Player> {
  AudioPlayer? player;
  bool playing = false;
  @override
  void dispose() {
    player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      act(
        playing ? CupertinoIcons.pause_fill : CupertinoIcons.play_fill,
        () async {
          try {
            final a = player ??= AudioPlayer();
            if (playing) {
              await a.pause();
            } else {
              if (a.audioSource == null) {
                if (widget.file == 'sample') {
                  await a.setAsset('assets/demo.wav');
                } else {
                  await a.setFilePath(
                    '${(await getApplicationDocumentsDirectory()).path}/${widget.file}',
                  );
                }
              }
              if (a.processingState == ProcessingState.completed)
                await a.seek(Duration.zero);
              if (mounted) setState(() => playing = true);
              await a.play();
            }
          } catch (_) {
            if (context.mounted)
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Аудио недоступно')));
          }
          if (mounted) setState(() => playing = false);
        },
        color: widget.file == "sample" ? ink : Colors.white,
      ),
      Flexible(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int k = 0; k < 22; k++)
              Container(
                width: 2,
                height: (5 + (k * 7) % 19).toDouble(),
                margin: const EdgeInsets.only(right: 2),
                color: playing
                    ? Colors.amber
                    : widget.file == "sample"
                    ? ink
                    : Colors.white,
              ),
            if (widget.file == 'sample')
              const Text('  0:12', style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
    ],
  );
}

class Room extends StatefulWidget {
  final _Home h;
  final int id;
  const Room(this.h, this.id, {super.key});
  @override
  State<Room> createState() => _Room();
}

class _Room extends State<Room> {
  final session = VoiceSession();
  final field = TextEditingController();
  final scroll = ScrollController();
  _Home get h => widget.h;
  int get i => widget.id;
  List<String> get msgs => h.chats['$i'] ??= [];
  String? reply;
  bool recording = false, busy = false;
  AudioRecorder? recorder;
  late String draftKey;
  String lastDraft = '';
  @override
  void initState() {
    super.initState();
    draftKey = 'draft-$i';
    lastDraft = prefs.getString(draftKey) ?? '';
    field.value = TextEditingValue(
      text: lastDraft,
      selection: TextSelection.collapsed(offset: lastDraft.length),
    );
    field.addListener(storeDraft);
  }

  void storeDraft() {
    if (lastDraft == field.text) return;
    lastDraft = field.text;
    if (lastDraft.isEmpty) {
      prefs.remove(draftKey);
    } else {
      prefs.setString(draftKey, lastDraft);
    }
  }

  @override
  void dispose() {
    session.dispose();
    recorder?.dispose();
    scroll.dispose();
    field.dispose();
    super.dispose();
  }

  void send([String? attachment]) {
    final text = attachment ?? field.text.trim();
    if (text.isEmpty || !mounted) return;
    if (attachment == null) field.clear();
    h.change(() {
      h.bump(i);
      prefs.setString('sent-$i-${msgs.length}', now());
      msgs.add(
        reply == null || attachment != null
            ? text
            : '↪ ${reply!.replaceAll("\n", " ")}\n$text',
      );
      prefs.setString('time$i', now());
    });
    setState(() => reply = null);
    if (scroll.hasClients)
      scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
  }

  Future<void> photo() async {
    if (kIsWeb) {
      h.notice('Фото доступны в версии iOS');
      return;
    }
    try {
      final f = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
        requestFullMetadata: false,
      );
      if (f == null || !mounted) return;
      final name = '${DateTime.now().microsecondsSinceEpoch}.jpg';
      await f.saveTo(
        '${(await getApplicationDocumentsDirectory()).path}/$name',
      );
      send('photo:$name');
    } catch (_) {
      if (mounted) h.notice('Не удалось открыть фото');
    }
  }

  Future<void> voice() async {
    if (kIsWeb) {
      h.notice('Диктофон доступен в версии iOS');
      return;
    }
    if (busy) return;
    busy = true;
    try {
      final r = recorder ??= AudioRecorder();
      if (recording) {
        final file = await r.stop();
        if (file != null) send('voice:${file.split('/').last}');
        if (mounted) setState(() => recording = false);
      } else if (await r.hasPermission() && mounted) {
        final dir = await getApplicationDocumentsDirectory();
        if (!mounted) return;
        await r.start(
          const RecordConfig(),
          path: '${dir.path}/${DateTime.now().microsecondsSinceEpoch}.m4a',
        );
        if (mounted) setState(() => recording = true);
      } else if (mounted) {
        h.notice('Разрешите доступ к микрофону');
      }
    } catch (_) {
      if (mounted) {
        setState(() => recording = false);
        h.notice('Не удалось записать звук');
      }
    } finally {
      busy = false;
    }
  }

  void options(String m, int index) => showCupertinoModalPopup<void>(
    context: context,
    builder: (_) => CupertinoActionSheet(
      actions: [
        if (h.kinds[i] != 0)
          CupertinoActionSheetAction(
            onPressed: () {
              h.back();
              h.saveCopy(m);
            },
            child: const Text('В Избранное'),
          ),
        CupertinoActionSheetAction(
          onPressed: () {
            h.back();
            setState(() => reply = summary(m));
          },
          child: const Text('Ответить'),
        ),
        CupertinoActionSheetAction(
          onPressed: () {
            h.back();
            h.copy(summary(m));
          },
          child: const Text('Скопировать'),
        ),
        if (index >= 0)
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () {
              h.back();
              h.change(() {
                for (int j = index; j < msgs.length - 1; j++) {
                  final next = prefs.getString('sent-$i-${j + 1}');
                  if (next == null) {
                    prefs.remove('sent-$i-$j');
                  } else {
                    prefs.setString('sent-$i-$j', next);
                  }
                  h.settings['heart$i$j'] =
                      h.settings['heart$i${j + 1}'] ?? false;
                }
                prefs.remove('sent-$i-${msgs.length - 1}');
                h.settings.remove('heart$i${msgs.length - 1}');
                msgs.removeAt(index);
                final last = prefs.getString('sent-$i-${msgs.length - 1}');
                if (last == null) {
                  prefs.remove('time$i');
                } else {
                  prefs.setString('time$i', last);
                }
              });
            },
            child: const Text('Удалить у меня'),
          ),
      ],
      cancelButton: CupertinoActionSheetAction(
        onPressed: h.back,
        child: const Text('Отмена'),
      ),
    ),
  );
  Widget bubble(String s, bool mine, String time, int idx) => Dismissible(
    key: ValueKey('$idx$s'),
    direction: DismissDirection.endToStart,
    confirmDismiss: (_) async {
      HapticFeedback.lightImpact();
      setState(() => reply = summary(s));
      return false;
    },
    background: h.slide(CupertinoIcons.reply, Alignment.centerRight),
    child: GestureDetector(
      onLongPress: () => options(s, idx),
      onDoubleTap: !(h.settings['Двойное касание'] ?? true)
          ? null
          : () => h.change(
              () => h.settings['heart$i$idx'] =
                  !(h.settings['heart$i$idx'] ?? false),
            ),
      child: Align(
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 3),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: .92, end: 1),
            duration: (h.settings['Анимации интерфейса'] ?? true)
                ? const Duration(milliseconds: 210)
                : Duration.zero,
            builder: (_, v, child) => Transform.scale(
              scale: v,
              alignment: Alignment.bottomRight,
              child: child,
            ),
            child: bubbleSkin(
              s,
              mine,
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * .83,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 9,
                  ),
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.end,
                    spacing: 8,
                    children: [
                      bodyOf(s, mine, idx),
                      if (h.settings['heart$i$idx'] == true) const Text('❤️'),
                      Text(
                        time,
                        style: TextStyle(
                          fontSize: 10,
                          color: mine ? Colors.white : soft,
                        ),
                      ),
                      if (mine)
                        const Icon(
                          Icons.done_all,
                          size: 14,
                          color: Colors.white,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) {
    final sample = i >= 5 || h.kinds[i] == 0 || h.settings["cleared$i"] == true
        ? <Widget>[]
        : i == 2
        ? [
            bubble('Я скучаю по тебе', false, '21:40', -1),
            bubble('Я тоже ❤️', true, '21:42', -2),
            bubble('Демо-мелодия', false, '21:43', -3),
            bubble('Обязательно ❤️', true, '21:46', -4),
          ]
        : [bubble(h.previews[i], false, '18:24', -1)];
    return screen(
      Column(
        children: [
          roomTop(),
          playerStrip(),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (h.settings['Обои чата'] ?? true)
                  Opacity(
                    opacity: light ? .38 : .62,
                    child: CustomPaint(painter: Pattern()),
                  ),
                if ((h.kinds[i] == 0 ||
                        i >= 5 ||
                        h.settings['cleared$i'] == true) &&
                    msgs.isEmpty)
                  Center(
                    child: glass(
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          h.kinds[i] != 0
                              ? 'Начните переписку\nНапишите первое сообщение.'
                              : 'Ваше личное хранилище\nЗдесь можно сохранять сообщения и файлы.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                LayoutBuilder(
                  builder: (_, c) => SingleChildScrollView(
                    reverse: true,
                    controller: scroll,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: c.maxHeight),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ...sample,
                            for (int j = 0; j < msgs.length; j++)
                              bubble(
                                msgs[j],
                                true,
                                prefs.getString('sent-$i-$j') ??
                                    (j == msgs.length - 1
                                        ? prefs.getString('time$i') ?? ''
                                        : ''),
                                j,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (reply != null)
            ListTile(
              leading: const Icon(CupertinoIcons.reply),
              title: Text(reply!, maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: act(Icons.close, () => setState(() => reply = null)),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 7, 10, 7),
            child: Row(
              children: [
                act(CupertinoIcons.paperclip, photo, color: ink),
                Expanded(
                  child: glass(
                    TextField(
                      controller: field,
                      readOnly: recording,
                      minLines: 1,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: recording ? 'Идёт запись…' : 'Сообщение...',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        suffixIcon: act(
                          CupertinoIcons.smiley,
                          emoji,
                          color: ink,
                        ),
                      ),
                    ),
                  ),
                ),
                gap(7),
                ValueListenableBuilder(
                  valueListenable: field,
                  builder: (_, v, child) => CircleAvatar(
                    backgroundColor: recording
                        ? Colors.red
                        : v.text.trim().isEmpty
                        ? panel
                        : orange,
                    radius: 22,
                    child: act(
                      recording
                          ? Icons.stop
                          : v.text.trim().isEmpty
                          ? CupertinoIcons.mic
                          : CupertinoIcons.arrow_up,
                      recording || v.text.trim().isEmpty ? voice : () => send(),
                      color: !recording && v.text.trim().isEmpty
                          ? ink
                          : Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
