/*
 * @Description:
 * @Author: ymx
 * @Date: 2024-01-29 17:18:46
 * @LastEditors: ymx
 * @LastEditTime: 2024-02-27 17:54:09
 */

export type State = {
  top: number;
  left: number;
  dialogType: string;
  dialogVisible: boolean;
  userId: string;
  currentTA: string;
  language: string;
  interfaceLng: string;
  settingModalVisible: boolean;
  disableWriting: boolean;
  showWritingIconOnce: boolean;
  iframeOpen: boolean;
  options: {
    sidebarIconDisplay: boolean;
    disableWebsites: string[];
    writingIconDisplay: boolean;
    writingIconDisableWebsites: string[];
  }
};

export const initialState: State = {
  top: 0,
  left: 0,
  dialogType: "",
  dialogVisible: false,
  userId: "",
  language: "English",
  interfaceLng: "en",
  currentTA:"",
  settingModalVisible: false,
  disableWriting: false,
  showWritingIconOnce: true,
  iframeOpen: false,
  options: {
    sidebarIconDisplay: true,
    disableWebsites: [],
    writingIconDisplay: true,
    writingIconDisableWebsites: []
  }
};
