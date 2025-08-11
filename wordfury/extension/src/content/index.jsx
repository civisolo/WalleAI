import ReactDOM from "react-dom/client";
import MainModal from "@/content/components/mainModal";
import { useStore, useDialogVisible } from "@/store";
import "./content.styl";
import { useUpdateEffect } from "ahooks";
import { useEffect, useState } from "react";
import { Readability } from "@mozilla/readability";
import SettingModal from "./components/settingModal";
import SidebarSetting from "./components/sidebarSetting";
import i18n from "@/i18n";
import { ConfigProvider } from "antd";
import zhCN from "antd/locale/zh_CN";
import enUS from "antd/locale/en_US";

function Content() {
  const dialogVisible = useDialogVisible();
  const options = useStore((state) => state.options);
  const [locale, setLocale] = useState(zhCN);
  const userId = useStore((state) => state.userId);

  useEffect(() => {
    if (i18n.language === "zh-CN" || i18n.language === "zh") {
      setLocale(zhCN);
    } else {
      setLocale(enUS);
    }
    useStore.setState({ interfaceLng: i18n.language });
  }, [i18n.language]);

  useEffect(() => {
    if (!chrome.storage) {
      return;
    }
    chrome.storage.local.get("options", (data) => {
      if (data.options != undefined) {
        useStore.setState({ options: data.options });
      }
    });
    chrome.storage.onChanged.addListener((changes, areaName) => {
      if (areaName === "local" && changes.options) {
        console.log("options changed", changes.options.newValue);
        useStore.setState({ options: { ...changes.options.newValue } });
      }
    });
  }, []);
  useUpdateEffect(() => {
    console.log("options useUpdateEffect", options);
    chrome.storage?.local.set({ options: options });
    if (options) {
      if (
        options.sidebarIconDisplay === false ||
        (options.disableWebsites &&
          options.disableWebsites.includes(window.location.hostname))
      ) {
        document.getElementById("icon-container-walle").style.display = "none";
      } else {
        document.getElementById("icon-container-walle").style.display = "block";
      }
      var btn = document.getElementById("walle-writing-entry-btn-mirror-node");
      if (
        options.writingIconDisplay === false ||
        (options.writingIconDisableWebsites &&
          options.writingIconDisableWebsites.includes(window.location.hostname))
      ) {
        if (btn) btn.style.display = "none";
      } else {
        if (btn) btn.style.display = "block";
      }
    }
  }, [options]);
  useEffect(() => {
    var btn = document.getElementById("walle-writing-entry-btn-mirror-node");
    console.log(userId, btn);
    if (btn) {
      btn.style.display = !userId ? "none" : "block";
    }
  }, [userId]);
  // return dialogVisible ? <MainModal /> : null;
  return (
    <ConfigProvider locale={locale}>
      <div className="CRX-content">
        {/* <div
          className="content-entry"
          onClick={() => {
            console.log(11);
            useStore.setState({
              dialogType: "writing",
              dialogVisible: true,
              top: 0,
              left: 260,
            });
          }}
        ></div> */}
        <MainModal />
        <SettingModal />
      </div>
    </ConfigProvider>
  );
}

const app = document.createElement("div");
app.id = "walle-content-root";
// 将刚创建的div插入body最后
document.body.appendChild(app);
// 将ReactDOM插入刚创建的div
const crxContainer = ReactDOM.createRoot(
  document.getElementById("walle-content-root")
);
crxContainer.render(<Content />);

/* eslint-disable no-unused-vars */
console.log = function () {};
console.log("side-panel script loaded");
var documentClone = document.cloneNode(true);
// eslint-disable-next-line no-undef
var article = new Readability(documentClone).parse();
if (article) {
  chrome.runtime.sendMessage({ action: "showBadge" });
} else {
  chrome.runtime.sendMessage({ action: "hideBadge" });
}
console.log(article);
chrome.runtime.onMessage?.addListener(function (msg, sender) {
  console.log("tab:", msg);
  var data = JSON.parse(msg);
  if (data.action == "toggle") {
    console.log("message received");
    chrome.runtime.sendMessage(
      JSON.stringify({
        action: "getTab",
        data: {
          content: article ? article.textContent : "",
        },
      }),
      (res) => {
        // 答复
        // alert(res)
      }
    );
    useStore.setState({ iframeOpen: !useStore.getState().iframeOpen });
    chrome.runtime.sendMessage({ action: "hideBadge" });
  } else if (data.action != "urlget") {
    useStore.setState({ iframeOpen: !useStore.getState().iframeOpen });
    chrome.runtime.sendMessage({ action: "hideBadge" });
  }
});

