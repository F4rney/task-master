import 'package:flutter/material.dart';

const List<String> _categories = ['Todas', 'Trabalho', 'Pessoal', 'Produtividade'];

void main() {
  runApp(const TaskMasterApp());
}

class TaskMasterApp extends StatelessWidget {
  const TaskMasterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TaskMaster',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F7FB),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          centerTitle: false,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const TaskMasterHomePage(),
        '/tasks': (context) => const TaskListPage(),
        '/completed': (context) => const CompletedTasksPage(),
        '/calendar': (context) => const CalendarPage(),
        '/settings': (context) => const SettingsPage(),
      },
    );
  }
}

class TaskItem {
  TaskItem({
    required this.title,
    required this.category,
    required this.priority,
    this.status = TaskStatus.pending,
  });

  final String title;
  final String category;
  final Priority priority;
  TaskStatus status;

  bool get isCompleted => status == TaskStatus.completed;
}

enum Priority { high, medium, low }

enum TaskStatus { pending, inProgress, analysis, completed }

extension PriorityInfo on Priority {
  Color get color {
    switch (this) {
      case Priority.high:
        return Colors.redAccent;
      case Priority.medium:
        return Colors.orangeAccent;
      case Priority.low:
        return Colors.green;
    }
  }

  String get label {
    switch (this) {
      case Priority.high:
        return 'Alta';
      case Priority.medium:
        return 'Média';
      case Priority.low:
        return 'Baixa';
    }
  }
}

extension TaskStatusInfo on TaskStatus {
  String get label {
    switch (this) {
      case TaskStatus.pending:
        return 'Pendente';
      case TaskStatus.inProgress:
        return 'Em andamento';
      case TaskStatus.analysis:
        return 'Em análise';
      case TaskStatus.completed:
        return 'Concluída';
    }
  }

  Color get color {
    switch (this) {
      case TaskStatus.pending:
        return Colors.grey;
      case TaskStatus.inProgress:
        return Colors.indigo;
      case TaskStatus.analysis:
        return Colors.orange;
      case TaskStatus.completed:
        return Colors.green;
    }
  }
}

class TaskRepository {
  TaskRepository._();

  static final TaskRepository instance = TaskRepository._();

  final List<TaskItem> tasks = [
    TaskItem(title: 'Planejar sprint de design', category: 'Trabalho', priority: Priority.high),
    TaskItem(title: 'Revisar prioridades da semana', category: 'Pessoal', priority: Priority.medium),
    TaskItem(title: 'Enviar notas ao calendário', category: 'Produtividade', priority: Priority.low),
  ];

  List<TaskItem> filteredTasks(String category) {
    if (category == 'Todas') return tasks;
    return tasks.where((task) => task.category == category).toList();
  }

  List<TaskItem> completedTasks() => tasks.where((task) => task.status == TaskStatus.completed).toList();

  int get completedCount => tasks.where((task) => task.status == TaskStatus.completed).length;

  int get pendingCount => tasks.where((task) => task.status != TaskStatus.completed).length;

  void addTask(TaskItem task) {
    tasks.add(task);
  }

  void updateStatus(TaskItem task, TaskStatus status) {
    task.status = status;
  }
}

