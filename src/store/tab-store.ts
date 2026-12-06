import { create } from "zustand";
import { OFFICE_TABS_KEY } from "@/lib/constants";
import { applyPath, readOfficeTabs, withoutTab, type OfficeTab } from "@/lib/office-tabs";

interface TabState {
  tabs: OfficeTab[];
  ready: boolean;
  sync: (pathname: string) => void;
  close: (key: string) => string;
  clear: () => void;
}

function read() {
  if (typeof window === "undefined") return [];
  try {
    return readOfficeTabs(JSON.parse(window.sessionStorage.getItem(OFFICE_TABS_KEY) ?? "[]"));
  } catch {
    return [];
  }
}

function write(tabs: OfficeTab[]) {
  if (typeof window === "undefined") return;
  window.sessionStorage.setItem(OFFICE_TABS_KEY, JSON.stringify(tabs));
}

export const useTabStore = create<TabState>((set, get) => ({
  tabs: [],
  ready: false,
  sync: (pathname) => {
    const base = get().ready ? get().tabs : read();
    const tabs = applyPath(base, pathname);
    if (get().ready && tabs === base) return;
    set({ tabs, ready: true });
    write(tabs);
  },
  close: (key) => {
    const result = withoutTab(get().tabs, key);
    set({ tabs: result.tabs, ready: true });
    write(result.tabs);
    return result.next;
  },
  clear: () => {
    set({ tabs: [], ready: true });
    write([]);
  },
}));