var iframe = document.createElement("iframe");
iframe.style.background = "black";
iframe.style.height = "100%";
iframe.style.width = "0px";
iframe.style.position = "fixed";
iframe.style.top = "0px";
iframe.style.right = "0px";
iframe.style.zIndex = "9000000000000000000";
iframe.style.border = "0px";
iframe.style.boxShadow = "-3px 0 3px -3px rgba(0, 0, 0, 0.5)";
iframe.allow = "clipboard-read; clipboard-write";
iframe.src = chrome.runtime.getURL("index.html");
iframe.id = "walle-sidebar-iframe";
document.body.appendChild(iframe);

var sidebarEntryBtn = document.createElement("div");
sidebarEntryBtn.className = "walle-sidebar-entry-btn";
sidebarEntryBtn.style = `
position: fixed;
top: 85%;
right: 0px;
z-index: 99999;
transform: translateY(-50%);
`;
document.body.appendChild(sidebarEntryBtn);

ReactDOM.createRoot(sidebarEntryBtn).render(<SidebarSetting />);

// 监听鼠标抬起事件来捕获选中的文本
document.addEventListener("mouseup", function () {
  const selectedText = window.getSelection().toString().trim();
  if (selectedText.length > 0) {
    // 用户选中了文本
    console.log("Selected text:", selectedText);
    // 获取选中文本的坐标和宽高
    const selection = window.getSelection();
    const range = selection.getRangeAt(0);
    const rect = range.getBoundingClientRect();
    const x = rect.left + window.screenX;
    const y = rect.top + window.screenY;
    const width = rect.width;
    const height = rect.height;
    console.log(rect, x, y);
    // 发送到后台脚本或执行其他操作
    chrome.runtime.sendMessage(
      JSON.stringify({
        action: "textSelected",
        q: selectedText,
        location: {
          top: y + height,
          left: x + width / 2,
        },
      })
    );
  }
});

// 监听点击事件来检测取消选中的动作
document.addEventListener("click", function () {
  const selectedText = window.getSelection().toString().trim();
  if (selectedText.length === 0) {
    // 没有文本被选中，可能是用户点击空白处取消了选中
    console.log("Selection cleared.");
    // 发送到后台脚本或执行其他操作
    chrome.runtime.sendMessage(
      JSON.stringify({
        action: "selectionCleared",
      })
    );
  }
});

document.addEventListener("visibilitychange", function () {
  if (document.visibilityState === "hidden") {
    // 用户切换到了其他标签页
    console.log("Tab switched.");
    // 发送到后台脚本或执行其他操作
    chrome.runtime.sendMessage(
      JSON.stringify({
        action: "tabSwitched",
      })
    );
  } else {
    // 用户切换回了当前标签页
    console.log("Tab switched back.");
    var isIframeOpen = useStore.getState().iframeOpen;
    // 发送到后台脚本或执行其他操作
    if (isIframeOpen) {
      chrome.runtime.sendMessage(
        JSON.stringify({
          action: "tabSwitchedBack",
        })
      );
    }
  }
});

const writeElement = document.createElement("span");
writeElement.id = "walle-writing-entry-btn-root";
writeElement.className = "walle-widget";
writeElement.style =
  "position: absolute; left: 0px; top: 0px; pointer-events: none; z-index: 2147483647;";
