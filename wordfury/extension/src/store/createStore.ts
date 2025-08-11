/*
 * @Description: 
 * @Author: ymx
 * @Date: 2024-01-29 17:18:46
 * @LastEditors: ymx
 * @LastEditTime: 2024-01-31 10:11:39
 */
import { create } from "zustand";

import type { State } from "./initialState";
import { initialState } from "./initialState";

interface Action {
  
}

export type Store = State & Action;

export const useStore = create<Store>()((set, get) => ({
  ...initialState,

  reset: () => set(initialState),
  setDialogVisible: (dialogVisible: boolean) => set({ dialogVisible }),
  setSettingModalVisible: (settingModalVisible: boolean) => set({ settingModalVisible }),
}));