class TaskMasterHomePage extends StatelessWidget {
  const TaskMasterHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final taskRepository = TaskRepository.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('TaskMaster', style: TextStyle(color: Colors.black)),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.black87),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
            tooltip: 'Configurações',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Bem-vindo ao TaskMaster', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Cinco telas navegáveis com interação simples e visual moderno.', style: TextStyle(fontSize: 16, color: Colors.black54)),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ActionCard(
                    title: 'Minhas tarefas',
                    subtitle: '${taskRepository.tasks.length} tarefas',
                    icon: Icons.checklist_rtl,
                    color: Colors.indigo,
                    onTap: () => Navigator.pushNamed(context, '/tasks'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ActionCard(
                    title: 'Calendário',
                    subtitle: 'Eventos e prazos',
                    icon: Icons.calendar_month,
                    color: Colors.deepPurple,
                    onTap: () => Navigator.pushNamed(context, '/calendar'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ActionCard(
                    title: 'Configurações',
                    subtitle: 'Preferências do app',
                    icon: Icons.settings,
                    color: Colors.teal,
                    onTap: () => Navigator.pushNamed(context, '/settings'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ActionCard(
                    title: 'Concluídas',
                    subtitle: '${taskRepository.completedCount} tarefas',
                    icon: Icons.check_circle_outline,
                    color: Colors.green,
                    onTap: () => Navigator.pushNamed(context, '/completed'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Tarefas recentes', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.separated(
                itemCount: taskRepository.tasks.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final task = taskRepository.tasks[index];
                  return RecentTaskCard(task: task);
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/tasks'),
        backgroundColor: Colors.red,
        tooltip: 'Nova tarefa',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class TaskListPage extends StatefulWidget {
  const TaskListPage({super.key});

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  String _selectedCategory = 'Todas';

  @override
  Widget build(BuildContext context) {
    final repository = TaskRepository.instance;
    final filteredTasks = repository.filteredTasks(_selectedCategory);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tarefas', style: TextStyle(color: Colors.black)),
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Organize seus compromissos', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Escolha uma categoria para filtrar as tarefas.', style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 16),
            SizedBox(
              height: 46,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  final selected = category == _selectedCategory;
                  return ChoiceChip(
                    label: Text(category),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedCategory = category),
                    selectedColor: Colors.indigo.shade100,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(color: selected ? Colors.indigo : Colors.black87),
                    side: const BorderSide(color: Colors.black12),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.separated(
                itemCount: filteredTasks.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final task = filteredTasks[index];
                  return TaskListItem(
                    task: task,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => TaskDetailPage(task: task)),
                      );
                      setState(() {});
                    },
                    onToggle: () => setState(() => repository.updateStatus(task, TaskStatus.completed)),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            Card(
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              color: Colors.green.shade50,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                leading: const Icon(Icons.check_circle, color: Colors.green),
                title: const Text('Tarefas concluídas', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${repository.completedCount} tarefas confirmadas'),
                trailing: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => Navigator.pushNamed(context, '/completed'),
                  child: const Text('Verificar'),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final newTask = await Navigator.push<TaskItem>(
            context,
            MaterialPageRoute(builder: (_) => const AddTaskPage()),
          );
          if (newTask != null) {
            setState(() {
              repository.addTask(newTask);
            });
          }
        },
        backgroundColor: Colors.red,
        tooltip: 'Adicionar tarefa',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class CompletedTasksPage extends StatefulWidget {
  const CompletedTasksPage({super.key});

  @override
  State<CompletedTasksPage> createState() => _CompletedTasksPageState();
}

class _CompletedTasksPageState extends State<CompletedTasksPage> {
  @override
  Widget build(BuildContext context) {
    final repository = TaskRepository.instance;
    final completedTasks = repository.completedTasks();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tarefas concluídas', style: TextStyle(color: Colors.black)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Confirme e reabra tarefas concluídas', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Se precisar, coloque em análise ou em andamento novamente.', style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 24),
            Expanded(
              child: completedTasks.isEmpty
                  ? const Center(child: Text('Nenhuma tarefa concluída ainda.'))
                  : ListView.separated(
                      itemCount: completedTasks.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final task = completedTasks[index];
                        return Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          child: ListTile(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            title: Text(task.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('${task.category} • ${task.priority.label}'),
                            trailing: PopupMenuButton<TaskStatus>(
                              icon: const Icon(Icons.more_vert),
                              itemBuilder: (_) => [
                                const PopupMenuItem(value: TaskStatus.inProgress, child: Text('Em andamento')),
                                const PopupMenuItem(value: TaskStatus.analysis, child: Text('Em análise')),
                                const PopupMenuItem(value: TaskStatus.pending, child: Text('Pendente')),
                              ],
                              onSelected: (status) => setState(() => repository.updateStatus(task, status)),
                            ),
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => TaskDetailPage(task: task)),
                              );
                              setState(() {});
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class AddTaskPage extends StatefulWidget {
  const AddTaskPage({super.key});

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final _titleController = TextEditingController();
  String _category = _categories[1];
  Priority _priority = Priority.medium;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nova tarefa', style: TextStyle(color: Colors.black)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Crie uma nova tarefa rápida', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Título da tarefa',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Categoria',
                border: OutlineInputBorder(),
              ),
              items: _categories.skip(1).map((value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _category = value);
                }
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Priority>(
              initialValue: _priority,
              decoration: const InputDecoration(
                labelText: 'Prioridade',
                border: OutlineInputBorder(),
              ),
              items: Priority.values.map((value) => DropdownMenuItem(value: value, child: Text(value.label))).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _priority = value);
                }
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                backgroundColor: Colors.red,
              ),
              onPressed: () {
                final title = _titleController.text.trim();
                if (title.isEmpty) return;
                Navigator.pop(context, TaskItem(title: title, category: _category, priority: _priority));
              },
              child: const Text('Salvar tarefa'),
            ),
          ],
        ),
      ),
    );
  }
}

class TaskDetailPage extends StatefulWidget {
  const TaskDetailPage({required this.task, super.key});

  final TaskItem task;

  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes da tarefa', style: TextStyle(color: Colors.black)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.task.title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                Chip(label: Text(widget.task.category)),
                const SizedBox(width: 12),
                Chip(label: Text(widget.task.priority.label), backgroundColor: widget.task.priority.color.withValues(alpha: 0.2)),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              widget.task.status.label,
              style: TextStyle(fontSize: 16, color: widget.task.status.color),
            ),
            const SizedBox(height: 24),
            const Text('Status da tarefa', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: TaskStatus.values.map((status) {
                final selected = widget.task.status == status;
                return ChoiceChip(
                  label: Text(status.label),
                  selected: selected,
                  selectedColor: status.color.withValues(alpha: 0.2),
                  labelStyle: TextStyle(color: selected ? status.color : Colors.black87),
                  side: BorderSide(color: status.color.withValues(alpha: 0.5)),
                  onSelected: (_) => setState(() => TaskRepository.instance.updateStatus(widget.task, status)),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text('Voltar'),
            ),
          ],
        ),
      ),
    );
  }
}

class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendário', style: TextStyle(color: Colors.black)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Agenda da semana', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Veja seus principais compromissos em uma visão rápida.', style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 24),
            Expanded(
              child: ListView(
                children: const [
                  CalendarEventCard(day: 'Segunda', time: '09:00', event: 'Reunião de alinhamento'),
                  CalendarEventCard(day: 'Terça', time: '14:00', event: 'Revisar backlog'),
                  CalendarEventCard(day: 'Quarta', time: '16:30', event: 'Entrega de relatório'),
                  CalendarEventCard(day: 'Quinta', time: '11:00', event: 'Planejamento semanal'),
                  CalendarEventCard(day: 'Sexta', time: '10:00', event: 'Ritual de equipe'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _focusMode = true;
  bool _remindersEnabled = true;
  bool _darkMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurações', style: TextStyle(color: Colors.black)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            SwitchListTile(
              title: const Text('Modo foco'),
              subtitle: const Text('Reduz distrações na interface'),
              value: _focusMode,
              onChanged: (value) => setState(() => _focusMode = value),
              activeThumbColor: Colors.indigo,
            ),
            SwitchListTile(
              title: const Text('Lembretes ativos'),
              subtitle: const Text('Receba notificações e alertas'),
              value: _remindersEnabled,
              onChanged: (value) => setState(() => _remindersEnabled = value),
              activeThumbColor: Colors.indigo,
            ),
            SwitchListTile(
              title: const Text('Tema escuro'),
              subtitle: const Text('Use um visual mais confortável à noite'),
              value: _darkMode,
              onChanged: (value) => setState(() => _darkMode = value),
              activeThumbColor: Colors.indigo,
            ),
            const SizedBox(height: 24),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Perfil'),
              subtitle: const Text('Editar informações do usuário'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 18),
              onTap: () {},
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.palette),
              title: const Text('Tema da interface'),
              subtitle: const Text('Personalize o visual do app'),
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}

class ActionCard extends StatelessWidget {
  const ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 16, offset: const Offset(0, 8)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(subtitle, style: const TextStyle(color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}

class RecentTaskCard extends StatelessWidget {
  const RecentTaskCard({required this.task, super.key});

  final TaskItem task;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: task.priority.color.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(12)),
          child: Icon(Icons.flag, color: task.priority.color),
        ),
        title: Text(task.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${task.category} • ${task.priority.label}'),
        trailing: Icon(task.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked, color: task.isCompleted ? Colors.green : Colors.black26),
      ),
    );
  }
}

class TaskListItem extends StatelessWidget {
  const TaskListItem({
    required this.task,
    required this.onTap,
    required this.onToggle,
    super.key,
  });

  final TaskItem task;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: task.priority.color.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(12)),
          child: Icon(Icons.flag, color: task.priority.color),
        ),
        title: Text(task.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${task.category} • ${task.priority.label}'),
        trailing: Checkbox(value: task.isCompleted, onChanged: (_) => onToggle()),
        onTap: onTap,
      ),
    );
  }
}

class CalendarEventCard extends StatelessWidget {
  const CalendarEventCard({required this.day, required this.time, required this.event, super.key});

  final String day;
  final String time;
  final String event;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 16, offset: const Offset(0, 8))],
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(color: Colors.indigo.shade50, borderRadius: BorderRadius.circular(16)),
            child: Center(
              child: Text(day.substring(0, 3), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(time, style: const TextStyle(color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
