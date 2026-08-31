import { BarChart3, Database, FileQuestion } from 'lucide-react';

interface EmptyStateProps {
  title: string;
  description: string;
  type?: 'no-data' | 'coming-soon' | 'error';
}

export function EmptyState({ title, description, type = 'no-data' }: EmptyStateProps) {
  const getIcon = () => {
    switch (type) {
      case 'coming-soon':
        return <Database className="h-12 w-12 text-muted-foreground/50" />;
      case 'error':
        return <FileQuestion className="h-12 w-12 text-destructive/50" />;
      default:
        return <BarChart3 className="h-12 w-12 text-muted-foreground/50" />;
    }
  };

  return (
    <div className="empty-state flex flex-col items-center justify-center bg-white p-5 rounded-2xl">
      {getIcon()}
      <h3 className="mt-4 text-lg font-semibold text-foreground">{title}</h3>
      <p className="mt-2 text-sm text-muted-foreground text-center max-w-xs">
        {description}
      </p>
    </div>
  );
}