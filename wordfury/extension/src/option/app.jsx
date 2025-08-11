import React, { useEffect } from "react";
import {
  Switch,
  Layout,
  theme,
  Menu,
  Typography,
  Card,
  List,
  Col,
  Row,
} from "antd";
import { useStore } from "@/store";
import { useUpdateEffect } from "ahooks";
import { useTranslation } from "react-i18next";
import "./app.styl";
import { DeleteOutlined } from "@ant-design/icons";

const { Content, Sider } = Layout;
const WebsiteList = (props) => {
    const { t } = useTranslation();
    return props.websites && props.websites.length > 0 ? (
      <>
        <Typography.Title
          level={3}
          style={{ fontWeight: 500, marginTop: "18px" }}
        >
          {props.title}
        </Typography.Title>
        <Card style={{ marginTop: "18px" }} bodyStyle={{ padding: "14px" }}>
            <Row gutter={[24, 24]}>
            {props.websites.map((item) => (
              <Col span={12} key={item}>
                <div
                  style={{
                    padding: "14px",
                    backgroundColor: "#f7f8fa",
                    borderRadius: "8px",
                    display: "flex",
                    flexDirection: "row",
                    justifyContent: "space-between",
                  }}
                >
                  <Typography.Text
                    style={{
                      overflow: "hidden",
                      textOverflow: "ellipsis",
                      whiteSpace: "nowrap",
                    }}
                  >
                    {item}
                  </Typography.Text>
                  <DeleteOutlined
                    style={{
                      fontSize: "16px",
                      color: "#ff4d4f",
                      cursor: "pointer",
                    }}
                    onClick={() => {
                      props.onDelete(item);
                    }}
                  />
                </div>
              </Col>
            ))}
          </Row>
        </Card>
      </>
    ) : null;
  };
const App = () => {
  const {
    token: { colorBgContainer, borderRadiusLG },
  } = theme.useToken();
  const { t } = useTranslation();
  const options = useStore((status) => status.options);

  const handleSidebarIconDisplayChange = (checked) => {
    useStore.setState({ options: { ...options, sidebarIconDisplay: checked } });
  };

  const handlerWitingIconDisplayChange = (checked) => {
    useStore.setState({ options: { ...options, writingIconDisplay: checked } });
  }

  useEffect(() => {
    chrome.storage?.local.get("options", (data) => {
      if (data.options !== undefined) {
        console.log("get options", data.options);
        useStore.setState({ options: data.options });
      }
    });
    chrome.storage?.onChanged.addListener((changes, areaName) => {
      console.log("changes", changes, areaName);
      if (areaName === "local" && changes.options) {
        console.log("options changed", changes.options.newValue);
        useStore.setState({ options: changes.options.newValue });
      }
    });
  }, []);
  useUpdateEffect(() => {
    console.log("options changed useUpdateEffect", options);
    chrome.storage?.local.set({ options: options });
  }, [options]);

  const handleDelete = (website) => {
    useStore.setState({
      options: {
        ...options,
        disableWebsites: options.disableWebsites.filter((i) => i !== website),
      },
    });
  };
  const handleDeleteWriting = (website) => {
    useStore.setState({
      options: {
        ...options,
        writingIconDisableWebsites: options.writingIconDisableWebsites.filter(
          (i) => i !== website
        ),
      },
    });
  }
  return (
    <Layout>
      <Content className="content">
        <div
          className="inner"
          style={{
            backgroundColor: colorBgContainer,
            borderRadius: borderRadiusLG,
          }}
        >
          <Layout
            style={{
              background: colorBgContainer,
              borderRadius: borderRadiusLG,
              flex: 1,
            }}
          >
            <Sider
              style={{
                background: colorBgContainer,
              }}
              width={200}
            >
              <Menu
                mode="inline"
                defaultSelectedKeys={["1"]}
                defaultOpenKeys={["sub1"]}
                style={{
                  height: "100%",
                  padding: "12px 10px",
                }}
                items={[{ key: "1", label: t("general") }]}
              />
            </Sider>
            <Content
              style={{
                padding: "24px",
                flex: 1,
              }}
            >
              <Typography.Title level={3} style={{ fontWeight: 500 }}>
                {t("sidebarIcon")}
              </Typography.Title>
              <p>{t("sidebarIconDesc")}</p>
              <Card
                style={{ marginTop: "18px" }}
                bodyStyle={{
                  padding: "14px",
                  display: "flex",
                  flexDirection: "row",
                  alignItems: "center",
                }}
              >
                <div>
                  <div>{t("sidebarIconAlwaysShow")}</div>
                  <div>{t("sidebarIconAlwaysShowDesc")}</div>
                </div>
                <Switch
                  checked={options.sidebarIconDisplay}
                  onChange={handleSidebarIconDisplayChange}
                  style={{ marginLeft: "50px" }}
                />
              </Card>
              <WebsiteList
                websites={options.disableWebsites}
                title={t("disableSidebarIconWebsites")}
                onDelete={handleDelete}
              />
              <Typography.Title level={3} style={{ fontWeight: 500, marginTop: "18px" }}>
                {t("writingAssistant")}
              </Typography.Title>
              <Card
                style={{ marginTop: "18px" }}
                bodyStyle={{
                  padding: "14px",
                  display: "flex",
                  flexDirection: "row",
                  alignItems: "center",
                }}
              >
                
                <Switch
                  checked={options.writingIconDisplay}
                  onChange={handlerWitingIconDisplayChange}
                  
                />
                <div>
                  <div style={{ marginLeft: "10px" }}>{t("showWritingIcon")}</div>
                </div>
              </Card>
              <WebsiteList
                websites={options.writingIconDisableWebsites}
                title={t("disableWritingIconWebsites")}
                onDelete={handleDeleteWriting}
              />
            </Content>
          </Layout>
        </div>
      </Content>
    </Layout>
  );
};


export default App;
