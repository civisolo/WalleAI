import { SettingOutlined } from "@ant-design/icons";
import { useEffect, useState } from "react";
import { useStore } from "@/store";
import "./sidebarSetting.styl";

const SidebarSetting = () => {
  const iframeOpen = useStore((state) => state.iframeOpen);
  const [isOver, setIsOver] = useState(false);
  var isDragging = true;
  var firstTime = 0;
  var lastTime = 0;

  const setIframeOpen = (val) => {
    useStore.setState({
      iframeOpen: val,
    });
  };

  const toggleIframe = () => {
    setIframeOpen(!iframeOpen);
  };

  useEffect(() => {
    var sidebar = document.getElementsByClassName("walle-sidebar-entry-btn")[0];
    sidebar.addEventListener("onMouseLeave", () => {
      setIsOver(false);
    });
  }, []);

  useEffect(() => {
    console.log("iframeOpen", iframeOpen);
    var sidebar = document.getElementsByClassName("walle-sidebar-entry-btn")[0];
    if (sidebar) {
      sidebar.style.right = iframeOpen ? "365px" : "-35px";
    }
    const iframe = document.getElementById("walle-sidebar-iframe");
    iframe.style.width = iframeOpen ? "400px" : "0px";

    var iconClose = document.getElementById("icon-close");
    iconClose.style.display = "none";
  }, [iframeOpen]);

  useEffect(() => {
    if (!iframeOpen) {
      if (isOver) {
        animateRight(
          document.getElementsByClassName("walle-sidebar-entry-btn")[0],
          0,
          200
        );
        document.getElementById("icon-close").style.display = "block";
      } else {
        animateRight(
          document.getElementsByClassName("walle-sidebar-entry-btn")[0],
          -35,
          200
        );
        document.getElementById("icon-close").style.display = "none";
      }
    }
  }, [isOver]);

  const animateRight = (element, targetRight, duration) => {
    var startRight = parseInt(element.style.right) || 0;
    var startTime = null;

    function step(timestamp) {
      if (!startTime) startTime = timestamp;
      var progress = timestamp - startTime;
      var percentage = Math.min(progress / duration, 1);
      var currentRight = startRight + (targetRight - startRight) * percentage;
      element.style.right = currentRight + "px";
      if (percentage < 1) {
        window.requestAnimationFrame(step);
      }
    }

    window.requestAnimationFrame(step);
  };

  return (
    <div
      onMouseLeave={() => {
        console.log("leave");
        setIsOver(false);
      }}
    >
      <div className="float-btn-box">
        <div
          id="icon-container-walle"
          style={{
            right: "0px",
            width: "100px",
            height: "40px",
            padding: "0 10px",
            boxSizing: "border-box",
            borderRadius: "32px",
            border: "1px solid #f4f6f8",
            backgroundColor: "#fff",
            boxShadow: "0 0 3px rgba(0, 0, 0, 0.5)",
            transition: "all 0.2s ease-in-out",
            zIndex: 1,
            marginRight: "-21px",
            position: "relative",
            cursor: "pointer",
          }}
          onClick={() => {
            console.log("click");
            console.log("isDragging", isDragging);
            if (!isDragging) toggleIframe();
          }}
          onMouseEnter={() => {
            setIsOver(true);
          }}
          onMouseDown={(e) => {
            e.preventDefault();
            firstTime = new Date().getTime();
            var sidebar = document.getElementsByClassName(
              "walle-sidebar-entry-btn"
            )[0];
            var disY = e.clientY - sidebar.offsetTop;
            document.onmousemove = function (e) {
              e.preventDefault();
              var top = e.clientY - disY;
              sidebar.style.top = top + "px";
            };
            document.onmouseup = function (e) {
              e.preventDefault();
              lastTime = new Date().getTime();
              if (lastTime - firstTime < 200) {
                isDragging = false;
              }
              console.log("up");
              document.onmousemove = null;
              document.onmouseup = null;
            };
          }}
        >
          <img
            src={
              import.meta.env.MODE === "development"
                ? "/icon.png"
                : chrome.runtime.getURL("icon.png")
            }
            alt="Icon"
            style={{
              height: "30px",
              // display: "block",
              margin: "4px 5px 0 0",
              float: "left",
              width: "auto",
            }}
          />
          <span
            id="shortcut-key-walle"
            style={{
              fontSize: "18px",
              lineHeight: "30px",
              fontWeight: "500",
              color: "rgb(74,84,235)",
              margin: "5px 0 0 0",
              float: "left",
            }}
          >
            ⌘E
          </span>
          <span
            id="icon-close"
            onClick={(e) => {
              e.stopPropagation();
              // 弹出设置框
              useStore.setState({
                settingModalVisible: true,
              });
            }}
          >
            ✕
          </span>
        </div>
      </div>
      <div
        className="tools-box"
        style={{
          position: "absolute",
          width: "48px",
          padding: "10px 4px",
          flexDirection: "column",
          display: !iframeOpen && isOver ? "flex" : "none",
          right: "0px",
        }}
      >
        <div
          className="bot"
          style={{
            position: "relative",
            width: "100%",
            display: "flex",
            flexDirection: "column",
            alignItems: "center",
            gap: "12px",
          }}
          onClick={() => {
            chrome.runtime.sendMessage({ openOptionsPage: true });
          }}
        >
          <div className="setting-menu">
            <SettingOutlined />
          </div>
        </div>
      </div>
    </div>
  );
};

export default SidebarSetting;
