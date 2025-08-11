
var documentClone = document.cloneNode(true);

var article = new Readability(documentClone).parse();
var url=null;
var title=null;
var content=null;
    browser.runtime.sendMessage({action:"gettab",content: article!=null?article.textContent:""}).then((response) => {
        console.log("Received response: ", response);
        if(response.data!=null){
            url=response.data.url;
            title=response.data.title;
            content=response.data.content;
            console.log("Received title: ", response.data.title);
            
        }
    });

browser.runtime.onMessage.addListener((request, sender, sendResponse) => {
    console.log("Received request: ", request);
});
$(document).ready(function () {
    buildIcon();
});

function buildIcon(){
    var iconContainer = document.createElement("div");
    iconContainer.id = "icon-container-walle";

    // 创建图标元素
    var iconImage = document.createElement("img");
    iconImage.src =  new URL("icon.png", "https://wallebot.co").href;
    iconImage.alt = "Icon";
    iconImage.style.height = "30px"; // 设置图片大小为32px
    iconImage.style.display = "block"; // 将图像显示为块元素
    iconImage.style.margin="5px 5px 5px 8px"; // 在图像周围添加自动边距以水平居中
    // 将图标元素添加到图标容器中
    iconContainer.appendChild(iconImage);
    
    // 将图标容器添加到文档的body中
    document.body.appendChild(iconContainer);
    
    var iconContainer = document.getElementById("icon-container-walle");
    
    // 设置图标容器的样式
    iconContainer.style.position = "fixed";
    iconContainer.style.lineHeight='40px'
    iconContainer.style.right = "-55px";
    iconContainer.style.top = "80%";
    iconContainer.style.transform = "translateY(-50%)";
    iconContainer.style.width = "100px";
    iconContainer.style.height = "40px";
    iconContainer.style.zIndex=9999;
    iconContainer.style.borderRadius = "50px";
    iconContainer.style.backgroundColor = "#fff";
    iconContainer.style.boxShadow = "0 0 3px rgba(0, 0, 0, 0.5)";
    iconContainer.addEventListener("click", function() {
        var con=content!=null?'&content='+content.substring(0, 1000):"";
        window.location.href = "wallebot://?url="+encodeURIComponent(url)+'&title='+title+con;
    });

    document.body.appendChild(iconContainer);


}
function animateRight(element, targetRight, duration) {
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
}


function toggle(){
  var iconContainer = document.getElementById("icon-container-walle");

    if(iframe.style.width == "0px"){
        iframe.style.width="400px";
        animateRight(iconContainer, 345, 200);
    }
    else{
        iframe.style.width="0px";
        animateRight(iconContainer, -55, 200);
    }
}
