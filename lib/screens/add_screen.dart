import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../models/task.dart';
import '../services/ai_service.dart';

class AddScreen extends StatefulWidget {
  final Task? taskDeEditat;
  final List<String> taskuriExistente;

  AddScreen({this.taskDeEditat, this.taskuriExistente = const []});

  @override
  _AddScreenState createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  late TextEditingController _titluCtrl;
  late TextEditingController _descriereCtrl;
  late String _prioritate;
  DateTime? _deadline;
  bool _loadingAI = false;
  String _sugestieTask = '';

  @override
  void initState() {
    super.initState();
    _titluCtrl = TextEditingController(text: widget.taskDeEditat?.titlu ?? '');
    _descriereCtrl = TextEditingController(text: widget.taskDeEditat?.descriere ?? '');
    _prioritate = widget.taskDeEditat?.prioritate ?? 'mediu';
    _deadline = widget.taskDeEditat?.deadline;
  }

  void _analizeazaCuAI() async {
    if (_titluCtrl.text.trim().isEmpty) {
      _showSnack('Scrie mai întâi titlul!', Color(0xFFFF9500));
      return;
    }
    setState(() => _loadingAI = true);
    final rezultat = await AiService.analizeazaTask(_titluCtrl.text.trim(), widget.taskuriExistente);
    setState(() {
      _loadingAI = false;
      _prioritate = rezultat['prioritate'] ?? 'mediu';
      if (rezultat['descriere']!.isNotEmpty && _descriereCtrl.text.isEmpty) {
        _descriereCtrl.text = rezultat['descriere']!;
      }
      _sugestieTask = rezultat['sugestie'] ?? '';
    });
  }

  void _selectDeadline() async {
    final DateTime? data = await showCupertinoModalPopup<DateTime>(
      context: context,
      builder: (context) {
        DateTime temp = _deadline ?? DateTime.now().add(Duration(days: 1));
        return Container(
          height: 300,
          color: Colors.white,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    child: Text('Anulează'),
                    onPressed: () => Navigator.pop(context),
                  ),
                  CupertinoButton(
                    child: Text('OK', style: TextStyle(fontWeight: FontWeight.bold)),
                    onPressed: () => Navigator.pop(context, temp),
                  ),
                ],
              ),
              Expanded(
                child: CupertinoDatePicker(
                  initialDateTime: temp,
                  minimumDate: DateTime.now(),
                  onDateTimeChanged: (dt) => temp = dt,
                ),
              ),
            ],
          ),
        );
      },
    );
    if (data != null) setState(() => _deadline = data);
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void salveaza() {
    String titlu = _titluCtrl.text.trim();
    if (titlu.isEmpty) {
      _showSnack('Titlul nu poate fi gol!', Color(0xFFFF9500));
      return;
    }
    final task = widget.taskDeEditat ?? Task(titlu: titlu);
    task.titlu = titlu;
    task.descriere = _descriereCtrl.text.trim();
    task.prioritate = _prioritate;
    task.deadline = _deadline;
    Navigator.pop(context, task);
  }

  @override
  void dispose() {
    _titluCtrl.dispose();
    _descriereCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.taskDeEditat != null;
    return Scaffold(
      backgroundColor: Color(0xFFF2F2F7),
      appBar: AppBar(
        backgroundColor: Color(0xFFF2F2F7),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          child: Text('Anulează', style: TextStyle(color: Color(0xFF007AFF))),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(isEdit ? 'Editează Task' : 'Task Nou'),
        actions: [
          CupertinoButton(
            padding: EdgeInsets.only(right: 16),
            child: Text('Salvează', style: TextStyle(color: Color(0xFF007AFF), fontWeight: FontWeight.w600)),
            onPressed: salveaza,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _section([
              _field(_titluCtrl, 'Titlu', autofocus: true),
              Divider(height: 1, indent: 16),
              _field(_descriereCtrl, 'Descriere', maxLines: 3),
            ]),
            SizedBox(height: 16),
            _aiButton(),
            if (_sugestieTask.isNotEmpty) ...[
              SizedBox(height: 10),
              Container(
                padding: EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Color(0xFF007AFF).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(CupertinoIcons.lightbulb, color: Color(0xFF007AFF), size: 18),
                    SizedBox(width: 10),
                    Expanded(child: Text('Sugestie: $_sugestieTask', style: TextStyle(fontSize: 13, color: Color(0xFF007AFF)))),
                  ],
                ),
              ),
            ],
            SizedBox(height: 24),
            _label('PRIORITATE'),
            SizedBox(height: 8),
            _section([
              _prioritateRow('scazut', 'Scăzut', Color(0xFF34C759), CupertinoIcons.arrow_down_circle),
              Divider(height: 1, indent: 56),
              _prioritateRow('mediu', 'Mediu', Color(0xFFFF9500), CupertinoIcons.circle),
              Divider(height: 1, indent: 56),
              _prioritateRow('ridicat', 'Ridicat', Color(0xFFFF3B30), CupertinoIcons.arrow_up_circle),
            ]),
            SizedBox(height: 24),
            _label('DEADLINE'),
            SizedBox(height: 8),
            _section([
              ListTile(
                leading: Icon(CupertinoIcons.calendar, color: Color(0xFF007AFF)),
                title: Text(
                  _deadline == null ? 'Adaugă deadline' : _formatDate(_deadline!),
                  style: TextStyle(fontSize: 16, color: _deadline == null ? Color(0xFF8E8E93) : Colors.black),
                ),
                trailing: _deadline != null
                    ? GestureDetector(
                  onTap: () => setState(() => _deadline = null),
                  child: Icon(CupertinoIcons.xmark_circle_fill, color: Color(0xFF8E8E93)),
                )
                    : Icon(CupertinoIcons.chevron_right, size: 14, color: Color(0xFFD1D1D6)),
                onTap: _selectDeadline,
              ),
            ]),
            SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _aiButton() {
    return GestureDetector(
      onTap: _loadingAI ? null : _analizeazaCuAI,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Color(0xFF5856D6),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_loadingAI)
              CupertinoActivityIndicator(color: Colors.white)
            else
              Icon(CupertinoIcons.sparkles, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Text(
              _loadingAI ? 'AI analizează...' : 'Analizează cu AI',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(children: children),
    );
  }

  Widget _field(TextEditingController ctrl, String placeholder, {bool autofocus = false, int maxLines = 1}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: TextField(
        controller: ctrl,
        autofocus: autofocus,
        maxLines: maxLines,
        style: TextStyle(fontSize: 16),
        decoration: InputDecoration(
          hintText: placeholder,
          hintStyle: TextStyle(color: Color(0xFFC7C7CC)),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _prioritateRow(String valoare, String label, Color color, IconData icon) {
    final selected = _prioritate == valoare;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(label, style: TextStyle(fontSize: 16)),
      trailing: selected ? Icon(CupertinoIcons.checkmark, color: Color(0xFF007AFF), size: 18) : null,
      onTap: () => setState(() => _prioritate = valoare),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: EdgeInsets.only(left: 16),
      child: Text(text, style: TextStyle(fontSize: 12, color: Color(0xFF8E8E93), fontWeight: FontWeight.w500, letterSpacing: 0.5)),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}