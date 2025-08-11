const supertest = require("supertest");
/*
 * Stripe route basic test
 */
const { expect } = require('chai');
const app = require("../app");
const request = supertest(app);
const mongoose = require('mongoose');

beforeAll(done => {
    done()
  })
  
afterAll(async () => {
})

test("generate stripe pay url ", async () => {
    res = await request
      .post("/stripe/payurl")
      .send({
        userId:new mongoose.Types.ObjectId(),
        productName:"Pay for tokens",
        amount:1000
      });
     console.log(res.body)
      
});