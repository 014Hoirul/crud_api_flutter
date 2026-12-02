import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CRUD API Flutter',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),
        useMaterial3: true,
      ),
      home: const TodoPage(),
    );
  }
}

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final String apiUrl = 'https://jsonplaceholder.typicode.com/todos';

  List<dynamic> todos = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchTodos();
  }

  // READ - mengambil data dari API
  Future<void> fetchTodos() async {
    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        setState(() {
          todos = jsonDecode(response.body);
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });

      showMessage('Gagal mengambil data: $e');
    }
  }

  // CREATE - menambahkan data
  Future<void> addTodo(String title) async {
    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'title': title,
          'completed': false,
          'userId': 1,
        }),
      );

      if (response.statusCode == 201) {
        final newTodo = jsonDecode(response.body);

        setState(() {
          todos.insert(0, newTodo);
        });

        showMessage('Data berhasil ditambahkan');
      }
    } catch (e) {
      showMessage('Gagal menambahkan data: $e');
    }
  }

  // UPDATE - mengubah data
  Future<void> updateTodo(int id, String title) async {
    try {
      final response = await http.put(
        Uri.parse('$apiUrl/$id'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'id': id,
          'title': title,
          'completed': false,
          'userId': 1,
        }),
      );

      if (response.statusCode == 200) {
        final updatedTodo = jsonDecode(response.body);

        setState(() {
          final index = todos.indexWhere(
            (todo) => todo['id'] == id,
          );

          if (index != -1) {
            todos[index] = updatedTodo;
          }
        });

        showMessage('Data berhasil diubah');
      }
    } catch (e) {
      showMessage('Gagal mengubah data: $e');
    }
  }

  // DELETE - menghapus data
  Future<void> deleteTodo(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$apiUrl/$id'),
      );

      if (response.statusCode == 200) {
        setState(() {
          todos.removeWhere(
            (todo) => todo['id'] == id,
          );
        });

        showMessage('Data berhasil dihapus');
      }
    } catch (e) {
      showMessage('Gagal menghapus data: $e');
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  void showTodoForm({
    int? id,
    String? oldTitle,
  }) {
    final controller = TextEditingController(
      text: oldTitle ?? '',
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            id == null ? 'Tambah Data' : 'Edit Data',
          ),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Judul Todo',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().isEmpty) {
                  return;
                }

                if (id == null) {
                  addTodo(controller.text.trim());
                } else {
                  updateTodo(
                    id,
                    controller.text.trim(),
                  );
                }

                Navigator.pop(context);
              },
              child: Text(
                id == null ? 'Tambah' : 'Simpan',
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CRUD Todo API'),
        centerTitle: true,
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: fetchTodos,
              child: ListView.builder(
                itemCount: todos.length,
                itemBuilder: (context, index) {
                  final todo = todos[index];

                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text(
                          '${todo['id']}',
                        ),
                      ),
                      title: Text(
                        todo['title'],
                      ),
                      subtitle: Text(
                        todo['completed']
                            ? 'Selesai'
                            : 'Belum selesai',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.edit,
                            ),
                            onPressed: () {
                              showTodoForm(
                                id: todo['id'],
                                oldTitle: todo['title'],
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                            ),
                            onPressed: () {
                              deleteTodo(
                                todo['id'],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showTodoForm();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}