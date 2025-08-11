console.log = function () { };
chrome.action.onClicked.addListener(function (tab) {
  var data = JSON.stringify(
    { action: "toggle", tabId: tab.id, title: tab.title, url: tab.url },
    null,
    2
  );
  chrome.tabs.sendMessage(tab.id, data, function (response) {
    if (
      chrome.runtime.lastError &&
      chrome.runtime.lastError.message ==
        "Could not establish connection. Receiving end does not exist."
    ) {
      chrome.tabs.create({ url: "index.html" });
      return;
    }
  });
  console.log("message sent");
});
chrome.commands.onCommand.addListener(async (command) => {
  const tabs = await chrome.tabs.query({
    active: true,
    currentWindow: true,
  });
  var tab = tabs[0];
  console.log("tab:", tab);

  var data = JSON.stringify(
    { action: "toggle", tabId: tab.id, title: tab.title, url: tab.url },
    null,
    2
  );
  chrome.tabs.sendMessage(tab.id, data);
  console.log("message sent");
});

async function getTab(data) {
  const tabs = await chrome.tabs.query({
    active: true,
    currentWindow: true,
  });
  var tab = tabs[0];
  console.log("tab:", tab);
  var data = JSON.stringify(
    {
      action: "urlget",
      tabId: tab.id,
      title: tab.title,
      url: tab.url,
      content: data?.data?.content ?? "",
    },
    null,
    2
  );
  console.log("data:", data);
  if (tab.title) {
    chrome.tabs.sendMessage(tab.id, data);
  }
}
chrome.runtime.onMessage.addListener(async (req, sender, sendResponse) => {
  console.log("req:", req);
  const tabs = await chrome.tabs.query({
    active: true,
    currentWindow: true,
  });
  var tab = tabs[0];
  if(req.openOptionsPage){
    chrome.runtime.openOptionsPage();
    return;
  }
  if(req.action == "showBadge"){
    
    chrome.action.setBadgeBackgroundColor({tabId: tab.id, color: "red"}, function() {
      chrome.action.setBadgeText({tabId: tab.id, text: "1"});
      chrome.action.setBadgeTextColor({tabId: tab.id, color: "white"});
    });
    return;
  }
  if(req.action == "hideBadge"){
    chrome.action.setBadgeText({tabId: tab.id, text: ""});
    return;
  }

  var data = JSON.parse(req);
  const res = data.action;
  if (res == "getTab") {
    getTab(data);
  }
  console.log(res);
  // sendResponse("{'status':'ok'}");
});

chrome.runtime.onInstalled.addListener(async () => {
  let parent = chrome.contextMenus.create({
    title: "Walle AI",
    type: "normal",
    contexts: ["selection"],
    id: "parent",
  });
  chrome.contextMenus.create({
    id: "summarize",
    title: "Summarize",
    type: "normal",
    contexts: ["selection"],
    parentId: "parent",
  });
  chrome.contextMenus.create({
    id: "translate",
    title: "Translate",
    type: "normal",
    contexts: ["selection"],
    parentId: "parent",
  });
  chrome.contextMenus.create({
    id: "explain",
    title: "Explain",
    type: "normal",
    contexts: ["selection"],
    parentId: "parent",
  });
  chrome.contextMenus.create({
    id: "grammar",
    title: "Grammar",
    type: "normal",
    contexts: ["selection"],
    parentId: "parent",
  });
});

chrome.contextMenus.onClicked.addListener((item, tab) => {
  const mid = item.menuItemId;
  var data = JSON.stringify(
    { action: mid, tabId: tab.id, q: item.selectionText, url: tab.url },
    null,
    2
  );
  chrome.tabs.sendMessage(tab.id, data);
});
