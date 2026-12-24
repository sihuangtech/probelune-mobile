import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models.dart';
import '../localization.dart';
import '../screens/monitor.dart';
import '../screens/incident.dart';
import 'status_badge.dart';
import 'availability_history.dart';
import 'tide_panel.dart';
import '../screens/management.dart';
import '../services/api.dart';
import '../check_catalog.dart';
import '../theme.dart';

/// 首页列表展示与连接、轮询生命周期独立，避免页面状态互相耦合。
class HomeFeed extends StatefulWidget {
  const HomeFeed({
    super.key,
    required this.data,
    required this.incidents,
    required this.instance,
    required this.offline,
    required this.tab,
  });
  final Json data;
  final List<Json> incidents;
  final Instance instance;
  final bool offline;
  final int tab;
  @override
  State<HomeFeed> createState() => _HomeFeedState();
}

class _HomeFeedState extends State<HomeFeed> {
  String search = '',
      selectedType = '',
      selectedStatus = '',
      incidentFilter = 'active';
  final storage = const FlutterSecureStorage();
  String get typeKey => 'monitor-type:${widget.instance.url}';
  @override
  void initState() {
    super.initState();
    storage
        .read(key: typeKey)
        .then((v) {
          if (mounted && types.contains(v)) setState(() => selectedType = v!);
        })
        .catchError((Object _) {});
  }

  void chooseType(String type) {
    setState(() => selectedType = type);
    storage.write(key: typeKey, value: type).catchError((Object _) {});
  }

