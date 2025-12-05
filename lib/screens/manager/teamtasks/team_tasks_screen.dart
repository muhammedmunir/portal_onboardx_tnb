import 'package:flutter/material.dart';
import 'package:portal_onboardx/models/task_model.dart';
import 'package:portal_onboardx/widgets/task_card.dart';
import 'package:portal_onboardx/utils/constants.dart';

class TeamTasksScreen extends StatefulWidget {
  const TeamTasksScreen({super.key});

  @override
  State<TeamTasksScreen> createState() => _TeamTasksScreenState();
}

class _TeamTasksScreenState extends State<TeamTasksScreen> {
  final List<Task> _tasks = [
    Task(
      id: '1',
      title: 'Develop User Authentication',
      description: 'Implement secure login and registration system',
      teamId: 'team1',
      assignedTo: '3',
      assignedToName: 'Software Developer',
      status: TaskStatus.inProgress,
      priority: TaskPriority.high,
      dueDate: DateTime.now().add(const Duration(days: 7)),
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      checklist: [
        ChecklistItem(
          id: '1',
          description: 'Design database schema',
          isCompleted: true,
          completedAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
        ChecklistItem(
          id: '2',
          description: 'Implement login API',
          isCompleted: true,
          completedAt: DateTime.now().subtract(const Duration(hours: 12)),
        ),
        ChecklistItem(
          id: '3',
          description: 'Create frontend login form',
          isCompleted: false,
        ),
        ChecklistItem(
          id: '4',
          description: 'Add password reset functionality',
          isCompleted: false,
        ),
      ],
      attachments: [],
    ),
    Task(
      id: '2',
      title: 'Mobile App UI Design',
      description: 'Design and implement mobile application user interface',
      teamId: 'team1',
      assignedTo: '4',
      assignedToName: 'UI/UX Designer',
      status: TaskStatus.pending,
      priority: TaskPriority.medium,
      dueDate: DateTime.now().add(const Duration(days: 14)),
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      checklist: [
        ChecklistItem(
          id: '1',
          description: 'Create wireframes',
          isCompleted: false,
        ),
        ChecklistItem(
          id: '2',
          description: 'Design color scheme',
          isCompleted: false,
        ),
        ChecklistItem(
          id: '3',
          description: 'Implement responsive layout',
          isCompleted: false,
        ),
      ],
      attachments: [],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Statistics Cards
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total Tasks',
                  _tasks.length.toString(),
                  Colors.blue,
                  Icons.task,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'In Progress',
                  _tasks.where((t) => t.status == TaskStatus.inProgress).length.toString(),
                  Colors.orange,
                  Icons.schedule,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Completed',
                  _tasks.where((t) => t.status == TaskStatus.completed).length.toString(),
                  Colors.green,
                  Icons.check_circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Tasks List
          Expanded(
            child: ListView.builder(
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                final task = _tasks[index];
                return TaskCard(task: task);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color, IconData icon) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const Spacer(),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}