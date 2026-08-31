// types/movie.ts
export interface Tag {
  id: string;
  title: string;
  selected: boolean;
}

export interface SelectTagsProps {
  tags: Tag[];
  onTagsChange: (tags: Tag[]) => void;
  title?: string;
}
