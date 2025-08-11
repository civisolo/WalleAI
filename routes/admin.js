/* eslint-disable no-unused-vars */

var express = require('express');
var router = express.Router();
var DB = require('../db.js')
const fs = require('fs');

router.get('/prompts', async function(req, res, next) {
    try{
        var lang = req.query.lang;
        var prompts = await DB.getAdminPrompts(lang);
        
        // console.log("prompts:",prompts);
        res.render('prompts.art',{
            works:prompts,
            lang:lang
        })
    }catch(err){
        console.log("err:",err);
    }
});

router.get('/prompts/api', async function(req, res, next) {
    try{
        var lang = req.query.lang;
        var search = req.query.search;
        var sort = req.query.sort;
        var order = req.query.order;
        var offset = req.query.offset;
        var limit = req.query.limit;
        var prompts = await DB.getAdminPromptsLimit(lang,search,offset,limit);
        var total = await DB.getAdminPromptsCount(lang,search);

        
        // console.log("prompts:",{total:total,rows:prompts});
        res.json({total:total,rows:prompts});
    }catch(err){
        console.log("err:",err);
    }
});

router.post('/prompts/update', async function(req, res, next) {
    try{
        var params = {
            work:req.body.work,
            workIcon:req.body.workIcon,
            role:req.body.role,
            lang:req.body.lang,
            case:req.body.case,
            icon:req.body.icon,
            color:req.body.color,
            today:req.body.today,
            image: req.body.image,
            model: req.body.model,
            prompt: req.body.prompt,
            form: req.body.form,
            delete: req.body.delete,
            indexWork: req.body.indexWork,
        }
        if(req.body.indexCase!=""){
            params.indexCase = parseInt(req.body.indexCase);
        }
        // 过滤form 数组中为null的值
        params.form = params.form.filter(s=>s!=null);

        // console.log("params:",params);
        var prompts = await DB.updateAdminPrompt(req.body._id,params);

        res.json(prompts);
    }catch(err){
        console.log("err:",err);
    }
});

router.post('/prompts/delete', async function(req, res, next) {
    try{
        var params = {
            _id:req.body._id,
        }
        var prompts = await DB.deleteAdminPrompt(params);
        
        // console.log("prompts:",prompts);
        res.json(prompts);
    }catch(err){
        console.log("err:",err);
    }
});


module.exports = router;
