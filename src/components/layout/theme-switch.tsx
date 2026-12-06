"use client";

import { Moon, Sun } from "lucide-react";
import { useTheme } from "next-themes";
import { Button } from "@/components/ui/button";
import { useTranslate } from "@/i18n/use-translate";

export function ThemeSwitch() {
  const { resolvedTheme, setTheme } = useTheme();
  const { t } = useTranslate();
  const dark = resolvedTheme === "dark";

  return (
    <Button
      type="button"
      variant="outline"
      size="icon"
      aria-label={t("Dark mode")}
      title={t("Dark mode")}
      onClick={() => setTheme(dark ? "light" : "dark")}
    >
      <Sun className="hidden dark:block" />
      <Moon className="dark:hidden" />
    </Button>
  );
}