writeElement.innerHTML = `
  <div class="">
    <div style="top: 0px; left: 0px; position: absolute">
      <style>
        .walle-writing-entry-btn-wrapper {
          position: absolute;
          right: 1px;
          bottom: 1px;
          pointer-events: all;
          cursor: pointer;
          user-select: none;
          -webkit-user-drag: none;
        }
        .walle-writing-entry-btn {
          display: flex;
          flex-direction: row;
          justify-content: center;
          align-items: center;
          background: transparent;
          transition: all ease 0.2s;
          border-radius: 20px;
          border: 1px solid transparent;
        }
        .walle-writing-clickable-item {
          cursor: pointer;
          user-select: none;
          -webkit-user-drag: none;
          display: flex;
          flex-direction: row;
          justify-content: center;
          align-items: center;
          padding: 0 4px;
          height: 26px;
          color: #a0a0a0;
        }
        .walle-writing-clickable-item.walle-writing-first {
          border-top-left-radius: 20px;
          border-bottom-left-radius: 20px;
        }
        .walle-writing-clickable-item.walle-writing-last {
          border-top-right-radius: 20px;
          border-bottom-right-radius: 20px;
        }
        .walle-writing-clickable-item:hover {
          color: #3872e0;
        }
        .walle-writing-divider {
          background-color: #eeeeee;
          min-width: 1px;
          height: 12px;
        }
  
        .walle-writing-entry-btn:hover {
          background: #ffffff;
          border: 1px solid rgba(115, 114, 120, 0.15);
        }
  
        .walle-writing-caret {
          width: 1.5px;
          background-color: #3872e0;
          pointer-events: none;
          position: absolute;
          border-radius: 1px;
        }
        .walle-writing-caret-head {
          background-color: #3872e0;
          width: 6px;
          height: 6px;
          border-radius: 6px;
          position: absolute;
          left: -2.25px;
        }
        @media print {
          .walle-writing-entry-btn {
            display: none;
          }
        }
      </style>
      <div
        id="walle-writing-entry-btn-mirror-node"
      >
      </div>
    </div>
  </div>
    `;

const writingBtn = document.createElement("div");
writingBtn.id = "walle-writing-entry-btn";
writingBtn.className = "walle-writing-entry-btn-wrapper";
writingBtn.style ="display: inline-flex; opacity: 1";
writingBtn.innerHTML = `<div class="walle-writing-entry-btn">
<span
 class="walle-writing-clickable-item walle-writing-first" 
 style="display:none;">
<svg class="icon-PIRQLq" width="18" height="18" fill="none" viewBox="0 0 16 16" style="min-width: 18px; min-height: 18px;"><g><path stroke-linejoin="round" stroke-linecap="round" stroke-width="1.2" stroke="currentColor" d="M8 3v4.75M11 3.39a5.5 5.5 0 1 1-6 0" data-follow-stroke="#637381"></path></g></svg></span>
  <span class="walle-writing-clickable-item walle-writing-last">
    <img
      src=""
      alt=""
      style="width: 24px; height: 24px; -webkit-user-drag: none"
    />
  </span>
  </div>`;

const img = writingBtn.querySelector("img");
img.src = chrome.runtime?.getURL("icon.png");
const last = writingBtn.querySelector(".walle-writing-last");
last.addEventListener("click", function () {
  var textarea = writeElement.parentElement.querySelector("textarea");
  if (!textarea) {
    textarea = writeElement.parentElement.querySelector("div[role='textbox']");
  }
  console.log("textarea", textarea, textarea.attributes);
  var tagOfListener = "";
  for (var i = 0; i < textarea.attributes.length; i++) {
    // console.log(textarea.attributes[i].name)
    if (textarea.attributes[i].name.startsWith("data-walle-add-listener_")) {
      tagOfListener = textarea.attributes[i].name;
      break;
    }
  }
  console.log("tagOfListener", tagOfListener);
  var rect = writingBtn.getBoundingClientRect();
  console.log("rect", rect, rect.left);
  const left = rect.left - 260 + rect.width;
  var top = rect.top - 300 + rect.height;
  if(top < 0) {
    top = 0;
  }
  useStore.setState({
    left: left,
    top: top,
    dialogType: "writing",
    currentTA: tagOfListener,
    dialogVisible: true,
  });
});
const close = writingBtn.querySelector(".walle-writing-first");
writingBtn.addEventListener("mouseover", function () {
  console.log("hover");
  console.log(close);
  close.style.display = "flex";
});
writingBtn.addEventListener("mouseout", function () {
  console.log("out");
  close.style.display = "none";
});
close.addEventListener("click", function () {
  console.log("close");
  useStore.setState({
    settingModalVisible: true,
    disableWriting: true,
  });
});

