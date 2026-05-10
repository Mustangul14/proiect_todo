import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../models/task.dart';
import '../widgets/task_card.dart';
import 'add_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Task> taskuri = [
    Task(titlu: 'Proiect Flutter', descriere: 'Finalizează aplicația To-Do', prioritate: 'ridicat'),
    Task(titlu: 'Cumpărături', descriere: 'Lapte, pâine, ouă', prioritate: 'mediu'),
    Task(titlu: 'Sport', descriere: 'Alergare 30 minute', prioritate: 'scazut'),
  ];
  String _filtru = 'toate';

  List<Task> get taskuriFiltrate {
    switch (_filtru) {
      case 'active': return taskuri.where((t) => !t.esteCompletat).toList();
      case 'completate': return taskuri.where((t) => t.esteCompletat).toList();
      default: return taskuri;
    }
  }

  void deschideAdaugare() async {
    final result = await Navigator.push(
      context,
      CupertinoPageRoute(builder: (context) => AddScreen(
        taskuriExistente: taskuri.map((t) => t.titlu).toList(),
      )),
    );
    if (result != null && result is Task) {
      setState(() => taskuri.add(result));
      _showSnack('Task adăugat!', Color(0xFF34C759));
    }
  }

  void editeazaTask(int index) async {
    final taskOriginal = taskuriFiltrate[index];
    final result = await Navigator.push(
      context,
      CupertinoPageRoute(builder: (context) => AddScreen(
        taskDeEditat: taskOriginal,
        taskuriExistente: taskuri.map((t) => t.titlu).toList(),
      )),
    );
    if (result != null && result is Task) {
      setState(() {
        final i = taskuri.indexOf(taskOriginal);
        taskuri[i] = result;
      });
      _showSnack('Task actualizat!', Color(0xFF007AFF));
    }
  }

  void stergeTask(int index) {
    final task = taskuriFiltrate[index];
    setState(() => taskuri.remove(task));
    _showSnack('Task șters', Color(0xFFFF3B30));
  }

  void stergeCompletate() {
    final numar = taskuri.where((t) => t.esteCompletat).length;
    if (numar == 0) {
      _showSnack('Nu există taskuri completate!', Color(0xFFFF9500));
      return;
    }
    setState(() => taskuri.removeWhere((t) => t.esteCompletat));
    _showSnack('$numar taskuri șterse', Color(0xFFFF3B30));
  }

  void toggleCompletat(int index) {
    final task = taskuriFiltrate[index];
    setState(() => task.esteCompletat = !task.esteCompletat);
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: TextStyle(fontWeight: FontWeight.w500)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: Duration(seconds: 2),
      ),
    );
  }

  int get numarCompletate => taskuri.where((t) => t.esteCompletat).length;
  double get progres => taskuri.isEmpty ? 0 : numarCompletate / taskuri.length;

  @override
  Widget build(BuildContext context) {
    final filtrate = taskuriFiltrate;
    return Scaffold(
      backgroundColor: Color(0xFFF2F2F7),
      appBar: AppBar(
        backgroundColor: Color(0xFFF2F2F7),
        title: Text('Taskurile mele', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.black)),
        actions: [
          CupertinoButton(
            padding: EdgeInsets.only(right: 8),
            child: Icon(CupertinoIcons.delete_simple, color: Color(0xFFFF3B30), size: 22),
            onPressed: stergeCompletate,
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress bar
          if (taskuri.isNotEmpty)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Progres', style: TextStyle(fontSize: 13, color: Color(0xFF8E8E93))),
                        Text('$numarCompletate din ${taskuri.length}',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF007AFF))),
                      ],
                    ),
                    SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progres,
                        backgroundColor: Color(0xFFF2F2F7),
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF34C759)),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          // Filter
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: CupertinoSegmentedControl<String>(
              children: {
                'toate': Padding(padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8), child: Text('Toate')),
                'active': Padding(padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8), child: Text('Active')),
                'completate': Padding(padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8), child: Text('Completate')),
              },
              groupValue: _filtru,
              onValueChanged: (val) => setState(() => _filtru = val),
              selectedColor: Color(0xFF007AFF),
              unselectedColor: Colors.white,
              borderColor: Color(0xFF007AFF),
            ),
          ),
          SizedBox(height: 8),
          // List
          Expanded(
            child: filtrate.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(CupertinoIcons.checkmark_circle, size: 60, color: Color(0xFFD1D1D6)),
                  SizedBox(height: 16),
                  Text(
                    _filtru == 'completate' ? 'Niciun task completat' : 'Niciun task',
                    style: TextStyle(fontSize: 17, color: Color(0xFF8E8E93), fontWeight: FontWeight.w500),
                  ),
                  SizedBox(height: 8),
                  Text('Apasă + pentru a adăuga', style: TextStyle(fontSize: 14, color: Color(0xFFC7C7CC))),
                ],
              ),
            )
                : ListView.builder(
              padding: EdgeInsets.only(bottom: 100),
              itemCount: filtrate.length,
              itemBuilder: (context, index) {
                return TaskCard(
                  task: filtrate[index],
                  onDelete: () => stergeTask(index),
                  onToggle: () => toggleCompletat(index),
                  onEdit: () => editeazaTask(index),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: deschideAdaugare,
        backgroundColor: Color(0xFF007AFF),
        child: Icon(CupertinoIcons.add, color: Colors.white, size: 28),
        elevation: 2,
      ),
    );
  }
}