  Future<void> manage(Json? monitor, String action) async {
    try {
      if (action == 'edit' || action == 'copy' || action == 'add') {
        await editMonitor(
          context,
          widget.instance,
          monitor: monitor,
          copy: action == 'copy',
          type: selectedType.isEmpty ? 'http' : selectedType,
        );
      } else if (monitor != null) {
        if (action == 'archive') {
          final yes = await showDialog<bool>(
            context: context,
            builder: (c) => AlertDialog(
              title: Text(message(c, 'mArchiveMonitorab80')),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(c, false),
                  child: Text(message(c, 'mCancel5f4d')),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(c, true),
                  child: Text(message(c, 'mConfirm5ef9')),
                ),
              ],
            ),
          );
          if (yes != true) return;
        }
        await Api(widget.instance.url, widget.instance.token).request(
          '/monitors/${monitor['id']}',
          method: 'PUT',
          body: {
            ...monitor,
            if (action == 'pause') 'enabled': monitor['enabled'] != true,
            if (action == 'archive') 'archived': monitor['archived'] != true,
          },
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  static const types = ['', 'tcp', 'udp', 'ping', 'http', 'dns'];
  String typeLabel(String type) => switch (type) {
    '' => message(context, 'mAllTypes9c1a'),
    'ping' => 'ICMP',
    'http' => 'HTTP / HTTPS',
    _ => type.toUpperCase(),
  };
  String latency(Json monitor) {
    final states = objects(monitor['states'])
      ..sort(
        (a, b) => ((b['last_at'] as num?) ?? 0).compareTo(
          (a['last_at'] as num?) ?? 0,
        ),
      );
    if (states.isEmpty) return '—';
    final result = object(states.first['result']);
    final stats = object(result['data']);
    final isPing = object(monitor['check'])['type'] == 'ping';
    final value = isPing ? stats['avg_ms'] : result['latency_ms'];
    final valid = isPing
        ? (stats['received'] as num? ?? 0) > 0
        : result['status'] == 'success';
    return valid && value is num ? '${decimal(value)} ms' : '—';
  }

  Json get data => widget.data;
  List<Json> get incidents => widget.incidents;
  bool get offline => widget.offline;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: switch (widget.tab) {
      1 => incidentCards(widget.instance),
      2 => nodeCards(),
      4 => overviewCards(),
      _ => monitorCards(widget.instance),
    },
  );
  TextStyle? get muted => Theme.of(context).textTheme.bodySmall;
  int get now =>
      (data['time'] as num?)?.toInt() ??
      DateTime.now().millisecondsSinceEpoch ~/ 1000;
  List<Json> get probeNodes =>
      objects(data['nodes'])
          .where((n) => n['role'] != 'panel' && n['revoked'] != true)
          .toList();
  bool isOnline(Json node) =>
      node['enabled'] == true && now - (node['last_seen'] as num? ?? 0) <= 60;

  void open(Json monitor) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => MonitorScreen(
        instance: widget.instance,
        monitor: monitor,
        offline: offline,
      ),
    ),
  );

  Widget heading(String key, [Widget? action]) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        Expanded(
          child: Text(
            message(context, key),
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        ?action,
      ],
    ),
  );

  /// 同类条目合并到一张卡片，用分隔线代替重复的卡片边界。
  Widget listCard(String title, List<Widget> rows) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            message(context, title),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          for (final (index, row) in rows.indexed) ...[
            if (index > 0) const Divider(),
            row,
          ],
        ],
      ),
    ),
  );

  Widget monitorRow(Json m) {
    final colors = ProbeColors.of(context);
    return InkWell(
      onTap: () => open(m),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m['name'] as String,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // 每个圆点对应一个执行位置，可直接看出是局部还是全部异常。
                  ExcludeSemantics(
                    child: Row(
                      children: [
                        for (final state in objects(m['states']).take(8))
                          Container(
                            width: 9,
                            height: 9,
                            margin: const EdgeInsets.only(right: 5),
                            decoration: BoxDecoration(
                              color: colors.status(state['status'] as String?),
                              shape: BoxShape.circle,
                            ),
                          ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            '${typeLabel(object(m['check'])['type'] as String? ?? '')}  ${latency(m)}',
                            style: muted,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            StatusBadge(
              m['maintenance'] == true ? 'maintenance' : m['status'] as String,
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> monitorCards(Instance instance) {
    final list = objects(data['monitors'])
        .where(
          (m) =>
              (selectedStatus.isEmpty || m['status'] == selectedStatus) &&
              (selectedType.isEmpty ||
                  object(m['check'])['type'] == selectedType) &&
              '${m['name']} ${m['group']} ${object(m['check'])['target']}'
                  .toLowerCase()
                  .contains(search.toLowerCase()),
        )
        .toList();
    return [
      heading(
        'mMonitorManagement436b',
        widget.instance.canEdit && !offline
            ? IconButton.filledTonal(
                onPressed: () => manage(null, 'add'),
                icon: const Icon(Icons.add),
                tooltip: message(context, 'mAddMonitorfdde'),
              )
            : null,
      ),
      Row(
        children: [
          Expanded(
            child: TextField(
              onChanged: (v) => setState(() => search = v),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: message(context, 'mSearchMonitors43db'),
              ),
            ),
          ),
          const SizedBox(width: 8),
          MenuAnchor(
            menuChildren: [
              for (final status in [
                '',
                'healthy',
                'down',
                'partial',
                'unknown',
                'pending',
                'paused',
                'archived',
              ])
                MenuItemButton(
                  onPressed: () => setState(() => selectedStatus = status),
                  child: Text(
                    status.isEmpty
                        ? message(context, 'mAllStatuses241b')
                        : statusText(context, status),
                  ),
                ),
            ],
            builder: (context, menu, _) => IconButton.outlined(
              isSelected: selectedStatus.isNotEmpty,
              onPressed: () => menu.isOpen ? menu.close() : menu.open(),
              icon: const Icon(Icons.filter_list),
              tooltip: message(context, 'mStatus7082'),
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final type in types)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(
                    '${typeLabel(type)} ${objects(data['monitors']).where((m) => type.isEmpty || object(m['check'])['type'] == type).length}',
                  ),
                  selected: selectedType == type,
                  onSelected: (_) => chooseType(type),
                ),
              ),
          ],
        ),
      ),
      if (selectedStatus.isNotEmpty)
        Align(
          alignment: Alignment.centerLeft,
          child: InputChip(
            label: Text(statusText(context, selectedStatus)),
            onDeleted: () => setState(() => selectedStatus = ''),
          ),
        ),
      if (checkIntroductions.containsKey(selectedType))
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            message(context, checkIntroductions[selectedType]!),
            style: muted,
          ),
        ),
      const SizedBox(height: 12),
      if (list.isEmpty) empty(),
      ...list.map(
        (m) => Card(
          key: ValueKey('${instance.url}:${m['id']}'),
          child: ListTile(
            contentPadding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
            title: Text(
              m['name'] as String,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${typeLabel(object(m['check'])['type'] as String? ?? '')}, ${endpoint(object(m['check']))}',
                  style: muted,
                ),
                AvailabilityHistory(
                  key: ValueKey('${instance.url}:${instance.id}:${m['id']}'),
                  instance: instance,
                  monitorId: m['id'] as String,
                  compact: true,
                  offline: offline,
                ),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusBadge(
                      m['maintenance'] == true
                          ? 'maintenance'
                          : m['status'] as String,
                    ),
                    Text('${message(context, 'mLatency267d')} ${latency(m)}'),
                  ],
                ),
                if (m['coverage_complete'] != true)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      message(context, 'mIncompleteCoverage77f2'),
                      style: muted,
                    ),
                  ),
              ],
            ),
            trailing: widget.instance.canEdit && !offline
                ? PopupMenuButton<String>(
                    onSelected: (action) => manage(m, action),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text(message(context, 'mEditcf6b')),
                      ),
                      PopupMenuItem(
                        value: 'copy',
                        child: Text(message(context, 'mCopy362a')),
                      ),
                      PopupMenuItem(
                        value: 'pause',
                        child: Text(
                          m['enabled'] == true
                              ? message(context, 'mPause81c2')
                              : message(context, 'mResume7049'),
                        ),
                      ),
                      PopupMenuItem(
                        value: 'archive',
                        child: Text(
                          m['archived'] == true
                              ? message(context, 'mRestore9a8d')
                              : message(context, 'mArchive51a5'),
                        ),
                      ),
                    ],
                  )
                : const Icon(Icons.chevron_right),
            onTap: () => open(m),
          ),
        ),
      ),
    ];
  }

  List<Widget> overviewCards() {
    final nodes = probeNodes;
    final monitors = objects(data['monitors'])
        .where((m) => m['archived'] != true)
        .toList();
    final assigned = <String>{};
    final live = monitors.where((m) => m['enabled'] == true).toList();
    final servers = <Widget>[];
    for (final node in nodes) {
      final checks = nodes.where((n) => n['name'] == node['name']).length == 1
          ? monitors.where((m) => m['name'] == node['name']).toList()
          : <Json>[];
      checks.sort(
        (a, b) => types
            .indexOf(object(a['check'])['type'] as String)
            .compareTo(types.indexOf(object(b['check'])['type'] as String)),
      );
      assigned.addAll(checks.map((m) => m['id'] as String));
      final active = checks.where((m) => m['enabled'] == true).toList();
      final status = active.isEmpty
          ? 'unknown'
          : active.every((m) => m['status'] == 'down')
          ? 'down'
          : active.any((m) => ['down', 'partial'].contains(m['status']))
          ? 'partial'
          : active.every(
              (m) => m['status'] == 'healthy' && m['coverage_complete'] == true,
            )
          ? 'healthy'
          : 'unknown';
      servers.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          node['name'] as String,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${message(context, 'mNodeHeartbeatf1f6')} ${timeText(node['last_seen'])}',
                          style: muted,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (checks.isNotEmpty) StatusBadge(status),
                ],
              ),
              if (checks.isEmpty)
                Text(message(context, 'mNoChecksa1b1'), style: muted),
              for (final m in checks)
                InkWell(
                  onTap: () => open(m),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            typeLabel(object(m['check'])['type'] as String),
                          ),
                        ),
                        StatusBadge(m['status'] as String),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }
    final remaining = monitors
        .where((m) => !assigned.contains(m['id']))
        .toList();
    return [
      TidePanel(
        failing: live
            .where((m) => ['down', 'partial'].contains(m['status']))
            .toList(),
        healthy: live.where((m) => m['status'] == 'healthy').length,
        total: live.length,
        onlineNodes: nodes.where(isOnline).length,
        nodes: nodes.length,
        onOpen: open,
      ),
      const SizedBox(height: 16),
      if (remaining.isNotEmpty)
        listCard('mPanelAndOtherTargetsf637', [
          for (final m in remaining) monitorRow(m),
        ]),
      if (servers.isNotEmpty) listCard('mServerHealth41b9', servers),
    ];
  }

  List<Widget> incidentCards(Instance instance) => [
    heading('mIncidentTimeline284d'),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final kind in ['active', 'recovered', 'all'])
          ChoiceChip(
            label: Text(statusText(context, kind)),
            selected: incidentFilter == kind,
            onSelected: (_) => setState(() => incidentFilter = kind),
          ),
      ],
    ),
    const SizedBox(height: 12),
    if (incidents.isEmpty) empty(),
    ...incidents
        .where(
          (i) =>
              incidentFilter == 'all' ||
              (incidentFilter == 'active'
                  ? i['recovered_at'] == 0
                  : (i['recovered_at'] as num? ?? 0) > 0),
        )
        .map(
          (i) => Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 6,
              ),
              leading: Icon(
                i['recovered_at'] == 0
                    ? Icons.warning_amber
                    : Icons.check_circle_outline,
                color: ProbeColors.of(context)
                    .status(i['recovered_at'] == 0 ? 'down' : 'healthy'),
              ),
              title: Text(
                i['name'] as String,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              subtitle: Text(
                '${message(context, i['recovered_at'] == 0 ? 'mActived2f1' : 'mRecovered1be5')}, ${timeText(i['opened_at'])}',
                style: muted,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => IncidentScreen(
                    instance: instance,
                    id: i['id'] as String,
                    initial: i,
                    offline: offline,
                  ),
                ),
              ),
            ),
          ),
        ),
  ];
  List<Widget> nodeCards() => [
    heading('mProbeNodes7d8c'),
    if (objects(data['nodes']).isEmpty) empty(),
    ...objects(data['nodes'])
        .where((n) => n['role'] != 'panel')
        .map(
          (n) => Card(
            child: ListTile(
              title: Text(
                n['name'] as String,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              subtitle: Text(
                '${n['region']} - ${n['network']}\n${message(context, 'mNodeHeartbeatf1f6')} ${timeText(n['last_seen'])}',
                style: muted,
              ),
              isThreeLine: true,
              trailing: StatusBadge(
                n['revoked'] == true || n['enabled'] != true
                    ? 'paused'
                    : DateTime.now().millisecondsSinceEpoch ~/ 1000 -
                              (n['last_seen'] as int) >
                          60
                    ? 'unknown'
                    : 'healthy',
              ),
            ),
          ),
        ),
  ];
  Widget empty() => Padding(
    padding: const EdgeInsets.all(32),
    child: Text(message(context, 'mNoMatchingEntriesAdjustFiltersOrdc24')),
  );
}
