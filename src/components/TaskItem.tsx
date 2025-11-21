import { Calendar, Edit2, Trash2, Clock } from 'lucide-react';
import { Task } from '../types';

interface TaskItemProps {
  task: Task;
  onToggle: (id: string, completed: boolean) => void;
  onEdit: (task: Task) => void;
  onDelete: (id: string) => void;
}

export function TaskItem({ task, onToggle, onEdit, onDelete }: TaskItemProps) {
  const priorityColors = {
    High: 'bg-red-100 text-red-700 border-red-200',
    Medium: 'bg-yellow-100 text-yellow-700 border-yellow-200',
    Low: 'bg-green-100 text-green-700 border-green-200',
  };

  const categoryColors = {
    Work: 'bg-blue-100 text-blue-700',
    Personal: 'bg-purple-100 text-purple-700',
    Study: 'bg-orange-100 text-orange-700',
    Other: 'bg-gray-100 text-gray-700',
  };

  const isOverdue = task.due_date && new Date(task.due_date) < new Date() && !task.completed;
  const isDueToday = task.due_date && new Date(task.due_date).toDateString() === new Date().toDateString();

  return (
    <div className={`bg-white rounded-xl p-4 shadow-sm hover:shadow-md transition-all border-l-4 ${
      task.completed ? 'border-gray-300 opacity-75' : priorityColors[task.priority].replace('bg-', 'border-').split(' ')[0]
    }`}>
      <div className="flex items-start gap-3">
        <input
          type="checkbox"
          checked={task.completed}
          onChange={(e) => onToggle(task.id, e.target.checked)}
          className="mt-1 w-5 h-5 rounded border-gray-300 text-blue-600 focus:ring-2 focus:ring-blue-500 cursor-pointer"
        />

        <div className="flex-1 min-w-0">
          <h3 className={`text-lg font-semibold mb-1 ${
            task.completed ? 'line-through text-gray-400' : 'text-gray-900'
          }`}>
            {task.title}
          </h3>

          {task.description && (
            <p className={`text-sm mb-3 ${
              task.completed ? 'text-gray-400' : 'text-gray-600'
            }`}>
              {task.description}
            </p>
          )}

          <div className="flex flex-wrap gap-2 items-center">
            <span className={`inline-flex items-center px-2.5 py-1 rounded-full text-xs font-medium border ${
              priorityColors[task.priority]
            }`}>
              {task.priority}
            </span>

            <span className={`inline-flex items-center px-2.5 py-1 rounded-full text-xs font-medium ${
              categoryColors[task.category]
            }`}>
              {task.category}
            </span>

            {task.due_date && (
              <span className={`inline-flex items-center gap-1 px-2.5 py-1 rounded-full text-xs font-medium ${
                isOverdue
                  ? 'bg-red-100 text-red-700'
                  : isDueToday
                  ? 'bg-orange-100 text-orange-700'
                  : 'bg-gray-100 text-gray-700'
              }`}>
                {isOverdue ? <Clock className="w-3 h-3" /> : <Calendar className="w-3 h-3" />}
                {new Date(task.due_date).toLocaleDateString()}
              </span>
            )}
          </div>
        </div>

        <div className="flex gap-1">
          <button
            onClick={() => onEdit(task)}
            className="p-2 text-gray-400 hover:text-blue-600 hover:bg-blue-50 rounded-lg transition-all"
            title="Edit task"
          >
            <Edit2 className="w-4 h-4" />
          </button>
          <button
            onClick={() => onDelete(task.id)}
            className="p-2 text-gray-400 hover:text-red-600 hover:bg-red-50 rounded-lg transition-all"
            title="Delete task"
          >
            <Trash2 className="w-4 h-4" />
          </button>
        </div>
      </div>
    </div>
  );
}
