/*
  # Task Management System Database Schema

  ## Overview
  Complete database schema for a multi-user task management system with authentication,
  task CRUD operations, and priority/category management.

  ## Tables Created
  
  ### 1. tasks
  Main task storage table containing:
  - `id` (uuid, primary key) - Unique task identifier
  - `user_id` (uuid, foreign key) - Links task to authenticated user
  - `title` (text) - Task name/description
  - `description` (text) - Detailed task information
  - `due_date` (timestamptz) - Task deadline
  - `priority` (text) - High, Medium, or Low priority level
  - `category` (text) - Work, Personal, Study, or Other
  - `completed` (boolean) - Task completion status
  - `created_at` (timestamptz) - Task creation timestamp
  - `updated_at` (timestamptz) - Last modification timestamp

  ## Security Implementation
  
  ### Row Level Security (RLS)
  - RLS enabled on tasks table to ensure data isolation
  - Users can only access their own tasks
  - All operations (SELECT, INSERT, UPDATE, DELETE) require authentication
  - Policies enforce user_id matching for complete data security

  ### Policies Created
  1. **"Users can view own tasks"** - SELECT access restricted to own tasks
  2. **"Users can create own tasks"** - INSERT requires user_id match
  3. **"Users can update own tasks"** - UPDATE restricted to own tasks
  4. **"Users can delete own tasks"** - DELETE restricted to own tasks

  ## Indexes
  - Primary index on id for fast lookups
  - Foreign key index on user_id for efficient user-based queries
  - Composite index on (user_id, due_date) for deadline sorting
  - Composite index on (user_id, priority) for priority filtering

  ## Important Notes
  - Authentication handled by Supabase Auth (auth.users table)
  - All timestamps use timezone-aware types (timestamptz)
  - Default values ensure data consistency
  - Constraints enforce valid priority and category values
*/

-- Create tasks table
CREATE TABLE IF NOT EXISTS tasks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  title text NOT NULL,
  description text DEFAULT '',
  due_date timestamptz,
  priority text CHECK (priority IN ('High', 'Medium', 'Low')) DEFAULT 'Medium',
  category text CHECK (category IN ('Work', 'Personal', 'Study', 'Other')) DEFAULT 'Personal',
  completed boolean DEFAULT false,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Enable RLS
ALTER TABLE tasks ENABLE ROW LEVEL SECURITY;

-- Create RLS policies
CREATE POLICY "Users can view own tasks"
  ON tasks FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create own tasks"
  ON tasks FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own tasks"
  ON tasks FOR UPDATE
  TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own tasks"
  ON tasks FOR DELETE
  TO authenticated
  USING (auth.uid() = user_id);

-- Create indexes for performance
CREATE INDEX IF NOT EXISTS idx_tasks_user_id ON tasks(user_id);
CREATE INDEX IF NOT EXISTS idx_tasks_user_due_date ON tasks(user_id, due_date);
CREATE INDEX IF NOT EXISTS idx_tasks_user_priority ON tasks(user_id, priority);

-- Create trigger to automatically update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_tasks_updated_at
  BEFORE UPDATE ON tasks
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();