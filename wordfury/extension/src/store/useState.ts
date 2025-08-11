import { useStore } from "./createStore";

export const useTop = () => useStore((state) => state.top);
export const useLeft = () => useStore((state) => state.left);
export const useDialogType = () => useStore((state) => state.dialogType);
export const useDialogVisible = () => useStore((state) => state.dialogVisible);
export const useCurrentTA = () => useStore((state) => state.currentTA);