window.addEventListener("load", () => {
  setTimeout(() => {
    chrome.runtime.sendMessage(
      JSON.stringify({
        action: "getUser",
      }),
      (res) => {
        if (res) {
          console.log("res", res);
          useStore.setState({
            userId: res.userId,
            language: res.language,
          });
        }
      }
    );
  }, 2000);
  var textarea = document.querySelector("textarea");
  if (textarea) {
    monitorTextarea(textarea);
  }
});

addObservers(document.body);
function addObservers(context) {
  const mutationObserver = new MutationObserver((mutations) => {
    for (let mutation of mutations) {
      var addedNodes = mutation.addedNodes;
      var removedNodes = mutation.removedNodes;
      addedNodes.forEach(function (node) {
        if (node.nodeType === Node.ELEMENT_NODE) {
          if (node.shadowRoot) {
            addObservers(node.shadowRoot);
          } else {
            handleNode(node);
          }
        }
      });
      removedNodes.forEach(function (node) {
        if (node.nodeName === "TEXTAREA") {
          // 处理被删除的 textarea
        }
      });
      if (mutation.type === "attributes" && mutation.attributeName === "role") {
        handleNode(mutation.target);
      }
    }
  });

  // 监听元素位置变化
  mutationObserver.observe(context, {
    childList: true,
    subtree: true,
    attributes: true,
  });
}

function monitorTextarea(textarea) {
  // 如果textarea没有显示在界面中，不处理
  if (textarea.offsetWidth == 0 && textarea.offsetHeight == 0) {
    return;
  }
  if (textarea.offsetHeight < 25) {
    return;
  }
  const walleWritingEntryBtnMirrorNode = writeElement.querySelector(
    "#walle-writing-entry-btn-mirror-node"
  );
  const handleFocus = () => {
    console.log("textarea focused");
    setTimeout(() => {
      writeElement.remove();
      settingWriteElement(walleWritingEntryBtnMirrorNode, textarea);
      textarea.parentElement.appendChild(writeElement);
    }, 500);
  };
  textarea.addEventListener("focus", handleFocus);

  // 创建 ResizeObserver 实例
  const resizeObserver = new ResizeObserver((entries) => {
    for (let entry of entries) {
      const target = entry.target;
      const { width, height } = target.getBoundingClientRect();
      walleWritingEntryBtnMirrorNode.style.width = width + "px";
      walleWritingEntryBtnMirrorNode.style.height = height + "px";
    }
  });

  // 监听元素尺寸变化

  resizeObserver.observe(textarea);

  // 监听显示状态变化
  var observer = new IntersectionObserver(function (entries) {
    entries.forEach(function (entry) {
      if (entry.isIntersecting) {
        console.log("textarea is visible");
        // 处理显示的 textarea
        // 如果存在，删除
        setTimeout(() => {
          writeElement.remove();
          settingWriteElement(walleWritingEntryBtnMirrorNode, textarea);
          textarea.parentElement.appendChild(writeElement);
        }, 500);
      } else {
        console.log("textarea is invisible");
        // 处理隐藏的 textarea
        writeElement.remove();
      }
    });
  });

  // 配置 IntersectionObserver
  var config = { root: null, threshold: 0 };

  // 监视 textarea 的显示状态
  observer.observe(textarea, config);
}

