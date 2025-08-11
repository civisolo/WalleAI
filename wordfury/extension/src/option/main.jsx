import React, { useEffect, useState } from "react";
import ReactDOM from "react-dom/client";
import { Suspense } from "react";
import { ConfigProvider } from "antd";
// 引入Ant Design中文语言包
import zhCN from "antd/locale/zh_CN";
import enUS from "antd/locale/en_US";

// 全局样式
import "@/common/styles/frame.styl";
import App from "./app";
import i18n from "@/i18n.js";

const Main = () => {
  const [locale, setLocale] = useState(zhCN);
  useEffect(() => {
    const lang = i18n.language;
    if (lang === "zh" || lang === "zh-CN") {
      setLocale(zhCN);
    } else {
      setLocale(enUS);
    }
  }, [i18n.language]);
  return (
    <ConfigProvider locale={locale}>
      <Suspense fallback="loading">
        <App />
      </Suspense>
    </ConfigProvider>
  );
};
ReactDOM.createRoot(document.getElementById("root")).render(<Main />);
