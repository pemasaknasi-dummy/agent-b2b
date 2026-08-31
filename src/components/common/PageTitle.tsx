import { ArrowLeft } from "lucide-react";
import { useNavigate } from "react-router";

interface PageTitleProps {
  pageTitle: string;
  rightSlot?: React.ReactNode;
  backUrl?: string;
  hasBack?: boolean;
}

const PageTitle: React.FC<PageTitleProps> = ({
  pageTitle,
  rightSlot,
  backUrl,
  hasBack = false,
}) => {
  const navigate = useNavigate();
  return (
    <div className="flex flex-wrap items-start flex-col gap-3 mb-6">
      <div className="flex justify-between w-full items-center">
        <div className="flex items-center gap-3">
          {hasBack && (
            <ArrowLeft
              className="cursor-pointer"
              onClick={() => {
                if (backUrl) {
                  navigate(backUrl);
                } else {
                  navigate(-1);
                }
              }}
            />
          )}
          <h2
            className="text-xl font-semibold text-gray-800 dark:text-white/90"
            x-text="pageName"
          >
            {pageTitle}
          </h2>
        </div>
        <div className="flex items-center gap-2">{rightSlot}</div>
      </div>
    </div>
  );
};

export default PageTitle;