function settingWriteElement(walleWritingEntryBtnMirrorNode, textarea) {
  walleWritingEntryBtnMirrorNode.style =
    "box-sizing: border-box; border: 1px solid transparent; border-radius: 10px;position: absolute; pointer-events: none; overflow: hidden;";
  // console.log("textarea.offsetParent.position", textarea.offsetParent.position);
  walleWritingEntryBtnMirrorNode.style.top = textarea.offsetTop + "px";
  walleWritingEntryBtnMirrorNode.style.left = textarea.offsetLeft + "px";
  walleWritingEntryBtnMirrorNode.style.width = textarea.offsetWidth + "px";
  walleWritingEntryBtnMirrorNode.style.height = textarea.offsetHeight + "px";

  const computedStyle = window.getComputedStyle(textarea);
  walleWritingEntryBtnMirrorNode.style.paddingTop = computedStyle.paddingTop;
  walleWritingEntryBtnMirrorNode.style.paddingRight =
    computedStyle.paddingRight;
  walleWritingEntryBtnMirrorNode.style.paddingBottom =
    computedStyle.paddingBottom;
  walleWritingEntryBtnMirrorNode.style.paddingLeft = computedStyle.paddingLeft;
  walleWritingEntryBtnMirrorNode.style.marginTop = computedStyle.marginTop;
  walleWritingEntryBtnMirrorNode.style.marginRight = computedStyle.marginRight;
  walleWritingEntryBtnMirrorNode.style.marginBottom =
    computedStyle.marginBottom;
  walleWritingEntryBtnMirrorNode.style.marginLeft = computedStyle.marginLeft;

  if(window.location.hostname != "mail.google.com"){
    walleWritingEntryBtnMirrorNode.appendChild(writingBtn);
  }

  let tagOfListener = window.crypto
    .getRandomValues(new Uint32Array(1))[0]
    .toString(36)
    .substring(2);
  const isSet = Object.values(textarea.attributes).find((v) => {
    if (v.name.startsWith("data-walle-add-listener_")) {
      return v.name;
    }
  });
  console.log("isSet", isSet, tagOfListener);
  if (!isSet) {
    textarea.setAttribute("data-walle-add-listener_" + tagOfListener, "true");
  }
  const userId = useStore.getState().userId;
  const options = useStore.getState().options;
  const showWritingIconOnce = useStore.getState().showWritingIconOnce;
  console.log("userId", userId);
  if (!userId || options.writingIconDisplay == false || showWritingIconOnce == false) {
    console.log("set display none");
    walleWritingEntryBtnMirrorNode.style.display = "none";
  } else {
    walleWritingEntryBtnMirrorNode.style.display = "block";
  }
}

function handleNode(node) {
  // if (node.nodeName == "DIV") {
  //   // console.log("TEXTAREA", node);
  // }
  if (
    (node.nodeName === "TEXTAREA" ||
      (node.nodeName == "DIV" && node.getAttribute("role") === "textbox")) &&
    !isHidden(node)
  ) {
    console.log("Found textarea:", node);
    if (node.closest("#walle-content-root") == null) {
      monitorTextarea(node);
    }
  } else if (
    node.nodeName == "DIV" &&
    node.getAttribute("role") === "button" &&
    node.getAttribute("aria-label") != null &&
    node.getAttribute("aria-label").indexOf("Enter") != -1
  ) {
    console.log("enter", node);
    if (window.location.hostname == "mail.google.com") {
      var table = node.closest("table");
      writingBtn.style.position = "absolute";
      writingBtn.style.right = "12px";
      writingBtn.style.bottom = "64px";
      table.parentNode.appendChild(writingBtn);
    }
  } else if (node.hasChildNodes()) {
    for (let child of node.childNodes) {
      if (child.nodeType === Node.ELEMENT_NODE) {
        handleNode(child);
      }
    }
  }
}

function isHidden(node) {
  var computedStyle = window.getComputedStyle(node); // 获取元素的计算样式

  var hidden =
    computedStyle.getPropertyValue("display") === "none" ||
    computedStyle.getPropertyValue("visibility") === "hidden" ||
    computedStyle.getPropertyValue("opacity") === "0" ||
    computedStyle.getPropertyValue("height") === "0" ||
    computedStyle.getPropertyValue("overflow") === "hidden";

  return hidden;
}
