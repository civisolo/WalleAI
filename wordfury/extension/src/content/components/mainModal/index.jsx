/* eslint-disable @typescript-eslint/no-unused-vars */
import { useState, useEffect, useImperativeHandle, forwardRef } from "react";
import {
  Button,
  Card,
  Flex,
  message,
  Input,
  List,
  Space,
  Typography,
} from "antd";
import {
  CloseOutlined,
  LeftOutlined,
  SendOutlined,
  LoadingOutlined,
} from "@ant-design/icons";
import { apiReqs, streamFetch } from "@/api";
import "./mainModal.styl";
import {
  useStore,
  useTop,
  useLeft,
  useDialogVisible,
  useCurrentTA,
} from "@/store";
import {
  useFloating,
  useDismiss,
  useInteractions,
  flip,
  shift,
  inline,
  size,
  autoUpdate,
} from "@floating-ui/react";
import { generateMongooseObjectId } from "@/utils";
import React from "react";
import { useTranslation, Trans } from "react-i18next";
import i18n from "@/i18n";
import { writePromptsZh, writePromptsEn } from "@/common/prompts";

const { TextArea } = Input;

function MainModal() {
  const { t } = useTranslation();
  const [templateList, setTemplateList] = useState(writePromptsZh);
  const [showViewType, setShowViewType] = useState("default"); // default, template, result
  const [currentTemplate, setCurrentTemplate] = useState(null);
  const [loading, setLoading] = useState(false);
  const [resultList, setResultList] = useState([]);
  const [isDrag, setIsDrag] = useState(false);
  const [dragOffset, setDragOffset] = useState({ x: 0, y: 0 });
  const [roomId, setRoomId] = useState("");
  const isDragRef = React.useRef(isDrag);
  const dragOffsetRef = React.useRef(dragOffset);
  const top = useTop();
  const left = useLeft();
  const isOpen = useDialogVisible();
  const interfaceLng = useStore((state) => state.interfaceLng);
  const setIsOpen = useStore((state) => state.setDialogVisible);
  const { refs, floatingStyles, context, x, y } = useFloating({
    placement: "top",
    open: isOpen,
    onOpenChange: (open, event, reason) => {
      // console.log("onOpenChange", open, event, reason);
      if (reason === "outside-press") {
        return;
      }
      setIsOpen(open);
    },
    middleware: [inline(), flip(), shift()],
    whileElementsMounted: autoUpdate,
  });
  const dismiss = useDismiss(context);

  const { getFloatingProps } = useInteractions([dismiss]);

  useEffect(() => {
    if (y <= 0) {
      refs.setReference({
        getBoundingClientRect: () => {
          return {
            width: 0,
            height: 0,
            x: x + 260,
            y: 0,
            left: x + 260,
            right: x + 260,
            top: 0,
            bottom: 0,
          };
        },
        getClientRects: () => [
          {
            width: 0,
            height: 0,
            x: x + 260,
            y: 0,
            left: x + 260,
            right: x + 260,
            top: 0,
            bottom: 0,
          },
        ],
      });
    }
  }, [x, y]);

  useEffect(() => {
    if (interfaceLng.startsWith("zh")) {
      setTemplateList(writePromptsZh);
    } else {
      setTemplateList(writePromptsEn);
    }
  }, [interfaceLng]);

  useEffect(() => {
    function handleMouseUp(event) {
      if (refs.floating.current?.contains(event.target)) {
        return;
      }

      setTimeout(() => {
        const selection = window.getSelection();
        const range =
          typeof selection?.rangeCount === "number" && selection.rangeCount > 0
            ? selection.getRangeAt(0)
            : null;

        if (selection?.isCollapsed) {
          console.log("selection is collapsed");
          setIsOpen(false);
          return;
        }

        if (range) {
          refs.setReference({
            getBoundingClientRect: () => range.getBoundingClientRect(),
            getClientRects: () => range.getClientRects(),
          });
          setIsOpen(true);
        }
      });
    }

    function handleMouseDown(event) {
      if (refs.floating.current?.contains(event.target)) {
        return;
      }

      if (window.getSelection()?.isCollapsed) {
        console.log("selection is collapsed11");
        setIsOpen(false);
      }
    }
    console.log("refs", refs);

    // window.addEventListener("mouseup", handleMouseUp);
    // window.addEventListener("mousedown", handleMouseDown);

    return () => {
      // window.removeEventListener("mouseup", handleMouseUp);
      // window.removeEventListener("mousedown", handleMouseDown);
    };
  }, [refs, isOpen]);
  const generateBoundingClientRect = () => {
    return {
      width: 0,
      height: 0,
      x: left,
      y: top > 300 ? top + 300 : top,
      left: left,
      right: left,
      top: top > 300 ? top + 300 : top,
      bottom: top > 300 ? top + 300 : top,
    };
  };
  useEffect(() => {
    console.log("isOpen", isOpen, left, top);
    if (!isOpen) {
      return;
    }

    setTimeout(() => {
      refs.setReference({
        getBoundingClientRect: () => generateBoundingClientRect(),
        getClientRects: () => [generateBoundingClientRect()],
      });
      setIsOpen(true);
    });
  }, [isOpen, left, top, refs]);

  useEffect(() => {
    if (isOpen) {
      document.addEventListener("mousemove", handleMouseMove);
      document.addEventListener("mouseup", handleMouseUp);
    } else {
      console.log("removeEventListener");
      document.removeEventListener("mousemove", handleMouseMove);
      document.removeEventListener("mouseup", handleMouseUp);
      setShowViewType("default");
      setResultList([]);
    }
  }, [isOpen]);

  const handleTemplateClick = (item) => {
    setShowViewType("template");
    setCurrentTemplate(item);
  };

  const handleStream = async (roomId, value, template) => {
    console.log(value, template);
    if (!value) {
      return;
    }
    setShowViewType("result");
    roomId = roomId ? roomId : generateMongooseObjectId();
    if (roomId) {
      setRoomId(roomId);
    } else {
      setRoomId(generateMongooseObjectId());
    }
    console.log("roomId", roomId);
    const data = {
      title: value,
      role:
        "你是一个写作助手，你会根据我提供的主题和描述，生成一个段落，并用" +
        useStore.getState().language +
        "语言输出这段文字。",
      prompt:
        "主题为：" + (template ? template.title + "描述为：" + value : value),
      room_id: roomId,
      model: "gpt3.5",
      language: useStore.getState().language,
    };
    console.log("data: ", data, template);
    const config = {
      data: data,
      userId: useStore.getState().userId,
    };
    setLoading(true);
    console.log("config", config);
    const res = streamFetch(config);
    var results = JSON.parse(JSON.stringify(resultList));
    results.push({ title: value, content: "" });
    for await (const chunk of res) {
      setLoading(false);
      let last = results[results.length - 1].content + chunk;
      results[results.length - 1].content = last;
      setResultList([...results]);
    }
  };

  const handleClose = () => {
    setIsOpen(false);
    useStore.setState({ left: -1, top: -1 });
    setShowViewType("default");
  };

  const handleMouseMove = (e) => {
    // console.log("handleMouseMove", e.clientX, e.clientY, dragOffsetRef.current.x, dragOffsetRef.current.y);

    var x = e.clientX - dragOffsetRef.current.x + 260;
    var y = e.clientY - dragOffsetRef.current.y;
    // console.log(x, y, window.innerWidth, window.innerHeight, 520, 400)
    if (x <= 0) {
      x = 0;
    }
    if (refs.floating.current && y >= refs.floating.current.clientHeight) {
      y = y + refs.floating.current.clientHeight;
    }
    if (y >= window.innerHeight) {
      y = window.innerHeight;
    }
    if (y <= 0) {
      y = 0;
    }
    if (isDragRef.current) {
      refs.setReference({
        getBoundingClientRect: () => {
          return {
            width: 0,
            height: 0,
            x: x,
            y: y,
            left: x,
            right: x,
            top: y,
            bottom: y,
          };
        },
        getClientRects: () => [
          {
            width: 0,
            height: 0,
            x: x,
            y: y,
            left: x,
            right: x,
            top: y,
            bottom: y,
          },
        ],
      });
    }
  };

  const handleMouseDown = (e) => {
    // console.log("handleMouseDown", e);
    setIsDrag(true);
    isDragRef.current = true;
    const floating = refs.floating.current;
    const floatingRect = floating.getBoundingClientRect();
    const offsetX = e.clientX - floatingRect.left;
    const offsetY = e.clientY - floatingRect.top;
    setDragOffset({ x: offsetX, y: offsetY });
    dragOffsetRef.current = { x: offsetX, y: offsetY };
  };

  const handleMouseUp = (e) => {
    // console.log("handleMouseUp", e);
    setIsDrag(false);
    isDragRef.current = false;
    setDragOffset({ x: 0, y: 0 });
    dragOffsetRef.current = { x: 0, y: 0 };
  };

  return isOpen ? (
    <div
      ref={refs.setFloating}
      style={{
        ...floatingStyles,
        color: "white",
        zIndex: 2147483647,
      }}
      {...getFloatingProps()}
    >
      <Card
        rootClassName="writing-card"
        title={
          <div className="header-title" onMouseDown={handleMouseDown}>
            <img
              src={
                import.meta.env.MODE === "development"
                  ? "/icon.png"
                  : chrome.runtime.getURL("icon.png")
              }
              style={{ width: 20, height: 20, marginRight: 10 }}
            />
            {t("writingAssistant")}
          </div>
        }
        extra={
          <div>
            <CloseOutlined onClick={handleClose} />
          </div>
        }
        style={{ width: 520 }}
        headStyle={{ minHeight: 40, padding: "0 16px" }}
        bodyStyle={{
          padding: "10px 16px 16px",
          display: "flex",
          flexDirection: "column",
        }}
      >
        <main>
          {
            {
              default: (
                <DefaultView
                  templateList={templateList}
                  onClickTemplate={handleTemplateClick}
                  onStream={handleStream}
                />
              ),
              template: (
                <TemplateView
                  template={currentTemplate}
                  onBackClick={() => {
                    setShowViewType("default");
                  }}
                  onStream={handleStream}
                />
              ),
              result: (
                <ResultView
                  resultList={resultList}
                  loading={loading}
                  onStream={(room, value, template) =>
                    handleStream(roomId, value, template)
                  }
                />
              ),
            }[showViewType]
          }
        </main>
      </Card>
    </div>
  ) : null;
}

