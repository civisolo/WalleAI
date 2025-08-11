var express = require('express');
var router = express.Router();
var DB = require('../db.js')
const fs = require('fs');

/* GET home page. */
router.get('/', async function(req, res, next) {
  var getType="db";
  var lang = req.acceptsLanguages('en', 'zh');

  try{
    if(getType == 'db'){
      if(lang=='zh'){
        res.redirect('/zh');
      }else{
        res.render('index_en.art', {
          title: 'Sign Up',
          works:null
        });
  
      }
    }else{
      if(lang=='zh'){
        fs.readFile('prompt/prompt_zh.json', 'utf8', (err, data) => {
          if (err) {
            console.log("err:",err);
            return res.status(500).json({ message: 'Internal Server Error' });
          }
          res.render('index_zh.art', {
            title: 'Sign Up',
            works:JSON.parse(data).works
          });
        
        });
      }else{
        fs.readFile('prompt/prompt_en.json', 'utf8', (err, data) => {
          if (err) {
            console.log("err:",err);
            return res.status(500).json({ message: 'Internal Server Error' });
          }
          res.render('index_en.art', {
            title: 'Sign Up',
            works:JSON.parse(data).works
          });
    
        });
      }
    }
}catch(err){
    console.log("err:",err);
    return res.status(500).json({ message: 'Internal Server Error' });
  }
});
router.get('/en', async function(req, res, next) {
      
  res.render('index_en.art', {
    title: 'Sign Up',
    works:null
  });
});

router.get('/zh', async function(req, res, next) {
      
      res.render('index_zh.art', {
        title: 'Sign Up',
        works:null
      });
});
router.get('/sitemp', async function(req, res, next) {
      
  res.render('sitemap.art', {
  });
});


router.get('/forgot/:uid/:email', function(req, res, next) {
  res.render('forgot.art', {
    hashid:req.params.uid,
    email:req.params.email
  });
});

router.get('/team/invite/:userId', function(req, res, next) {
  //todo:
  req.session.userId=req.params.userId;
  console.log("session:",req.session.userId);
  res.redirect('/wordfury');
});

router.get('/team/invite/:userId/:email', function(req, res, next) {
  //todo:
  req.session.userId=req.params.userId;
  req.session.email=req.params.email;
  console.log("session:",req.session.userId,req.session.email);

  DB.inviteTeamByEmail(req.params.email,req.session.userId);
  res.redirect('/wordfury');
});

router.get('/invite/:userId/:email', function(req, res, next) {
  res.render('register.art', {
    inviteId:req.params.userId,
    email:req.params.email,
  });
});

router.get('/invite/:userId', function(req, res, next) {
  res.render('register.art', {
    inviteId:req.params.userId
  });
});

router.get('/version', function(req, res, next) {
  res.json({"version":"1.1.8"});
});

module.exports = router;

