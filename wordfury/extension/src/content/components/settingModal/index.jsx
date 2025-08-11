import { Input, Space, Modal, Radio } from "antd";
import "./settingModal.styl";
import { useStore } from "@/store";
import React from "react";
import { useTranslation, Trans } from "react-i18next";

const { TextArea } = Input;

const settingModal = () => {
  const settingModalVisible = useStore((state) => state.settingModalVisible);
  const options = useStore((state) => state.options);
  const setSettingModalVisible = useStore(
    (state) => state.setSettingModalVisible
  );
  const disableWriting = useStore((state) => state.disableWriting);

  const { t } = useTranslation();
  const [value, setValue] = React.useState(1);
  const onChange = (e) => {
    console.log("radio checked", e.target.value);
    setValue(e.target.value);
  };
  const handleOk = () => {
    setSettingModalVisible(false);
    if (value == 1) {
      // Disable until next visit
      if (disableWriting) {
        document.getElementById(
          "walle-writing-entry-btn-mirror-node"
        ).style.display = "none";
        useStore.setState({
          showWritingIconOnce: false,
        });
      } else {
        document.getElementById("icon-container-walle").style.display = "none";
      }
    } else if (value == 2) {
      // Disable for this site
      if (disableWriting) {
        useStore.setState({
          options: {
            ...options,
            writingIconDisableWebsites: [
              ...(options.writingIconDisableWebsites || []),
              window.location.hostname,
            ],
          },
        });
      } else {
        useStore.setState({
          options: {
            ...options,
            disableWebsites: [
              ...(options.disableWebsites || []),
              window.location.hostname,
            ],
          },
        });
      }
    } else {
      // Disable globally
      if (disableWriting) {
        useStore.setState({
          options: { ...options, writingIconDisplay: false },
        });
      } else {
        useStore.setState({
          options: { ...options, sidebarIconDisplay: false },
        });
      }
    }
    useStore.setState({ disableWriting: false });
  };
  const handleCancel = () => {
    setSettingModalVisible(false);
    useStore.setState({ disableWriting: false });
  };
  return (
    <Modal
      title={t("disableConfirmTitle")}
      open={settingModalVisible}
      onOk={handleOk}
      onCancel={handleCancel}
      zIndex={9999}
    >
      <Radio.Group onChange={onChange} value={value}>
        <Space direction="vertical">
          <Radio value={1}>{t("disableConfirm1")}</Radio>
          <Radio value={2}>{t("disableConfirm2")}</Radio>
          <Radio value={3}>{t("disableConfirm3")}</Radio>
        </Space>
      </Radio.Group>
      <p>
        <Trans i18nKey="disableConfirmTip">
          * You can re-enable in
          <span
            style={{
              color: "blue",
              cursor: "pointer",
            }}
            onClick={() => {
              chrome.runtime.sendMessage({ openOptionsPage: true });
            }}
          >
            Options
          </span>
          .
        </Trans>
      </p>
    </Modal>
  );
};

export default settingModal;