function ResultView(props) {
  const { t } = useTranslation();
  const [value, setValue] = useState("");
  const [loading, setLoading] = useState(props.loading);
  const [resultList, setResultList] = useState(props.resultList);

  const [messageApi, contextHolder] = message.useMessage();
  const currentTA = useStore((state) => state.currentTA);


  useEffect(() => {
    setLoading(props.loading);
  }, [props.loading]);

  useEffect(() => {
    setResultList([...props.resultList]);
  }, [props.resultList]);

  const handleInputChange = (e) => {
    setValue(e.target.value);
  };

  const handleCopy = () => {
    const text = resultList[0].content;
    const input = document.createElement("input");
    input.value = text;
    document.body.appendChild(input);
    input.select();
    document.execCommand("copy");
    document.body.removeChild(input);
    messageApi.success(t("复制成功"));
  };

  const handleInsert = () => {
    const text = resultList[0].content;
    console.log("currentTA", currentTA);
    // 根据attribute获取当前的textarea
    var ta = document.querySelector("textarea[" + currentTA + '="true"]');
    if (!ta) {
      ta = document.querySelector("div[" + currentTA + '="true"]');
      // 插入最里层
      while (
        ta.hasChildNodes() &&
        ta.childNodes[0].nodeType == Node.ELEMENT_NODE &&
        ta.childNodes[0].tagName !== "BR"
      ) {
        ta = ta.childNodes[0];
      }
      ta.innerHTML = text;
    } else {
      ta.value = text;
    }
    console.log("ta", ta);
    ta.dispatchEvent(new Event("input", { bubbles: true }));

    useStore.setState({ dialogVisible: false });
  };

  const handleSend = (e) => {
    if (e.shiftKey) {
      return;
    }
    e.preventDefault();
    props.onStream(null, value);
    setValue("");
  };

  return (
    <div className="writing-result-view">
      {contextHolder}
      <main>
        {resultList.length > 0 && (
          <List
            style={{
              maxHeight: window.innerHeight - 300,
              overflow: "auto",
            }}
            dataSource={resultList}
            split={false}
            renderItem={(item, index) => (
              <List.Item>
                <Card
                  title={item.title}
                  size="small"
                  headStyle={{
                    padding: "0 0 0 10px",
                    background: "rgba(140,201,255,.16)",
                    borderBottom: "0px solid #e8e8e8",
                  }}
                >
                  {item.content}
                  <Flex justify="space-between" style={{ marginTop: "10px" }}>
                    <Space>
                      <Button type="primary" onClick={handleInsert}>
                        {t("insert")}
                      </Button>
                      <Button onClick={handleCopy}>{t("copy")}</Button>
                    </Space>
                  </Flex>
                </Card>
              </List.Item>
            )}
          />
        )}
        {loading && (
          <div>
            <List.Item className="loading-item">
              <LoadingOutlined style={{ marginRight: "10px" }} />
              {t("working")}
            </List.Item>
          </div>
        )}
      </main>
      <div className="writing-input">
        <TextArea
          placeholder={t("tellMeWhatYouWantToWrite")}
          autoSize={{
            minRows: 1,
            maxRows: 5,
          }}
          value={value}
          onChange={handleInputChange}
          styles={{ textarea: { padding: "10px" } }}
          onPressEnter={handleSend}
        />
        <SendButton value={value} onClickSend={handleSend} />
      </div>
    </div>
  );
}

