var createError = require('http-errors');
/*
 * WordFury Express App
 */
var express = require('express');
var path = require('path');
var cookieParser = require('cookie-parser');
var logger = require('morgan');

var indexRouter = require('./routes/index');
var usersRouter = require('./routes/users');
var aiRouter = require('./routes/ai');
var stripeRouter = require('./routes/stripe');
var gptRouter = require('./routes/gpt');
var session = require('express-session')
var bodyParser = require('body-parser');
require('dotenv').config({ path: `.env.local` });


const cors = require('cors');

var app = express();
app.use(cors());
app.use(session({
  secret: process.env.SESSION_SECRET || 'change_this_secret',
  resave: false,
  saveUninitialized: true,
}))



// view engine setup
app.engine('art', require('express-art-template'));
app.set('views', path.join(__dirname, 'views'));
app.set('view engine', 'art');
const template = require('art-template')

template.defaults.root = path.join(__dirname,'views');

//配置模板的默认后缀
template.defaults.extname = '.art';
template.defaults.imports.colorReplace=function(value){
  if(value!=null && value!=''){
    return value.replace('0xFF','#');
  }else{
    return value;
  }
};


app.use(logger('dev'));
app.use(cookieParser());
app.use(express.static(path.join(__dirname, 'public')));

app.use(bodyParser.urlencoded({ extended: true }));
app.use(bodyParser.json(
  {
    limit: '20mb',
    verify: (req, res, buf) => {
      req.rawBody = buf
    }
  }
));
app.use(bodyParser.raw());
app.use(function(err, req, res, next) {
  if (err && err.message == 'request entity too large') {
    return res.json({success:false, error: 'FileSizeTooLarge' });
  }

  next();
});
//设置跨域访问
app.all("*", function (req, res, next) {
  //设置允许跨域的域名，*代表允许任意域名跨域
  res.header("Access-Control-Allow-Origin", req.headers.origin || '*');
  // //允许的header类型
  res.header("Access-Control-Allow-Headers", "Content-Type, Authorization, X-Requested-With,X-PINGOTHER");
  // //跨域允许的请求方式 
  res.header("Access-Control-Allow-Methods", "PUT,POST,GET,DELETE,OPTIONS");
  // 可以带cookies
  res.header("Access-Control-Allow-Credentials", true);
  if (req.method == 'OPTIONS') {
    res.sendStatus(200);
  } else {
    next();
  }
})

app.use('/', indexRouter);
app.use('/users', usersRouter);
app.use('/gpt', gptRouter);
app.use('/ai', aiRouter);
app.use('/stripe', stripeRouter);
app.use('/admin', require('./routes/admin'));

// catch 404 and forward to error handler
app.use(function(req, res, next) {
  next(createError(404));
});

// error handler
app.use(function(err, req, res, next) {
  // set locals, only providing error in development
  res.locals.message = err.message;
  res.locals.error = req.app.get('env') === 'development' ? err : {};

  // render the error page
  res.status(err.status || 500);
});

module.exports = app;
