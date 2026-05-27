import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../theme/app_theme.dart';
import '../models/patient_case.dart';
import '../services/storage_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<PatientCase> _allCases = [];
  List<PatientCase> _filtered = [];
  final _searchCtrl = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    final cases = await StorageService.loadAllCases();
    setState(() {
      _allCases = cases;
      _filtered = cases;
      _isLoading = false;
    });
  }

  void _search(String q) {
    setState(() {
      _filtered = q.isEmpty
          ? _allCases
          : _allCases
              .where((c) =>
                  c.patientName
                      .toLowerCase()
                      .contains(q.toLowerCase()) ||
                  (c.treatment ?? '')
                      .toLowerCase()
                      .contains(q.toLowerCase()))
              .toList();
    });
  }

  Future<void> _delete(PatientCase pc) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Delete Case',
            style: TextStyle(color: AppTheme.primary)),
        content:
            Text('Delete the record for ${pc.patientName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await StorageService.deleteCase(pc.id);
      _loadHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient History'),
        actions: [
          if (_allCases.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_rounded),
              tooltip: 'Clear all',
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    title: const Text('Clear All History'),
                    content: const Text(
                        'Delete all records? Cannot be undone.'),
                    actions: [
                      TextButton(
                        onPressed: () =>
                            Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: () =>
                            Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        child: const Text('Clear All'),
                      ),
                    ],
                  ),
                );
                if (ok == true) {
                  await StorageService.clearAllCases();
                  _loadHistory();
                }
              },
            ),
        ],
      ),
      body: Column(children: [

        // ── Search bar ────────────────────────────────
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchCtrl,
            onChanged: _search,
            decoration: InputDecoration(
              hintText: 'Search by name or treatment...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchCtrl.clear();
                        _search('');
                      },
                    )
                  : null,
            ),
          ),
        ),

        // ── Stats ─────────────────────────────────────
        if (_allCases.isNotEmpty)
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              _chip('Total', '${_allCases.length}'),
              const SizedBox(width: 8),
              _chip('Shown', '${_filtered.length}'),
            ]),
          ),
        const SizedBox(height: 8),

        // ── List ──────────────────────────────────────
        Expanded(
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppTheme.primary,
                  ),
                )
              : _filtered.isEmpty
                  ? _empty()
                  : RefreshIndicator(
                      onRefresh: _loadHistory,
                      color: AppTheme.primary,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        itemCount: _filtered.length,
                        itemBuilder: (_, i) =>
                            _caseCard(_filtered[i]),
                      ),
                    ),
        ),
      ]),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamedAndRemoveUntil(
            context, '/patient', (_) => false),
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New Case',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            )),
      ),
    );
  }

  Widget _caseCard(PatientCase pc) {
    final color =
        AppTheme.treatmentColor(pc.treatment ?? '');
    final icon = AppTheme.treatmentIcon(pc.treatment ?? '');

    return Dismissible(
      key: Key(pc.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        await _delete(pc);
        return false;
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_rounded,
            color: Colors.white, size: 28),
      ),
      child: GestureDetector(
        onTap: () => Navigator.pushNamed(
          context, '/result',
          arguments: pc,
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.primary.withOpacity(0.12),
            ),
          ),
          child: Row(children: [
            // Thumbnail — web safe
            Container(
              width: 56, height: 56,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: color.withOpacity(0.3),
                ),
              ),
              child: pc.xrayBytes != null
                  ? ClipRRect(
                      borderRadius:
                          BorderRadius.circular(11),
                      child: Image.memory(
                        pc.xrayBytes!,
                        fit: BoxFit.cover,
                      ),
                    )
                  : Icon(icon, size: 28, color: color),
            ),
            const SizedBox(width: 14),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(pc.patientName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Color(0xFF222222),
                      )),
                  const SizedBox(height: 4),
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.13),
                        borderRadius:
                            BorderRadius.circular(6),
                      ),
                      child: Text(
                        pc.treatment ?? 'Unknown',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('${pc.age}y, ${pc.gender}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                        )),
                  ]),
                  const SizedBox(height: 4),
                  Text(_fmtDate(pc.dateCreated),
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[400],
                      )),
                ],
              ),
            ),

            if (pc.confidence != null)
              Column(children: [
                Text('${pc.confidence}%',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: color,
                      fontSize: 16,
                    )),
                Text('conf.',
                    style: TextStyle(
                      fontSize: 9,
                      color: Colors.grey[400],
                    )),
              ]),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right_rounded,
                color: Colors.grey[400], size: 20),
          ]),
        ),
      ),
    );
  }

  Widget _chip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12, vertical: 6,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text('$label: ',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            )),
        Text(value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppTheme.primary,
            )),
      ]),
    );
  }

  Widget _empty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80, height: 80,
            decoration: const BoxDecoration(
              color: const Color(0xFFF5F5F5),
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(16),
            child: Image.asset('assets/logo.png',
                fit: BoxFit.contain),
          ),
          const SizedBox(height: 16),
          Text(
            _searchCtrl.text.isNotEmpty
                ? 'No cases match your search'
                : 'No patient cases yet',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchCtrl.text.isNotEmpty
                ? 'Try a different name or treatment'
                : 'Analyze a case and tap Save to see it here',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  String _fmtDate(DateTime d) {
    const m = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${d.day} ${m[d.month - 1]} ${d.year}  '
        '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}';
  }
}