ResultView.displayName = "ResultView";

function TemplateView(props) {
  const { t } = useTranslation();
  const [value, setValue] = useState("");
  const handleInputChange = (e) => {
    setValue(e.target.value);
  };
  const handleClickSend = (e) => {
    if (e.shiftKey) {
      return;
    }
    e.preventDefault();
    props.onStream(null, value, props.template);
    setValue("");
  };
  return (
    <div className="writing-template-view">
      <Button
        type="text"
        icon={<LeftOutlined />}
        onClick={() => props.onBackClick()}
        style={{ padding: "4px 4px" }}
      >
        {t("back")}
      </Button>
      <div className="runner">
        <div className="title">{props.template?.title}</div>
        <TextArea
          placeholder={props.template?.prompt}
          autoSize={{
            minRows: 6,
            maxRows: 6,
          }}
          variant="borderless"
          value={value}
          onChange={handleInputChange}
          onPressEnter={handleClickSend}
        />
        <SendButton value={value} onClickSend={handleClickSend} />
      </div>
    </div>
  );
}

function DefaultView(props) {
  const { t } = useTranslation();
  const [value, setValue] = useState("");
  const handleInputChange = (e) => {
    setValue(e.target.value);
  };
  const handleClickSend = (e) => {
    if (e.shiftKey) {
      return;
    }
    e.preventDefault();
    props.onStream(null, value);
    setValue("");
  };
  return (
    <div className="writing-default-view">
      <Typography.Title
        level={5}
        style={{ display: "flex", margin: "0 0 0.5rem 0" }}
      >
        {t("ideasForYou")}
      </Typography.Title>
      <main className="main">
        <Flex className="template-list" wrap="wrap" gap={10}>
          {props.templateList.map((item) => (
            <Button
              key={item.title}
              className="template-item"
              onClick={() => props.onClickTemplate(item)}
            >
              {item.title}
            </Button>
          ))}
        </Flex>
      </main>
      <div className="writing-input">
        <TextArea
          placeholder={t("tellMeWhatYouWantToWrite")}
          autoSize={{
            minRows: 1,
            maxRows: 5,
          }}
          value={value}
          onChange={handleInputChange}
          styles={{ textarea: { padding: "10px" } }}
          onPressEnter={handleClickSend}
        />
        <SendButton value={value} onClickSend={handleClickSend} />
      </div>
    </div>
  );
}

function SendButton(props) {
  const { value } = props;
  const [text, setText] = useState(value);

  useEffect(() => {
    setText(value);
  }, [value]);

  return (
    <div
      className="writing-send-button"
      style={text ? { color: "#3872e0" } : {}}
    >
      <SendOutlined
        style={{ width: "16px", height: "16px" }}
        onClick={props.onClickSend}
      />
    </div>
  );
}

export default MainModal;
