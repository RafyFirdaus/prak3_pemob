import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/firestore_service.dart';

class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key, required this.uid});
  final String uid;
  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  late final FirestoreService service = FirestoreService(widget.uid);
  late final Stream<List<Task>> stream = service.getTasks();
  final Set<String> pending = {};
  Future<void> action(String id, Future<void> Function() operation) async {
    if (pending.contains(id)) return;
    setState(() => pending.add(id));
    try {
      await operation();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Gagal menyimpan perubahan. Periksa koneksi dan coba lagi.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => pending.remove(id));
    }
  }

  Future<void> editTask([Task? task]) async {
    final controller = TextEditingController(text: task?.title);
    var saving = false;
    String? error;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(task == null ? 'Tambah tugas' : 'Edit tugas'),
          content: TextField(
            controller: controller,
            autofocus: true,
            enabled: !saving,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'Judul tugas',
              errorText: error,
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      final title = controller.text.trim();
                      if (title.isEmpty) {
                        setDialogState(
                          () => error = 'Judul tidak boleh kosong.',
                        );
                        return;
                      }
                      setDialogState(() {
                        saving = true;
                        error = null;
                      });
                      try {
                        if (task == null) {
                          await service.add(title);
                        } else {
                          await service.edit(task.id, title);
                        }
                        if (dialogContext.mounted) Navigator.pop(dialogContext);
                      } catch (_) {
                        if (dialogContext.mounted) {
                          setDialogState(() {
                            saving = false;
                            error = 'Gagal menyimpan. Coba lagi.';
                          });
                        }
                      }
                    },
              child: Text(saving ? 'Menyimpan…' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
  }

  Future<void> deleteTask(Task task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus tugas?'),
        content: Text('Tugas "${task.title}" akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await action(task.id, () => service.delete(task.id));
    }
  }

  String date(DateTime? value) {
    if (value == null) return 'Menyimpan tanggal…';
    final d = value.toLocal();
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Daftar Tugas'),
      actions: [
        IconButton(
          tooltip: 'Keluar',
          onPressed: () async {
            try {
              await FirebaseAuth.instance.signOut();
            } catch (_) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Gagal keluar. Coba lagi.')),
                );
              }
            }
          },
          icon: const Icon(Icons.logout),
        ),
      ],
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: StreamBuilder<List<Task>>(
          stream: stream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                child: Text(
                  'Gagal memuat tugas. Periksa koneksi dan aturan Firestore.',
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final tasks = snapshot.data!;
            if (tasks.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.checklist_rounded, size: 56),
                      SizedBox(height: 16),
                      Text('Belum ada tugas'),
                      SizedBox(height: 8),
                      Text('Tambahkan tugas pertamamu.'),
                    ],
                  ),
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                return Card(
                  child: ListTile(
                    leading: Checkbox(
                      value: task.isDone,
                      onChanged: pending.contains(task.id)
                          ? null
                          : (value) => action(
                              task.id,
                              () => service.toggle(task.id, value ?? false),
                            ),
                    ),
                    title: Text(
                      task.title,
                      style: TextStyle(
                        decoration: task.isDone
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    subtitle: Text(date(task.timestamp)),
                    onTap: () => editTask(task),
                    trailing: IconButton(
                      tooltip: 'Hapus ${task.title}',
                      onPressed: pending.contains(task.id)
                          ? null
                          : () => deleteTask(task),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => editTask(),
      icon: const Icon(Icons.add),
      label: const Text('Tambah tugas'),
    ),
  );
}
