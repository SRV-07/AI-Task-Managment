export interface Task {
  id: string;
  user_id: string;
  title: string;
  description: string;
  due_date: string | null;
  priority: 'High' | 'Medium' | 'Low';
  category: 'Work' | 'Personal' | 'Study' | 'Other';
  completed: boolean;
  created_at: string;
  updated_at: string;
}

export interface User {
  id: string;
  email: string;
}
