browser.runtime.onMessage.addListener(async (request, sender, sendResponse) => {
    console.log("Received request: ", request);

    if (request.action ==='gettab')
        var data=await getTab(request.content);
        sendResponse({  data });
});

async function getTab(content) {
  const tabs = await browser.tabs.query({
    active: true,
    currentWindow: true,
  });
  var tab = tabs[0];
  console.log("tab:", tab);
    var data = { action: "urlget", tabId: tab.id, title: tab.title, url: tab.url, content: content };
  console.log("data:", data);
    return data;
}
