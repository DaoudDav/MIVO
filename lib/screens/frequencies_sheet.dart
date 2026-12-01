import 'package:flutter/material.dart';
import '../data/sample.dart';
import '../services/repo.dart';
import '../state/app_state.dart';
import '../theme.dart';

Future<void> showFrequencies(BuildContext context) => showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const FrequenciesSheet());

class FrequenciesSheet extends StatefulWidget {
  const FrequenciesSheet({super.key});
  @override
  State<FrequenciesSheet> createState() => _FrequenciesSheetState();
}

class _FrequenciesSheetState extends State<FrequenciesSheet> {
  String _q = '';
  bool _loading = true;
  List<Freq> _freqs = [];
  String? _error;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await Repo.frequencies();
      if (mounted)
        setState(() {
          _freqs = data;
          _loading = false;
        });
    } catch (_) {
      if (mounted)
        setState(() {
          _error = 'Unable to load frequencies';
          _loading = false;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final shown = _freqs
        .where((f) =>
            _q.isEmpty ||
            f.name.toLowerCase().contains(_q.toLowerCase()) ||
            f.code.contains(_q.toLowerCase()))
        .toList();
    return Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
            height: MediaQuery.of(context).size.height * .78,
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
            decoration: BoxDecoration(
                color: dark ? Pal.dark.card : Colors.white,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(26))),
            child: Column(children: [
              Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                      color: p.mut.withOpacity(.5),
                      borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 10),
              Row(children: [
                const Text('Frequencies',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                const Spacer(),
                IconButton(
                    icon: Icon(Icons.close, color: p.mut),
                    onPressed: () => Navigator.pop(context))
              ]),
              TextField(
                  onChanged: (v) => setState(() => _q = v),
                  decoration: InputDecoration(
                      hintText: 'Find a language or frequency',
                      prefixIcon: Icon(Icons.search, color: p.mut))),
              const SizedBox(height: 10),
              Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _error != null
                          ? Center(child: Text(_error!))
                          : ListView.separated(
                              itemCount: shown.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (_, i) {
                                final f = shown[i];
                                final selected = f.code == AppState.I.freq;
                                final fg = selected ? p.onInk : p.tx;
                                return GestureDetector(
                                    onTap: () {
                                      AppState.I.setFreq(f.code);
                                      Navigator.pop(context);
                                    },
                                    child: Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                            color: selected ? p.ink : p.row,
                                            borderRadius:
                                                BorderRadius.circular(18)),
                                        child: Row(children: [
                                          Text(f.flag,
                                              style: const TextStyle(
                                                  fontSize: 26)),
                                          const SizedBox(width: 12),
                                          Expanded(
                                              child: Text(f.name,
                                                  style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: fg))),
                                          Text(selected ? 'Current' : 'Switch',
                                              style: TextStyle(
                                                  fontSize: 11,
                                                  color:
                                                      selected ? lime : p.acc,
                                                  fontWeight: FontWeight.w600))
                                        ])));
                              }))
            ])));
  }
}
