import 'package:flutter/material.dart';
import '../data/sample.dart';
import '../state/app_state.dart';
import '../theme.dart';

Future<void> showFrequencies(BuildContext context) => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const FrequenciesSheet(),
    );

class FrequenciesSheet extends StatefulWidget {
  const FrequenciesSheet({super.key});
  @override
  State<FrequenciesSheet> createState() => _FrequenciesSheetState();
}

class _FrequenciesSheetState extends State<FrequenciesSheet> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final shown = freqs.where((f) => _q.isEmpty || f.name.toLowerCase().contains(_q.toLowerCase()) || f.code.contains(_q.toLowerCase())).toList();
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.78,
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF1B1B1F) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: Column(children: [
          Container(width: 38, height: 4, decoration: BoxDecoration(color: p.mut.withOpacity(0.5), borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 10),
          Row(children: [
            const Text('Frequencies', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const Spacer(),
            IconButton(icon: Icon(Icons.close, color: p.mut), onPressed: () => Navigator.pop(context)),
          ]),
          TextField(
            onChanged: (v) => setState(() => _q = v),
            decoration: InputDecoration(
              hintText: 'Find a language or frequency',
              prefixIcon: Icon(Icons.search, color: p.mut),
              filled: true,
              fillColor: p.row,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListenableBuilder(
              listenable: AppState.I,
              builder: (_, __) => ListView.separated(
                padding: const EdgeInsets.only(bottom: 20),
                itemCount: shown.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final f = shown[i];
                  final sel = f.code == AppState.I.freq;
                  final fg = sel ? p.onInk : p.tx;
                  return GestureDetector(
                    onTap: () {
                      AppState.I.setFreq(f.code);
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(color: sel ? p.ink : p.row, borderRadius: BorderRadius.circular(18)),
                      child: Row(children: [
                        Text(f.flag, style: const TextStyle(fontSize: 26)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(f.name, style: TextStyle(fontWeight: FontWeight.w600, color: fg)),
                            Text('${f.online} online · ${f.servers} servers', style: TextStyle(fontSize: 11, color: fg.withOpacity(0.7))),
                          ]),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(color: sel ? lime : p.acc, borderRadius: BorderRadius.circular(13)),
                          child: Text(sel ? 'Current' : 'Switch',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: sel ? inkC : Colors.white)),
                        ),
                      ]),
                    ),
                  );
                },
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
