var express = require("express");
var router = express.Router();
var DB = require("../db.js");
const rateLimit = require("express-rate-limit");

//release
var stripe = require("stripe")(process.env.STRIPE_SECRET_KEY);
var endpointSecret = process.env.STRIPE_WEBHOOK_SECRET; //release
var price = process.env.STRIPE_PRICE_ID;
if (process.env.NODE_ENV == "development") {
  //debug
  stripe = require("stripe")(process.env.STRIPE_SECRET_KEY_TEST || process.env.STRIPE_SECRET_KEY);
  endpointSecret = process.env.STRIPE_WEBHOOK_SECRET_TEST || endpointSecret;
  price = process.env.STRIPE_PRICE_ID_TEST || price;
}
const { v4: uuidv4 } = require("uuid");

/* GET users listing. */
router.get("/abc", async function (req, res, next) {
  res.send("respond with a resource");
});
const limiter = rateLimit({
  windowMs: 1 * 60 * 1000, // 3 minutes
  max: 600, // limit each IP to 100 requests per windowMs
});

//  apply to all requests
router.use(limiter);

const repeatLimiter = rateLimit({
  windowMs: 5 * 1000, // 1 hour window
  max: 1, // start blocking after 5 requests
  message:
    "Too many accounts requests from this IP, please try again after 10 seconds",
});

router.get("/payurl/:userid", repeatLimiter, async (req, res) => {
  try {
    const orderId = uuidv4();
    const priceR = await stripe.prices.retrieve(price);
    // 生成 Payment Link
    const link = await stripe.paymentLinks.create({
      line_items: [
        {
          price: priceR.id,
          quantity: 1,
        },
      ],
      metadata: {
        order_id: orderId,
        userId: req.params.userid,
      },
    });
    //db insert order table
    await DB.makeStripeOrder(req.params.userid, {
      outTradeNo: orderId,
      status: "unpay",
    });
    res.redirect(link.url);
  } catch (e) {
    res.json({ error: "server error" });
    console.error(e);
  }
});

router.post("/webhook", async (req, res) => {
  const sig = req.headers["stripe-signature"];
  let event;
  try {
    event = stripe.webhooks.constructEvent(req.rawBody, sig, endpointSecret);
  } catch (err) {
    console.log(`Webhook Error: ${err.message}`, req.headers, req.rawBody);
    res.status(400).send(`Webhook Error: ${err.message}`);
    return;
  }

  // Handle the event
  switch (event.type) {
    case "payment_intent.succeeded":
      const paymentIntentSucceeded = event.data.object;
      // Then define and call a function to handle the event payment_intent.succeeded
      break;
    // ... handle other event types
    case "checkout.session.completed":
      const checkoutIntent = event.data.object;
      console.log(checkoutIntent.metadata);
      var orderId = checkoutIntent.metadata.order_id;
      var userId = checkoutIntent.metadata.userId;
      await DB.updateStripeOrder(userId, orderId, 1000000);
      //update user data todo
      // Then define and call a function to handle the event payment_intent.succeeded
      break;
    // ... handle other event types
    default:
      console.log(`Unhandled event type ${event.type}`);
  }
  res.json({ error: "no" });
});

module.exports = router;
